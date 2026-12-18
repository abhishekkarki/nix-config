# Personal development environment

# Prioritize Home Manager outside project-specific environments.
if [[ -z "${IN_NIX_SHELL:-}" &&
      -z "${VIRTUAL_ENV:-}" &&
      -z "${CONDA_PREFIX:-}" &&
      -d "$HOME/.nix-profile/bin" ]]; then

    export PATH="$HOME/.nix-profile/bin:$PATH"

fi

# Remove duplicate PATH entries while preserving their order.
nix_config_clean_path() {
    local entry
    local -a entries
    local -a result=()
    local -A seen=()

    IFS=: read -r -a entries <<< "$PATH"

    for entry in "${entries[@]}"; do
        [[ -z "$entry" ]] && continue

        if [[ -z "${seen[$entry]+exists}" ]]; then
            result+=("$entry")
            seen["$entry"]=1
        fi
    done

    local IFS=:
    export PATH="${result[*]}"
}

nix_config_clean_path
unset -f nix_config_clean_path

# Interactive shell configuration
if [[ $- == *i* ]]; then

    # Development environment
    alias dev='$HOME/code/personal/nix-config/dev'
    alias devcheck='$HOME/code/personal/nix-config/dev check'

    # Directory navigation
    alias personal='cd ~/code/personal'
    alias work='cd ~/code/work'
    alias nixconfig='cd ~/code/personal/nix-config'
    alias dots='cd ~/dotfiles'

    # Development utilities
    alias v='nvim'
    alias lg='lazygit'
    alias ll='eza -lah'
    alias lt='eza --tree --level=2'

    # Home Manager
    alias hmgen='home-manager generations'

    # Zoxide
    if command -v zoxide >/dev/null 2>&1 &&
       ! declare -F __zoxide_z >/dev/null; then
        eval "$(zoxide init bash)"
    fi

fi
