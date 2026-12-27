-- karch: configuración inicial de Hyprland 0.57 (Lua).
-- Parte del ejemplo oficial (/usr/share/hypr/hyprland.lua). Los cambios
-- respecto a él están marcados con "Kego".
--
-- Atajos principales (Super = tecla Windows). La lista completa: Super+F1.
--   Super+Enter  terminal (Alacritty)   Super+Espacio  lanzador (fuzzel)
--   Super+Ctrl+Enter  terminal de reserva (foot)
--   Super+Q  cerrar ventana             Super+B  mostrar u ocultar la barra
--   Super+F  navegador (Brave)          Super+N  VS Code
--   Super+E  archivos (Thunar)          Super+Mayús+E  archivos en la terminal (yazi)
--   Super+H J K L  pasar a otra ventana (izquierda, abajo, arriba, derecha)
--   Super+Mayús+H J K L  mover la ventana
--   Super+1..0  cambiar de escritorio   Super+Mayús+1..0  llevar la ventana
--   Super+Ctrl+L  bloquear pantalla     Super+M  menú de sesión
--
-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/configuring/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
-- Kego: con "auto", Hyprland calcula la escala con el tamaño de la pantalla. La del portátil
-- (15,6" a 1920x1080) saldría al 150 %; así queda al 125 %, como en Windows.
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1.25,
})
-- Kego: las máquinas virtuales dicen que su pantalla mide 0 mm, y "auto" las pondría al 200 %.
hl.monitor({
    output   = "Virtual-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
-- Kego: con la tapa cerrada y un monitor conectado, la pantalla del portátil se apaga y todo pasa al
-- monitor. El script mira cómo está la tapa, así que da igual qué haya cambiado.
local tapa = "sh ~/.config/hypr/scripts/tapa.sh"
for _, cambio in ipairs({ "hyprland.start", "config.reloaded", "monitor.added", "monitor.removed" }) do
    hl.on(cambio, function () hl.exec_cmd(tapa) end)
end
hl.bind("switch:Lid Switch", hl.dsp.exec_cmd(tapa), { locked = true })


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "alacritty"  -- Kego
local fileManager = "thunar"     -- Kego
local menu        = "fuzzel"     -- Kego


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function ()
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

-- Kego: programas que se abren con la sesión
hl.on("hyprland.start", function ()
    hl.exec_cmd("waybar")                          -- barra superior
    hl.exec_cmd("mako")                            -- notificaciones
    hl.exec_cmd("systembus-notify")                -- avisos del sistema: earlyoom, cuando cierra un programa por falta de memoria
    hl.exec_cmd("hypridle")                        -- atenúa, bloquea y suspende por inactividad
    hl.exec_cmd("hyprpaper")                       -- fondo: ~/.config/hypr/hyprpaper.conf
    hl.exec_cmd("hyprsunset")                      -- luz nocturna: ~/.config/hypr/hyprsunset.conf
    hl.exec_cmd("udiskie")                         -- monta las memorias USB al conectarlas
    hl.exec_cmd("wl-paste --watch cliphist store") -- guarda el historial del portapapeles
    hl.exec_cmd("sh ~/.config/hypr/scripts/bateria.sh") -- avisa cuando queda poca batería
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent") -- pide la contraseña cuando hace falta
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10, -- Kego

        border_size = 2,

        col = {
            active_border   = { colors = {"rgba(33ccffff)", "rgba(00ff99ff)"}, angle = 45 }, -- Kego: el degradado de la K
            inactive_border = "rgba(22303dff)", -- Kego
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 0.9, -- Kego: las demás ventanas, algo transparentes

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 6,  -- Kego
            passes    = 2,  -- Kego
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,     -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = true,  -- Kego: el fondo lo pone hyprpaper
        background_color        = 0xff0b0e14, -- Kego: color de fondo si hyprpaper no arranca
        disable_splash_rendering = true, -- Kego: sin la frase de Hyprland abajo del fondo
    },
})


----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "latam", -- Kego: teclado latinoamericano
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true, -- Kego: como en Windows
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/configuring/core/devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more
-- Kego: programas
hl.bind(mainMod .. " + Return",        hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + CTRL + Return", hl.dsp.exec_cmd("foot"))     -- por si Alacritty no abre
hl.bind(mainMod .. " + space",         hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + R",             hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + F",             hl.dsp.exec_cmd("brave"))
hl.bind(mainMod .. " + N",             hl.dsp.exec_cmd("code"))
hl.bind(mainMod .. " + E",             hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + E",     hl.dsp.exec_cmd("foot yazi")) -- foot muestra las imágenes
hl.bind(mainMod .. " + SHIFT + V",     hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu --prompt 'Portapapeles: ' | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + SHIFT + C",     hl.dsp.exec_cmd("hyprpicker -a -n")) -- copia el color de un punto
hl.bind(mainMod .. " + SHIFT + T",     hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/texto.sh")) -- copia el texto de una zona

-- Kego: capturas
hl.bind("Print",               hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/captura.sh pantalla"))
hl.bind("SHIFT + Print",       hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/captura.sh zona"))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/captura.sh editar"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/grabar.sh")) -- otra vez para terminar

-- Kego: sesión y ayuda
hl.bind(mainMod .. " + F1",         hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/teclas.sh"))      -- chuleta de teclas
hl.bind(mainMod .. " + apostrophe", hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/teclas.sh"))      -- la tecla de "?", por si F1 necesita Fn
hl.bind(mainMod .. " + M",          hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/menu-sesion.sh"))
hl.bind(mainMod .. " + CTRL + L",   hl.dsp.exec_cmd("loginctl lock-session")) -- hypridle lanza hyprlock
hl.bind(mainMod .. " + CTRL + Q",   hl.dsp.exec_cmd("hyprshutdown"))          -- cerrar sesión
hl.bind(mainMod .. " + CTRL + R",   hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mainMod .. " + B",          hl.dsp.exec_cmd("pkill -USR1 -x waybar")) -- mostrar u ocultar la barra

-- Kego: ventanas
hl.bind(mainMod .. " + Q",   hl.dsp.window.close())
hl.bind(mainMod .. " + C",   hl.dsp.window.close())
hl.bind(mainMod .. " + V",   hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P",   hl.dsp.window.pseudo())
hl.bind(mainMod .. " + T",   hl.dsp.layout("togglesplit"))    -- dwindle only
hl.bind(mainMod .. " + Tab", hl.dsp.window.cycle_next())

-- Kego: H J K L o las flechas pasan a otra ventana; con Mayús, la mueven
for direccion, teclas in pairs({ left = { "H", "left" }, down = { "J", "down" }, up = { "K", "up" }, right = { "L", "right" } }) do
    for _, tecla in ipairs(teclas) do
        hl.bind(mainMod .. " + " .. tecla,         hl.dsp.focus({ direction = direccion }))
        hl.bind(mainMod .. " + SHIFT + " .. tecla, hl.dsp.window.move({ direction = direccion }))
    end
end

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/nivel.sh volumen 5%+"),  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/nivel.sh volumen 5%-"),  { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/nivel.sh volumen mudo"), { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),    { locked = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/nivel.sh brillo 5%+"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/nivel.sh brillo 5%-"),   { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Kego: cada programa se abre en su escritorio, el del icono de la barra.
-- Para saber la clase de una ventana:  hyprctl activewindow | grep class
for escritorio, clases in pairs({
    ["2"] = "brave-browser|firefox",
    ["3"] = "[Cc]ode",
    ["4"] = "obsidian|discord",
    ["5"] = "vlc|com.obsproject.Studio",
}) do
    hl.window_rule({ match = { class = "^(" .. clases .. ")$" }, workspace = escritorio })
end

-- Kego: sin transparencia donde los colores importan, aunque no sea la ventana activa.
hl.window_rule({
    match  = { class = "^(mpv|vlc|imv|com.obsproject.Studio|brave-browser|firefox|gimp.*|org.inkscape.Inkscape|scrcpy|org.remmina.Remmina)$" },
    opaque = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})
