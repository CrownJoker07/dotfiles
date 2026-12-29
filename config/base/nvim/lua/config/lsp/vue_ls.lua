return {
  name = "vue_ls",
  config = {
    cmd = { "vue-language-server", "--stdio" },
    filetypes = { "vue" },
    root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
    handlers = {
      ["tsserver/request"] = function(_, params, ctx)
        local client = vim.lsp.get_client_by_id(ctx.client_id)
        local id, command, payload = unpack(params[1])
        local function forward(attempt)
          local ts = vim.lsp.get_clients({ name = "ts_ls", bufnr = ctx.bufnr })[1]
          -- ts_ls may still be initializing when Vue sends its first request.
          if not ts and attempt < 10 then
            vim.defer_fn(function()
              forward(attempt + 1)
            end, 100)
            return
          end
          if not ts then
            client:notify("tsserver/response", { { id, vim.NIL } })
            return
          end

          ts:exec_cmd({
            title = "Vue",
            command = "typescript.tsserverRequest",
            arguments = { command, payload },
          }, { bufnr = ctx.bufnr }, function(_, result)
            client:notify("tsserver/response", { { id, result and result.body or vim.NIL } })
          end)
        end
        forward(0)
      end,
    },
  },
}
