--[[
================================================================================
  ⚔️  BLOX FRUITS AUTO SUITE  ⚔️
  Auto Farm • Fast Attack • Auto Raid • Fruit Mastery • Sea Events • Race V4
--------------------------------------------------------------------------------
  Version : 1.4.1
  Type    : Script Hub (single file, no external dependencies)
  Tested on executor API : Delta / Fluxus / Hydrogen / Arceus X / AWP style
--------------------------------------------------------------------------------
  Keybind : RIGHT SHIFT  = show / hide the menu
            END         = unload the script
--------------------------------------------------------------------------------
  Load:
    loadstring(game:HttpGet("https://files.catbox.moe/qnkb1c.lua"))()
  or paste the whole file into your executor and execute it while in Blox Fruits.
================================================================================
]]

--==============================================================================
-- SERVICES / BOOTSTRAP
--==============================================================================
local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local VirtualUser       = game:GetService("VirtualUser")
local StarterGui        = game:GetService("StarterGui")
local HttpService       = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui           = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local function env()
	if typeof(getgenv) == "function" then
		local ok, g = pcall(getgenv)
		if ok and type(g) == "table" then
			return g
		end
	end
	return _G
end

-- Kill a previous instance of this script (re-execution safe)
if env().BF_AutoHubCleanup then
	pcall(env().BF_AutoHubCleanup)
end
local TOKEN = {}
env().BF_AutoHubToken = TOKEN

local function alive()
	return env().BF_AutoHubToken == TOKEN
end

local PLACE_IDS = {
	[2753915549] = 1, -- First Sea
	[4442272183] = 2, -- Second Sea
	[7449423635] = 3, -- Third Sea
}
local SEA = PLACE_IDS[game.PlaceId]

local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not Remotes then
	Remotes = ReplicatedStorage:WaitForChild("Remotes", 20)
end
local CommF = Remotes and Remotes:FindFirstChild("CommF_")
local CommE = Remotes and Remotes:FindFirstChild("CommE")

--==============================================================================
-- CONFIG (everything here is saved/loaded by the Settings tab)
--==============================================================================
local Config = {
	Version = "1.4.1",
	AutoUpdate = true,
	UpdateManifest = "https://api.pastes.dev/4XIxap45fm",
	UpdateScript = "https://files.catbox.moe/93vwb2.lua",

	-- Farm
	AutoFarm = false,
	FarmMode = "Auto Quest", -- Auto Quest | Selected Mob | Everything Nearby
	SelectedMob = "",
	AutoQuest = true,
	AutoReward = true,
	BringMob = true,
	FarmRange = 300,
	AutoChest = false,
	AutoFruit = false,

	-- Combat
	FastAttack = false,
	AttackDelay = 0.10,
	AttackMethod = "Tool", -- Tool | Remote | Both
	AttackAnywhere = true,
	AutoSkill = false,
	SkillZ = true,
	SkillX = true,
	SkillC = true,
	SkillV = false,
	AutoHaki = false,
	AutoKen = false,
	GodMode = true,
	AutoPhoenix = true,
	AutoBuddha = false,
	AutoRetreat = true,
	RetreatAt = 35,
	HealTo = 65,
	AutoRespawn = true,
	ReturnAfterDeath = true,
	AutoEquip = false,

	-- Raid
	AutoRaid = false,
	RaidChip = "Flame",
	AutoBuyChip = true,
	RaidSolo = true,

	-- Fruit mastery
	AutoMastery = false,
	MasteryFruit = "",
	MasteryWithFarm = true,

	-- Sea events
	SeaEvent = false,
	SeaRange = 2500,
	AutoBoat = true,
	BotMode = false,
	AutoHop = true,

	-- Race V4
	AutoV4 = false,
	AutoTrial = false,
	AutoV4Skill = false,
	TempleCFrame = CFrame.new(6067, 297, 4580),

	-- ESP
	EspEnemies = false,
	EspChests = false,
	EspFruits = false,

	-- Misc
	Notifications = true,
	AntiAfk = true,
	HopOnDeath = false,
}

local CFG_FILE = "BF_AutoSuite_Config.json"

--==============================================================================
-- UTILITIES
--==============================================================================
local function getChar()
	local c = LocalPlayer.Character
	if c and c.Parent then
		return c
	end
	return nil
end

local function getHRP()
	local c = getChar()
	if c then
		local hrp = c:FindFirstChild("HumanoidRootPart")
		if hrp then
			return hrp
		end
	end
	return nil
end

local function getHum()
	local c = getChar()
	if c then
		return c:FindFirstChildOfClass("Humanoid")
	end
	return nil
end

local function getTool()
	local c = getChar()
	if c then
		return c:FindFirstChildOfClass("Tool")
	end
	return nil
end

local function equipTool(name)
	local c = getChar()
	if not c then
		return false
	end
	local hum = getHum()
	if not hum then
		return false
	end
	local tool = c:FindFirstChild(name) or LocalPlayer.Backpack:FindFirstChild(name)
	if tool and tool:IsA("Tool") then
		hum:EquipTool(tool)
		return true
	end
	return false
end

local function distFromPlayer(pos)
	local hrp = getHRP()
	if not hrp or not pos then
		return math.huge
	end
	return (hrp.Position - pos).Magnitude
end

--- Teleport. `instant` = snap, otherwise tween.
local function teleportTo(pos, instant, offsetY)
	if not pos then
		return
	end
	local hrp = getHRP()
	if not hrp then
		return
	end
	local target = CFrame.new(pos + Vector3.new(0, offsetY or 4, 0))
	if instant then
		hrp.CFrame = target
	else
		local d = (hrp.Position - pos).Magnitude
		local info = TweenInfo.new(math.clamp(d / 320, 0.1, 0.9), Enum.EasingStyle.Linear)
		local t = TweenService:Create(hrp, info, { CFrame = target })
		t:Play()
	end
end

local function teleportToPart(part, offset)
	if part then
		local root = part:IsA("BasePart") and part or part:FindFirstChild("HumanoidRootPart")
		if root then
			teleportTo(root.Position, true, offset)
		end
	end
end

--- Fire a CommF_ remote with adaptive argument fallbacks.
local function invoke(...)
	if not CommF then
		return false, nil
	end
	local args = { ... }
	local ok, res = pcall(function()
		return CommF:InvokeServer(unpack(args))
	end)
	if ok then
		return true, res
	end
	return false, nil
end

--- Fire a CommE_ event.
local function fireE(...)
	if not CommE then
		return
	end
	local args = { ... }
	pcall(function()
		CommE:FireServer(unpack(args))
	end)
end

local function toKeyCode(key)
	if type(key) == "string" then
		local ok, code = pcall(function()
			return Enum.KeyCode[key]
		end)
		if ok then
			return code
		end
	end
	return key
end

local function pressKey(key)
	if typeof(keypress) == "function" then
		local ok = pcall(keypress, tostring(key))
		if ok then
			return
		end
	end
	key = toKeyCode(key)
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, key, false, game)
		task.wait(0.04)
		VirtualInputManager:SendKeyEvent(false, key, false, game)
	end)
end

local function holdKey(key, down)
	key = toKeyCode(key)
	pcall(function()
		VirtualInputManager:SendKeyEvent(down and true or false, key, false, game)
	end)
end

local _levelCache, _levelAt = 0, 0
local function getLevel()
	if os.clock() - _levelAt < 5 then
		return _levelCache
	end
	local n = nil
	for _, arg in ipairs({ { "GetLevel" }, { "GetStat", "Level" }, { "GetLevel", true } }) do
		local ok, res = invoke(unpack(arg))
		if ok and res ~= nil then
			local parsed = tonumber(res) or tonumber(tostring(res):match("%d+"))
			if parsed then
				n = parsed
				break
			end
		end
	end
	_levelCache = n or _levelCache
	_levelAt = os.clock()
	return _levelCache
end

local function getEnemiesFolder()
	return workspace:FindFirstChild("Enemies")
end

--- All living enemies in workspace.Enemies.
local function getEnemies()
	local list = {}
	local folder = getEnemiesFolder()
	if not folder then
		return list
	end
	for _, v in ipairs(folder:GetChildren()) do
		if v:IsA("Model") then
			local hum = v:FindFirstChildOfClass("Humanoid")
			local root = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
			if hum and hum.Health > 0 and root then
				list[#list + 1] = { model = v, hum = hum, root = root, pos = root.Position, name = v.Name }
			end
		end
	end
	return list
end

--- Nearest living enemy.  `filter` = lowercase name substring (nil = any).
local function getNearestEnemy(filter, maxDist)
	local hrp = getHRP()
	if not hrp then
		return nil
	end
	local best, bestD = nil, maxDist or math.huge
	for _, e in ipairs(getEnemies()) do
		local matches = true
		if filter and filter ~= "" then
			matches = string.find(string.lower(e.name), filter, 1, true) ~= nil
		end
		if matches then
			local d = (hrp.Position - e.pos).Magnitude
			if d < bestD then
				best, bestD = e, d
			end
		end
	end
	return best, bestD
end

--- Pull an enemy's root towards the player.
local function bringMob(enemy)
	if not enemy or not enemy.root then
		return
	end
	local hrp = getHRP()
	if not hrp then
		return
	end
	if enemy.root.Anchored then
		return
	end
	pcall(function()
		enemy.root.CFrame = hrp.CFrame * CFrame.new(0, 0, 3)
		enemy.root.Velocity = Vector3.zero
	end)
end

--- One attack tick (respects the configured method).
local function attackOnce()
	local method = Config.AttackMethod
	if method ~= "Remote" then
		local tool = getTool()
		if tool then
			pcall(function()
				tool:Activate()
			end)
		end
	end
	if method ~= "Tool" then
		fireE("Attack")
	end
end

local function equipBestWeapon()
	if not Config.AutoEquip then
		return
	end
	local c = getChar()
	if not c then
		return
	end
	if getTool() then
		return
	end
	local backpack = LocalPlayer.Backpack
	if not backpack then
		return
	end
	local priority = { "Sword", "Blade", "Cutlass", "Saber", "Katana", "Fruit" }
	for _, p in ipairs(priority) do
		for _, v in ipairs(backpack:GetChildren()) do
			if v:IsA("Tool") and string.find(string.lower(v.Name), string.lower(p)) then
				local hum = getHum()
				if hum then
					hum:EquipTool(v)
				end
				return
			end
		end
	end
end

--==============================================================================
-- NOTIFICATION HELPERS  (visual toasts are attached by the UI file)
--==============================================================================
local toastHook = nil

local function notify(title, text, duration)
	if Config.Notifications then
		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = tostring(title),
				Text = tostring(text),
				Duration = duration or 3,
			})
		end)
	end
	if toastHook then
		pcall(toastHook, title, text)
	end
end

--==============================================================================
-- CONFIG PERSISTENCE
--==============================================================================
local function saveConfig()
	if typeof(writefile) ~= "function" then
		return false
	end
	local ok = pcall(function()
		local copy = {}
		for k, v in pairs(Config) do
			if typeof(v) ~= "CFrame" and typeof(v) ~= "Instance" then
				copy[k] = v
			end
		end
		writefile(CFG_FILE, HttpService:JSONEncode(copy))
	end)
	return ok
end

local function loadConfig()
	if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then
		return false
	end
	if not isfile(CFG_FILE) then
		return false
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(CFG_FILE))
	end)
	if ok and type(data) == "table" then
		for k, v in pairs(data) do
			if Config[k] ~= nil and type(v) == type(Config[k]) then
				Config[k] = v
			end
		end
		return true
	end
	return false
end
--==============================================================================
-- UI FRAMEWORK (custom, no external library)
--==============================================================================
local ACCENT = Color3.fromRGB(124, 92, 255)
local ACCENT_DARK = Color3.fromRGB(84, 60, 190)
local BG = Color3.fromRGB(17, 17, 24)
local PANEL = Color3.fromRGB(26, 26, 38)
local PANEL_LIGHT = Color3.fromRGB(34, 34, 48)
local TEXT = Color3.fromRGB(238, 238, 248)
local MUTED = Color3.fromRGB(150, 150, 170)
local GOOD = Color3.fromRGB(90, 210, 140)
local BAD = Color3.fromRGB(240, 100, 110)

local function create(class, parent, props)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	create("UICorner", parent, { CornerRadius = UDim.new(0, radius or 8) })
end

local function stroke(parent, color, thickness, transparency)
	create("UIStroke", parent, {
		Color = color or Color3.fromRGB(60, 60, 80),
		Thickness = thickness or 1,
		Transparency = transparency or 0,
	})
end

local function guiParents()
	local list = {}
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			list[#list + 1] = hui
		end
	end
	pcall(function()
		list[#list + 1] = CoreGui
	end)
	pcall(function()
		list[#list + 1] = LocalPlayer:WaitForChild("PlayerGui", 5)
	end)
	return list
end

-- Destroy the old UI wherever it lives.
for _, parent in ipairs(guiParents()) do
	pcall(function()
		local old = parent:FindFirstChild("BF_AutoHub")
		if old then
			old:Destroy()
		end
	end)
end

local guiProps = {
	Name = "BF_AutoHub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
}

local Gui
for _, parent in ipairs(guiParents()) do
	local ok, made = pcall(function()
		return create("ScreenGui", parent, guiProps)
	end)
	if ok and made then
		Gui = made
		break
	end
end
if not Gui then
	Gui = create("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"), guiProps)
end
pcall(function()
	if syn and syn.protect_gui then
		syn.protect_gui(Gui)
	end
end)

local Main = create("Frame", Gui, {
	Name = "Main",
	Size = UDim2.fromOffset(640, 430),
	Position = UDim2.new(0.5, -320, 0.5, -215),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
	ClipsDescendants = true,
})
corner(Main, 12)
stroke(Main, Color3.fromRGB(65, 55, 110), 1, 0.2)

local scale = create("UIScale", Main, { Scale = 1 })
local function fitScreen()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local s = math.min(1, (vp.X - 30) / 640, (vp.Y - 30) / 430)
	scale.Scale = math.clamp(s, 0.62, 1)
end
fitScreen()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScreen)
end

-- Header ---------------------------------------------------------------------
local Header = create("Frame", Main, {
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = Color3.fromRGB(22, 22, 33),
	BorderSizePixel = 0,
})
create("Frame", Header, {
	Size = UDim2.new(1, 0, 0, 2),
	Position = UDim2.new(0, 0, 1, -2),
	BackgroundColor3 = ACCENT,
	BorderSizePixel = 0,
})

local Title = create("TextLabel", Header, {
	Text = "⚔️  BLOX FRUITS AUTO SUITE",
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextColor3 = TEXT,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 14, 0, 0),
	Size = UDim2.new(1, -110, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
})

local function headerButton(text, xOffset, color, callback)
	local b = create("TextButton", Header, {
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = color,
		BackgroundColor3 = PANEL_LIGHT,
		BorderSizePixel = 0,
		Position = UDim2.new(1, xOffset, 0.5, -11),
		Size = UDim2.fromOffset(24, 22),
		AutoButtonColor = false,
	})
	corner(b, 6)
	b.MouseButton1Click:Connect(callback)
	return b
end

local minimizeButton = headerButton("—", -60, MUTED, function() end)
local closeButton = headerButton("✕", -32, BAD, function() end)

-- Toast container ------------------------------------------------------------
local ToastHolder = create("Frame", Gui, {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -14, 1, -14),
	Size = UDim2.fromOffset(300, 10),
	BackgroundTransparency = 1,
})
create("UIListLayout", ToastHolder, {
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	Padding = UDim.new(0, 6),
})

local function toast(title, text)
	local t = create("Frame", ToastHolder, {
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = PANEL,
		BorderSizePixel = 0,
		BackgroundTransparency = 0.05,
	})
	corner(t, 8)
	stroke(t, ACCENT, 1, 0.35)
	create("Frame", t, {
		Size = UDim2.new(0, 3, 1, -12),
		Position = UDim2.new(0, 8, 0, 6),
		BackgroundColor3 = ACCENT,
		BorderSizePixel = 0,
	})
	create("TextLabel", t, {
		Text = tostring(title),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = TEXT,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, 6),
		Size = UDim2.new(1, -26, 0, 16),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	create("TextLabel", t, {
		Text = tostring(text),
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = MUTED,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, 24),
		Size = UDim2.new(1, -26, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	})
	task.delay(3.5, function()
		if t.Parent then
			TweenService:Create(t, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
			task.wait(0.3)
			t:Destroy()
		end
	end)
end
toastHook = toast

-- Layout --------------------------------------------------------------------
local Sidebar = create("Frame", Main, {
	Size = UDim2.new(0, 150, 1, -52),
	Position = UDim2.new(0, 10, 0, 48),
	BackgroundTransparency = 1,
})
local TabList = create("Frame", Sidebar, {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
})
create("UIListLayout", TabList, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) })

local Content = create("ScrollingFrame", Main, {
	Size = UDim2.new(1, -176, 1, -60),
	Position = UDim2.new(0, 168, 0, 48),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = ACCENT,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
})
create("UIListLayout", Content, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
create("UIPadding", Content, {
	PaddingRight = UDim.new(0, 8),
	PaddingBottom = UDim.new(0, 10),
})

local tabs = {}
local activeTabButton = nil
local activePage = nil
local firstTabButton, firstTabPage = nil, nil
local openPopups = {}

local function closeAllPopups()
	for fn in pairs(openPopups) do
		pcall(fn)
	end
	openPopups = {}
end

local function selectTab(button, page)
	closeAllPopups()
	if activeTabButton == button then
		return
	end
	if activeTabButton then
		activeTabButton.TextColor3 = MUTED
		activeTabButton.BackgroundColor3 = PANEL
	end
	if activePage then
		activePage.Visible = false
	end
	activeTabButton, activePage = button, page
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.BackgroundColor3 = ACCENT_DARK
	page.Visible = true
	Content.CanvasPosition = Vector2.zero
end

local function makeTab(name)
	local button = create("TextButton", TabList, {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = PANEL,
		BorderSizePixel = 0,
		Text = "  " .. name,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = MUTED,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
	})
	corner(button, 8)
	local page = create("Frame", Content, {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
	})
	create("UIListLayout", page, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })

	button.MouseButton1Click:Connect(function()
		selectTab(button, page)
	end)

	if not firstTabButton then
		firstTabButton, firstTabPage = button, page
	end

	tabs[name] = page
	return page
end

function showFirstTab()
	if firstTabButton then
		selectTab(firstTabButton, firstTabPage)
	end
end

-- Widgets -------------------------------------------------------------------
local refreshers = {}

local function section(parent, text)
	local frame = create("Frame", parent, {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
	})
	local label = create("TextLabel", frame, {
		Text = string.upper(text),
		Font = Enum.Font.GothamBlack,
		TextSize = 10,
		TextColor3 = ACCENT,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local line = create("Frame", frame, {
		Size = UDim2.new(1, -label.TextBounds.X - 10, 0, 1),
		Position = UDim2.new(0, label.TextBounds.X + 8, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(48, 48, 66),
		BorderSizePixel = 0,
	})
	return frame
end

local function paragraph(parent, text)
	local label = create("TextLabel", parent, {
		Text = text,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = MUTED,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	return label
end

local function toggle(parent, label, key, callback)
	local row = create("Frame", parent, {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = PANEL,
		BorderSizePixel = 0,
	})
	corner(row, 7)
	create("TextLabel", row, {
		Text = label,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = TEXT,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -60, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local switch = create("Frame", row, {
		Size = UDim2.fromOffset(34, 18),
		Position = UDim2.new(1, -44, 0.5, -9),
		BackgroundColor3 = Color3.fromRGB(50, 50, 68),
		BorderSizePixel = 0,
	})
	corner(switch, 9)
	local knob = create("Frame", switch, {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(0, 2, 0.5, -7),
		BackgroundColor3 = Color3.fromRGB(210, 210, 225),
		BorderSizePixel = 0,
	})
	corner(knob, 7)

	local function render(value)
		TweenService:Create(switch, TweenInfo.new(0.15), {
			BackgroundColor3 = value and ACCENT or Color3.fromRGB(50, 50, 68),
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), {
			Position = value and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
		}):Play()
	end
	render(Config[key] and true or false)

	local button = create("TextButton", row, {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
	})
	button.MouseButton1Click:Connect(function()
		Config[key] = not Config[key]
		render(Config[key])
		if callback then
			pcall(callback, Config[key])
		end
		if key ~= "Notifications" then
			saveConfig()
		end
	end)

	refreshers[#refreshers + 1] = function()
		render(Config[key] and true or false)
	end
	return row
end

local function slider(parent, label, key, min, max, step, suffix)
	local row = create("Frame", parent, {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = PANEL,
		BorderSizePixel = 0,
	})
	corner(row, 7)
	create("TextLabel", row, {
		Text = label,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = TEXT,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 0, 5),
		Size = UDim2.new(1, -90, 0, 16),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local valueLabel = create("TextLabel", row, {
		Text = "",
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = ACCENT,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -80, 0, 6),
		Size = UDim2.fromOffset(70, 16),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local bar = create("Frame", row, {
		Size = UDim2.new(1, -20, 0, 5),
		Position = UDim2.new(0, 10, 0, 29),
		BackgroundColor3 = Color3.fromRGB(48, 48, 66),
		BorderSizePixel = 0,
	})
	corner(bar, 3)
	local fill = create("Frame", bar, {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = ACCENT,
		BorderSizePixel = 0,
	})
	corner(fill, 3)
	local knob = create("Frame", bar, {
		Size = UDim2.fromOffset(12, 12),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
	})
	corner(knob, 6)

	local function render(value)
		value = math.clamp(tonumber(value) or min, min, max)
		local alpha = (max == min) and 0 or (value - min) / (max - min)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		local shown = value
		if step >= 1 then
			shown = math.floor(value + 0.5)
		else
			shown = string.format("%.2f", value)
		end
		valueLabel.Text = tostring(shown) .. (suffix or "")
	end

	local dragging = false
	local function setFromX(x)
		local rel = (x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
		rel = math.clamp(rel, 0, 1)
		local raw = min + (max - min) * rel
		local snapped = math.floor((raw / step) + 0.5) * step
		snapped = math.clamp(snapped, min, max)
		Config[key] = snapped
		render(snapped)
	end

	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX(input.Position.X)
		end
	end)
	knob.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			dragging = false
			saveConfig()
		end
	end)

	render(Config[key])
	refreshers[#refreshers + 1] = function()
		render(Config[key])
	end
	return row
end

local function dropdown(parent, label, key, options, callback)
	local row = create("Frame", parent, {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = PANEL,
		BorderSizePixel = 0,
	})
	corner(row, 7)
	create("TextLabel", row, {
		Text = label,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = TEXT,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(0.45, -10, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local valueText = create("TextLabel", row, {
		Text = tostring(Config[key] or ""),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = ACCENT,
		BackgroundTransparency = 1,
		Position = UDim2.new(0.45, 0, 0, 0),
		Size = UDim2.new(0.55, -30, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	create("TextLabel", row, {
		Text = "▾",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = MUTED,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -22, 0, 0),
		Size = UDim2.fromOffset(20, 32),
	})

	local function apply(value)
		Config[key] = value
		valueText.Text = tostring(value)
		if callback then
			pcall(callback, value)
		end
	end

	local button = create("TextButton", row, {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
	})
	button.MouseButton1Click:Connect(function()
		if button:GetAttribute("Open") then
			return
		end
		button:SetAttribute("Open", true)

		local abs = row.AbsolutePosition - Main.AbsolutePosition
		local popX = math.clamp(abs.X + row.AbsoluteSize.X - 230, 8, math.max(8, Main.AbsoluteSize.X - 238))
		local popY = math.clamp(abs.Y + 36, 44, math.max(44, Main.AbsoluteSize.Y - 208))
		local pop = create("Frame", Main, {
			Size = UDim2.fromOffset(230, 200),
			Position = UDim2.fromOffset(popX, popY),
			BackgroundColor3 = PANEL_LIGHT,
			BorderSizePixel = 0,
			ZIndex = 20,
		})
		corner(pop, 8)
		stroke(pop, ACCENT, 1, 0.3)

		local search = create("TextBox", pop, {
			Size = UDim2.new(1, -44, 0, 26),
			Position = UDim2.fromOffset(6, 6),
			BackgroundColor3 = PANEL,
			BorderSizePixel = 0,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			PlaceholderText = "Search...",
			PlaceholderColor3 = MUTED,
			Text = "",
			ClearTextOnFocus = false,
			ZIndex = 21,
		})
		corner(search, 6)
		create("UIPadding", search, { PaddingLeft = UDim.new(0, 8) })

		local list = create("ScrollingFrame", pop, {
			Size = UDim2.new(1, -12, 1, -40),
			Position = UDim2.fromOffset(6, 34),
			BackgroundTransparency = 1,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = ACCENT,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 21,
		})
		create("UIListLayout", list, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })

		local function closePop()
			if button:GetAttribute("Open") == nil then
				return
			end
			button:SetAttribute("Open", false)
			openPopups[closePop] = nil
			pop:Destroy()
		end
		openPopups[closePop] = true

		local close = create("TextButton", pop, {
			Text = "✕",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = MUTED,
			BackgroundColor3 = PANEL,
			BorderSizePixel = 0,
			Position = UDim2.new(1, -30, 0, 6),
			Size = UDim2.fromOffset(24, 26),
			ZIndex = 22,
		})
		corner(close, 6)
		close.MouseButton1Click:Connect(closePop)

		local function build(filter)
			for _, child in ipairs(list:GetChildren()) do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end
			for _, option in ipairs(options) do
				if filter == "" or string.find(string.lower(tostring(option)), string.lower(filter), 1, true) then
					local opt = create("TextButton", list, {
						Size = UDim2.new(1, 0, 0, 24),
						BackgroundColor3 = (tostring(option) == tostring(Config[key])) and ACCENT_DARK or PANEL,
						BorderSizePixel = 0,
						Text = tostring(option),
						Font = Enum.Font.Gotham,
						TextSize = 11,
						TextColor3 = TEXT,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 22,
					})
					corner(opt, 5)
					create("UIPadding", opt, { PaddingLeft = UDim.new(0, 8) })
					opt.MouseButton1Click:Connect(function()
						apply(option)
						saveConfig()
						closePop()
					end)
				end
			end
		end
		build("")
		search:GetPropertyChangedSignal("Text"):Connect(function()
			build(search.Text)
		end)
	end)

	refreshers[#refreshers + 1] = function()
		valueText.Text = tostring(Config[key] or "")
	end
	return row
end

local function button(parent, label, color, callback)
	local b = create("TextButton", parent, {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = color or PANEL_LIGHT,
		BorderSizePixel = 0,
		Text = label,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = TEXT,
		AutoButtonColor = false,
	})
	corner(b, 7)
	b.MouseButton1Click:Connect(function()
		local ok, err = pcall(callback)
		if not ok then
			notify("Error", tostring(err))
		end
	end)
	return b
end

local function labelRow(parent, text, color)
	local l = create("TextLabel", parent, {
		Text = text,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = color or MUTED,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	})
	return l
end

--==============================================================================
-- TABS
--==============================================================================
local FarmPage = makeTab("Farm")
local CombatPage = makeTab("Combat")
local RaidPage = makeTab("Raid")
local MasteryPage = makeTab("Mastery")
local SeaPage = makeTab("Sea Events")
local V4Page = makeTab("Race V4")
local SettingsPage = makeTab("Settings")
local InfoPage = makeTab("Info")

--==============================================================================
-- MINIMIZE / DRAG / KEYBINDS / CLEANUP
--==============================================================================
local minimized = false
local restoreHeight = UDim2.fromOffset(640, 430)

minimizeButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		restoreHeight = Main.Size
		Sidebar.Visible = false
		Content.Visible = false
		Main.Size = UDim2.fromOffset(640, 40)
		minimizeButton.Text = "▢"
	else
		Sidebar.Visible = true
		Content.Visible = true
		Main.Size = restoreHeight
		minimizeButton.Text = "—"
	end
end)

local dragging = false
local dragStart, startPos, lastInputChanged
Header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Main.Position
		local conn = UserInputService.InputChanged:Connect(function(move)
			if dragging and (move.UserInputType == Enum.UserInputType.MouseMovement or move.UserInputType == Enum.UserInputType.Touch) then
				local delta = move.Position - dragStart
				Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
		lastInputChanged = conn
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
		if lastInputChanged then
			lastInputChanged:Disconnect()
			lastInputChanged = nil
		end
	end
end)

local function cleanup()
	env().BF_AutoHubToken = nil
	if Gui then
		Gui:Destroy()
	end
	if env().BF_AutoHubCleanup == cleanup then
		env().BF_AutoHubCleanup = nil
	end
end
env().BF_AutoHubCleanup = cleanup

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.RightShift then
		Gui.Enabled = not Gui.Enabled
	elseif input.KeyCode == Enum.KeyCode.End then
		cleanup()
	end
end)

closeButton.MouseButton1Click:Connect(function()
	cleanup()
end)

Config.Notifications = Config.Notifications ~= false
--==============================================================================
-- GAME DATA
--==============================================================================
local FRUITS = {
	"Rocket", "Spin", "Blade", "Spring", "Bomb", "Smoke", "Spike", "Flame",
	"Falcon", "Ice", "Sand", "Diamond", "Light", "Rubber", "Barrier", "Magma",
	"Door", "Buddha", "Love", "Spider", "Sound", "Phoenix", "Portal", "Rumble",
	"Pain", "Blizzard", "Gravity", "Mammoth", "T-Rex", "Kitsune", "Dough",
	"Shadow", "Venom", "Control", "Spirit", "Dragon", "Leopard", "Yeti", "Gas",
}

local FRUIT_SET = {}
for _, f in ipairs(FRUITS) do
	FRUIT_SET[string.lower(f)] = true
end

local RAID_CHIPS = {
	"Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma",
	"Buddha", "Love", "Phoenix", "Dough", "Shadow", "Blizzard", "Gravity",
	"Portal", "Kitsune", "Sound",
}

-- Quest database: mob name = quest name, level = minimum level to accept.
local QUEST_DB = {
	-- First Sea
	{ Mob = "Bandit", Level = 5, Sea = 1 },
	{ Mob = "Monkey", Level = 10, Sea = 1 },
	{ Mob = "Gorilla", Level = 20, Sea = 1 },
	{ Mob = "Pirate", Level = 30, Sea = 1 },
	{ Mob = "Brute", Level = 45, Sea = 1 },
	{ Mob = "Desert Bandit", Level = 60, Sea = 1 },
	{ Mob = "Jungle Pirate", Level = 90, Sea = 1 },
	{ Mob = "Pirate Brute", Level = 120, Sea = 1 },
	{ Mob = "Fishman", Level = 150, Sea = 1 },
	{ Mob = "Fishman Captain", Level = 200, Sea = 1 },
	{ Mob = "Sky Bandit", Level = 250, Sea = 1 },
	{ Mob = "Dark Master", Level = 300, Sea = 1 },
	{ Mob = "Fajita", Level = 350, Sea = 1 },
	{ Mob = "God's Guard", Level = 400, Sea = 1 },
	{ Mob = "Shanda", Level = 450, Sea = 1 },
	{ Mob = "Royal Guard", Level = 500, Sea = 1 },
	{ Mob = "Swan Pirate", Level = 550, Sea = 1 },
	{ Mob = "Galley Pirate", Level = 625, Sea = 1 },
	{ Mob = "Galley Captain", Level = 700, Sea = 1 },
	-- Second Sea
	{ Mob = "Raider", Level = 725, Sea = 2 },
	{ Mob = "Mercenary", Level = 800, Sea = 2 },
	{ Mob = "Sea Soldier", Level = 900, Sea = 2 },
	{ Mob = "Zombie", Level = 1000, Sea = 2 },
	{ Mob = "Reborn Skeleton", Level = 1100, Sea = 2 },
	{ Mob = "Living Zombie", Level = 1200, Sea = 2 },
	{ Mob = "Demonic Soul", Level = 1300, Sea = 2 },
	{ Mob = "Posessed Ex", Level = 1400, Sea = 2 },
	{ Mob = "Diamond Pirate", Level = 1500, Sea = 2 },
	-- Third Sea
	{ Mob = "Pirate Millionaire", Level = 1600, Sea = 3 },
	{ Mob = "Pistol Billionaire", Level = 1700, Sea = 3 },
	{ Mob = "Sea Soldier", Level = 1800, Sea = 3 },
	{ Mob = "Reborn Skeleton", Level = 1900, Sea = 3 },
	{ Mob = "Living Zombie", Level = 2000, Sea = 3 },
	{ Mob = "Demonic Soul", Level = 2100, Sea = 3 },
	{ Mob = "Posessed Ex", Level = 2200, Sea = 3 },
	{ Mob = "Hydra", Level = 2300, Sea = 3 },
	{ Mob = "Fossil", Level = 2400, Sea = 3 },
	{ Mob = "Terrorshark", Level = 2500, Sea = 3 },
}

local SEA_MOB_NAMES = {
	"Terrorshark", "Sea Beast", "Leviathan", "Hydra", "Fossil", "Ghost",
	"Shark", "Pirate Ship", "Kraken",
}

--==============================================================================
-- MODULE STATE
--==============================================================================
local State = {
	RaidStartedAt = 0,
	LastRaidAttempt = 0,
	LastChipBuy = 0,
	LastQuest = nil,
	LastQuestAt = 0,
	LastNotify = {},
	BadQuests = {},
	MasteryNotified = false,
	HookBusy = false,
	Dead = false,
	LastLootAt = 0,
}

local function onceNotify(id, title, text, cooldown)
	local now = os.clock()
	if (State.LastNotify[id] or 0) + (cooldown or 8) > now then
		return
	end
	State.LastNotify[id] = now
	notify(title, text)
end

local function humanoidAlive()
	local hum = getHum()
	return hum ~= nil and hum.Health > 0
end

local function currentSea()
	return SEA or 0
end

--==============================================================================
-- SURVIVAL (retreat / respawn / return)
--==============================================================================
local Survival = { retreating = false, anchor = nil, dead = false }

function Survival.busy()
	return Survival.retreating or Survival.dead
end

function Survival.setAnchor(pos)
	if pos and not Survival.busy() then
		Survival.anchor = pos
	end
end

function Survival.onDeath()
	if Survival.dead then
		return
	end
	Survival.dead = true
	Survival.retreating = false
	if Config.HopOnDeath or not Config.AutoRespawn then
		return
	end
	notify("Death", "Respawning and returning...")
	task.delay(2, function()
		if not Survival.dead then
			return
		end
		invoke("Respawn")
		task.delay(6, function()
			if Survival.dead then
				invoke("Respawn")
			end
		end)
	end)
end

function Survival.onSpawn(char)
	task.spawn(function()
		local hrp = char and char:WaitForChild("HumanoidRootPart", 12)
		task.wait(1.2)
		Survival.dead = false
		if Config.ReturnAfterDeath and Survival.anchor and hrp then
			teleportTo(Survival.anchor, true, 5)
		end
	end)
end

local lastPhoenix = 0
local buddhaAt = 0
local lastBuddhaZ = 0

function Survival.tick()
	local hum = getHum()
	local hrp = getHRP()
	if not hum or hum.Health <= 0 or not hrp then
		return
	end

	-- Client-side health lock. Damage is server-side but the client owns its
	-- Humanoid, so resetting health every tick makes most hits bounce back.
	if Config.GodMode then
		if hum.Health < hum.MaxHealth then
			pcall(function()
				hum.Health = hum.MaxHealth
			end)
		end
	end

	-- Phoenix heal (X) whenever it is equipped.
	if Config.AutoPhoenix and os.clock() - lastPhoenix > 2.5 and hum.Health / math.max(hum.MaxHealth, 1) < 0.85 then
		local tool = getTool()
		if tool and string.find(string.lower(tool.Name), "phoenix", 1, true) then
			lastPhoenix = os.clock()
			pressKey("X")
		end
	end

	-- Buddha: equip and transform once when enabled.
	if Config.AutoBuddha and os.clock() - buddhaAt > 3 then
		buddhaAt = os.clock()
		local tool = getTool()
		if not (tool and string.find(string.lower(tool.Name), "buddha", 1, true)) then
			if equipTool("Buddha") then
				lastBuddhaZ = os.clock()
			end
		elseif os.clock() - lastBuddhaZ > 25 then
			lastBuddhaZ = os.clock()
			pressKey("Z")
		end
	end
	local maxHealth = hum.MaxHealth > 0 and hum.MaxHealth or 100
	local percent = (hum.Health / maxHealth) * 100

	if Config.AutoRetreat and not Survival.retreating and percent < Config.RetreatAt then
		Survival.retreating = true
		if not Survival.anchor then
			Survival.anchor = hrp.Position
		end
		notify("Retreat", "Low health (" .. math.floor(percent) .. "%) - backing off.")
	end

	if Survival.retreating then
		local base = Survival.anchor or hrp.Position
		hrp.CFrame = CFrame.new(base + Vector3.new(0, 90, 0))
		if percent >= Config.HealTo then
			Survival.retreating = false
			teleportTo(base, true, 4)
			notify("Retreat", "Health recovered, back to farming.")
		end
	end
end

--==============================================================================
-- WORLD CACHE (chests / fruits) — one scan per 2 seconds
--==============================================================================
local WorldCache = { Chests = {}, Fruits = {}, At = 0 }

local function refreshWorldCache()
	if os.clock() - WorldCache.At < 2 then
		return
	end
	WorldCache.At = os.clock()
	local chests, fruits = {}, {}
	local char = getChar()
	local function classify(v)
		if not v:IsA("BasePart") then
			return
		end
		if v.Name == "Chest" then
			chests[#chests + 1] = v
		elseif v.Name ~= "Handle" and FRUIT_SET[string.lower(v.Name)] and char and not v:IsDescendantOf(char) then
			fruits[#fruits + 1] = v
		elseif v.Name == "Handle" and v.Parent and v.Parent:IsA("Model") and FRUIT_SET[string.lower(v.Parent.Name)] then
			fruits[#fruits + 1] = v
		end
	end
	local folder = workspace:FindFirstChild("Fruits")
	if folder then
		for _, v in ipairs(folder:GetDescendants()) do
			classify(v)
		end
	else
		for _, v in ipairs(workspace:GetDescendants()) do
			classify(v)
		end
	end
	WorldCache.Chests = chests
	WorldCache.Fruits = fruits
end

local function usePrompt(prompt)
	if not prompt then
		return
	end
	if typeof(fireproximityprompt) == "function" then
		pcall(fireproximityprompt, prompt)
		return
	end
	pcall(function()
		prompt:InputHoldBegin()
		task.wait(0.15)
		prompt:InputHoldEnd()
	end)
end

local function nearestFrom(list, maxDist)
	local hrp = getHRP()
	if not hrp then
		return nil
	end
	local best, bestD = nil, maxDist
	for _, part in ipairs(list) do
		if part and part.Parent then
			local d = (hrp.Position - part.Position).Magnitude
			if d < bestD then
				best, bestD = part, d
			end
		end
	end
	return best
end

local function touchPart(part)
	local hrp = getHRP()
	if not hrp or not part then
		return
	end
	if typeof(firetouchinterest) == "function" then
		pcall(firetouchinterest, hrp, part, 0)
		task.wait(0.05)
		pcall(firetouchinterest, hrp, part, 1)
	else
		pcall(function()
			hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
		end)
	end
end

-- Chests are workspace children whose name contains "Chest"; they are collected by touch.
local chestCache = { list = {}, at = 0 }

local function nearestChest(maxDist)
	if os.clock() - chestCache.at > 1 then
		chestCache.at = os.clock()
		local list = {}
		for _, v in ipairs(workspace:GetChildren()) do
			if string.find(string.lower(v.Name), "chest", 1, true) then
				local part = v:IsA("BasePart") and v or (v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart"))
				if part then
					list[#list + 1] = part
				end
			end
		end
		chestCache.list = list
	end
	local hrp = getHRP()
	if not hrp then
		return nil
	end
	local best, bestD = nil, maxDist or 1500
	for _, part in ipairs(chestCache.list) do
		if part and part.Parent then
			local d = (hrp.Position - part.Position).Magnitude
			if d < bestD then
				best, bestD = part, d
			end
		end
	end
	return best
end

local function hopServer()
	local ok, body = pcall(function()
		return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
	end)
	if not ok then
		return false
	end
	local okDecode, data = pcall(function()
		return game:GetService("HttpService"):JSONDecode(body)
	end)
	if not okDecode or type(data) ~= "table" or type(data.data) ~= "table" then
		return false
	end
	local candidates = {}
	for _, server in ipairs(data.data) do
		if tonumber(server.playing) and tonumber(server.maxPlayers) and tonumber(server.playing) < tonumber(server.maxPlayers) - 2 then
			candidates[#candidates + 1] = server.id
		end
	end
	if #candidates == 0 then
		return false
	end
	local id = candidates[math.random(1, #candidates)]
	pcall(function()
		game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer)
	end)
	return true
end

local Loot = {}

function Loot.tick()
	if not (Config.AutoChest or Config.AutoFruit) then
		return
	end
	if Config.BotMode and Config.AutoHop and os.clock() - (State.LastLootAt or 0) > 60 then
		State.LastLootAt = os.clock()
		notify("Bot", "No loot for 60s - hopping server.")
		hopServer()
		return
	end
	if not humanoidAlive() or Survival.busy() then
		return
	end

	if Config.AutoChest then
		local chest = nearestChest(Config.BotMode and 5000 or 1500)
		if chest then
			teleportTo(chest.Position, true, 3)
			task.wait(0.12)
			local prompt = chest:FindFirstChildOfClass("ProximityPrompt")
				or (chest.Parent and chest.Parent:FindFirstChildOfClass("ProximityPrompt"))
			if prompt then
				usePrompt(prompt)
			end
			touchPart(chest)
			State.LastLootAt = os.clock()
			task.wait(0.1)
		end
	end

	if Config.AutoFruit then
		refreshWorldCache()
		local fruit = nearestFrom(WorldCache.Fruits, Config.BotMode and 6000 or 2000)
		if fruit then
			teleportTo(fruit.Position, true, 3)
			task.wait(0.25)
			touchPart(fruit)
			State.LastLootAt = os.clock()
			task.wait(0.15)
		end
	end
end

--==============================================================================
-- QUEST HELPERS
--==============================================================================
local _questCache, _questCacheAt = "", 0

local function questStatus(force)
	if not force and os.clock() - _questCacheAt < 1 then
		return _questCache
	end
	_questCacheAt = os.clock()
	local ok, res = invoke("CheckQuest")
	_questCache = (ok and type(res) == "string") and res or ""
	return _questCache
end

local function pickBestQuest()
	local level = getLevel()
	local sea = currentSea()
	local best = nil
	local fallback = nil
	for _, q in ipairs(QUEST_DB) do
		if q.Sea == sea and not State.BadQuests[q.Mob] then
			if not fallback then
				fallback = q
			end
			if level >= q.Level and (not best or q.Level > best.Level) then
				best = q
			end
		end
	end
	return best or fallback
end

local function claimQuest()
	if not Config.AutoQuest then
		return
	end
	local best = pickBestQuest()
	if not best then
		return
	end
	local now = os.clock()
	if State.LastQuest == best.Mob and now - State.LastQuestAt < 6 then
		return
	end
	State.LastQuest = best.Mob
	State.LastQuestAt = now
	invoke("StartQuest", best.Mob, best.Level)
	-- Validate: if the quest still is not active, blacklist it for the session.
	task.delay(2.5, function()
		local status = questStatus(true)
		if status ~= "InProgress" and status ~= "Ready" then
			State.BadQuests[best.Mob] = true
			if State.LastQuest == best.Mob then
				State.LastQuest = nil
			end
		end
	end)
end

local function handleQuestTurnIn()
	if not Config.AutoReward then
		return
	end
	if questStatus() == "Ready" then
		invoke("Reward")
		invoke("FinishQuest")
		State.LastQuest = nil
	end
end

--==============================================================================
-- FARM
--==============================================================================
local inRaid
local function farmTarget()
	local filter
	if Config.FarmMode == "Selected Mob" and Config.SelectedMob ~= "" then
		filter = Config.SelectedMob
	elseif Config.FarmMode == "Auto Quest" then
		local best = State.LastQuest
		if not best then
			local nextQuest = pickBestQuest()
			best = nextQuest and nextQuest.Mob or nil
		end
		filter = best
	end
	local maxDist = 100000
	if Config.FarmMode == "Everything Nearby" then
		maxDist = Config.FarmRange or 300
	end
	local enemy = getNearestEnemy(filter, maxDist)
	if not enemy then
		return nil
	end
	local hrp = getHRP()
	return enemy, hrp and (hrp.Position - enemy.root.Position).Magnitude or math.huge
end

local function traverseToEnemy(enemy)
	local hrp = getHRP()
	if not hrp or not enemy or not enemy.root then
		return
	end
	local distance = (hrp.Position - enemy.root.Position).Magnitude
	if distance > 90 then
		teleportTo(enemy.root.Position, false, 6)
		task.wait(0.28)
	elseif Config.BringMob then
		bringMob(enemy)
	end
	-- face the mob
	pcall(function()
		local look = enemy.root.Position
		hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(look.X, hrp.Position.Y, look.Z))
	end)
end

local Farm = {}

function Farm.tick()
	if not Config.AutoFarm then
		return
	end
	if not humanoidAlive() or Survival.busy() then
		return
	end

	local raidNow = Config.AutoRaid and inRaid()
	if Config.AutoRaid and not raidNow then
		local starting = os.clock() - State.LastRaidAttempt < 6
			or (State.RaidStartedAt > 0 and os.clock() - State.RaidStartedAt < 20)
		if starting then
			return -- let the raid module teleport to the NPC / enter the raid first
		end
	end

	if Config.AutoQuest and not raidNow then
		local status = questStatus()
		if status == "Ready" then
			handleQuestTurnIn()
		elseif status ~= "InProgress" then
			claimQuest()
		end
	end

	local enemy, distance
	if raidNow then
		enemy = getNearestEnemy(nil, 5000)
		if enemy then
			local hrp = getHRP()
			distance = hrp and (hrp.Position - enemy.root.Position).Magnitude or 0
		end
	else
		enemy, distance = farmTarget()
		if not enemy then
			-- fallback: quest mob might not exist in this server, kill anything nearby
			enemy = getNearestEnemy(nil, 5000)
			if enemy then
				local hrp = getHRP()
				distance = hrp and (hrp.Position - enemy.root.Position).Magnitude or 0
			end
		end
	end
	if enemy then
		Survival.setAnchor(enemy.root.Position)
		if distance > 90 then
			teleportTo(enemy.root.Position, false, 6)
			task.wait(0.28)
		else
			traverseToEnemy(enemy)
		end
	end
end

--==============================================================================
-- COMBAT LOOP (fast attack / skills / haki / V4)
--==============================================================================
local function anyCombatActive()
	return Config.FastAttack
		or Config.AutoFarm
		or Config.AutoRaid
		or Config.AutoMastery
		or Config.SeaEvent
		or Config.AutoTrial
end

local lastSkill = 0
local lastHaki = 0
local lastV4 = 0
local lastKen = 0

local function combatTick()
	if not humanoidAlive() then
		return
	end

	if anyCombatActive() then
		equipBestWeapon()
		if Config.AttackAnywhere then
			attackOnce()
		else
			local target = getNearestEnemy(nil, 80)
			if target then
				attackOnce()
			end
		end
	end

	if Config.AutoSkill and anyCombatActive() and os.clock() - lastSkill > 0.28 then
		lastSkill = os.clock()
		if getNearestEnemy(nil, 90) then
			if Config.SkillZ then
				pressKey("Z")
			end
			if Config.SkillX then
				pressKey("X")
			end
			if Config.SkillC then
				pressKey("C")
			end
			if Config.SkillV then
				pressKey("V")
			end
		end
	end

	if Config.AutoHaki and os.clock() - lastHaki > 5 then
		lastHaki = os.clock()
		pressKey("J")
	end

	if Config.AutoKen and os.clock() - lastKen > 6 then
		lastKen = os.clock()
		if getNearestEnemy(nil, 120) then
			pressKey("K")
		end
	end

	if Config.AutoV4Skill and os.clock() - lastV4 > 6 then
		lastV4 = os.clock()
		if getNearestEnemy(nil, 120) then
			pressKey("Y")
		end
	end
end

--==============================================================================
-- RAID
--==============================================================================
local RAID_POS = Vector3.new(5527, 180, 2005) -- "Raid" NPC (Third Sea); adjustable in the UI

local _raidCache, _raidAt = false, 0

function inRaid()
	if os.clock() - _raidAt < 1 then
		return _raidCache
	end
	_raidAt = os.clock()
	_raidCache = false
	local map = workspace:FindFirstChild("Map")
	if map and map:FindFirstChild("Raid") then
		_raidCache = true
	elseif workspace:FindFirstChild("Raid") then
		_raidCache = true
	else
		local ok, res = invoke("CheckRaid")
		if ok then
			if res == true then
				_raidCache = true
			elseif type(res) == "string" and string.find(string.lower(res), "raid", 1, true) then
				_raidCache = true
			end
		end
	end
	return _raidCache
end

local Raid = {}
local raidFails = 0

function Raid.tick()
	if not Config.AutoRaid then
		raidFails = 0
		return
	end
	if not humanoidAlive() or Survival.busy() then
		return
	end

	-- Keep the raid island clear; the combat loop handles the hitting.
	if inRaid() or (State.RaidStartedAt > 0 and os.clock() - State.RaidStartedAt < 20) then
		raidFails = 0
		if Config.AutoChest then
			-- raid reward chest
			local chest = workspace:FindFirstChild("RaidChest", true) or workspace:FindFirstChild("Chest", true)
			if chest then
				local part = chest:IsA("BasePart") and chest or chest:FindFirstChildWhichIsA("BasePart")
				local hrp = getHRP()
				if part and hrp and (hrp.Position - part.Position).Magnitude < 60 then
					usePrompt(chest:FindFirstChildOfClass("ProximityPrompt") or chest:FindFirstChildWhichIsA("ProximityPrompt", true))
				end
			end
		end
		return
	end

	if os.clock() - State.LastRaidAttempt < 7 then
		return
	end
	State.LastRaidAttempt = os.clock()

	-- Walk to the raid NPC if we are far away.
	local hrp = getHRP()
	if hrp and (hrp.Position - RAID_POS).Magnitude > 220 then
		teleportTo(RAID_POS, true, 6)
		task.wait(0.7)
	end

	if Config.AutoBuyChip and os.clock() - State.LastChipBuy > 20 then
		State.LastChipBuy = os.clock()
		invoke("Raids", "Buy", Config.RaidChip)
		task.wait(0.35)
	end
	local ok = invoke("Raids", "Start", Config.RaidChip)
	if not ok then
		ok = invoke("Raids", "Start")
	end
	if ok then
		State.RaidStartedAt = os.clock()
	end
	task.wait(1)

	if not inRaid() then
		raidFails = raidFails + 1
		if raidFails >= 3 then
			onceNotify("raidfail", "Auto Raid", "Could not start a raid. Check level / chip / position.", 20)
			raidFails = 0
		end
	end
end

--==============================================================================
-- FRUIT MASTERY
--==============================================================================
local lastEquip = 0
local nearestSeaBeast

local function equippedFruit()
	local tool = getTool()
	if tool and FRUIT_SET[string.lower(tool.Name)] then
		return tool.Name
	end
	return nil
end

local Mastery = {}

function Mastery.tick()
	if not Config.AutoMastery then
		return
	end
	if not humanoidAlive() or Survival.busy() then
		return
	end
	local want = Config.MasteryFruit
	if want == "" then
		return
	end
	if os.clock() - lastEquip > 1.5 then
		lastEquip = os.clock()
		if string.lower(equippedFruit() or "") ~= string.lower(want) then
			if not equipTool(want) then
				onceNotify("nofruit", "Fruit Mastery", "Fruit not found in Backpack: " .. want, 15)
			end
		end
	end
	if Config.MasteryWithFarm and not Config.AutoFarm then
		local enemy = Config.SeaEvent and nearestSeaBeast() or getNearestEnemy(nil, 100000)
		if enemy then
			Survival.setAnchor(enemy.root.Position)
			local hrp = getHRP()
			if hrp and (hrp.Position - enemy.root.Position).Magnitude > 60 then
				teleportTo(enemy.root.Position, true, 8)
			else
				bringMob(enemy)
			end
		end
	end
end

--==============================================================================
-- SEA EVENTS
--==============================================================================
function nearestSeaBeast()
	local hrp = getHRP()
	if not hrp then
		return nil
	end
	local best, bestD = nil, Config.SeaRange
	for _, e in ipairs(getEnemies()) do
		for _, key in ipairs(SEA_MOB_NAMES) do
			if string.find(string.lower(e.name), string.lower(key), 1, true) then
				local d = (hrp.Position - e.pos).Magnitude
				if d < bestD then
					best, bestD = e, d
				end
				break
			end
		end
	end
	return best
end

local lastBoat = 0
local Sea = {}

local function equipBoat()
	local hum = getHum()
	if not hum or not LocalPlayer.Backpack then
		return nil
	end
	for _, v in ipairs(LocalPlayer.Backpack:GetChildren()) do
		if v:IsA("Tool") and string.find(string.lower(v.Name), "boat", 1, true) then
			hum:EquipTool(v)
			return v
		end
	end
	return nil
end

function Sea.tick()
	if not Config.SeaEvent then
		return
	end
	if not humanoidAlive() or Survival.busy() then
		return
	end

	local hum = getHum()
	local beast = nearestSeaBeast()
	if beast then
		Survival.setAnchor(beast.root.Position)
		holdKey("W", false)
		if hum and hum.Sit then
			hum.Sit = false
			task.wait(0.15)
		end
		local hrp = getHRP()
		if hrp and (hrp.Position - beast.root.Position).Magnitude > 40 then
			teleportTo(beast.root.Position, true, 5)
		else
			bringMob(beast)
		end
		return
	end

	local hrp = getHRP()
	if not hrp then
		return
	end

	-- Cruise forward while sitting in a boat.
	if hum and hum.Sit then
		holdKey("W", true)
	end

	-- No sea event in range: deploy a boat near water level.
	if Config.AutoBoat and not (hum and hum.Sit) and hrp.Position.Y < 40 and os.clock() - lastBoat > 6 then
		lastBoat = os.clock()
		local tool = equipBoat()
		if tool then
			task.wait(0.25)
			pcall(function()
				tool:Activate()
			end)
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 1)
				task.wait(0.05)
				VirtualInputManager:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 1)
			end)
		end
	end
end

--==============================================================================
-- RACE V4
--==============================================================================
local V4 = {}
local lastV4Attempt = 0
local lastTrialPrompt = 0

local function inTemple()
	local hrp = getHRP()
	return hrp and (hrp.Position - Config.TempleCFrame.Position).Magnitude < 260
end

local function triggerTrialPrompt()
	if os.clock() - lastTrialPrompt < 3 then
		return
	end
	lastTrialPrompt = os.clock()
	local hrp = getHRP()
	if not hrp then
		return
	end
	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			local part = v.Parent
			if part and part:IsA("BasePart") and (part.Position - hrp.Position).Magnitude < 60 then
				usePrompt(v)
				return
			end
		end
	end
end

function V4.tick()
	if not (Config.AutoV4 or Config.AutoTrial) then
		return
	end
	if not humanoidAlive() or Survival.busy() then
		return
	end
	if not inTemple() then
		if os.clock() - lastV4Attempt > 6 then
			lastV4Attempt = os.clock()
			teleportTo(Config.TempleCFrame.Position, true, 5)
			task.wait(0.6)
		end
		return
	end

	if Config.AutoTrial then
		local trialEnemy = getNearestEnemy("trial", 100000)
		if not trialEnemy then
			trialEnemy = getNearestEnemy("warrior", 100000)
		end
		local hrp = getHRP()
		if trialEnemy and hrp then
			Survival.setAnchor(trialEnemy.root.Position)
			if (hrp.Position - trialEnemy.root.Position).Magnitude > 60 then
				teleportTo(trialEnemy.root.Position, true, 5)
			else
				bringMob(trialEnemy)
			end
		else
			triggerTrialPrompt()
		end
	end

	if Config.AutoV4 and os.clock() - lastV4Attempt > 9 then
		lastV4Attempt = os.clock()
		if not invoke("RaceV4", "Awaken") then
			invoke("RaceV4")
		end
		triggerTrialPrompt()
	end
end

--==============================================================================
-- ESP
--==============================================================================
local espTracked = {}

local function clearEsp()
	for inst in pairs(espTracked) do
		if inst and inst.Parent then
			local h = inst:FindFirstChild("BF_ESP")
			if h then
				h:Destroy()
			end
		end
	end
	espTracked = {}
end

local function espTick()
	local wantEnemies = Config.EspEnemies
	local wantChests = Config.EspChests
	local wantFruits = Config.EspFruits
	if not (wantEnemies or wantChests or wantFruits) then
		clearEsp()
		return
	end

	local fresh = {}
	local function add(inst, color)
		if not inst or not inst.Parent then
			return
		end
		local h = inst:FindFirstChild("BF_ESP")
		if not h then
			h = Instance.new("Highlight")
			h.Name = "BF_ESP"
			h.FillColor = color
			h.OutlineColor = color
			h.FillTransparency = 0.55
			h.OutlineTransparency = 0
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.Parent = inst
		end
		fresh[inst] = true
	end

	if wantEnemies then
		for _, e in ipairs(getEnemies()) do
			add(e.model, Color3.fromRGB(255, 90, 90))
		end
	end
	if wantChests or wantFruits then
		refreshWorldCache()
		if wantChests then
			for _, part in ipairs(WorldCache.Chests) do
				add(part, Color3.fromRGB(255, 205, 80))
			end
		end
		if wantFruits then
			for _, part in ipairs(WorldCache.Fruits) do
				add(part, Color3.fromRGB(110, 255, 140))
			end
		end
	end

	for inst in pairs(espTracked) do
		if not fresh[inst] then
			local h = inst.Parent and inst:FindFirstChild("BF_ESP")
			if h then
				h:Destroy()
			end
		end
	end
	espTracked = fresh
end

--==============================================================================
-- ANTI-AFK / DEATH HANDLING
--==============================================================================
LocalPlayer.Idled:Connect(function()
	if not Config.AntiAfk then
		return
	end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end)

local deathConn = nil
local function bindCharacter(char)
	if not char then
		return
	end
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then
		return
	end
	if deathConn then
		deathConn:Disconnect()
	end
	deathConn = hum.Died:Connect(function()
		Survival.onDeath()
		if not Config.HopOnDeath or State.HookBusy then
			return
		end
		State.HookBusy = true
		notify("Death", "Hopping to a new server in 6s...")
		task.wait(6)
		pcall(function()
			game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
		end)
	end)
end

if LocalPlayer.Character then
	bindCharacter(LocalPlayer.Character)
	local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		Survival.anchor = hrp.Position
	end
end
LocalPlayer.CharacterAdded:Connect(function(char)
	bindCharacter(char)
	Survival.onSpawn(char)
end)
local runUpdate

--==============================================================================
-- FARM PAGE
--==============================================================================
section(FarmPage, "Automation")
toggle(FarmPage, "Auto Farm", "AutoFarm", function(v)
	if v then
		notify("Auto Farm", "Started. Pick a mode below.")
	end
end)
dropdown(FarmPage, "Farm Mode", "FarmMode", { "Auto Quest", "Selected Mob", "Everything Nearby" })
toggle(FarmPage, "Auto Accept / Turn-in Quests", "AutoQuest")
toggle(FarmPage, "Auto Claim Quest Reward", "AutoReward")
toggle(FarmPage, "Bring Mobs To Player", "BringMob")
slider(FarmPage, "Farm Range", "FarmRange", 50, 2000, 10, " studs")

section(FarmPage, "Collect")
toggle(FarmPage, "Auto Collect Chests (works alone)", "AutoChest")
toggle(FarmPage, "Auto Collect Fruits", "AutoFruit")

section(FarmPage, "Mob Selection")
local mobOptions = {}
for _, q in ipairs(QUEST_DB) do
	mobOptions[#mobOptions + 1] = q.Mob
end
table.sort(mobOptions)
local seenMob = {}
local uniqueMobs = {}
for _, m in ipairs(mobOptions) do
	if not seenMob[m] then
		seenMob[m] = true
		uniqueMobs[#uniqueMobs + 1] = m
	end
end
mobOptions = uniqueMobs

dropdown(FarmPage, "Target Mob", "SelectedMob", mobOptions, function(v)
	Config.FarmMode = "Selected Mob"
	notify("Target", "Now farming: " .. tostring(v))
end)
button(FarmPage, "Teleport To Nearest Enemy", nil, function()
	local enemy = getNearestEnemy(nil, 100000)
	if enemy then
		teleportTo(enemy.root.Position, true, 8)
	else
		notify("Farm", "No enemies found in this server.")
	end
end)

--==============================================================================
-- COMBAT PAGE
--==============================================================================
section(CombatPage, "Fast Attack")
toggle(CombatPage, "Fast Attack (always on)", "FastAttack")
slider(CombatPage, "Attack Delay", "AttackDelay", 0.03, 0.5, 0.01, "s")
dropdown(CombatPage, "Attack Method", "AttackMethod", { "Tool", "Remote", "Both" })
toggle(CombatPage, "Attack Even With No Enemy Nearby", "AttackAnywhere")
paragraph(CombatPage, "Tool = activates the equipped tool (safe). Remote = fires CommE Attack (faster, can desync). Both = mixed.")

section(CombatPage, "Skills")
toggle(CombatPage, "Auto Use Skills", "AutoSkill")
toggle(CombatPage, "Skill Z", "SkillZ")
toggle(CombatPage, "Skill X", "SkillX")
toggle(CombatPage, "Skill C", "SkillC")
toggle(CombatPage, "Skill V", "SkillV")
toggle(CombatPage, "Auto Haki (J)", "AutoHaki")
toggle(CombatPage, "Auto Equip Weapon", "AutoEquip")
paragraph(CombatPage, "Skills only fire while an enemy is within 90 studs. Haki is toggled every 5s.")

section(CombatPage, "Survival")
toggle(CombatPage, "Client GodMode (HP lock)", "GodMode")
toggle(CombatPage, "Auto Retreat When Low HP", "AutoRetreat")
slider(CombatPage, "Retreat Below HP %", "RetreatAt", 10, 70, 5, "%")
toggle(CombatPage, "Auto Respawn", "AutoRespawn")
toggle(CombatPage, "Return After Respawn", "ReturnAfterDeath")
toggle(CombatPage, "Auto Ken Dodge (K)", "AutoKen")
toggle(CombatPage, "Auto Phoenix Heal", "AutoPhoenix")
toggle(CombatPage, "Auto Buddha Form", "AutoBuddha")
paragraph(CombatPage, "Retreat floats you above the fight until you heal, then drops you back. Respawn uses the game's respawn remote; Return teleports you back to where you died.")

--==============================================================================
-- RAID PAGE
--==============================================================================
section(RaidPage, "Auto Raid")
toggle(RaidPage, "Auto Raid", "AutoRaid", function(v)
	if v then
		notify("Auto Raid", "Buy a chip and start a raid at the Raid NPC.")
	end
end)
dropdown(RaidPage, "Raid Chip", "RaidChip", RAID_CHIPS)
toggle(RaidPage, "Auto Buy Chip", "AutoBuyChip")
toggle(RaidPage, "Auto Collect Chests / Reward", "AutoChest")

local raidStatus = labelRow(RaidPage, "Status: idle", MUTED)

button(RaidPage, "Start Raid Now", ACCENT_DARK, function()
	invoke("Raids", "Buy", Config.RaidChip)
	task.wait(0.3)
	if not invoke("Raids", "Start", Config.RaidChip) then
		invoke("Raids", "Start")
	end
end)
button(RaidPage, "Teleport To Raid NPC", nil, function()
	teleportTo(RAID_POS, true, 6)
end)
button(RaidPage, "Set Raid NPC Position To My Position", nil, function()
	local hrp = getHRP()
	if hrp then
		RAID_POS = hrp.Position
		notify("Raid", "Raid NPC position updated for this session.")
	end
end)

section(RaidPage, "Info")
paragraph(RaidPage, "Requires the raid NPC area of your sea (the default position is the Third Sea raid NPC). Buy the chip with Auto Buy Chip on, or start manually. Fast Attack and Auto Chest should be on for a smooth run.")

--==============================================================================
-- MASTERY PAGE
--==============================================================================
section(MasteryPage, "Fruit Mastery")
toggle(MasteryPage, "Auto Fruit Mastery", "AutoMastery", function(v)
	if v then
		State.MasteryNotified = false
		notify("Mastery", "Select a fruit and keep it in your Backpack.")
	end
end)
toggle(MasteryPage, "Farm Enemies While Mastering", "MasteryWithFarm")

local masteryOptions = { "Rocket", "Spin", "Blade", "Flame", "Ice", "Light", "Magma", "Buddha", "Love", "Dough", "Shadow", "Portal", "Kitsune" }
dropdown(MasteryPage, "Fruit To Master", "MasteryFruit", masteryOptions)

button(MasteryPage, "Refresh Fruit List From Backpack", nil, function()
	local list = {}
	if not LocalPlayer.Backpack then
		notify("Mastery", "Backpack not loaded yet.")
		return
	end
	for _, tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
		if tool:IsA("Tool") and FRUIT_SET[string.lower(tool.Name)] then
			list[#list + 1] = tool.Name
		end
	end
	if #list == 0 then
		notify("Mastery", "No fruit found in your Backpack.")
		return
	end
	table.sort(list)
	local page = MasteryPage
	dropdown(page, "Fruit To Master", "MasteryFruit", list)
	notify("Mastery", "Fruit list refreshed (" .. #list .. ").")
end)

button(MasteryPage, "Equip Selected Fruit", nil, function()
	if equipTool(Config.MasteryFruit) then
		notify("Mastery", "Equipped " .. Config.MasteryFruit)
	else
		notify("Mastery", "Fruit not in Backpack.")
	end
end)
paragraph(MasteryPage, "Mastery needs the fruit equipped and enemies nearby. Keep Auto Farm or 'Farm Enemies While Mastering' on, and enable Fast Attack + Auto Skills on the Combat tab.")

--==============================================================================
-- SEA EVENTS PAGE
--==============================================================================
section(SeaPage, "Sea Events")
toggle(SeaPage, "Auto Sea Event (Terrorshark / Sea Beast)", "SeaEvent", function(v)
	if v then
		notify("Sea Event", "Sailing in Third Sea works best.")
	end
end)
slider(SeaPage, "Sea Event Range", "SeaRange", 500, 5000, 100, " studs")
toggle(SeaPage, "Auto Deploy Boat", "AutoBoat")

button(SeaPage, "Teleport To Nearest Sea Beast", nil, function()
	local hrp = getHRP()
	local best = nil
	for _, e in ipairs(getEnemies()) do
		for _, key in ipairs(SEA_MOB_NAMES) do
			if string.find(string.lower(e.name), string.lower(key), 1, true) then
				if not best or (hrp.Position - e.pos).Magnitude < (hrp.Position - best.pos).Magnitude then
					best = e
				end
				break
			end
		end
	end
	if best then
		teleportTo(best.root.Position, true, 5)
	else
		notify("Sea Event", "No sea beast in range.")
	end
end)

section(SeaPage, "Info")
paragraph(SeaPage, "The script unseats you and teleports onto the beast, then the combat loop attacks it. Sea events spawn in the Third Sea; keep Fast Attack on and use a strong fruit/sword.")

--==============================================================================
-- RACE V4 PAGE
--==============================================================================
section(V4Page, "Race V4")
toggle(V4Page, "Auto Ancient Trial", "AutoTrial", function(v)
	if v then
		notify("V4", "Teleporting to the Temple of Time.")
	end
end)
toggle(V4Page, "Auto Awaken V4 (attempt)", "AutoV4")
toggle(V4Page, "Auto Use V4 Ability (Y)", "AutoV4Skill")

button(V4Page, "Teleport To Temple Of Time", ACCENT_DARK, function()
	teleportTo(Config.TempleCFrame.Position, true, 5)
end)
button(V4Page, "Set Temple Position To My Position", nil, function()
	local hrp = getHRP()
	if hrp then
		Config.TempleCFrame = CFrame.new(hrp.Position)
		notify("V4", "Temple position saved for this session.")
	end
end)

button(V4Page, "Check Race / V4 Status", nil, function()
	local ok, res = invoke("RaceV4")
	if ok and res ~= nil then
		notify("V4", tostring(res), 8)
	else
		notify("V4", "No response from RaceV4 remote.")
	end
end)

section(V4Page, "How it works")
paragraph(V4Page, "1. Awaken your race first (Temple of Time, Ancient One).\n2. Stand in the Temple and start the trial for your race.\n3. Auto Trial teleports to trial mobs and fights them.\n4. After the trial, use Auto Awaken to finish the awakening.\nIf a position is off, walk to the spot and press the save button.")

--==============================================================================
-- SETTINGS PAGE
--==============================================================================
section(SettingsPage, "ESP")
toggle(SettingsPage, "Enemy ESP", "EspEnemies")
toggle(SettingsPage, "Chest ESP", "EspChests")
toggle(SettingsPage, "Fruit ESP", "EspFruits")

section(SettingsPage, "General")
toggle(SettingsPage, "Notifications", "Notifications")
toggle(SettingsPage, "Anti AFK", "AntiAfk")
toggle(SettingsPage, "Hop Server On Death", "HopOnDeath")
paragraph(SettingsPage, "Hotkeys: Right Shift = toggle menu, End = unload.")

section(SettingsPage, "Bot / Multi-account")
toggle(SettingsPage, "Loot Bot Mode (wide range + hop)", "BotMode")
toggle(SettingsPage, "Auto Hop Empty Servers", "AutoHop")
button(SettingsPage, "Copy This Server ID", nil, function()
	if typeof(setclipboard) == "function" then
		setclipboard(game.JobId)
		notify("Server", "Job ID copied. Paste it in the bot's Join box.")
	else
		notify("Server", "Job ID: " .. tostring(game.JobId), 12)
	end
end)
local jobBox = create("TextBox", SettingsPage, {
	Size = UDim2.new(1, 0, 0, 28),
	BackgroundColor3 = PANEL,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
	PlaceholderText = "Paste a server Job ID to join...",
	PlaceholderColor3 = MUTED,
	Text = "",
	ClearTextOnFocus = false,
})
corner(jobBox, 7)
create("UIPadding", jobBox, { PaddingLeft = UDim.new(0, 8) })
button(SettingsPage, "Join Server By ID", nil, function()
	local id = (jobBox.Text or ""):gsub("%s", "")
	if id == "" then
		notify("Server", "Paste a Job ID first.")
		return
	end
	notify("Server", "Teleporting to server...")
	pcall(function()
		game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer)
	end)
end)
paragraph(SettingsPage, "Multi-account: run this on your main, press Copy This Server ID, then paste it into the same box on the bot account and Join. Use Loot Bot Mode on the bot to sweep fruits and chests server-wide.")

section(SettingsPage, "Updates")
toggle(SettingsPage, "Auto Update On Launch", "AutoUpdate")
button(SettingsPage, "Check For Updates Now", ACCENT_DARK, function()
	task.spawn(runUpdate, true)
end)
paragraph(SettingsPage, "Updates are pulled from the update manifest. Installed version: v" .. Config.Version .. ".")

section(SettingsPage, "Presets")
local function applyPreset(preset)
	for k, v in pairs(preset) do
		Config[k] = v
	end
	for _, fn in ipairs(refreshers) do
		pcall(fn)
	end
	saveConfig()
end
button(SettingsPage, "Preset: Auto Farm", GOOD, function()
	applyPreset({
		AutoFarm = true, FastAttack = true, AutoSkill = true, AutoQuest = true,
		AutoReward = true, BringMob = true, AutoHaki = true, AutoEquip = true,
		FarmMode = "Auto Quest", AutoChest = true, AutoFruit = true,
		AutoRetreat = true, AutoRespawn = true, ReturnAfterDeath = true, AutoKen = true,
	})
	notify("Preset", "Auto Farm preset enabled.")
end)
button(SettingsPage, "Preset: Raid", GOOD, function()
	applyPreset({
		AutoRaid = true, FastAttack = true, AutoSkill = true, AutoChest = true,
		AutoBuyChip = true, AutoEquip = true,
		AutoRetreat = true, AutoRespawn = true, ReturnAfterDeath = true, AutoKen = true,
	})
	notify("Preset", "Raid preset enabled.")
end)
button(SettingsPage, "Preset: Mastery + Sea", GOOD, function()
	applyPreset({
		AutoMastery = true, MasteryWithFarm = true, SeaEvent = true,
		FastAttack = true, AutoSkill = true, AutoHaki = true, AutoBoat = true,
		AutoRetreat = true, AutoRespawn = true, ReturnAfterDeath = true, AutoKen = true,
	})
	notify("Preset", "Mastery + Sea preset enabled.")
end)

section(SettingsPage, "Config")
button(SettingsPage, "Save Config", nil, function()
	if saveConfig() then
		notify("Config", "Saved.")
	else
		notify("Config", "This executor has no writefile.")
	end
end)
button(SettingsPage, "Load Config", nil, function()
	if loadConfig() then
		for _, fn in ipairs(refreshers) do
			pcall(fn)
		end
		notify("Config", "Loaded.")
	else
		notify("Config", "No saved config found.")
	end
end)
button(SettingsPage, "Reset Config", nil, function()
	if typeof(writefile) == "function" then
		pcall(function()
			writefile(CFG_FILE, "{}")
		end)
	end
	notify("Config", "Saved config cleared. Re-execute to fully reset.")
end)
button(SettingsPage, "Stop All Features", BAD, function()
	for _, key in ipairs({
		"AutoFarm", "FastAttack", "AutoRaid", "AutoMastery", "SeaEvent",
		"AutoTrial", "AutoV4", "AutoSkill", "AutoHaki", "AutoV4Skill",
		"AutoChest", "AutoFruit",
	}) do
		Config[key] = false
	end
	for _, fn in ipairs(refreshers) do
		pcall(fn)
	end
	saveConfig()
	notify("Stopped", "All features disabled.")
end)
button(SettingsPage, "Unload Script", BAD, function()
	cleanup()
end)

--==============================================================================
-- INFO PAGE
--==============================================================================
section(InfoPage, "About")
paragraph(InfoPage, "Blox Fruits Auto Suite v" .. Config.Version .. "\nAuto Farm, Fast Attack, Auto Raid, Fruit Mastery, Sea Events and Race V4 helpers in one lightweight hub.")

section(InfoPage, "Notes")
paragraph(InfoPage, "• Auto Farm uses CheckQuest + StartQuest; if a quest name is wrong the script simply retries the next one.\n• Fast Attack relies on tool activation — an empty hand does nothing.\n• Raid & V4 positions are session defaults; save your own if they are off.\n• All calls are pcall-wrapped; a failed remote never stops the script.")

section(InfoPage, "Credits")
paragraph(InfoPage, "Built for personal use. Remote names target the live Blox Fruits CommF_/CommE API. Adapt freely.")

--==============================================================================
-- UPDATER (GitHub manifest)
--==============================================================================
local function parseVersion(v)
	local a, b, c = tostring(v or ""):match("^(%d+)%.(%d+)%.(%d+)")
	return tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0
end

local function versionNewer(remote, localVersion)
	local ra, rb, rc = parseVersion(remote)
	local la, lb, lc = parseVersion(localVersion)
	if ra ~= la then
		return ra > la
	end
	if rb ~= lb then
		return rb > lb
	end
	return rc > lc
end

local updateBusy = false

function runUpdate(manual)
	if updateBusy then
		return
	end
	updateBusy = true

	local stamp = tostring(os.time()) .. tostring(math.random(1000, 9999))
	local ok, body = pcall(function()
		return game:HttpGet(Config.UpdateManifest .. "?u=" .. stamp)
	end)
	if not ok or type(body) ~= "string" then
		if manual then
			notify("Update", "Could not reach the update server.", 6)
		else
			warn("[BF Auto] update: server unreachable")
		end
		updateBusy = false
		return
	end

	local okJson, data = pcall(function()
		return HttpService:JSONDecode(body)
	end)
	local remote = nil
	if okJson and type(data) == "table" and type(data.version) == "string" then
		remote = data.version:match("^(%d+%.%d+%.%d+)")
	end
	if not remote then
		if manual then
			notify("Update", "Update manifest was invalid.", 6)
		end
		updateBusy = false
		return
	end

	if not versionNewer(remote, Config.Version) then
		if manual then
			notify("Update", "You are on the latest version (v" .. Config.Version .. ").")
		end
		updateBusy = false
		return
	end

	notify("Update", "Downloading v" .. remote .. "...")
	local url = (type(data) == "table" and type(data.url) == "string") and data.url or Config.UpdateScript
	local okCode, code = pcall(function()
		return game:HttpGet(url .. "?u=" .. stamp)
	end)
	if not okCode or type(code) ~= "string" or not string.find(code, "BLOX FRUITS AUTO SUITE", 1, true) then
		notify("Update", "Download failed, keeping v" .. Config.Version .. ".", 8)
		updateBusy = false
		return
	end

	local chunk = loadstring(code) or loadstring(code, "=BFUpdate")
	if not chunk then
		notify("Update", "Downloaded file did not compile.", 8)
		updateBusy = false
		return
	end

	env().BF_UpdateOk = remote
	local oldCleanup = env().BF_AutoHubCleanup
	if oldCleanup then
		pcall(oldCleanup)
	end
	local okRun, err = pcall(chunk)
	if not okRun then
		notify("Update", "New version failed: " .. tostring(err), 10)
		updateBusy = false
	end
end

--==============================================================================
-- STATUS LOOP
--==============================================================================
local elapsed = 0
task.spawn(function()
	while alive() do
		elapsed = elapsed + 1
		local parts = {}
		if Config.AutoFarm then
			parts[#parts + 1] = "Farm"
		end
		if Config.FastAttack then
			parts[#parts + 1] = "Attack"
		end
		if Config.AutoRaid then
			parts[#parts + 1] = "Raid"
		end
		if Config.AutoMastery then
			parts[#parts + 1] = "Mastery"
		end
		if Config.SeaEvent then
			parts[#parts + 1] = "Sea"
		end
		local text = "Lv " .. tostring(getLevel()) .. "  •  Sea " .. tostring(currentSea())
		if #parts > 0 then
			text = text .. "  •  " .. table.concat(parts, ", ")
		end
		Title.Text = "⚔️  BF AUTO SUITE   |   " .. text
		if raidStatus then
			if Config.AutoRaid then
				raidStatus.Text = inRaid() and "Status: inside raid" or "Status: trying to start..."
				raidStatus.TextColor3 = inRaid() and GOOD or MUTED
			else
				raidStatus.Text = "Status: idle"
				raidStatus.TextColor3 = MUTED
			end
		end
		task.wait(1)
	end
end)

--==============================================================================
-- MAIN LOOPS
--==============================================================================
task.spawn(function()
	while alive() do
		local ok, err = pcall(Farm.tick)
		if not ok then
			warn("[BF Auto] farm: " .. tostring(err))
		end
		task.wait(0.15)
	end
end)

task.spawn(function()
	while alive() do
		if anyCombatActive() then
			local ok, err = pcall(combatTick)
			if not ok then
				warn("[BF Auto] combat: " .. tostring(err))
			end
		end
		task.wait(Config.AttackDelay or 0.1)
	end
end)

for _, mod in ipairs({ Raid, Loot, Mastery, Sea, V4, Survival }) do
	task.spawn(function()
		while alive() do
			local ok, err = pcall(mod.tick)
			if not ok then
				warn("[BF Auto] module: " .. tostring(err))
			end
			task.wait(0.5)
		end
	end)
end

task.spawn(function()
	while alive() do
		pcall(espTick)
		task.wait(0.7)
	end
end)

--==============================================================================
-- BOOT
--==============================================================================
if not CommF then
	notify("Warning", "CommF_ remote not found - game may not be loaded yet.", 10)
elseif not SEA then
	notify("Warning", "This place is not Blox Fruits (or an unsupported sea).", 10)
else
	notify("BF Auto Suite", "Loaded. Right Shift toggles the menu.", 5)
end

local loaded = loadConfig()
if loaded then
	for _, fn in ipairs(refreshers) do
		pcall(fn)
	end
	notify("Config", "Saved settings restored.")
end

-- Open the Farm tab by default
showFirstTab()

local justUpdated = env().BF_UpdateOk
if justUpdated then
	env().BF_UpdateOk = nil
end
if justUpdated and tostring(justUpdated) == Config.Version then
	notify("Update", "Updated to v" .. Config.Version .. ".")
elseif Config.AutoUpdate then
	task.spawn(function()
		task.wait(3)
		runUpdate(false)
	end)
end
