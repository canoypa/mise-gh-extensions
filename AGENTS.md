# mise-gh-extensions

A mise package plugin that manages GitHub CLI extensions declared as `"gh:OWNER/REPO" = "latest" | "<pin>"` in `[bootstrap.packages]`. The hooks in `hooks/` implement the contract in mise's [package plugin development guide](https://mise.jdx.dev/package-plugin-development.html). Shared logic lives in `lib/gh_extensions.lua`.

## Checks

- `mise-tasks/test` runs every test. It links the plugin into temporary mise directories and uses a fake `gh` that records its calls, so it never touches the real mise state or installed extensions. `mise run test` runs the same script, but it first requires trusting this repository's `mise.toml`.
- `mise run lint` runs hk (lua-language-server, stylua, actionlint). `mise run format` formats the Lua files.
- When a hook starts relying on a new `gh` behavior, update the fake `gh` in `mise-tasks/test` to match. Take that behavior from the cli/cli source (`pkg/cmd/extension/`).

## gh behaviors the hooks depend on

- `gh extension install` exits 0 without changes when the extension is already installed, and `--force` ignores `--pin`. A pin change therefore removes the extension and reinstalls it.
- `gh extension upgrade` exits 0 without changes for a pinned extension unless `--force` is given. Upgrades of `"latest"` requests use `--force` so that an earlier pin is released.
- `remove` and `upgrade` select the extension by command name and ignore the owner. Check that the installed OWNER/REPO matches the request before running them.
- `gh extension list` marks pins only with color. For script extensions, the VERSION column is the 8-character commit SHA.

## mise contract

- `PackageInstalled` must return exactly the requested `name` for each request, and it must stay side-effect free.
- A `"latest"` request arrives with `version = nil`. Pinned requests are also passed to `PackageUpgrade`, and that hook skips them.
- Report an installed extension as installed. mise records any package that goes from missing to installed as owned, and `prune` then removes it.

## Shell

`cmd.exec` runs a shell string. Pass every value through `quote()` (POSIX single quotes), including values read from `gh` output. The quoting is why `mise.plugin.toml` limits `os` to macOS and Linux. Names are also validated against gh's own `OWNER/gh-NAME` rule.

## Repository

Reference GitHub Actions by version tag. `.github/workflows/actions.lock` pins their commits, so run `gh actions-lock` after changing a `uses:` line.
