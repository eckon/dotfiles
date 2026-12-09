local autocmd = vim.api.nvim_create_autocmd
local augroup = require("eckon.helper.utils").augroup("lsp")
local cc = require("eckon.helper.custom-command").custom_command

require("eckon.plugin.lsp.nvim-lspconfig")
require("eckon.plugin.lsp.blink")
require("eckon.plugin.lsp.schemastore")

-- Languages with special plugins or setups
require("eckon.plugin.lsp.lazydev")
require("eckon.plugin.lsp.easy-dotnet")

-- NOTE: this is just the default, other parts might overwrite it again (e.g. root_markers)
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
  root_markers = { ".git" },
})

-- NOTE: binaries are installed via mise (`config/mise/config.toml`) and need to be in the path
-- NOTE: some other languages specific lsps might be configured with custom tool
-- NOTE: lsp settings are in the `/lsp` folder, they extent (not replace) lspconfig
vim.lsp.enable({
  "cssls",
  "emmet_language_server",
  "html",
  "jsonls",
  "marksman",
  "pyright",
  "rust_analyzer",
  "taplo",
  "terraformls",
  "tsc",
  "vimls",
  "yamlls",
})

-- enable inlay hints by default in all buffers with lsp and this feature
vim.lsp.inlay_hint.enable(true)

-- enable multi update/highlight, e.g. html tags highlight closing and updating it (emmet might also do it without this)
vim.lsp.linked_editing_range.enable(true)

-- configure css (and other) color highlights to be an inline box instead of a background (default)
vim.lsp.document_color.enable(true, {}, { style = "virtual" })

-- NOTE: other things to consider, which might not be active by default
-- - code lense
-- - inline completion

autocmd("lspattach", {
  desc = "Add lsp specific key maps for current buffer",
  callback = function(args)
    local bind_map = require("eckon.helper.utils").bind_map
    local nmap = function(lhs, rhs, desc)
      bind_map("n")(lhs, rhs, {
        desc = "LSP: " .. desc,
        buf = args.buf,
      })
    end

    -- `K` is default to hover in neovim, see `lsp-defaults` for more

    nmap("gd", function()
      require("snacks").picker.lsp_definitions()
    end, "Go to definitions")

    nmap("grr", function()
      require("snacks").picker.lsp_references()
    end, "Go to references")

    nmap("gri", function()
      require("snacks").picker.lsp_implementations()
    end, "Go to implementations")

    nmap("grt", function()
      require("snacks").picker.lsp_type_definitions()
    end, "Go to type definition")

    -- set by default neovim, aligned with closest function in snacks
    nmap("gO", function()
      require("snacks").picker.lsp_symbols()
    end, "Go to document symbol")

    nmap("gs", function()
      require("snacks").picker.lsp_symbols()
    end, "Go to buffer symbols")

    nmap("gS", function()
      require("snacks").picker.lsp_workspace_symbols()
    end, "Go to workspace symbols")
  end,
  group = augroup,
})

autocmd("LspProgress", {
  desc = "Show LSP progress independent on notifier",
  callback = function(ev)
    local value = ev.data.params.value
    if type(value) ~= "table" then
      return
    end

    -- one message per progress token, so parallel progresses do not overwrite each other
    local is_done = value.kind == "end"
    vim.api.nvim_echo({ { value.message or (is_done and "Done" or "Processing") } }, false, {
      id = ("lsp.%s.%s"):format(ev.data.client_id, ev.data.params.token),
      kind = "progress",
      source = "Lsp",
      title = value.title,
      status = is_done and "success" or "running",
      percent = value.percentage,
    })
  end,
  group = augroup,
})

cc.add("Toggle inlay hints", {
  desc = "Enable and disable inlay hints",
  callback = function()
    if vim.lsp.inlay_hint.is_enabled() then
      vim.lsp.inlay_hint.enable(false)
    else
      vim.lsp.inlay_hint.enable(true)
    end
  end,
})
