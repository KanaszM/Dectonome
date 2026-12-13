#!/usr/bin/env bash
set -euo pipefail

TARGET_BRANCH="${1:-}"

if [ -z "$TARGET_BRANCH" ]; then
	echo "Usage: $0 <branch-name>" >&2
	exit 2
fi

if ! git check-ref-format "refs/heads/$TARGET_BRANCH"; then
	echo "Invalid branch name: $TARGET_BRANCH" >&2
	exit 2
fi

export TARGET_BRANCH

echo "- Creating or switching to $TARGET_BRANCH in the parent repository..."

if git ls-remote --exit-code --heads origin "refs/heads/$TARGET_BRANCH" >/dev/null 2>&1; then
	git fetch origin "+refs/heads/$TARGET_BRANCH:refs/remotes/origin/$TARGET_BRANCH"
fi

if git show-ref --verify --quiet "refs/heads/$TARGET_BRANCH"; then
	git switch -- "$TARGET_BRANCH"

	if git show-ref --verify --quiet "refs/remotes/origin/$TARGET_BRANCH"; then
		git pull --ff-only origin "$TARGET_BRANCH"
	fi
elif git show-ref --verify --quiet "refs/remotes/origin/$TARGET_BRANCH"; then
	git switch --track -c "$TARGET_BRANCH" "origin/$TARGET_BRANCH"
else
	git fetch origin "+refs/heads/main:refs/remotes/origin/main"
	git switch -c "$TARGET_BRANCH" --no-track origin/main
fi

echo "- Initializing submodules..."
git submodule update --init --recursive

echo "- Committing and pushing submodules to $TARGET_BRANCH..."

git submodule foreach --recursive '
	set -e
	echo "- Processing $name on $TARGET_BRANCH"

	if git ls-remote --exit-code --heads origin "refs/heads/$TARGET_BRANCH" \
		>/dev/null 2>&1; then
		git fetch origin "+refs/heads/$TARGET_BRANCH:refs/remotes/origin/$TARGET_BRANCH"
	fi

	if git show-ref --verify --quiet "refs/heads/$TARGET_BRANCH"; then
		git switch -- "$TARGET_BRANCH"

		if git show-ref --verify --quiet "refs/remotes/origin/$TARGET_BRANCH"; then
			git pull --ff-only origin "$TARGET_BRANCH"
		fi
	elif git show-ref --verify --quiet "refs/remotes/origin/$TARGET_BRANCH"; then
		git switch --track -c "$TARGET_BRANCH" "origin/$TARGET_BRANCH"
	else
		git fetch origin "+refs/heads/main:refs/remotes/origin/main"
		git switch -c "$TARGET_BRANCH" --no-track origin/main
	fi

	git add -A

	if ! git diff --cached --quiet; then
		git commit -m "-"
	fi

	git push -u origin "$TARGET_BRANCH"
'

echo "- Committing parent repository..."
git add -A

if ! git diff --cached --quiet; then
	git commit -m "-"
fi

echo "- Pushing parent repository to $TARGET_BRANCH..."
git push -u origin "$TARGET_BRANCH"

echo "- All done!"
