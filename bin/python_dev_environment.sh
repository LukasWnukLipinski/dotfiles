#!/usr/bin/env bash
# installs a basic local python dev environment
set -euo pipefail

has()
{
	command -v "$1" >/dev/null 2>&1
}

install_homebrew()
{
	echo 'installing homebrew'
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

	# a fresh homebrew is not on the PATH yet
	local brew
	for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
		if [[ -x "$brew" ]]; then
			eval "$("$brew" shellenv)"
			break
		fi
	done
}

# the libraries that pyenv needs to build python
prepare_pyenv()
{
	if has apt-get; then
		sudo apt-get update
		sudo apt-get install -y \
			build-essential \
			curl \
			git \
			libbz2-dev \
			libffi-dev \
			liblzma-dev \
			libncurses-dev \
			libreadline-dev \
			libsqlite3-dev \
			libssl-dev \
			tk-dev \
			xz-utils \
			zlib1g-dev
	elif has brew; then
		brew update
		brew install openssl readline sqlite3 xz zlib
	fi
}

install_pyenv()
{
	echo 'installing pyenv'
	curl -fsSL https://raw.githubusercontent.com/pyenv/pyenv-installer/master/bin/pyenv-installer | bash
}

if [[ $(uname -s) == Darwin ]] && ! has brew; then
	install_homebrew
fi

if has pyenv || [[ -d "${PYENV_ROOT:-$HOME/.pyenv}" ]]; then
	echo "pyenv already installed"
else
	echo "pyenv not found"
	prepare_pyenv
	install_pyenv
fi
