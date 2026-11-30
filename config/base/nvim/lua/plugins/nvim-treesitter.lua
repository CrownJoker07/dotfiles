-- Omitted filetype lists default to the parser name.
local languages = {
  { "bash", { "bash", "sh" } },
  { "c_sharp", { "cs" } },
  { "json" },
  { "kotlin" },
  { "lua" },
  { "markdown" },
  { "markdown_inline", {} },
  { "python" },
  { "typescript", { "typescript", "typescriptreact" } },
  { "vim" },
  { "vimdoc", { "help" } },
}

local parsers = {}
local filetypes = {}
for _, language in ipairs(languages) do
  local parser, supported_filetypes = unpack(language)
  parsers[#parsers + 1] = parser
  vim.list_extend(filetypes, supported_filetypes or { parser })
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      if vim.fn.has("win32") == 1 and vim.fn.executable("clang") == 1 then
        vim.env.CC = "clang"
      end

      if #vim.api.nvim_list_uis() > 0 then
        if vim.fn.executable("tree-sitter") == 1 then
          require("nvim-treesitter").install(parsers)
        else
          vim.api.nvim_create_autocmd("User", {
            pattern = "MasonToolsUpdateCompleted",
            once = true,
            callback = function()
              if vim.fn.executable("tree-sitter") == 1 then
                require("nvim-treesitter").install(parsers)
              end
            end,
          })
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = filetypes,
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },
}
