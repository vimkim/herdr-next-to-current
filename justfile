# herdr-next-to-current task runner. Run `just` for the menu or `just --choose` to pick a recipe.

[private]
default:
    @just --list

# Install the CLI with `uv tool install --reinstall .` (primary main checkout only)
sync:
    @test -d .git || { echo "Run just sync from the primary checkout, not a task worktree." >&2; exit 1; }
    @test "$(git branch --show-current)" = main || { echo "Run just sync from main." >&2; exit 1; }
    uv tool install --reinstall .

# Run the CLI from this checkout, for example: just run tab --help
run *args:
    uv run herdr-next-to-current {{args}}

# Lint, run the unit tests, and build the wheel and sdist
check: lint test build

# Run the unit tests against the fake Unix socket and PTY
test:
    uv run python -m unittest discover -v

# Run the opt-in live test against a disposable Herdr server (needs herdr on PATH)
test-live:
    HERDR_LIVE_TEST=1 uv run python -m unittest tests.test_live -v

# Check lint rules and formatting with ruff
lint:
    uv run ruff check .
    uv run ruff format --check .

# Fix lint issues and format the code with ruff
fmt:
    uv run ruff check --fix .
    uv run ruff format .

# Build the wheel and sdist into dist/
build:
    uv build

# Regenerate the README diagram SVGs (set ARCHIFY to the archify skill directory)
readme-diagrams:
    utils/readme-diagrams.sh

# Remove build output and the ruff cache
clean:
    rm -rf dist .ruff_cache
