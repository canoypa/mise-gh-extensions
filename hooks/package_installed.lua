local gh_extensions = require("gh_extensions")

---@param ctx PackageInstalledCtx
---@return PackageInstalledResult
function PLUGIN:PackageInstalled(ctx)
    gh_extensions.validate(ctx.packages)
    local results = {}
    if #ctx.packages == 0 then
        return { packages = results }
    end
    local installed = gh_extensions.installed()
    for _, package in ipairs(ctx.packages) do
        local extension = installed[package.name:lower()]
        if extension ~= nil then
            table.insert(results, { name = package.name, state = "installed", version = extension.version })
        else
            table.insert(results, { name = package.name, state = "missing" })
        end
    end
    return { packages = results }
end
