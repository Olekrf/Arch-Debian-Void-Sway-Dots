# .bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
PS1='[\u@\h \W]\$ '


# Added by Antigravity CLI installer
export PATH="/home/ahhutt/.local/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

export AGY_CLI_HIDE_ACCOUNT_INFO=1

