-- managed by ivn-term

-- Read theme from file, default to flexoki-dark
local theme_file = vim.fn.expand("~/.config/ivn-term/nvim.theme")
local theme = "flexoki-dark"
if vim.fn.filereadable(theme_file) == 1 then
  theme = vim.fn.readfile(theme_file)[1] or "flexoki-dark"
end

return {
  { "kepano/flexoki-neovim", name = "flexoki" },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = theme },
  },
}
