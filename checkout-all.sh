#!/usr/bin/env bash
set -euo pipefail

BRANCH="main"

checkout_main() {
	if git ls-remote --exit-code --heads origin "refs/heads/$BRANCH" \
		>/dev/null 2>&1; then
		git fetch origin "+refs/heads/$BRANCH:refs/remotes/origin/$BRANCH"
	fi

	if git show-ref --verify --quiet "refs/heads/$BRANCH"; then
		git switch -- "$BRANCH"

		if git show-ref --verify --quiet "refs/remotes/origin/$BRANCH"; then
			git pull --ff-only origin "$BRANCH"
		fi
	elif git show-ref --verify --quiet "refs/remotes/origin/$BRANCH"; then
		git switch --track -c "$BRANCH" "origin/$BRANCH"
	else
		echo "Branch '$BRANCH' is not available locally or on origin." >&2
		return 1
	fi
}

echo "- Checking out main in the parent repository..."
checkout_main

echo "- Initializing submodules..."
git submodule update --init --recursive

echo "- Checking out main in recursive submodules..."
git submodule foreach --recursive '
	set -e
	echo "- Processing $name on main"

	if git ls-remote --exit-code --heads origin "refs/heads/main" \
		>/dev/null 2>&1; then
		git fetch origin "+refs/heads/main:refs/remotes/origin/main"
	fi

	if git show-ref --verify --quiet refs/heads/main; then
		git switch -- main

		if git show-ref --verify --quiet refs/remotes/origin/main; then
			git pull --ff-only origin main
		fi
	elif git show-ref --verify --quiet refs/remotes/origin/main; then
		git switch --track -c main origin/main
	else
		echo "Branch main is not available in $name locally or on origin." >&2
		exit 1
	fi

	git submodule update --init --recursive
'

echo "- All done!"
