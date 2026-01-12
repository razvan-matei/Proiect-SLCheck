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

symlink_check() {
	local link="$1"
	
	[[ ! -L "$link" ]] && return 1
	
	if ! readlink -f "$link" >/dev/null 2>&1; then
		return 0
	fi
	
	return 1
}

check_links() {
	local dir="$1"
	
	for entry in "$dir"/*; do
		[[ ! -e "$entry" && ! -L "$entry" ]] && continue
		
		if [[ -L "$entry" ]]; then
			if symlink_check "$entry"; then
				echo "Broken symlink: $entry -> $(readlink "$entry")"
			else
				if [[ "$follow_symlinks" == true && -d "$entry" ]]; then
					check_links "$entry"
				fi
			fi
					
		elif [[ -d "$entry" && ! -L "$entry" ]]; then
			check_links "$entry"
		fi
	done
}

check_links "$1"
