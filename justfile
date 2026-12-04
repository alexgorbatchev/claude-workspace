set dotenv-load := false

# Run CLI in human mode (default)
run *args:
    bun run src/main.ts {{ args }}

# Run CLI in agent-facing token-conservative mode
run-ai *args:
    AGENT=1 bun run src/main.ts {{ args }}

# Run unit tests
test:
    bun test

# Run local test runner
test-local *args:
    bun run scripts/test-local.ts {{ args }}

# Run worktree test runner
test-worktree *args:
    bun run scripts/test-worktree.ts {{ args }}

# Typecheck and lint
check:
    bun run check

# Format code
fix:
    bun run fix

# Install the locked development dependencies
setup:
    bun install --frozen-lockfile

# Remove ignored, reinstallable outputs and expired scratch files
clean:
    #!/bin/sh
    set -eu
    git config --no-includes --file .cleanup --list >/dev/null
    targets=$(git config --no-includes --file .cleanup --get-all clean.path) || test "$?" -eq 1
    printf '%s\n' "$targets" | while IFS= read -r target; do
        case "$target" in
            '') continue ;;
            /*|../*|*/../*|*/..|..|.|./*|*/./*) exit 1 ;;
            */) [ -d "$target" ] && [ ! -L "${target%/}" ] || continue ;;
            *) [ -f "$target" ] && [ ! -L "$target" ] || continue ;;
        esac
        git --literal-pathspecs clean -fdX -- "$target"
    done
    if [ -d .tmp ] && [ ! -L .tmp ] && git check-ignore -q -- .tmp/; then
        find .tmp -xdev -mindepth 1 -maxdepth 1 -type f -mtime +0 -ctime +0 \
            -exec git --literal-pathspecs clean -fX -- {} +
    fi
