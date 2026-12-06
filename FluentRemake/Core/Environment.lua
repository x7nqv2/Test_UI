-- Core/Environment.lua
-- Safe platform, Studio/Executor detection, GUI parenting, and FileSystem wrappers.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Environment = {}

Environment.IsStudio = RunService:IsStudio()
Environment.LocalPlayer = Players.LocalPlayer
Environment.Mobile = not Environment.IsStudio
	and table.find({ Enum.Platform.IOS, Enum.Platform.Android }, UserInputService:GetPlatform()) ~= nil
Environment.IsFisch = (game.GameId == 5750914919)

local memoryFS = {
	folders = {},
	files = {},
}

local function getGlobal(name)
	local env = (getgenv and getgenv()) or _G
	if type(env) == "table" and env[name] ~= nil then
		return env[name]
	end
	return rawget(_G, name)
end

function Environment.GetSafeGuiParent()
	if not Environment.IsStudio then
		local gethuiFn = gethui or getGlobal("gethui")
		if type(gethuiFn) == "function" then
			local ok, result = pcall(gethuiFn)
			if ok and typeof(result) == "Instance" then
				return result
			end
		end
	end

	local localPlayer = Environment.LocalPlayer or Players.LocalPlayer
	if localPlayer then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui", 5)
		if playerGui then
			return playerGui
		end
	end

	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		return coreGui
	end

	return nil
end

function Environment.ProtectGui(gui)
	if not gui or Environment.IsStudio then
		return
	end
	local protectFn = protectgui or getGlobal("protectgui") or (syn and syn.protect_gui)
	if type(protectFn) == "function" then
		pcall(protectFn, gui)
	end
end

function Environment.IsFolder(path)
	if type(path) ~= "string" or path == "" then
		return false
	end
	if Environment.IsStudio then
		return memoryFS.folders[path] == true
	end
	local fn = isfolder or getGlobal("isfolder")
	if type(fn) ~= "function" then
		return memoryFS.folders[path] == true
	end
	local ok, res = pcall(fn, path)
	return ok and res == true
end

function Environment.MakeFolder(path)
	if type(path) ~= "string" or path == "" then
		return false
	end
	if Environment.IsStudio then
		memoryFS.folders[path] = true
		return true
	end
	local fn = makefolder or getGlobal("makefolder")
	if type(fn) ~= "function" then
		memoryFS.folders[path] = true
		return true
	end
	local ok = pcall(fn, path)
	return ok
end

function Environment.IsFile(path)
	if type(path) ~= "string" or path == "" then
		return false
	end
	if Environment.IsStudio then
		return memoryFS.files[path] ~= nil
	end
	local fn = isfile or getGlobal("isfile")
	if type(fn) ~= "function" then
		return memoryFS.files[path] ~= nil
	end
	local ok, res = pcall(fn, path)
	return ok and res == true
end

function Environment.ReadFile(path)
	if type(path) ~= "string" or path == "" then
		return nil, "invalid path"
	end
	if Environment.IsStudio then
		if memoryFS.files[path] ~= nil then
			return memoryFS.files[path], nil
		end
		return nil, "file not found"
	end
	local fn = readfile or getGlobal("readfile")
	if type(fn) ~= "function" then
		if memoryFS.files[path] ~= nil then
			return memoryFS.files[path], nil
		end
		return nil, "readfile unavailable"
	end
	local ok, res = pcall(fn, path)
	if ok then
		return res, nil
	end
	return nil, tostring(res)
end

function Environment.WriteFile(path, content)
	if type(path) ~= "string" or path == "" then
		return false, "invalid path"
	end
	if Environment.IsStudio then
		memoryFS.files[path] = tostring(content or "")
		return true, nil
	end
	local fn = writefile or getGlobal("writefile")
	if type(fn) ~= "function" then
		memoryFS.files[path] = tostring(content or "")
		return true, nil
	end
	local ok, err = pcall(fn, path, tostring(content or ""))
	if ok then
		return true, nil
	end
	return false, tostring(err)
end

function Environment.ListFiles(path)
	if type(path) ~= "string" or path == "" then
		return {}
	end
	if Environment.IsStudio then
		local out = {}
		for filePath in pairs(memoryFS.files) do
			if filePath:sub(1, #path) == path then
				table.insert(out, filePath)
			end
		end
		return out
	end
	local fn = listfiles or getGlobal("listfiles")
	if type(fn) ~= "function" then
		return {}
	end
	local ok, res = pcall(fn, path)
	if ok and type(res) == "table" then
		return res
	end
	return {}
end

return Environment
