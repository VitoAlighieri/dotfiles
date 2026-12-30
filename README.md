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
| git y delta  | `dot_config/git/`                       | `~/.config/git/`          | Todos     |
| fzf          | `dot_config/fzf/config`                 | `~/.config/fzf/config`    | Todos     |
| superfile    | `dot_config/superfile/`                 | `~/.config/superfile/`    | Todos     |
| VS Code      | `dot_config/private_Code/User/settings.json` | `~/.config/Code/User/` | Todos (\*)|
| PowerShell 7 | `dot_config/powershell/`                | `~/.config/powershell/`   | Windows   |
| Flow Launcher| `AppData/Roaming/FlowLauncher/Settings/`| `%APPDATA%\FlowLauncher\` | Windows   |
| bash y zsh   | `dot_config/shell/dotfiles.sh`          | `~/.config/shell/`        | Linux     |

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
| `FZF_DEFAULT_OPTS_FILE`| `~/.config/fzf/config` | fzf        |
| `FZF_DEFAULT_COMMAND`| `fd --type f --hidden …` | que fzf busque con fd |
| `COLORTERM`          | `truecolor`         | que bat use los colores exactos del tema |

- **lsd**, **starship** y **git** ya leen de `~/.config` en Windows de forma
  nativa, no necesitan variable.
- **PowerShell** busca su profile en `Documents\PowerShell\`. Allí solo hay un
  archivo mínimo que carga el de `~/.config/powershell/`, que es el que se edita. Si
  ya tenías uno, va a la Papelera.
- **VS Code** no usa variable: su carpeta `%APPDATA%\Code\User` se convierte en
  un enlace (*junction*) a `~/.config/Code/User`, así funciona igual se abra
  desde donde se abra (ver [VS Code](#vs-code)).
- En **AppData** solo quedan la config de Flow Launcher, que no puede leerla de
  otro sitio, y los datos que genera cada programa (los plugins de Neovim en
  `nvim-data`, por ejemplo). Las copias antiguas de bat y Neovim van a la Papelera
  en el primer `apply`; la de seguridad de [VS Code](#vs-code) la borras tú.

En **Linux** todo es nativo. Los [alias](#alias-y-atajos) y un par de variables los
carga esta línea, que chezmoi añade al final de tu `~/.bashrc` y tu `~/.zshrc` (si no
la quieres, coméntala: si la borras, vuelve a ponerla):

```sh
[ -f ~/.config/shell/dotfiles.sh ] && . ~/.config/shell/dotfiles.sh
```

> Tras el primer `apply` en Windows, lo más fiable es **cerrar sesión y volver
> a entrar**: los programas que ya estaban abiertos (terminales, Flow
> Launcher…) siguen con las variables de entorno antiguas.

## Alias y atajos

### Buscar con fzf

Iguales en Windows y en Linux. Los que se escriben aceptan un texto inicial:
`ff config`. Si lleva comas o signos, ponlo entre comillas: `frg 'hola, mundo'`.

| Alias o atajo | Qué hace                                                          |
| ------------- | ----------------------------------------------------------------- |
| `ff`          | Busca archivos y los abre en Neovim                               |
| `fcd`         | Busca una carpeta y entra en ella                                 |
| `frg`         | Busca texto **dentro** de los archivos y abre Neovim en esa línea |
| `fgl`         | Historial de git con el diff de cada commit; `Enter` lo abre entero |
| `fgb`         | Ramas de git; `Enter` cambia a la elegida                         |
| `Ctrl+T`      | Inserta en el comando que estás escribiendo la ruta de uno o varios archivos |
| `Ctrl+R`      | Busca en el historial de comandos                                 |
| `Alt+C`       | Como `fcd`, sin perder lo que tengas escrito                      |

- No salen los archivos que excluye un `.gitignore`.
- `frg` busca lo que escribes tal cual, no como expresión regular (para eso, `rg`), y
  solo distingue mayúsculas si escribes alguna.
- En Windows tampoco sale `AppData` ni, con `frg`, lo que hay en OneDrive (leerlo lo
  descargaría). Para buscar ahí, entra antes en esa carpeta.
- En una carpeta de red de Windows (`\\servidor\…`) no funcionan: asígnale antes una
  letra con `net use Z: \\servidor\carpeta`.

Dentro del buscador (las mismas teclas que en el selector de Neovim que se abre con
`<espacio><espacio>`):

| Tecla                    | Qué hace                                       |
| ------------------------ | ---------------------------------------------- |
| `Enter` · `Esc`          | Elegir · salir sin hacer nada                  |
| `Tab` · `Ctrl+A`         | Marcar uno · todos (en `ff` y `Ctrl+T`)        |
| `Ctrl+J` `Ctrl+K`, flechas | Moverse por la lista (`Ctrl+D` `Ctrl+U`, media página) |
| `Ctrl+F` · `Ctrl+B`      | Bajar · subir en la vista previa               |
| `Alt+P`                  | Mostrar u ocultar la vista previa              |

En la terminal de VS Code usa las flechas: `Ctrl+J`, `Ctrl+K` y `Ctrl+F` se los queda
VS Code.

### git

`git diff`, `git show`, `git log -p`, `git blame` y `git add -p` ya salen con
delta, sin hacer nada más. `n` y `N` saltan al cambio siguiente y al anterior, y
`q` sale. En dos columnas: `git -c delta.side-by-side=true diff`. Para comparar
dos archivos cualesquiera: `delta a.txt b.txt`.

### Comandos de siempre (PowerShell)

| Alias                     | Ejecuta                                        |
| ------------------------- | ---------------------------------------------- |
| `ls` (`l`) · `ll` · `la` (`lla`) | lsd: normal · en lista · en lista con ocultos |
| `cat`                     | bat                                            |
| `find`                    | fd                                             |
| `grep`                    | ripgrep (`rg`)                                 |
| `man`                     | tldr                                           |
| `spf`                     | [superfile](#superfile)                        |
| `htop`                    | neohtop-cli, si lo tienes instalado            |
| `which`                   | `Get-Command`                                  |
| `touch` · `head` · `tail` | Crear un archivo (si ya existe, solo le cambia la fecha) · ver sus primeras · sus últimas líneas |
| `ssrm`                    | Borra las capturas de `Pictures\Screenshots`   |

En el repo, los de PowerShell están en `dot_config/powershell/` (`profile.ps1` y
`fzf.ps1`). En Linux solo se definen los de fzf y `spf`, en
`dot_config/shell/dotfiles.sh`; el resto de comandos se quedan como estén.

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
y hace que PowerShell 7 cargue el `profile.ps1` compartido. Los scripts se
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

Esto vale para todo lo compartido (bat, fzf, git, lsd, nvim, ripgrep, starship,
superfile, VS Code) y también para PowerShell y Flow Launcher. VS Code y Flow
Launcher escriben sus propios ajustes, y `apply` impone la versión del repo, así
que acuérdate de hacer `re-add` cuando cambies algo desde su interfaz
(`chezmoi diff` te enseña qué ha cambiado).

Haz el `re-add` y el commit **antes** de traer cambios del repo: después,
`chezmoi update` los junta con los tuyos (si chocan, se para sin tocar tus archivos) y
`chezmoi git push` sube los tuyos. Si ya los has traído sin aplicarlos (o has respondido
`quit` al `apply`), `chezmoi re-add` a secas devolvería esos archivos a su versión
anterior: pásale solo el que has cambiado tú, por ejemplo
`chezmoi re-add ~/.config/Code/User/settings.json`, y antes del commit mira con
`chezmoi git diff` que no quite nada que viniera del repo.

## Preinstalación automática (winget)

La lista de programas está en **`.chezmoidata/packages.yaml`**. En cada
`chezmoi apply`, por cada programa: si **no** está instalado → `winget install`;
si hay **versión más nueva** → `winget upgrade`. El script se reejecuta al
editar la lista y, además, una vez al día.

Por defecto asegura **Neovim, Starship, lsd, bat, fd, fzf, ripgrep, delta,
superfile, tldr, coreutils (comandos Unix nativos), Git, PowerShell 7, Flow
Launcher, VS Code** y la **Nerd Font JetBrainsMono**. Hay extras comentados
(toolchains de LSP…) listos para activar.

Para añadir un programa, añade su Id de winget (búscalo con
`winget search <nombre>`) y ejecuta `chezmoi apply`.

## Tema (Catppuccin Macchiato)

El mismo tema en todo, en todas las máquinas:

- **starship, lsd, nvim, fzf, ripgrep**: el tema va dentro de su config
  (compartida), se aplica solo.
- **bat y delta**: usan el Catppuccin Macchiato que traen incluido (bat desde la
  0.26; delta, desde la 0.19), sin copias ni cachés. En Linux, si tu bat es anterior
  (Ubuntu 24.04, Debian 13), el script `run_onchange_after_40-bat-theme` le instala
  el tema, y delta lo toma de ahí. Con un bat más nuevo, o sin bat, delta tiene que
  ser 0.19 o posterior.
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

`Q` funciona gracias a la función `spf` del `profile.ps1` (en Linux, la de
`~/.config/shell/dotfiles.sh`).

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

- **git**: tu nombre, tu email y las credenciales son de cada equipo y van en
  `~/.gitconfig` (`git config --global` escribe ahí), que tiene prioridad sobre la
  config compartida. Si ya tenías un `~/.config/git/config`, el primer
  `chezmoi apply` (completo, sin rutas) lo guarda como `config.pre-dotfiles`, que
  sigue valiendo.
- **Linux**: instala con tu gestor de paquetes fzf, fd, bat, ripgrep, lsd y delta
  (delta suele ser el paquete `git-delta`; en Debian, Ubuntu y Fedora, fd es
  `fd-find`). Hacen falta fzf 0.55 (para el tema y los atajos de teclado) y lsd 1.1,
  o posteriores: los de Ubuntu 24.04 son más antiguos. Ejecuta `chezmoi apply` después
  de instalarlos, y también cuando el sistema actualice bat: así se pone al día su tema.
- **Coreutils**: añade ~75 comandos Unix (`wc`, `cut`, `head`, `sha256sum`…).
  Tus [alias](#alias-y-atajos) y los de PowerShell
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
.chezmoiscripts/      Scripts (winget, variables de entorno, profile, git, bat, shell, VS Code)
.assets/              Archivos que usan los scripts (tema para bat antiguos)
dot_config/           -> ~/.config  (común a todos los SO)
AppData/              -> ~/AppData  (solo Windows: Flow Launcher)
```

## Licencia

[MIT](LICENSE)
