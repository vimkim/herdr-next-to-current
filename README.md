<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/readme/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/readme/hero-light.svg">
    <img src="./assets/readme/hero-light.svg" width="100%" alt="herdr-next-to-current: open a Herdr Space or tab right next to the current one">
  </picture>
</p>

<p align="center"><strong>English</strong> · <a href="./README.ko.md">한국어</a></p>

herdr-next-to-current is a Python CLI for the Herdr terminal multiplexer. It creates a Space directly below the invoking Space or a tab directly to the right of the invoking tab, and it moves the invoking Space before a numbered row. Herdr's socket API calls Spaces `workspaces`.

## How it works

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/readme/how-it-works-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/readme/how-it-works-light.svg">
    <img src="./assets/readme/how-it-works-light.svg" width="100%" alt="herdr-next-to-current data flow: CLI call and Herdr socket, source capture, create or reorder target, move and verify, focus, exit code and failures.log">
  </picture>
</p>

The CLI first captures the invoking Space or tab from explicit flags, `HERDR_*` variables, or `pane.current`, and checks that it still exists. For `workspace` and `tab`, it creates the new item without focus, moves it next to the source, and reads the order back to verify the placement. It then focuses the new item unless you pass `--no-focus`. For `reorder`, the popup or `--before` picks the destination, and the same move-and-verify step runs. For every non-zero exit, the CLI also appends a record to `failures.log`.

## Quickstart

You need Linux or WSL, Python 3.11+, [uv](https://docs.astral.sh/uv/), [just](https://just.systems/), and Herdr 0.9.3 or 0.9.5 with protocol 22.

```sh
git clone https://github.com/vimkim/herdr-next-to-current.git ~/gh/herdr-next-to-current
cd ~/gh/herdr-next-to-current && just sync
herdr-next-to-current tab
```

Run the last command from a Herdr pane. Run `just --choose` in the checkout to pick a development recipe from a menu.

## Usage

```sh
herdr-next-to-current workspace
herdr-next-to-current workspace --label review --cwd ~/project --no-focus
herdr-next-to-current tab
herdr-next-to-current tab --label review --cwd ~/project --no-focus
herdr-next-to-current tab --env KEY=VALUE
herdr-next-to-current reorder
herdr-next-to-current reorder --before 2
herdr-next-to-current reorder --before-id WORKSPACE_ID --json
herdr-next-to-current reorder --to-end
```

| Option | Applies to | Effect |
| --- | --- | --- |
| `--label TEXT` | `workspace`, `tab` | Label for the new Space or tab. |
| `--cwd DIR` | `workspace`, `tab` | Start in this directory. Without it, Herdr applies its own directory policy. |
| `--env KEY=VALUE` | `workspace`, `tab` | Set an environment variable for the launched process. Repeat for more variables. |
| `--no-focus` | `workspace`, `tab` | Keep focus where it is. |
| `--before NUMBER` | `reorder` | Move before the numbered sidebar row. |
| `--before-id ID` | `reorder` | Move before the Space with this ID. |
| `--to-end` | `reorder` | Move to the end of the list. |
| `--json` | all | Print the outcome as JSON. |
| `--quiet` | all | Print nothing on success. |

The CLI captures the source once, so queued creations from the same source appear newest first. Public focus is session-wide. Reordering keeps existing panes and processes.

For tabs, `[A, B, C]` becomes `[A, B, NEW, C]` when you invoke the command from B. A final source receives a new final tab. Tab placement does not move Spaces or their groups.

The `reorder` popup numbers fully expanded sidebar rows, includes the current Space, and adds an `N+1` end-of-list choice. Type a number and press Enter to move. Backspace edits the number, PgUp and PgDn scroll, `r` refreshes, and Esc or `q` cancels. If membership, order, or grouping changes, the popup clears the selection and asks again. Labels are not identities. Git worktree groups stay visible with an explanation, but this release cannot move a grouped Space or move a Space before one.

## Source and session

Explicit selectors take precedence. An explicit socket requires an explicit source:

```sh
herdr-next-to-current --socket /path/to/session.sock --source-workspace ID workspace
herdr-next-to-current --socket /path/to/session.sock --source-workspace ID --source-tab TAB_ID tab
```

The options `--socket`, `--source-workspace`, and `--source-tab` go before the subcommand. The options `--json`, `--quiet`, and the workflow options go after it.

For Spaces, custom shell and popup commands use `HERDR_ACTIVE_WORKSPACE_ID` with `HERDR_SOCKET_PATH`. Pane commands resolve `HERDR_PANE_ID` through `pane.current`, so a moved pane still reports its current Space. Without a pane ID, the CLI uses `HERDR_WORKSPACE_ID`. Stale or missing context fails, and the CLI never falls back to server-wide focus. Outside Herdr, pass both `--socket` and `--source-workspace`.

Tab commands need both a workspace ID and a tab ID. Custom commands supply `HERDR_ACTIVE_WORKSPACE_ID` and `HERDR_ACTIVE_TAB_ID`. Pane commands resolve both through one `pane.current` call. Without a pane ID, `HERDR_WORKSPACE_ID` and `HERDR_TAB_ID` must both exist. An incomplete custom-command context fails instead of falling back to inherited pane variables. Explicit tab selectors need both `--source-workspace` and `--source-tab`, and they override inherited context.

When tab creation omits `--cwd`, Herdr applies its configured directory policy to the captured workspace's active tab and pane. The socket API cannot pin that policy to the invoking tab, so use `--cwd` for an exact directory.

## Results

The CLI prints a human-readable line by default. `--quiet` suppresses success output. `--json` prints the status, source ID, new ID when known, completed stage, error, and exit code.

| Exit | Meaning |
| --- | --- |
| 0 | Complete, already placed, or cancelled before a mutation |
| 2 | Usage, context, group, or unsupported-server error, or another failure before a mutation |
| 3 | New Space or tab kept, but placement or focus is incomplete |
| 4 | The outcome of a mutation is unknown, so inspect the session before retrying |

A lost create response never causes a retry or a guessed new ID. After a lost move response, the CLI reads the order back to check the result. A per-socket lock serializes helper runs, but other clients can still change the session, and the helper does not fight them with repeated moves. The CLI never closes an incomplete creation.

Failures go to `$XDG_STATE_HOME/herdr-next-to-current/failures.log`, which defaults to `~/.local/state/herdr-next-to-current/`. The log and one rotated copy are each capped at 64 KiB. When Herdr accepts notifications, the CLI also shows one with the log location. A failed notification does not replace the original error. A failed popup move stays visible, and an uncertain move still exits 4 if you cancel afterward.

## Installation and shortcuts

`just sync` runs `uv tool install --reinstall .` from the primary `main` checkout and refuses to run from a task worktree or another branch. The installed command does not need the source checkout or its `.venv`. Run `just sync` after every source change, even without a version bump. It also converts an earlier editable install.

To install into a separate location without replacing your normal command, set `UV_TOOL_DIR` and `UV_TOOL_BIN_DIR` and run `uv tool install --reinstall .`. `uv tool dir --bin` prints the command directory, and `uv tool update-shell` adds it to `PATH`. Uninstall with `uv tool uninstall herdr-next-to-current`. Tool installation resolves dependencies separately from `uv.lock`, and the package has no third-party runtime dependencies.

The chezmoi integration binds Alt+C to quiet Space creation and Alt+Shift+C to the reorder popup. A separate Alt+T change runs quiet adjacent tab creation. The integration disables Herdr's native creation for these keys so it cannot intercept them. Alt+W, the existing workspace up and down helpers, and the tab movement bindings stay available. The bootstrap keeps occupied, dirty, or topic-branch checkouts and returns a failure for skipped installs that can be retried. Daily updates require a clean primary `main` that tracks `origin/main` with the expected GitHub origin, and they skip checkouts that are ahead or diverged. Read the [integration and verification notes](docs/verification.md) before rollout.

## Development

```sh
just check      # ruff, fake Unix socket and PTY tests, wheel and sdist build
just test-live  # opt-in live test against a disposable Herdr server
```

`just test-live` sets `HERDR_LIVE_TEST=1` and needs `herdr` on `PATH`. The test starts its own Herdr server, two PTY clients, config, state, and sockets in a temporary directory, and never touches your working session. It covers shortcut delivery, popup context, cwd, placement, focus, reorder, adjacent tabs, and pane and process identity. You still need to check shortcut interception on your actual terminal.

`just readme-diagrams` regenerates the diagram SVGs from `assets/readme/source/how-it-works.json` with Archify. Set `ARCHIFY` if the skill is not at `~/.claude/skills/archify`.

[PLAN.md](PLAN.md) records the implementation contract. The [workspace API evidence](docs/workspace-order-evidence.md) explains the versioned sidebar projection and the ID-anchored move. The [tab API evidence](docs/tab-order-evidence.md) records tab insertion semantics and the limits of separate create, move, and focus requests.
