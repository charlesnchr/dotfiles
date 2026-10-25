
# Prevent global /etc/zshrc from calling compinit before zim
skip_global_compinit=1  # Ubuntu/Debian
NOSYSZSHRC=1            # NixOS

export PATH="$HOME/.local/bin:$PATH"
export PATH="/opt/homebrew/bin:$PATH"
export PATH="$HOME/bin:$PATH"
export PATH="$HOME/.local/share/fnm/aliases/default/bin:$PATH"
# Set ZDOTDIR if you want to re-home Zsh.
export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
export XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$HOME/.cache}
export ZDOTDIR=${ZDOTDIR:-$HOME}

# Ensure path arrays do not contain duplicates.
typeset -gU path fpath

# Set the list of directories that zsh searches for commands.
path=(
  $HOME/{,s}bin(N)
  $HOME/.local/{,s}bin(N)
  # Prefer rustup shims (cargo/rustc/rust-analyzer) over Homebrew's `rust`.
  /opt/homebrew/opt/rustup/bin(N)
  /opt/{homebrew,local}/{,s}bin(N)
  /usr/local/{,s}bin(N)
  $path
)

colo() {
    if [ $(cat ~/dotfiles/is_dark_mode) -eq 1 ]; then x=0; else x=1; fi; echo $x > ~/dotfiles/is_dark_mode
}

# Homebrew
if [[ -f /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [[ -f /opt/homebrew/bin/brew ]]; then
    export HOMEBREW_PREFIX="/opt/homebrew"
    export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
    export HOMEBREW_REPOSITORY="/opt/homebrew"
    export PATH="/opt/homebrew/bin:/opt/homebrew/sbin${PATH+:$PATH}"
    export MANPATH="/opt/homebrew/share/man${MANPATH+:$MANPATH}:"
    export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
fi

# Ensure rustup shims win even after `brew shellenv` prepends Homebrew's bin dirs.
path=( {/opt/homebrew,/home/linuxbrew/.linuxbrew}/opt/rustup/bin(N) $path )

# npm globals use a version-independent prefix on Linux (npm config prefix).
path=( $HOME/.npm-global/bin(N) $path )

# Keep ~/.local/bin ahead of Homebrew so personal wrappers (e.g. ts) win.
path=( $HOME/.local/bin(N) $path )

# Optional: rustup adds this; avoid hard-failing on machines without it.
[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# OpenClaw: export vars from global env file for all shells (needed by tools like netlify)
# Keep secrets in ~/.openclaw/.env; this just exports them into the shell environment.
if [[ -f "$HOME/.openclaw/.env" ]]; then
  set -a
  source "$HOME/.openclaw/.env"
  set +a
fi

export OPENCLAW_GIT_DIR=~/openclaw
# NixOS can start non-interactive shells with a sparse PATH; use the system binary explicitly.
if [[ "$(/run/current-system/sw/bin/hostname 2>/dev/null || printf '')" = "nixos" ]]; then
    export PATH="/run/wrappers/bin:/run/current-system/sw/bin:$HOME/.nix-profile/bin:$PATH"
fi

# Prefer transparent user CLI shims over package-manager binaries.
path=( "$HOME/.local/bin" $path )

# The shared dotenv environment block lives in .bashrc (also used by agent Bash tools).
[[ -r "$HOME/.bashrc" ]] && . "$HOME/.bashrc"
