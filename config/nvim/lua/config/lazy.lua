-- La primera vez descarga lazy.nvim y LazyVim, en las versiones guardadas en lazy-lock.json. Si faltara
-- LazyVim, lazy.nvim aún no conocería los demás plugins: los borraría de esa lista y los instalaría en
-- su última versión. Parte de la plantilla oficial de LazyVim.
local plugins = vim.fn.stdpath("data") .. "/lazy/"
local hay_lista, guardadas = pcall(function()
  return vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath("config") .. "/lazy-lock.json"), "\n"))
end)
for _, repo in ipairs({ "folke/lazy.nvim", "LazyVim/LazyVim" }) do
  local nombre = vim.fs.basename(repo)
  local carpeta = plugins .. nombre
  if not vim.uv.fs_stat(carpeta) then
    local salida = vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/" .. repo .. ".git", carpeta })
    if vim.v.shell_error ~= 0 then
      -- Sin internet: Neovim se abre igual, sin plugins.
      vim.api.nvim_echo({ { "No se pudo descargar " .. nombre .. ". Neovim se abre sin plugins.\n" .. salida, "WarningMsg" } }, true, {})
      return
    end
    if hay_lista and guardadas[nombre] then
      vim.fn.system({ "git", "-C", carpeta, "checkout", "-q", guardadas[nombre].commit })
    end
  end
end
vim.opt.rtp:prepend(plugins .. "lazy.nvim")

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
