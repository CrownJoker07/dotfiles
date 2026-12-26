vim.api.nvim_create_autocmd("BufReadCmd", {
  group = vim.api.nvim_create_augroup("config_kotlin_jar_sources", { clear = true }),
  pattern = "jar://*!/*",
  desc = "Read Kotlin LSP sources from JAR archives",
  callback = function(event)
    local archive, entry = event.match:match("^jar://(.+)!/(.+)$")
    entry = vim.uri_decode(entry)
    local options = vim.bo[event.buf]
    if vim.endswith(entry, ".class") or vim.endswith(entry, ".kotlin_builtins") then
      local client = vim.lsp.get_clients({ name = "kotlin_lsp" })[1]
      local response = client and client:request_sync("workspace/executeCommand", {
        command = "decompile",
        arguments = { vim.uri_from_bufnr(event.buf) },
      }, 5000, event.buf)
      local result = response and response.result
      if type(result) ~= "table" or type(result.code) ~= "string" then
        local reason = response and response.err and response.err.message
        vim.notify(reason or "Kotlin LSP could not load " .. entry, vim.log.levels.WARN)
        return
      end

      vim.api.nvim_buf_set_lines(event.buf, 0, -1, false, vim.split(result.code, "\n", { plain = true }))
      options.buftype = "nowrite"
      options.swapfile = false
      options.modified = false
      options.modifiable = false
      options.filetype = result.language and result.language:lower() or "java"
    else
      vim.fn["zip#Read"]("zipfile://" .. vim.uri_decode(archive) .. "::" .. entry, 1)
    end
    options.readonly = true
  end,
})

local function native_locations(item, symbol, is_call)
  local toolchain, library = item.filename:match("^(.+)/klib/(.+)/default/linkdata/")
  if not (library and vim.endswith(item.filename, ".knm")) then
    return { item }
  end

  library = toolchain .. "/klib/" .. library
  local klib = toolchain .. "/bin/klib"
  if vim.fn.executable(klib) ~= 1 then
    vim.notify("Kotlin/Native klib tool is unavailable: " .. klib, vim.log.levels.WARN)
    return {}
  end

  -- Kotlin LSP cannot decompile file:// KLIB metadata. The CLI dump has different line numbers.
  local result = vim.system({ klib, "dump-metadata", library }, { text = true }):wait(10000)
  if result.code ~= 0 then
    vim.notify("Kotlin/Native metadata dump failed: " .. vim.trim(result.stderr), vim.log.levels.WARN)
    return {}
  end

  local filename = "klib-metadata://" .. library
  local lines = vim.split(result.stdout, "\n", { plain = true, trimempty = true })
  local matches, preferred = {}, {}
  for row, line in ipairs(lines) do
    -- Class names in the metadata dump can be qualified, such as platform/Foundation/NSUserDefaults.
    local kind, col = line:match("%s(%a+)%s+()" .. vim.pesc(symbol) .. "%f[^%w_./]")
    if not kind then
      kind, col = line:match("%s(%a+)%s+[%w_./]+[/.]()" .. vim.pesc(symbol) .. "%f[^%w_./]")
    end
    if kind == "val" or kind == "var" or kind == "fun" or kind == "class" or kind == "interface"
      or kind == "object" or kind == "typealias" then
      local location = { filename = filename, lnum = row, col = col, text = vim.trim(line) }
      table.insert(matches, location)
      if (is_call and kind == "fun") or (not is_call and (kind == "val" or kind == "var")) then
        table.insert(preferred, location)
      end
    end
  end

  if #matches == 0 then
    vim.notify("Kotlin/Native declaration not found in metadata: " .. symbol, vim.log.levels.WARN)
    return {}
  end

  local buf = vim.fn.bufadd(filename)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].swapfile = false
  vim.fn.bufload(buf)
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modified = false
  vim.bo[buf].modifiable = false
  for _, location in ipairs(matches) do
    location.bufnr = buf
  end
  return #preferred > 0 and preferred or matches
end

local function definition()
  local word = vim.fn.expand("<cword>")
  local tail = vim.fn.getline("."):sub(vim.fn.col("."))
  local is_call = tail:match("^[%w_]*%s*%(") ~= nil
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()
  vim.lsp.buf.definition({
    on_list = function(list)
      if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= buf then
        return
      end
      local items = {}
      for _, item in ipairs(list.items) do
        vim.list_extend(items, native_locations(item, word, is_call))
      end
      if #items == 1 then
        local item = items[1]
        local location = item.user_data
        local uri = location and (location.uri or location.targetUri) or vim.uri_from_bufnr(item.bufnr)
        local target = vim.uri_to_bufnr(uri)
        vim.fn.bufload(target)
        if item.lnum > vim.api.nvim_buf_line_count(target) then
          vim.notify("Kotlin LSP definition line is unavailable in " .. item.filename, vim.log.levels.WARN)
          return
        end
        local pos = { line = item.lnum - 1, character = item.col - 1 }
        vim.api.nvim_win_call(win, function()
          vim.lsp.util.show_document({
            uri = uri,
            range = { start = pos, ["end"] = pos },
          }, "utf-8")
        end)
      elseif #items > 1 then
        list.items = items
        vim.fn.setqflist({}, " ", list)
        vim.cmd("botright copen")
      end
    end,
  })
end

return {
  name = "kotlin_lsp",
  definition = definition,
  config = {
    cmd = { "intellij-server", "--stdio" },
    filetypes = { "kotlin" },
    root_markers = {
      "settings.gradle",
      "settings.gradle.kts",
      "pom.xml",
      "build.gradle",
      "build.gradle.kts",
      "workspace.json",
    },
    workspace_required = true,
  },
}
