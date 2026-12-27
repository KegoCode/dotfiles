# dotfiles

Mi escritorio para Arch Linux: Hyprland, barra, lanzador, terminal y Neovim. Cian `#33ccff` y verde `#00ff99` sobre `#0b0e14`, con atajos al estilo de Qtile. Nació en karch, mi propio Arch Linux, pero funciona en cualquier Arch con Hyprland 0.57 o posterior.

![Escritorio con fastfetch, una terminal y btop](capturas/escritorio.png)

| Lanzador y notificaciones | Pantalla de bloqueo |
|---|---|
| ![Lanzador](capturas/lanzador.png) | ![Pantalla de bloqueo](capturas/bloqueo.png) |

## Instalar

```bash
sudo pacman -S --needed git
git clone https://github.com/KegoCode/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

Mira qué haría, sin cambiar nada:

```bash
./instalar.sh --ver
```

Y elige una de las dos:

```bash
./instalar.sh              # Solo la configuración
./instalar.sh --paquetes   # También los programas que usa
```

Después cierra la sesión y vuelve a entrar.

- **Lo que ya tenías** se guarda antes en `~/.local/state/dotfiles/original/`.
- **Se puede repetir** las veces que quieras: solo cambia lo que falte.
- **No borres `~/dotfiles`:** los archivos de `~/.config` son enlaces a esa carpeta. Si la mueves, ejecuta `./instalar.sh` otra vez.
- **Los paquetes** están en `paquetes.txt` y `paquetes-aur.txt` (estos necesitan `paru` o `yay`). `--paquetes` también actualiza el sistema, porque Arch no admite actualizaciones a medias.
- **No toca** nada fuera de tu carpeta personal, salvo los paquetes si los pides. Tampoco el inicio de sesión: si no tienes uno, abre Hyprland con `start-hyprland`.

### En otro equipo

Está hecho para mi portátil. Revisa esto:

| Qué | Dónde se cambia |
|---|---|
| Pantalla del portátil al 125 % (15,6" a 1920x1080) | `scale` de `eDP-1` en `config/hypr/hyprland.lua`. Con `"auto"` lo decide Hyprland. Si la tuya no se llama `eDP-1` (míralo con `hyprctl monitors`), cámbiala también en `config/hypr/scripts/tapa.sh` |
| Teclado latinoamericano | `kb_layout` en `config/hypr/hyprland.lua` |
| Fecha en español de Colombia. Sin ese idioma en el sistema, no sale el reloj de la barra | Actívalo: descomenta `es_CO.UTF-8` en `/etc/locale.gen` y ejecuta `sudo locale-gen`. O cambia `locale` en `config/waybar/config.jsonc` |
| Clic en la red abre `impala`, que necesita `iwd` | Con NetworkManager, cambia `foot impala` por `foot nmtui` en `config/waybar/config.jsonc` |
| Bloquea a los 5 minutos y suspende a los 30 | `config/hypr/hypridle.conf` |
| Modo oscuro en Firefox y los programas GTK 4 | `gsettings set org.gnome.desktop.interface color-scheme prefer-dark` |

Los servidores de lenguajes de Neovim necesitan `npm`: instálalo con `mise use -g node@lts` o `sudo pacman -S npm`.

## Actualizar

```bash
cd ~/dotfiles && git pull && ./instalar.sh
```

Recarga Hyprland con **Super+Ctrl+R**. Para la barra y las notificaciones, cierra la sesión y vuelve a entrar.

La barra enseña cuántas actualizaciones del sistema y del AUR hay pendientes; sin ninguna, no se ve nada. Con un clic se abre una terminal y se actualiza. Si llevas más de dos semanas sin hacerlo, el número se pone amarillo y sale un aviso al día. Los días están en `config/hypr/scripts/actualizaciones.sh`.

## Monitor externo

Al conectar un monitor se usan las dos pantallas. Si cierras la tapa, la del portátil se apaga y sus ventanas pasan al monitor; al abrirla o desconectar el monitor, vuelve. Sin monitor, cerrar la tapa suspende el portátil. Lo hace `config/hypr/scripts/tapa.sh`.

## Deshacer

```bash
./instalar.sh --deshacer
```

Quita los enlaces y devuelve lo que había antes. Si cambiaste algo después de instalar, no lo borra: queda en `~/.local/state/dotfiles/reemplazado/`. No desinstala paquetes. También vale `--deshacer --ver`.

## Atajos

**Super** es la tecla Windows. **Super+F1** muestra la lista completa.

| Atajo | Acción |
|---|---|
| Super+Enter / Super+Ctrl+Enter | Terminal (Alacritty) / terminal de reserva (foot) |
| Super+Espacio | Buscar y abrir un programa |
| Super+F / Super+N | Brave / VS Code |
| Super+E / Super+Mayús+E | Archivos (Thunar) / archivos en la terminal (yazi) |
| Super+Q | Cerrar la ventana |
| Super+H J K L o flechas | Pasar a otra ventana; con Mayús, moverla |
| Super+V / Super+T | Ventana flotante / cambiar la división |
| Super+1…0 | Ir a un escritorio; con Mayús, llevar la ventana |
| Super+B | Mostrar u ocultar la barra |
| Super+Mayús+V | Historial del portapapeles |
| Super+Mayús+T | Copiar el texto de una zona de la pantalla, aunque sea una imagen o un vídeo |
| Impr Pant / Mayús+Impr Pant / Super+Impr Pant | Captura de la pantalla / de una zona / de una zona para dibujar encima |
| Super+Mayús+Impr Pant | Grabar la pantalla: arrastra para elegir una zona o haz clic para grabarla entera. Con el mismo atajo termina. Va a `~/Vídeos/Grabaciones`, con el sonido del equipo |
| Super+Ctrl+L / Super+M | Bloquear / menú de sesión |

En la terminal: `ll`, `lt`, `z carpeta`, `lg` (lazygit), `gst`, `dcu` (docker compose up), `mkcd`, `abrir`, `copiar`, `actualizar`. Están todos en `config/bash/terminal.bash`. En karch, `actualizar` trae también los cambios de karch y de estos dotfiles, `copias` maneja las copias de seguridad y `volver` devuelve el sistema a un snapshot anterior.

## Qué hay y dónde va

Cada archivo de `config/` va a la misma ruta de `~/.config/`:

| Carpeta | Qué es |
|---|---|
| `config/hypr/` | Hyprland, bloqueo, inactividad, fondo, luz nocturna, scripts y lista de teclas |
| `config/waybar/`, `config/mako/`, `config/fuzzel/` | Barra, notificaciones y lanzador |
| `config/alacritty/`, `config/foot/` | Terminales |
| `config/bash/terminal.bash` | Prompt, alias y herramientas. Lo carga un bloque que se añade a `~/.bashrc` |
| `config/nvim/` | Neovim con LazyVim |
| `config/btop/`, `config/fastfetch/` | Monitor y resumen del sistema |
| `config/gtk-3.0/`, `config/gtk-4.0/` | Modo oscuro en los programas GTK |
| `config/mimeapps.list` | Con qué programa se abre cada archivo |

Son enlaces, menos `btop.conf`, los dos `settings.ini` de GTK, `mimeapps.list`, `lazyvim.json` y `lazy-lock.json`, que se copian porque los programas los reescriben. Si uno de ellos ha cambiado, el instalador lo respeta.

Los lenguajes que añadas en Neovim con `:LazyExtras` se guardan en esa copia. Para llevarlos a tus otros equipos: `cp ~/.config/nvim/lazyvim.json ~/dotfiles/config/nvim/` y haz commit.

## Plugins de Neovim

Neovim instala las versiones guardadas en `config/nvim/lazy-lock.json`, que se han probado juntas. Para actualizarlos, `:Lazy update` cuando quieras. Después:

```bash
nvim-versiones           # qué plugins no están en la versión guardada
nvim-versiones volver    # si algo falla, pone otra vez las guardadas
nvim-versiones guardar   # si va bien unos días, guarda las nuevas: falta el commit
```

Los servidores de lenguajes, que se ven con `:Mason`, no entran en la lista.

## Cambiar algo

Edita el archivo en `~/dotfiles` o en `~/.config`: es el mismo, salvo los que se copian. Un archivo nuevo dentro de `config/` se instala solo al repetir `./instalar.sh`. Si cambias un atajo, cámbialo también en `config/hypr/teclas.txt`.

GitHub comprueba cada PR, y `main` todos los lunes con el Arch de ese día: scripts, instalador, configuración de Hyprland, Neovim con sus plugins y paquetes. Si falla, te avisa por correo. Para hacerlo en tu equipo:

```bash
bash pruebas/probar-instalador.sh
bash pruebas/probar-tapa.sh
bash pruebas/probar-actualizaciones.sh
bash pruebas/probar-neovim.sh
Hyprland --verify-config
```

## Licencia y créditos

Puedes usarlo, cambiarlo y compartirlo con la [licencia MIT](LICENSE). Estos archivos parten de otros proyectos y esas partes conservan su licencia, que está en [`licencias/`](licencias):

- `hyprland.lua`, `hyprlock.conf` y `hypridle.conf` parten de los ejemplos oficiales de [Hyprland](https://github.com/hyprwm/Hyprland), [hyprlock](https://github.com/hyprwm/hyprlock) y [hypridle](https://github.com/hyprwm/hypridle) (licencia BSD de 3 cláusulas).
- `nvim/lua/config/lazy.lua` parte de la [plantilla de LazyVim](https://github.com/LazyVim/starter) (licencia Apache 2.0).
