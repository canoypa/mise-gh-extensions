local cmd = require("cmd")
local log = require("log")

local M = {}

local NAME_PATTERN = "^[A-Za-z0-9][A-Za-z0-9%-]*/gh%-[A-Za-z0-9._%-]+$"

---@param packages { name: string }[]
function M.validate(packages)
    local invalid = {}
    for _, package in ipairs(packages) do
        if not package.name:match(NAME_PATTERN) then
            table.insert(invalid, string.format("%q: expected OWNER/gh-NAME", package.name))
        end
    end
    if #invalid > 0 then
        error("invalid gh extension request: " .. table.concat(invalid, "; "))
    end
end

--- Quotes a value for the POSIX shell that runs `cmd.exec`.
---@param value string
---@return string
function M.quote(value)
    return "'" .. (value:gsub("'", "'\\''")) .. "'"
end

---@param args string
---@return string
function M.gh(args)
    return cmd.exec("gh extension " .. args)
end

---@class InstalledExtension
---@field command string command name as printed by gh; `remove` and `upgrade` select by it
---@field repo string OWNER/REPO as printed by gh
---@field version? string

--- Keyed by lowercased OWNER/REPO.
---@return table<string, InstalledExtension>
function M.installed()
    local installed = {}
    for line in M.gh("list"):gmatch("[^\r\n]+") do
        local command, repo, version = line:match("^gh ([^\t]*)\t([^\t]*)\t?([^\t]*)")
        -- Extensions installed from a local directory have an empty REPO column.
        if repo ~= nil and repo ~= "" then
            installed[repo:lower()] = {
                command = command,
                repo = repo,
                version = version ~= "" and version or nil,
            }
        end
    end
    return installed
end

---@param package { name: string, version?: string }
---@return string
function M.install_args(package)
    if package.version ~= nil then
        return "install " .. M.quote(package.name) .. " --pin " .. M.quote(package.version)
    end
    return "install " .. M.quote(package.name)
end

---@param package_name string
---@param args string
---@return string? failure
function M.run(package_name, args)
    local ok, err = pcall(M.gh, args)
    if not ok then
        return package_name .. ": " .. tostring(err)
    end
end

---@param args string
function M.would_run(args)
    log.info("would run: gh extension " .. args)
end

---@param failures string[]
function M.raise(failures)
    if #failures > 0 then
        error(table.concat(failures, "\n"))
    end
end

return M
