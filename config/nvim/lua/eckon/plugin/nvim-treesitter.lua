-- NOTE: this plugin needs the `tree-sitter-cli` to exist in the environment
vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

-- NOTE: this plugin runs the setup call with default values on adding, so no need to do anything here
local treesitter = require("nvim-treesitter")

-- handle fenced code blocks in markdown, or in vim help, these are not getting auto installed as its based on filetype
treesitter.install({
  "bash",
  "json",
  "lua",
  "sql",
  "vim",
})

-- enforce an update on startup to never be outdated
treesitter.update()

-- filetypes where treesitter should not be started
local excluded_filetypes = {
  "csv", -- normal highlight is way better (show cases different columns)
}

---Start treesitter in a buffer, if it still exists and the parser is available
---@param buf integer
---@param lang string
local start = function(buf, lang)
  if vim.api.nvim_buf_is_valid(buf) and vim.treesitter.language.add(lang) then
    vim.treesitter.start(buf, lang)
  end
end

-- installation and starting of treesitter does not happen automatically anymore, so handle it by filetype
vim.api.nvim_create_autocmd("FileType", {
  desc = "Start and install treesitter on filetypes that exist",
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match) or args.match
    local ts_exists = vim.list_contains(treesitter.get_available(), lang)
    local is_excluded = vim.list_contains(excluded_filetypes, args.match)
    if not ts_exists or is_excluded then
      return
    end

    if vim.list_contains(treesitter.get_installed(), lang) then
      return start(args.buf, lang)
    end

    -- install missing parser in the background, start treesitter when it is done
    local task = vim.async.run("treesitter-install-" .. lang, function()
      local err = vim.async.await(function(done)
        local install = treesitter.install(lang)
        install:await(vim.schedule_wrap(done))
        return install
      end)
      if err then
        error(("treesitter: installing %q failed: %s"):format(lang, err), 0)
      end

      start(args.buf, lang)
    end)

    task:raise_on_error()
  end,
  group = require("eckon.helper.utils").augroup("treesitter"),
})

-- add keybindings for easier dynamic selections
local bind_map = require("eckon.helper.utils").bind_map
local vmap = function(lhs, rhs, desc)
  bind_map("x")(lhs, rhs, {
    desc = "Treesitter: " .. desc,
    remap = true,
  })
end

vmap("<CR>", "an", "Increase selection")
vmap("<BS>", "in", "Decrease selection")
