
#!/usr/bin/env bash
set -e

echo "- Initializing submodules..."
git submodule update --init --recursive

echo "- Committing and pushing submodules..."

git submodule foreach --recursive '
    BRANCH=main

    echo "- Processing $name"

    # Switch to main, creating it from origin/main if necessary
    if git show-ref --verify --quiet refs/heads/$BRANCH; then
        git switch $BRANCH
    else
        git switch -c $BRANCH --track origin/$BRANCH
    fi

    git add -A

    if ! git diff --cached --quiet; then
        git commit -m "-"
    fi

    git push -u origin $BRANCH
'

echo "- Committing parent repository..."

git add -A

if ! git diff --cached --quiet; then
    git commit -m "-"
fi

echo "- Pushing parent repository to main..."
git push origin main

echo "- All done!"
