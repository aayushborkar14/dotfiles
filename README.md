# dotfiles

My configuration files for fish, homebrew, kitty, nvim, pixi, starship.

## Installation

Clone this repo, install `stow`, and run `make`. This symlinks the configs, installs `pixi` if needed, and runs `pixi global sync` to set up the portable Neovim environment (LSPs, formatters, DAPs, and CLI tools).

On macOS, run `brew bundle` in home to install desktop apps and extra CLI tools. This does not install Firefox CSS; manually copy the chrome directory (symlinking does not work for `userContent.css` on Mac).
