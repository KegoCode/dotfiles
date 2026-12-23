-- Descarga lazy.nvim la primera vez. Parte de la plantilla oficial de LazyVim.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  local salida = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", repo, lazypath })
  if vim.v.shell_error ~= 0 then
    -- Sin internet: Neovim se abre igual, sin plugins.
    vim.api.nvim_echo({ { "No se pudo descargar lazy.nvim. Neovim se abre sin plugins.\n" .. salida, "WarningMsg" } }, true, {})
    return
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { import = "plugins" }, -- Tus plugins: archivos en lua/plugins/
  },
  defaults = { lazy = false, version = false },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = true, notify = false }, -- Busca actualizaciones sin avisar; se instalan con :Lazy
  performance = {
    rtp = { disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin" } },
  },
})
