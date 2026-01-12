#!/bin/bash

follow_symlinks=false

if [[ "$1" == "--follow-symlinks" ]]; then
	follow_symlinks=true
	shift
fi

if [[ -z "$1" || ! -d "$1" ]]; then
	echo "Usage: $0 [--follow-symlinks] <directory>"
	exit 1
fi

check_links() {
	local dir="$1"
	
	for entry in "$dir"/*; do
		if [[ -L "$entry" ]]; then
			target=$(readlink "$entry")
			if [[ ! -e "$entry" ]]; then
				echo "Broken symlink: $entry -> $target"
			elif [[ -d "$entry" && "$follow_symlinks" == true ]]; then
				check_links "$entry"
			fi
		elif [[ -d "$entry" && ! -L "$entry" ]]; then
			check_links "$entry"
		fi
	done
}

check_links "$1"
