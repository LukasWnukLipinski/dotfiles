#!/bin/bash
# Sets up the dotfiles in $HOME, following https://www.atlassian.com/git/tutorials/dotfiles
# Files that are in the way are moved to ~/.dotfiles-backup.

dotfiles()
{
  /usr/bin/git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" "$@"
}

# A function, so that `return` works both when the script is run and when it is sourced
dotfiles_init()
{
  local backup="$HOME/.dotfiles-backup" file

  if [[ -d "$HOME/.dotfiles" ]]; then
    echo "error: directory ~/.dotfiles already exists." >&2
    return 1
  fi

  echo "initialising dotfiles"
  git clone --bare https://github.com/LukasWnukLipinski/dotfiles "$HOME/.dotfiles" || return 1

  while IFS= read -r -d '' file; do
    if [[ -e "$HOME/$file" || -L "$HOME/$file" ]]; then
      echo "Backing up pre-existing $file"
      mkdir -p "$backup/$(dirname "$file")" && mv "$HOME/$file" "$backup/$file" || return 1
    fi
  done < <(dotfiles ls-tree -r -z --name-only --full-tree HEAD)

  # From $HOME, because a checkout only covers the current directory of the work tree
  (cd "$HOME" && dotfiles checkout) || return 1
  dotfiles config --local status.showUntrackedFiles no
  echo "Checked out dotfiles."
}

dotfiles_init
