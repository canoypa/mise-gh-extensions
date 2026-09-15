local gh_extensions = require("gh_extensions")

---@param ctx PackageUninstallCtx
function PLUGIN:PackageUninstall(ctx)
    gh_extensions.validate(ctx.packages)
    local installed = gh_extensions.installed()
    local failures = {}
    for _, package in ipairs(ctx.packages) do
        -- `gh extension remove` ignores the owner and removes whichever extension
        -- provides the command, so only remove when OWNER/REPO is the one installed.
        local current = installed[package.name:lower()]
        if current ~= nil then
            failures[#failures + 1] = gh_extensions.run(package.name, "remove " .. gh_extensions.quote(current.command))
        end
    end
    gh_extensions.raise(failures)
    return {}
end
