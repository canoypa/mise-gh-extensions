local gh_extensions = require("gh_extensions")

---@param package PackageRequest
---@param current InstalledExtension
---@param remove_args string
---@param install_args string
---@return string?
local function replace_pinned(package, current, remove_args, install_args)
    local remove_failure = gh_extensions.run(package.name, remove_args)
    if remove_failure ~= nil then
        return remove_failure
    end
    local message = gh_extensions.run(package.name, install_args)
    if message == nil then
        return nil
    end
    if current.version == nil then
        return message .. "\nthe previously installed version could not be restored"
    end
    local restore_args = "install "
        .. gh_extensions.quote(current.repo)
        .. " --pin "
        .. gh_extensions.quote(current.version)
    local restored, restore_err = pcall(gh_extensions.gh, restore_args)
    if restored then
        return message .. "\nrestored " .. current.repo .. " pinned at " .. current.version
    end
    return message .. "\nrestoring " .. current.version .. " also failed: " .. tostring(restore_err)
end

---@param ctx PackageActionCtx
function PLUGIN:PackageInstall(ctx)
    gh_extensions.validate(ctx.packages)
    local installed = gh_extensions.installed()
    local failures = {}
    for _, package in ipairs(ctx.packages) do
        local current = installed[package.name:lower()]
        local install_args = gh_extensions.install_args(package)
        if current == nil then
            if ctx.dry_run then
                gh_extensions.would_run(install_args)
            else
                failures[#failures + 1] = gh_extensions.run(package.name, install_args)
            end
        elseif package.version ~= nil and package.version ~= current.version then
            -- `gh extension install` exits 0 without changing an extension that is
            -- already installed, and `--force` upgrades to the latest release while
            -- ignoring `--pin`, so changing the pinned version needs remove + install.
            local remove_args = "remove " .. gh_extensions.quote(current.command)
            if ctx.dry_run then
                gh_extensions.would_run(remove_args)
                gh_extensions.would_run(install_args)
            else
                local failure = replace_pinned(package, current, remove_args, install_args)
                if failure ~= nil then
                    table.insert(failures, failure)
                end
            end
        end
    end
    gh_extensions.raise(failures)
    return {}
end
