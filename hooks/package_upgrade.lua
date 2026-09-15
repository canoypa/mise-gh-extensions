local gh_extensions = require("gh_extensions")

---@param ctx PackageActionCtx
function PLUGIN:PackageUpgrade(ctx)
    gh_extensions.validate(ctx.packages)
    local installed = gh_extensions.installed()
    local failures = {}
    for _, package in ipairs(ctx.packages) do
        local current = installed[package.name:lower()]
        if package.version == nil and current ~= nil then
            -- Without `--force`, gh leaves a pinned extension unchanged and still exits 0,
            -- so an extension pinned before being declared as "latest" would never upgrade.
            local upgrade_args = "upgrade " .. gh_extensions.quote(current.command) .. " --force"
            if ctx.dry_run then
                gh_extensions.would_run(upgrade_args)
            else
                failures[#failures + 1] = gh_extensions.run(package.name, upgrade_args)
            end
        end
    end
    gh_extensions.raise(failures)
    return {}
end
