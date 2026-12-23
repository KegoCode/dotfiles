-- Plugins propios. Cada archivo de esta carpeta se carga solo.
return {
  -- tokyonight, el tema que trae LazyVim, con los colores de karch: los de la terminal y el escritorio.
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night",
      on_colors = function(c)
        c.bg, c.bg_dark, c.bg_float, c.bg_popup = "#0b0e14", "#0b0e14", "#111821", "#111821"
        c.bg_sidebar, c.bg_statusline, c.bg_highlight = "#0b0e14", "#111821", "#16202b"
        c.bg_visual, c.border = "#22303d", "#22303d"
        c.fg, c.fg_dark, c.fg_float, c.fg_sidebar = "#c8d3df", "#a9b6c4", "#c8d3df", "#a9b6c4"
        c.comment, c.fg_gutter = "#64748a", "#3a4858"
        c.blue, c.cyan, c.teal = "#33ccff", "#1fe5cc", "#1cbfae"
        c.green, c.yellow, c.red, c.magenta = "#00ff99", "#ffc857", "#ff5c7a", "#b794f6"
      end,
    },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight" } },
}
