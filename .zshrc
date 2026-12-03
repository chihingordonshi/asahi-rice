# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ "$TERM" == "xterm-kitty" ]] && [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Lines configured by zsh-newuser-install
HISTFILE=~/.histfile
HISTSIZE=100
SAVEHIST=1000
bindkey -e
# End of lines configured by zsh-newuser-install
# The following lines were added by compinstall
# zstyle :compinstall filename '/home/chihin/.zshrc'

export EDITOR=vim

alias kskbl='lsblk'
alias zdjd='tldr'

alias ls='eza --icons --group-directories-first'
alias ll='eza -lah --icons --group-directories-first --git'
alias la='eza -a --icons --group-directories-first'
alias tree='eza --tree --icons --group-directories-first'
alias bat='bat --paging=never'
alias ..='cd ..'
alias so='source .zshrc'
alias ff='fastfetch'

alias srv="doas warp-cli disconnect && doas tailscale up && TERM=xterm-256color ssh chsrv"
alias warp="doas tailscale down && doas warp-cli connect"


alias stickman='touchbar play stickman'
alias lg='lazygit'
alias music='cmus'
alias ipynb='cd ~/amsr-venv && source .venv/bin/activate && uv run jupyter lab'
alias pluto='cd ~/amsr-venv && ./julia -e "using Pluto; Pluto.run()"'
alias amsr='cd ~/amsr-venv && source .venv/bin/activate'
alias julia='~/amsr-venv/julia'
alias jl='~/amsr-venv/julia'

alias venv='source .venv/bin/activate'

alias mount-gentoo='doas mount -o subvol=@ /dev/nvme0n1p11 /mnt/gentoo && doas mount -o subvol=@home /dev/nvme0n1p11 /mnt/gentoo/home && doas mount /dev/nvme0n1p9 /mnt/gentoo/efi'

[[ -f /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh ]] && source /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh
[[ -f ~/.local/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh ]] && source ~/.local/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh
source ~/.zsh_functions

# Must run before zoxide's `cd` override below: nvm.sh detects NVM_DIR via
# `\cd -q ...`, which skips aliases but not shell functions, so zoxide's `cd`
# would otherwise intercept it and leave NVM_DIR unset.
[[ -f /usr/share/nvm/nvm.sh ]] && source /usr/share/nvm/nvm.sh

eval "$(direnv hook zsh)"
eval "$(navi widget zsh)"
command -v mcfly >/dev/null && eval "$(mcfly init zsh)"
source <(fzf --zsh)

# End of lines added by compinstall
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"

# Keep TLDR pages local: GitHub Releases is currently unreliable through the
# Mihomo network path, while the populated cache remains available offline.
export TLDR_CACHE_MAX_AGE=8760

# Show a small random Pokémon sprite when an interactive terminal starts.
if (( $+commands[pokemon-colorscripts] )); then
# pokemon-colorscripts --random --no-title
fi

if [[ -f /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme ]]; then
  source /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme
elif [[ -f ~/.local/share/powerlevel10k/powerlevel10k.zsh-theme ]]; then
  source ~/.local/share/powerlevel10k/powerlevel10k.zsh-theme
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

 typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

 eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"

# >>> juliaup initialize >>>

# !! Contents within this block are managed by juliaup !!

path=('/home/chihin/.juliaup/bin' $path)
export PATH
# Tab completion for juliaup and julia channel selection
[ -f "/home/chihin/.julia/juliaup/completions/zsh.zsh" ] && source "/home/chihin/.julia/juliaup/completions/zsh.zsh"

# <<< juliaup initialize <<<

eval "$(zoxide init zsh --cmd cd)"

export PATH="$HOME/Projects/utils-venv/.venv/bin:$PATH"

if [ -e /home/chihin/.nix-profile/etc/profile.d/nix.sh ]; then . /home/chihin/.nix-profile/etc/profile.d/nix.sh; fi # added by Nix installer

[ ! -f "$HOME/.x-cmd.root/X" ] || . "$HOME/.x-cmd.root/X" # boot up x-cmd.
