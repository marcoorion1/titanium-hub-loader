local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local MM2 = 142823291
local SellLemons = 79268393072444

local GAME_SCRIPTS = {
	[MM2] = "https://vampauth.com/v1/loaders/38c309724add3e3ec6dfd881f39ead56.lua",
	[SellLemons] = "https://vampauth.com/v1/loaders/d702d291b843d9c02818c384c2db4ef7.lua",
}

local KEY_SYSTEM_URL = "https://vampauth.com/ECC7C09348EF4C2A/flow"
local KEY_FOLDER = "TitaniumHub"
local SAVED_KEY_FILE = KEY_FOLDER .. "/saved_key.txt"

script_key = script_key or "PASTE-YOUR-KEY-HERE"

local function kickWithMessage(message)
	local localPlayer = Players.LocalPlayer
	if localPlayer then
		localPlayer:Kick(message)
	end
end

local targetScriptUrl = GAME_SCRIPTS[game.PlaceId]
if not targetScriptUrl then
	kickWithMessage(string.format("[Titanium Hub] Unsupported game (PlaceId: %d).", game.PlaceId))
	return
end

local function isValidKey(key)
	return type(key) == "string" and key ~= "" and key ~= "PASTE-YOUR-KEY-HERE"
end

local function trimKey(raw)
	if type(raw) ~= "string" then
		return ""
	end
	return (raw:gsub("^%s*(.-)%s*$", "%1"))
end

local function loadSavedKey()
	if type(isfile) == "function" and type(readfile) == "function" and isfile(SAVED_KEY_FILE) then
		local ok, saved = pcall(readfile, SAVED_KEY_FILE)
		if ok then
			local cleaned = trimKey(saved)
			if isValidKey(cleaned) then
				return cleaned
			end
		end
	end
	return nil
end

local function saveKeyToDisk(key)
	if not isValidKey(key) or type(writefile) ~= "function" then
		return
	end
	pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(KEY_FOLDER) then
			makefolder(KEY_FOLDER)
		end
		writefile(SAVED_KEY_FILE, key)
	end)
end

local function clearSavedKey()
	if type(delfile) == "function" and type(isfile) == "function" and isfile(SAVED_KEY_FILE) then
		pcall(delfile, SAVED_KEY_FILE)
	elseif type(writefile) == "function" and type(isfile) == "function" and isfile(SAVED_KEY_FILE) then
		pcall(writefile, SAVED_KEY_FILE, "")
	end
end

local function runLoader(key)
	script_key = key
	if type(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			env.script_key = key
		end
	end

	local ok, source = pcall(function()
		return game:HttpGet(targetScriptUrl)
	end)
	if not ok or type(source) ~= "string" or source == "" then
		clearSavedKey()
		kickWithMessage("[Titanium Hub] Failed to fetch script: " .. tostring(source))
		return
	end

	local fn, compileErr = loadstring(source)
	if not fn then
		clearSavedKey()
		kickWithMessage("[Titanium Hub] Failed to compile script: " .. tostring(compileErr))
		return
	end

	saveKeyToDisk(key)
	fn()
end

-- Hold LeftShift while executing to reset/clear a saved key and re-enter a new one.
if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
	clearSavedKey()
elseif isValidKey(script_key) then
	runLoader(trimKey(script_key))
	return
else
	local savedKey = loadSavedKey()
	if savedKey then
		runLoader(savedKey)
		return
	end
end

-- Try reading from clipboard if the executor supports getclipboard()
if type(getclipboard) == "function" then
	local ok, clip = pcall(getclipboard)
	local cleaned = ok and trimKey(clip) or ""
	if isValidKey(cleaned) then
		runLoader(cleaned)
		return
	end
end

-- Fallback: minimal paste prompt so the user can paste their copied key into script_key
local uiParent = (type(gethui) == "function" and select(2, pcall(gethui))) or CoreGui
local gui = Instance.new("ScreenGui")
gui.Name = "TitaniumKeyPrompt"
gui.ResetOnSpawn = false
gui.Parent = uiParent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(320, 140)
frame.Position = UDim2.new(0.5, -160, 0.5, -70)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.fromOffset(10, 8)
title.BackgroundTransparency = 1
title.Text = "Titanium Hub — Paste Key"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = frame

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -20, 0, 36)
box.Position = UDim2.fromOffset(10, 44)
box.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
box.TextColor3 = Color3.fromRGB(255, 255, 255)
box.PlaceholderText = "Paste copied key here..."
box.Text = ""
box.ClearTextOnFocus = false
box.Font = Enum.Font.Gotham
box.TextSize = 14
box.Parent = frame
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

local getKeyBtn = Instance.new("TextButton")
getKeyBtn.Size = UDim2.new(0.5, -14, 0, 34)
getKeyBtn.Position = UDim2.fromOffset(10, 92)
getKeyBtn.BackgroundColor3 = Color3.fromRGB(48, 48, 56)
getKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
getKeyBtn.Text = "Get key"
getKeyBtn.Font = Enum.Font.GothamBold
getKeyBtn.TextSize = 14
getKeyBtn.Parent = frame
Instance.new("UICorner", getKeyBtn).CornerRadius = UDim.new(0, 6)

local submit = Instance.new("TextButton")
submit.Size = UDim2.new(0.5, -14, 0, 34)
submit.Position = UDim2.new(0.5, 4, 0, 92)
submit.BackgroundColor3 = Color3.fromRGB(65, 130, 255)
submit.TextColor3 = Color3.fromRGB(255, 255, 255)
submit.Text = "Load Script"
submit.Font = Enum.Font.GothamBold
submit.TextSize = 14
submit.Parent = frame
Instance.new("UICorner", submit).CornerRadius = UDim.new(0, 6)

getKeyBtn.MouseButton1Click:Connect(function()
	local opened = pcall(function()
		GuiService:OpenBrowserWindow(KEY_SYSTEM_URL)
	end)
	local copyFn = type(setclipboard) == "function" and setclipboard or (type(toclipboard) == "function" and toclipboard or nil)
	if copyFn then
		pcall(copyFn, KEY_SYSTEM_URL)
	end
	getKeyBtn.Text = opened and "Opened!" or "Link Copied!"
	task.delay(1.5, function()
		if getKeyBtn.Parent then
			getKeyBtn.Text = "Get key"
		end
	end)
end)

submit.MouseButton1Click:Connect(function()
	local entered = (box.Text or ""):gsub("^%s*(.-)%s*$", "%1")
	if isValidKey(entered) then
		gui:Destroy()
		runLoader(entered)
	else
		box.PlaceholderText = "Please paste a valid key first!"
	end
end)
