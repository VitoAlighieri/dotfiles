# dotfiles

Dotfiles de **Vito Alighieri** gestionados con [chezmoi](https://chezmoi.io).
Multiplataforma: **una sola configuración compartida para todas las máquinas**
(Windows y Linux). Solo PowerShell y Flow Launcher son exclusivos de Windows.
VS Code se instala solo en Windows, pero sus settings son comunes a todos.

## Idea principal

Todo lo común vive en **`~/.config`** (en el repo, bajo `dot_config/`). En Linux
es la ruta nativa; en Windows redirigimos las herramientas a esa misma carpeta
con variables de entorno, así que **el mismo archivo de config sirve en todos los
SO** y, si lo cambias en uno y lo subes, se aplica igual en el resto.

## Qué gestiona

| Programa     | Config en el repo                       | Se aplica en              | SO        |
| ------------ | --------------------------------------- | ------------------------- | --------- |
| Starship     | `dot_config/starship.toml`              | `~/.config/starship.toml` | Todos     |
| Neovim       | `dot_config/nvim/`                      | `~/.config/nvim/`         | Todos     |
| bat          | `dot_config/bat/`                       | `~/.config/bat/`          | Todos     |
| lsd          | `dot_config/lsd/`                       | `~/.config/lsd/`          | Todos     |
| ripgrep      | `dot_config/ripgrep/config`             | `~/.config/ripgrep/config`| Todos     |
| superfile    | `dot_config/superfile/`                 | `~/.config/superfile/`    | Todos     |
| VS Code      | `dot_config/private_Code/User/settings.json` | `~/.config/Code/User/` | Todos (\*)|
| PowerShell 7 | `dot_config/powershell/profile.ps1`     | `Documents\PowerShell\`   | Windows   |
| Flow Launcher| `AppData/Roaming/FlowLauncher/Settings/`| `%APPDATA%\FlowLauncher\` | Windows   |

(\*) VS Code solo se **instala** en Windows; en Linux, si lo instalas tú, usa
los mismos settings y extensiones. Ver [VS Code](#vs-code).

### Cómo se comparten en Windows

`~/.config` no es la ruta por defecto de algunas apps en Windows, así que se
fijan estas variables de entorno de usuario (de forma persistente, mediante
`.chezmoiscripts/run_onchange_after_30-windows-env.ps1.tmpl`, y también en el
profile):

| Variable             | Valor               | Para            |
| -------------------- | ------------------- | --------------- |
| `XDG_CONFIG_HOME`    | `~/.config`         | Neovim, fd, superfile, … |
| `BAT_CONFIG_DIR`     | `~/.config/bat`     | bat             |
| `RIPGREP_CONFIG_PATH`| `~/.config/ripgrep/config` | ripgrep  |

- **lsd** y **starship** ya leen de `~/.config` en Windows de forma nativa, no
  necesitan variable.
- **VS Code** no usa variable: su carpeta `%APPDATA%\Code\User` se convierte en
  un enlace (*junction*) a `~/.config/Code/User`, así funciona igual se abra
  desde donde se abra (ver [VS Code](#vs-code)).
- En **Linux** todo es nativo. Solo ripgrep necesita una línea en tu shell:
  `export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"`. Opcionalmente,
  otra para salir de [superfile](#superfile) en la carpeta donde estabas.

> Tras el primer `apply` en Windows, lo más fiable es **cerrar sesión y volver
> a entrar**: los programas que ya estaban abiertos (terminales, Flow
> Launcher…) siguen con las variables de entorno antiguas.

## Instalación en un equipo nuevo

**Windows** (PowerShell):

```powershell
winget install --id twpayne.chezmoi
# abre una terminal NUEVA (para que encuentre chezmoi) y:
chezmoi init --apply VitoAlighieri
```

**Linux** (instala chezmoi en `~/.local/bin` y aplica en un solo paso):

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" init --apply VitoAlighieri
```

Para los siguientes comandos `chezmoi`, `~/.local/bin` tiene que estar en el
PATH: en Ubuntu/Debian basta con cerrar sesión y volver a entrar; en otras
distros añade `export PATH="$HOME/.local/bin:$PATH"` a tu `~/.bashrc` o
`~/.zshrc`.

Al aplicar (en Windows), chezmoi: **preinstala los programas** con winget,
copia las configs a `~/.config`, fija las variables de entorno, prepara VS Code
y despliega el `profile.ps1` en la ruta real de PowerShell 7. Los scripts se
ejecutan con Windows PowerShell 5.1 y `-ExecutionPolicy Bypass` (configurado en
`.chezmoi.toml.tmpl`), así que funcionan aunque el Windows sea recién instalado.

### Actualizar un equipo que ya usa estos dotfiles

```sh
chezmoi git pull      # trae los cambios del repo
chezmoi init          # solo si cambió .chezmoi.toml.tmpl (chezmoi te avisa)
chezmoi diff          # revisa qué va a cambiar
chezmoi apply
```

(`chezmoi update` hace `git pull` + `apply` de una vez.)

## Sincronizar cambios entre máquinas

chezmoi es **unidireccional** (repo → equipo). Para llevar un cambio de una
máquina a otra:

1. En la máquina donde tocaste la config (vale cualquier SO):
   ```sh
   chezmoi re-add        # mete tus cambios en vivo de vuelta al repo
   chezmoi cd            # entra al repo
   git add -A && git commit -m "..." && git push
   ```
2. En las demás máquinas:
   ```sh
   chezmoi update        # hace git pull + apply
   ```

Esto vale para todo lo compartido (bat, lsd, nvim, ripgrep, starship, superfile,
VS Code) y también para Flow Launcher. VS Code y Flow Launcher escriben sus propios
ajustes, y `apply` impone la versión del repo, así que acuérdate de hacer
`re-add` cuando cambies algo desde su interfaz (`chezmoi diff` te enseña qué
ha cambiado).

## Preinstalación automática (winget)

La lista de programas está en **`.chezmoidata/packages.yaml`**. En cada
`chezmoi apply`, por cada programa: si **no** está instalado → `winget install`;
si hay **versión más nueva** → `winget upgrade`. El script se reejecuta al
editar la lista y, además, una vez al día.

Por defecto asegura **Neovim, Starship, lsd, bat, fd, ripgrep, superfile, tldr,
coreutils (comandos Unix nativos), Git, PowerShell 7, Flow Launcher, VS Code** y
la **Nerd Font JetBrainsMono**. Hay extras comentados (delta, toolchains de LSP…)
listos para activar.

Para añadir un programa, añade su Id de winget (búscalo con
`winget search <nombre>`) y ejecuta `chezmoi apply`.

## Tema (Catppuccin Macchiato)

El mismo tema en todo, en todas las máquinas:

- **starship, lsd, nvim**: el tema va dentro de su config (compartida), se
  aplica solo.
- **bat**: el tema custom se registra automáticamente con `bat cache --build`
  (script `run_onchange_after_40-bat-cache`), también en máquinas nuevas.
- **superfile**: usa el tema `catppuccin-macchiato` que trae incluido (ver
  [superfile](#superfile)).
- **Flow Launcher**: el tema `Catppuccin Macchiato.xaml` se despliega en
  `%APPDATA%\FlowLauncher\Themes\` y queda activado en su `Settings.json`.
- **VS Code**: `settings.json` activa *Catppuccin Macchiato* y sus iconos; las
  extensiones del tema se instalan solas (ver [VS Code](#vs-code)).

## superfile

Gestor de archivos en la terminal. Se abre con `spf` (o `spf <carpeta>`).

- **Config**: una sola carpeta, `dot_config/superfile/`, para Windows y Linux.
  Tema Catppuccin Macchiato, iconos, vista previa con su borde y Neovim como
  editor.
- **Instalación**: en Windows con winget (`yorukot.superfile`), que también lo
  actualiza. En Linux, con tu gestor de paquetes si lo tiene (en Arch,
  `sudo pacman -S superfile`). En Ubuntu/Debian no está en apt: usa el
  instalador oficial, y repítelo para actualizarlo:
  `bash -c "$(curl -sLo- https://superfile.dev/install.sh)"`.
- **Fuente**: superfile usa la de tu terminal. Si ves cuadros en lugar de iconos,
  selecciona *JetBrainsMono Nerd Font* en los ajustes de la terminal.
- **Tema**: es el que trae superfile, que lo reescribe en cada versión nueva. Por
  eso en el repo lleva el prefijo `create_`: chezmoi solo lo crea si falta (sin él,
  superfile usaría Mocha sin avisar) y luego no lo toca, ni con `chezmoi re-add`.
  No lo edites: para otros colores, cópialo con otro nombre, añade su excepción en
  `.chezmoiignore.tmpl`, súbelo con `chezmoi add <archivo>` y pon su nombre en
  `theme` de `config.toml`.
- **Subir cambios**: `config.toml` y `hotkeys.toml`, con `chezmoi re-add` como
  siempre. No uses `chezmoi add` con la carpeta entera: quitaría el prefijo del
  tema.

Los atajos son los de fábrica más sus equivalentes de Vim, iguales en los dos
sistemas. `?` los muestra todos; los principales:

| Tecla                    | Qué hace                                            |
| ------------------------ | --------------------------------------------------- |
| `h` `j` `k` `l`, flechas | Subir de carpeta, bajar, subir, entrar/abrir        |
| `y` · `x` · `p`          | Copiar · cortar · pegar                             |
| `d` · `D`                | A la papelera · borrar del todo (ambos preguntan)   |
| `a` · `r`                | Crear · renombrar                                   |
| `v`, y luego `J` `K` `A` | Modo selección: hacia abajo, hacia arriba, todo     |
| `e` · `E`                | Abrir en Neovim el archivo · la carpeta             |
| `N` · `Tab` · `w`        | Dividir · cambiar de panel · cerrarlo               |
| `/` · `.` · `f`          | Buscar · archivos ocultos · vista previa            |
| `q` · `Q`                | Salir · salir y dejar la terminal en esa carpeta    |

Para crear una **carpeta** con `a`, termina el nombre en `/` (en Windows, en `\`).

`Q` funciona en Windows gracias a la función `spf` del `profile.ps1`. En Linux,
añade esto a tu `~/.bashrc` o `~/.zshrc`:

```sh
spf() {
    local dir; dir="$(command spf path-list --lastdir-file)"
    rm -f -- "$dir"
    command spf "$@"
    if [ -f "$dir" ]; then . "$dir"; rm -f -- "$dir"; fi
}
```

## VS Code

- **Settings comunes**: `dot_config/private_Code/User/settings.json` → tema
  Catppuccin Macchiato y sus iconos, JetBrainsMono Nerd Font, modo Vim
  (VSCodeVim) y el menú **WhichKey** con `<espacio>` (código, buscar, ir a,
  refactorizar, árbol de ficheros).
- **Instalación**: solo en Windows (winget). No lo actualiza winget porque VS
  Code se actualiza solo. En Linux, si tienes VS Code (paquete oficial
  `.deb`/`.rpm`/snap), usa los mismos settings y extensiones; Flatpak, VSCodium
  y WSL leen de otras rutas y no se gestionan.
- **Extensiones**: la lista está en `.chezmoidata/packages.yaml`
  (`vscode.extensions`). Los scripts `run_onchange_after_50-vscode-extensions`
  instalan las que falten y reintentan solas si alguna falla: Catppuccin
  (tema e iconos), Vim, WhichKey y Fuzzy Search, que son las que usa
  `settings.json` (hay extras comentados equivalentes a los LSP de Neovim).
  Solo actúan cuando VS Code ya usa la config compartida en ese equipo (en
  Windows, una vez enlazado; en Linux, una vez adoptado): mientras espera, o
  con el opt-out, no se instala nada.

### Cómo se comparte en Windows

El script `run_onchange_before_20-vscode-userdir` convierte
`%APPDATA%\Code\User` en una *junction* (enlace de carpeta, no necesita permisos
de administrador) que apunta a `~/.config/Code/User`. VS Code sigue usando su
ruta de siempre, pero los settings son los compartidos, se abra desde donde se
abra.

**Primera vez en un Windows donde ya usabas VS Code:**

1. **Cierra VS Code** y lanza el `apply` desde una terminal que no sea la de
   VS Code. Si está abierto, el script no hace nada y se reintenta en el
   siguiente `chezmoi apply`.
2. Se **copia** tu carpeta de usuario (atajos, snippets, estado de extensiones,
   sesiones, historial…) a `~/.config/Code/User`. El original se conserva entero
   como copia de seguridad en `%APPDATA%\Code\User.pre-dotfiles-<fecha>`
   (incluido tu `settings.json` anterior). Puedes borrarla cuando compruebes que
   todo va bien (es la que recupera *Deshacerlo*, más abajo). Si algo falla a
   mitad, se deshace solo; y si no pudiera dejarlo todo como estaba, te dice
   dónde está tu copia y no sigue hasta que la recuperes o la apartes.
3. **Settings Sync**: si alguna vez usaste la sincronización de VS Code, el
   script se para y te avisa. Si siguiera activa, subiría los settings
   compartidos a la nube y **borraría tus otros ajustes en todas las máquinas
   sincronizadas**. Desactívala (Ctrl+Shift+P → `Settings Sync: Turn Off`),
   cierra VS Code y confirma con (en una línea):
   ```powershell
   $env:DOTFILES_VSCODE_MIGRATE='sync-off'; chezmoi apply; $env:DOTFILES_VSCODE_MIGRATE=$null
   ```
   Si después quieres seguir usando Settings Sync para otras cosas
   (extensiones, atajos…), al volver a activarla (Ctrl+Shift+P →
   `Settings Sync: Backup and Sync Settings...`) **desmarca Settings en la lista
   que aparece antes de iniciar sesión**: nada más iniciar sesión sincroniza, y
   desmarcarlo después ya llega tarde. Si te sale un conflicto en *Settings*, es
   que seguía marcado: cancela y empieza de nuevo (nunca *Accept Local*).
4. Si dentro de tu carpeta de usuario hay **enlaces** (por ejemplo, una carpeta
   de snippets enlazada a otro sitio), la copia no los incluye: el script te
   los enseña y espera a que lo confirmes con
   `$env:DOTFILES_VSCODE_MIGRATE='1'; chezmoi apply; $env:DOTFILES_VSCODE_MIGRATE=$null`.
5. Si usas **perfiles** de VS Code, los settings compartidos solo se aplican al
   perfil *Default*.

Si en algún equipo prefieres que VS Code **no** se enlace (por ejemplo, para
seguir con Settings Sync allí), crea este fichero y el script no volverá a
tocarlo (en un equipo nuevo, hazlo antes del `chezmoi init --apply`):

```powershell
New-Item -ItemType File -Force "$env:APPDATA\Code\.dotfiles-no-junction"
```

**Deshacerlo** (con VS Code cerrado, en PowerShell):

```powershell
[IO.Directory]::Delete("$env:APPDATA\Code\User")    # borra solo el enlace, no los datos
Rename-Item "$env:APPDATA\Code\User.pre-dotfiles-<fecha>" User
New-Item -ItemType File -Force "$env:APPDATA\Code\.dotfiles-no-junction"   # que chezmoi no lo vuelva a enlazar
```

Si no tienes copia `User.pre-dotfiles-*` (en un equipo instalado desde cero no
se crea, o ya la borraste), en lugar del `Rename-Item` copia tu configuración
actual; si no, VS Code arrancará vacío:

```powershell
robocopy "$HOME\.config\Code\User" "$env:APPDATA\Code\User" /E /XF .dotfiles-junction
```

Lo que cambiaste mientras estaba enlazado sigue en `~/.config/Code/User`. Para
volver a enlazarlo, borra `.dotfiles-no-junction` y, con VS Code cerrado,
ejecuta `$env:DOTFILES_VSCODE_MIGRATE='1'; chezmoi apply; $env:DOTFILES_VSCODE_MIGRATE=$null`
(lo que hubiera en `~/.config/Code/User` se guarda aparte, en
`~/.config/Code/User.prev-<fecha>`). Si en ese equipo volviste a usar Settings
Sync, el script te pedirá antes desactivarla, como en el paso 3.

### En Linux

La primera vez que chezmoi gestiona `~/.config/Code/User/settings.json` lo
sobrescribe sin preguntar. Por eso, si ya tenías uno, antes se guarda en
`settings.json.pre-dotfiles` (script `run_onchange_before_05-vscode-settings-backup`).
Hecho eso, el script deja la marca `~/.config/Code/User/.dotfiles-adopted` y no
vuelve a intervenir. Esa copia solo se hace en un `chezmoi apply` completo (no
con `chezmoi apply <ruta>`), así que la primera vez usa el `apply` normal.

En estos casos chezmoi **no toca VS Code** en ese equipo (ningún comando, ni
`apply <ruta>` ni `edit --apply`), te avisa en cada `apply` y el resto de los
dotfiles se aplica igual (lo decide `.chezmoitemplates/vscode-linux-state`):

- Si has usado **Settings Sync** (existe `~/.config/Code/User/sync`), por el
  mismo motivo que en Windows. Desactívala (Ctrl+Shift+P →
  `Settings Sync: Turn Off`) y confirma con:
  ```sh
  DOTFILES_VSCODE_MIGRATE=sync-off chezmoi apply
  ```
- Si `~/.config/Code` o `~/.config/Code/User` es un **enlace simbólico** (por
  ejemplo, a Dropbox): chezmoi lo cambiaría por una carpeta normal y VS Code
  dejaría de ver el resto de su configuración. El aviso te da el comando para
  convertirlo en una carpeta normal con el mismo contenido (con VS Code
  cerrado).
- Si prefieres que chezmoi no toque VS Code en ese equipo (en uno nuevo,
  antes del primer `apply`):
  ```sh
  mkdir -p ~/.config/Code && touch ~/.config/Code/.dotfiles-no-manage
  ```
  Bórralo para volver a gestionarlo.

### Atajos y snippets

No se gestionan por defecto (así la migración conserva los tuyos). Para
sincronizarlos también, hazlo desde la máquina que tenga los buenos, con VS
Code cerrado:

```sh
cd ~/.config/Code/User
chezmoi add snippets
chezmoi add keybindings.json        # solo si existe: VS Code no lo crea hasta que cambias algún atajo
chezmoi managed --include=symlinks  # no debe salir nada de .config/Code
```

Ojo con los **enlaces simbólicos** (Linux): chezmoi guarda un enlace como
enlace, y en las demás máquinas **borraría** su carpeta de snippets entera para
poner el enlace. Antes de añadirlos, mira que `ls -ld snippets keybindings.json`
no muestre `->`; si lo muestra, conviértelos primero en carpeta/fichero normal:

```sh
cp -aT "$(readlink -f snippets)" snippets.tmp && rm snippets && mv -T snippets.tmp snippets
cp --remove-destination "$(readlink -f keybindings.json)" keybindings.json
```

Si `chezmoi managed --include=symlinks` lista alguno, quítalo del repo con
`chezmoi forget <ruta>` antes de subir nada, conviértelo y vuelve a añadirlo.

Después, el primer `apply` en cada otra máquina sustituirá su
`keybindings.json` y los snippets que se llamen igual. El resto de
`~/.config/Code` (sesiones, cachés, tokens…) es estado de cada equipo:
`.chezmoiignore` impide que acabe en el repo.

## Notas

- **Coreutils**: añade ~75 comandos Unix (`wc`, `cut`, `head`, `sha256sum`…).
  Tus alias (`ls`→lsd, `cat`→bat, `grep`→rg, `find`→fd) y los de PowerShell
  (`cp`, `mv`, `rm`, `pwd`…) tienen prioridad; para forzar la versión coreutils
  llámala con `.exe` (p. ej. `cp.exe`). Requiere PowerShell 7.4+.
- **Nerd Font**: en Windows se instala sola (JetBrainsMono); recuerda
  seleccionarla en los ajustes de tu terminal (VS Code ya la usa). En Linux
  instálala tú, por ejemplo descomprimiendo `JetBrainsMono.zip` de
  [nerd-fonts](https://github.com/ryanoasis/nerd-fonts/releases) en
  `~/.local/share/fonts` y ejecutando `fc-cache -f`.

## Estructura

```
.chezmoi.toml.tmpl    Config de chezmoi
.chezmoiignore.tmpl   Qué NO desplegar (por SO)
.chezmoiremove        Limpieza de rutas antiguas (Windows)
.chezmoidata/         Datos para plantillas (lista de paquetes)
.chezmoitemplates/    Plantillas compartidas (estado de VS Code en Linux)
.chezmoiscripts/      Scripts (winget, variables de entorno, profile, bat, VS Code)
dot_config/           -> ~/.config  (común a todos los SO)
AppData/              -> ~/AppData  (solo Windows: Flow Launcher)
```

## Licencia

[MIT](LICENSE)
