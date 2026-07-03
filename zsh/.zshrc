# Enable persistent history
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt HIST_SAVE_NO_DUPS
setopt INC_APPEND_HISTORY

# Move to directories without cd
setopt autocd

# Initialize completion
autoload -Uz compinit && compinit

# Make completion case insensitve
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# The most important aliases ever (the only thing I borrowed from OMZ)
alias l='ls -lah'
alias la='ls -lAh'
alias ll='ls -lh'
alias ls='ls -G'
alias lsa='ls -lah'
# Always use NeoVim
alias vi=nvim
alias vim=nvim
# Go to project root
alias cdr='cd $(git rev-parse --show-toplevel)'
# Biff
alias biff='clj -M:dev'

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

# Set up zoxide to move between folders efficiently
eval "$(zoxide init zsh)"

# Set up XDG config home
export XDG_CONFIG_HOME="$HOME/.config"

# Set up Powerlevel10k
source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# If you have installed completions using Homebrew, its completions may
# not be on your $FPATH if you are using the system zsh. Homebrew installs
# zsh completion definitions to /opt/homebrew/share/zsh/site-functions,
# which will be on $FPATH for the Homebrew-installed zsh, but not for the
# system zsh.
# If you want it to work with the system zsh, add this to your ~/.zshrc
# before it sources oh-my-zsh.sh.
if (( ! ${fpath[(I)/opt/homebrew/share/zsh/site-functions]} )); then
  FPATH=/opt/homebrew/share/zsh/site-functions:$FPATH
fi

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

# Mise (version manager) — also sets JAVA_HOME for the active java
eval "$(~/.local/bin/mise activate zsh)"
# Mise command/option completions (needs the `usage` brew formula)
eval "$(~/.local/bin/mise completion zsh)"

# Babashka Tasks
_bb_tasks() {
    local matches=(`bb tasks |tail -n +3 |cut -f1 -d ' '`)
    compadd -a matches
    _files # autocomplete filenames as well
}
compdef _bb_tasks bb

# Terraform
autoload -U +X bashcompinit && bashcompinit
complete -o nospace -C /opt/homebrew/bin/terraform terraform

# Zsh Autoenv
source ~/.zsh-autoenv/autoenv.zsh

# Load SSH keys from 1Password
export SSH_AUTH_SOCK=~/Library/Group\ Containers/2BUA8C4S2C.com.1password/t/agent.sock

# Custom scripts
export PATH=$PATH:~/.local/bin:~/Projects/Personal/scripts

# bun completions
[ -s "/Users/carlos/.bun/_bun" ] && source "/Users/carlos/.bun/_bun"

# try
eval "$(try init ~/src/tries)"


# opencode
export PATH=/Users/carlos/.opencode/bin:$PATH
