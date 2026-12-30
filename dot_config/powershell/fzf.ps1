# =====================================================================
# fzf + fd + bat + rg + delta: alias y atajos (lo carga profile.ps1)
# ---------------------------------------------------------------------
#   ff    busca archivos y los abre en Neovim
#   fcd   busca una carpeta y entra en ella
#   frg   busca texto dentro de los archivos y abre Neovim en esa linea
#   fgl   historial de git; al elegir un commit, lo muestra entero
#   fgb   ramas de git; al elegir una, cambia a ella
#
#   Ctrl+T  inserta en la linea la ruta de uno o varios archivos
#   Ctrl+R  busca en el historial de comandos
#   Alt+C   busca una carpeta y entra en ella
#
# Los alias aceptan un texto inicial:  ff config
# El aspecto, las teclas y el tema estan en ~/.config/fzf/config.
# En Linux, los mismos alias estan en ~/.config/shell/dotfiles.sh.
# =====================================================================

if (-not (Get-Command fzf -CommandType Application -ErrorAction SilentlyContinue)) { return }

# fzf responde en UTF-8, pero PowerShell lee la respuesta con la codificacion de
# la consola (CP850 en un Windows en espanol): sin esto, las enes y los acentos
# de las rutas llegarian rotos.
function Use-Utf8Console {
    param([scriptblock]$Action)
    $previous = [Console]::OutputEncoding
    [Console]::OutputEncoding = [Text.UTF8Encoding]::new()
    try { & $Action } finally { [Console]::OutputEncoding = $previous }
}

# --- Selectores -------------------------------------------------------
# Las listas las genera el propio fzf ($env:FZF_DEFAULT_COMMAND o start:reload):
# aparecen al momento y, si eliges antes de que terminen, no hay que esperar.
# Sin AppData, que desde tu carpeta de usuario lo llenaria todo de ruido (si
# entras en AppData, dentro si busca).

function Select-FzfFile {
    param([string]$Query)
    Use-Utf8Console {
        fzf --multi --query $Query --preview 'bat --force-colorization --style=numbers --line-range=:500 -- {}'
    }
}

function Select-FzfFolder {
    param([string]$Query)
    Use-Utf8Console {
        fzf --query $Query `
            --bind 'start:reload:fd --type d --hidden --strip-cwd-prefix --exclude .git --exclude AppData' `
            --preview 'lsd --tree --depth 2 --color always --icon always -- {}'
    }
}

# --- Alias ------------------------------------------------------------

# El texto inicial como una sola cadena (de  ff a,b  PowerShell hace una lista).
function Join-FzfQuery {
    param([array]$Words)
    ($Words | ForEach-Object { $_ -join ',' }) -join ' '
}

function ff {
    $files = @(Select-FzfFile (Join-FzfQuery $args))
    if ($files) { nvim -- $files }
}

function fcd {
    $folder = Select-FzfFolder (Join-FzfQuery $args)
    if ($folder) { Set-Location -LiteralPath $folder }
}

function frg {
    $query = Join-FzfQuery $args
    # Busca con ripgrep a cada tecla (con el texto vacio, nada) lo que escribes tal
    # cual, no como expresion regular. Tampoco entra en OneDrive desde fuera: leer sus
    # archivos descargaria los que estan en la nube. La vista previa va debajo, salvo en
    # una ventana muy ancha: al lado no cabria la linea encontrada. Los datos son archivo,
    # linea, columna (no se muestra: es para el cursor de Neovim) y texto.
    $search = 'if defined FZF_QUERY (rg --column --line-number --no-heading --color=always --fixed-strings --smart-case ' +
        '--field-match-separator=\t --hidden --glob=!.git --glob=!AppData --glob=!OneDrive*/ -- {q} || exit 0)'
    $match = Use-Utf8Console {
        fzf --ansi --disabled --query $query --delimiter '\t' --with-nth '1,2,4..' --tabstop 4 --with-shell 'cmd /s/c' `
            --bind "start:reload:$search" --bind "change:reload:$search" `
            --preview 'bat --force-colorization --style=numbers --highlight-line {2} -- {1}' `
            --preview-window '+{2}/2,<100(down,50%,border-top)'
    }
    if ($match) {
        $file, $line, $column, $null = $match -split "`t", 4
        nvim "+call cursor($line,$column)" -- $file
    }
}

function fgl {
    $query = Join-FzfQuery $args
    git rev-parse --git-dir > $null
    if ($LASTEXITCODE) { return }
    $show = 'git show --color=always {1}'
    if (Get-Command delta -ErrorAction SilentlyContinue) { $show += ' | delta' }
    $commit = Use-Utf8Console {
        fzf --ansi --no-sort --query $query --preview $show `
            --bind 'start:reload:git log --color=always --pretty=linea'
    }
    if ($commit) { git show ($commit -split ' ')[0] }
}

function fgb {
    $query = Join-FzfQuery $args
    git rev-parse --git-dir > $null
    if ($LASTEXITCODE) { return }
    $format = '%(refname)%09%(color:#a6da95)%(refname:short)%(color:reset)%09' +
        '%(color:#939ab7)%(committerdate:relative)%(color:reset) %(contents:subject)'
    $branch = Use-Utf8Console {
        git for-each-ref --color=always --sort=-committerdate "--format=$format" refs/heads refs/remotes |
            Where-Object { $_ -notmatch '^refs/remotes/[^/]+/HEAD\t' } |
            fzf --ansi --query $query --delimiter '\t' --with-nth 2.. --nth 1 `
                --preview 'git log --color=always --pretty=linea --max-count=200 {1}'
    }
    if (-not $branch) { return }
    # De origin/x: la local x si ya existe; si no, la crea y la enlaza.
    $branch = ($branch -split "`t")[0]
    $name = $branch -replace '^refs/(heads|remotes/[^/]+)/'
    git show-ref --verify --quiet "refs/heads/$name"
    if ($LASTEXITCODE) { git switch --track ($branch -replace '^refs/remotes/') } else { git switch $name }
}

# --- Atajos de teclado ------------------------------------------------

# Abre un selector mientras escribes un comando y luego repinta el prompt.
# $Picker recibe la linea actual y devuelve lo elegido.
function Invoke-FzfKey {
    param([scriptblock]$Picker)
    $readLine = [Microsoft.PowerShell.PSConsoleReadLine]
    $line = $null
    $cursor = 0
    $readLine::GetBufferState([ref]$line, [ref]$cursor)
    $readLine::SetCursorPosition(0)
    $exitCode = $global:LASTEXITCODE
    $picked = & $Picker $line
    $global:LASTEXITCODE = $exitCode # el de tu ultimo comando, no el de fzf

    # El prompt se repinta a partir de donde fzf deja el cursor: si ha movido la
    # pantalla, la fila que recuerda PSReadLine ya no vale. En UTF-8, para que salgan
    # los iconos de starship.
    $top = [Math]::Max(0, [Console]::CursorTop - (Get-PSReadLineOption).ExtraPromptLineCount)
    [Console]::SetCursorPosition(0, $top)
    [Console]::Write("`e[J")
    Use-Utf8Console { $readLine::InvokePrompt($null, $top) }
    $readLine::SetCursorPosition($cursor)
    $picked
}

Set-PSReadLineKeyHandler -Chord Ctrl+t -BriefDescription FzfFile -Description 'fzf: insertar la ruta de un archivo' -ScriptBlock {
    $files = Invoke-FzfKey { Select-FzfFile }
    if ($files) {
        # Entre comillas si la ruta tiene espacios u otros caracteres especiales.
        $paths = foreach ($file in $files) {
            if ($file -match '^[\w\\/.:~+-]+$') { $file }
            else { "'" + [Management.Automation.Language.CodeGeneration]::EscapeSingleQuotedStringContent($file) + "'" }
        }
        Use-Utf8Console { [Microsoft.PowerShell.PSConsoleReadLine]::Insert($paths -join ' ') }
    }
}

Set-PSReadLineKeyHandler -Chord Alt+c -BriefDescription FzfFolder -Description 'fzf: entrar en una carpeta' -ScriptBlock {
    $null = Invoke-FzfKey {
        $folder = Select-FzfFolder
        if ($folder) { Set-Location -LiteralPath $folder }
    }
}

Set-PSReadLineKeyHandler -Chord Ctrl+r -BriefDescription FzfHistory -Description 'fzf: buscar en el historial' -ScriptBlock {
    $command = Invoke-FzfKey {
        param($line)
        # Del mas reciente al mas antiguo y sin repetir. Separados por NUL,
        # porque un comando puede ocupar varias lineas.
        $seen = [Collections.Generic.HashSet[string]]::new()
        $history = @([Microsoft.PowerShell.PSConsoleReadLine]::GetHistoryItems().CommandLine)
        [array]::Reverse($history)
        $commands = $history.Where({ $seen.Add($_) }) -join "`0"
        Use-Utf8Console { $commands | fzf --read0 --scheme=history --query $line --bind ctrl-r:toggle-sort }
    }
    if ($command) {
        $line = $null
        $cursor = 0
        [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
        Use-Utf8Console {
            [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0, $line.Length, ($command -join "`n").TrimEnd())
        }
    }
}
