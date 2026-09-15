-- metadata.lua
-- Package plugin metadata
-- Documentation: https://mise.jdx.dev/package-plugin-development.html

PLUGIN = { -- luacheck: ignore
    name = "gh-extensions",

    -- Plugin version (not the version of any managed extension)
    version = "0.1.0",

    description = "Manage GitHub CLI extensions from [bootstrap.packages]",

    author = "canoypa",

    homepage = "https://github.com/canoypa/mise-gh-extensions",

    license = "MIT",

    notes = {
        "Requires the gh CLI on PATH",
    },
}
