---@type vim.lsp.Config
return {
  handlers = {
    -- jsonls still warns about trailing commas (519) in jsonc, drop them
    ["textDocument/diagnostic"] = function(err, result, ctx)
      local bufnr = ctx.bufnr
      if result and result.items and bufnr and vim.bo[bufnr].filetype == "jsonc" then
        result.items = vim.tbl_filter(function(d)
          return d.code ~= 519
        end, result.items)
      end
      vim.lsp.diagnostic.on_diagnostic(err, result, ctx)
    end,
  },
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
}
