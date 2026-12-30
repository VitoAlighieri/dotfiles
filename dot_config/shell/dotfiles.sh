# =====================================================================
# Variables, alias y atajos para bash y zsh (Linux)
# ---------------------------------------------------------------------
# Lo carga esta linea, que chezmoi anade a ~/.bashrc y ~/.zshrc:
#   [ -f ~/.config/shell/dotfiles.sh ] && . ~/.config/shell/dotfiles.sh
#
#   ff    busca archivos y los abre en Neovim
#   fcd   busca una carpeta y entra en ella
#   frg   busca texto dentro de los archivos y abre Neovim en esa linea
#   fgl   historial de git; al elegir un commit, lo muestra entero
#   fgb   ramas de git; al elegir una, cambia a ella
#   spf   superfile: con `Q` sale y deja la terminal en esa carpeta
#
#   Ctrl+T  inserta en la linea la ruta de uno o varios archivos
#   Ctrl+R  busca en el historial de comandos
#   Alt+C   busca una carpeta y entra en ella
#
# En Windows, lo mismo esta en ~/.config/powershell/ (profile.ps1 y fzf.ps1).
# =====================================================================

# Si ya tenias un alias con alguno de estos nombres, no se podria definir.
unalias ff fcd frg fgl fgb spf 2>/dev/null || :

export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"
# bat: colores exactos del tema. Por ssh o en WSL nadie define esta variable.
export COLORTERM="${COLORTERM:-truecolor}"

spf() {
    local dir
    dir=$(command spf path-list --lastdir-file)
    rm -f -- "$dir"
    command spf "$@"
    if [ -f "$dir" ]; then . "$dir"; rm -f -- "$dir"; fi
}

if command -v fzf >/dev/null 2>&1; then
    # En Debian y Ubuntu, fd se llama fdfind y bat, batcat. Solo valen los programas:
    # fzf no ve tus alias ni tus funciones.
    _dot_has() {
        if [ -n "${ZSH_VERSION-}" ]; then whence -p "$1" >/dev/null
        else [ -x "$(type -P "$1")" ]; fi
    }
    for _dot_fd in fd fdfind; do _dot_has $_dot_fd && break; done
    for _dot_bat in bat batcat; do _dot_has $_dot_bat && break; done
    _dot_tree='lsd --tree --depth 2 --color always --icon always --'
    _dot_has lsd || _dot_tree='ls -A --color=always --'
    _dot_bat="$_dot_bat --force-colorization --style=numbers"

    # Lo que lista fzf: archivos, con los ocultos y respetando .gitignore.
    if _dot_has "$_dot_fd"; then
        _dot_fd="$_dot_fd --hidden --strip-cwd-prefix --exclude .git"
        export FZF_DEFAULT_COMMAND="$_dot_fd --type f"
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND="$_dot_fd --type d"
    fi
    unset -f _dot_has
    export FZF_CTRL_T_OPTS="--preview '$_dot_bat --line-range=:500 -- {}'"
    export FZF_ALT_C_OPTS="--preview '$_dot_tree {}'"
    export FZF_CTRL_R_OPTS=--no-multi # un comando; si no, Ctrl+A los marcaria todos

    # Aspecto, teclas y tema, y los atajos Ctrl+T, Ctrl+R y Alt+C. Hace falta fzf
    # 0.55: uno anterior no entiende el archivo y se queda con su aspecto normal.
    export FZF_DEFAULT_OPTS_FILE="$HOME/.config/fzf/config"
    _dot_keys=
    if [ -n "${ZSH_VERSION-}" ]; then
        _dot_keys="$(fzf --zsh 2>/dev/null)" || unset FZF_DEFAULT_OPTS_FILE
    elif [ -n "${BASH_VERSION-}" ]; then
        _dot_keys="$(fzf --bash 2>/dev/null)" || unset FZF_DEFAULT_OPTS_FILE
    fi
    eval "$_dot_keys"
    unset _dot_keys

    ff() {
        local files file
        files=$(fzf --multi --query "$*" --preview "$_dot_bat --line-range=:500 -- {}") || return
        set --
        while IFS= read -r file; do set -- "$@" "$file"; done <<FIN
$files
FIN
        nvim -- "$@"
    }

    fcd() {
        local folder
        folder=$(FZF_DEFAULT_COMMAND="${FZF_ALT_C_COMMAND:-find . -type d}" \
            fzf --query "$*" --preview "$_dot_tree {}") && CDPATH= cd -- "$folder"
    }

    frg() {
        # Busca con ripgrep a cada tecla (con el texto vacio, nada) lo que escribes tal
        # cual, no como expresion regular. La vista previa va debajo, salvo en una
        # ventana muy ancha: al lado no cabria la linea encontrada. Los datos son archivo,
        # linea, columna (no se muestra: es para el cursor de Neovim) y texto, separados
        # por tabuladores porque un nombre de archivo puede llevar dos puntos.
        local search match file line column tab
        tab=$(printf '\t')
        search='[ -z {q} ] || rg --column --line-number --no-heading --color=always --fixed-strings'
        search="$search --field-match-separator='\\t' --smart-case --hidden --glob='!.git' -- {q} || exit 0"
        match=$(fzf --ansi --disabled --query "$*" --delimiter '\t' --with-nth '1,2,4..' --tabstop 4 \
            --bind "start:reload:$search" --bind "change:reload:$search" \
            --preview "$_dot_bat --highlight-line {2} -- {1}" \
            --preview-window '+{2}/2,<100(down,50%,border-top)' </dev/null) || return
        IFS=$tab read -r file line column match <<FIN
$match
FIN
        nvim "+call cursor($line,$column)" -- "$file"
    }

    fgl() {
        local commit show='git show --color=always {1}'
        git rev-parse --git-dir >/dev/null || return
        command -v delta >/dev/null 2>&1 && show="$show | delta"
        commit=$(git log --color=always --pretty=linea |
            fzf --ansi --no-sort --query "$*" --preview "$show") && git show "${commit%% *}"
    }

    fgb() {
        local branch format name tab
        tab=$(printf '\t')
        git rev-parse --git-dir >/dev/null || return
        format='%(refname)%09%(color:#a6da95)%(refname:short)%(color:reset)%09'
        format="$format"'%(color:#939ab7)%(committerdate:relative)%(color:reset) %(contents:subject)'
        branch=$(git for-each-ref --color=always --sort=-committerdate --format="$format" refs/heads refs/remotes |
            command grep -av "^refs/remotes/[^/]*/HEAD$tab" |
            fzf --ansi --query "$*" --delimiter '\t' --with-nth 2.. --nth 1 \
                --preview 'git log --color=always --pretty=linea --max-count=200 {1}') || return
        branch=${branch%%"$tab"*}
        # De origin/x: la local x si ya existe; si no, la crea y la enlaza.
        name=${branch#refs/heads/}
        name=${name#refs/remotes/*/}
        if git show-ref --verify --quiet "refs/heads/$name"; then
            git switch "$name"
        else
            git switch --track "${branch#refs/remotes/}"
        fi
    }
fi
