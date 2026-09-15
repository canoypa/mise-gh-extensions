# mise-gh-extensions

A [mise](https://mise.jdx.dev) package plugin that manages
[GitHub CLI extensions](https://cli.github.com/manual/gh_extension) from
`[bootstrap.packages]`.

## Requirements

- macOS or Linux
- mise (tested with 2026.9.6)
- `gh` on `PATH`, installed manually or through global `[tools]`

## Installation

```toml
[bootstrap.plugins]
gh = "https://github.com/canoypa/mise-gh-extensions"

[bootstrap.packages]
"gh:OWNER/gh-NAME" = "latest"
"gh:OWNER/gh-OTHER" = "v1.0.0"
```

The package name is the extension repository as `OWNER/REPO`.
The value is `"latest"` or a version to pin (`gh extension install --pin`).

- `"latest"` accepts whatever version is installed. Use `mise bootstrap packages upgrade` to update.
- A pin must equal the `VERSION` column of `gh extension list`: the release tag for binary extensions, the 8-character commit SHA for script extensions.
- Changing a pin removes the installed extension and installs the pinned version.
- Pinned extensions are not upgraded. After a pin is changed to `"latest"`, `upgrade` releases it once a newer version is available.

## Usage

```sh
mise bootstrap plugins apply
mise bootstrap packages status
mise bootstrap packages apply
mise bootstrap packages upgrade --manager gh
mise bootstrap packages prune --manager gh --dry-run
```

`prune` removes only extensions that mise installed and that are no longer declared.

## Development

```sh
mise run test
```

The test links this plugin into temporary mise directories and runs it against a fake `gh`.

## License

MIT
