# config.nu
#
# Installed by:
# version = "0.109.1"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# Nushell sets "sensible defaults" for most configuration settings, 
# so your `config.nu` only needs to override these defaults if desired.
#
# You can open this file in your default editor using:
#     config nu
#
# You can also pretty-print and page through the documentation for configuration
# options using:
#     config nu --doc | nu-highlight | less -R

# ENV
$env.config.buffer_editor = "nvim"
$env.path ++= ["~/.local/bin"]
$env.path ++= ["/opt/homebrew/bin"]
$env.PATH ++= ["~/.cargo/bin"]
$env.PATH = ($env.PATH | prepend ($env.HOME | path join ".local/share/bob/nvim-bin"))

$env.FZF_DEFAULT_OPTS = "
  --color=fg:#c5c9c5,fg+:#c5c9c5,bg:#181616,bg+:#282727
  --color=hl:#8ba4b0,hl+:#7fb4ca,info:#8a9a7b,marker:#87a987
  --color=prompt:#c4746e,spinner:#957fb8,pointer:#957fb8,header:#7a8382
  --color=border:#282727,label:#717c7c,query:#c5c9c5"

$env.config.show_banner = false

use apis.nu *

if not (which fnm | is-empty) {
    ^fnm env --json | from json | load-env

    $env.PATH = $env.PATH | prepend ($env.FNM_MULTISHELL_PATH | path join (if $nu.os-info.name == 'windows' {''} else {'bin'}))
    $env.config.hooks.env_change.PWD = (
        $env.config.hooks.env_change.PWD? | append {
            condition: {|| ['.nvmrc' '.node-version', 'package.json'] | any {|el| $el | path exists}}
            code: {|| ^fnm use --install-if-missing}
        }
    )
}

# ALIASES
alias v = nvim
alias h = herdr
alias hsl = herdr session list


# FUNCTIONS
def lz [depth: int = 1] {
  ^eza --all --no-user --icons=always --long --tree --header --recurse --level $depth
}

# Recursively list the contents of a directory to a chosen depth
def lsr [depth: int = 1] {
  glob **/* --depth $depth 
  | each { |p| ls -l $p } 
  | flatten 
  | select name type size modified
  | update name { |row| $row.name | path relative-to (pwd) }
}

def f [query?: string] {
    ( fzf --query (  $query | default '' )
        --preview 'bat --color=always --style=numbers --line-range=:500 {}' 
        --height "90%" 
        --border )
}

# Pick a saved prompt, preview on top, copy contents to clipboard
def "prompt" [] {
  let dir = ($env.HOME | path join dotfiles prompts .local share prompts)
  let preview = $"bat --color=always --wrap=auto --style=plain --line-range=:500 ($dir)/"
  try {
    let name = (
      with-env { SHELL: "/bin/bash" } {
        ls $dir
        | where type == file
        | get name
        | path basename
        | str join (char nl)
        | ( ^fzf
          --height "75%"
          --popup "40%,60%"
          --margin "12%"
          --padding 1
          --border rounded
          --preview ($preview + "{}")
          --preview-window "up,70%,border-bottom,rounded,wrap" )
      }
      | str trim
    )
    open ($dir | path join $name) | ^pbcopy
    print $"Copied ($name) to clipboard"
  }
}

# 1. Search for text in files using Ripgrep
# 2. Interactively restart Ripgrep with reload action
# 3. Open the file in Vim
def fg [query?: string] {
    let rg_prefix = "rg --column --line-number --no-heading --color=always --smart-case"
    
    ( ^fzf --ansi --disabled --query ($query | default "") 
        --bind $"start:reload:($rg_prefix) '{q}'" 
        --bind $"change:reload:sleep 0.1; ($rg_prefix) {q} || true" 
        --delimiter : 
        --preview 'bat  --color=always --line-range=:500 {1}' 
        --height "90%" 
        --preview-window 'right,50%,border-bottom,+{2}+3/3,~3' 
        --bind 'enter:become(nvim {1} +{2})' )
}

def "config v" [] {
    nvim ~/dotfiles/nvim/.config/nvim
}

# PROMPT
# needs to stay at the end of config according to: https://starship.rs/
mkdir ($nu.data-dir | path join "vendor/autoload")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")
# Source JJ completions
source scripts/completions-jj.nu
