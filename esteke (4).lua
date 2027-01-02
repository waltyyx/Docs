local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Cresent = { Version = "18.0", Windows = {} }

local ICONS = {
	home = 10723407389, info = 10723415903, settings = 10734950309, user = 10747373176,
	users = 10747373426, x = 10747384394, minus = 10734896206, check = 10709790644,
	["chevron-down"] = 10709790948, bell = 10709775704, keyboard = 10723416765,
	sliders = 10734963400, code = 10709810463, monitor = 10734896881,
	smartphone = 10734963940, clock = 10709805144, wifi = 10747382504,
	activity = 10709752035, hash = 10723405975, play = 10734923549,
	power = 10734930466, eye = 10723346959, sword = 10734975486,
	shield = 10734951847, zap = 10723345749, star = 10734966248,
	search = 10734943674, ["map-pin"] = 10734886004, palette = 10734910430,
	sun = 10734974297, moon = 10734897102, edit = 10734883598,
	music = 10734905958, pause = 10734919336, shuffle = 10734953451,
	["skip-back"] = 10734961526, ["skip-forward"] = 10734961809,
	["repeat"] = 10734933966, ["repeat-1"] = 10734933826, ["volume-2"] = 10747375679,
	["grip-vertical"] = 10723405236, ["volume-x"] = 10747375880,
	circle = 10709798174, trash = 10747362393,
	["chevron-left"] = 10709791281, copy = 10709812159, plus = 10734924532,
	["alert-triangle"] = 10709753149, link = 10723426722, rocket = 10734934585, heart = 10723406885,
	["chevron-right"] = 10709791437,
}

local ICON_SOURCE = "https://github.com/dawid-scripts/Fluent/raw/refs/heads/master/src/Icons.lua"
local FULL = {}
pcall(function()
	local assets = loadstring(game:HttpGet(ICON_SOURCE))().assets
	if type(assets) == "table" then FULL = assets end
end)

function Cresent:GetIcons()
	local seen, names = {}, {}
	for key in pairs(FULL) do
		local short = string.gsub(key, "^lucide%-", "")
		seen[short] = true
		table.insert(names, short)
	end
	for key in pairs(ICONS) do
		if not seen[key] and next(FULL) == nil then table.insert(names, key) end
	end
	table.sort(names)
	return names
end

local THEMES = {
	Midnight = {
		Background = Color3.fromRGB(11, 14, 26), Element = Color3.fromRGB(21, 26, 44),
		Hover = Color3.fromRGB(30, 37, 61), Stroke = Color3.fromRGB(45, 54, 86),
		Text = Color3.fromRGB(232, 236, 250), Muted = Color3.fromRGB(136, 147, 184),
		Accent = Color3.fromRGB(122, 162, 255), OnAccent = Color3.fromRGB(8, 12, 30),
	},
	Ocean = {
		Background = Color3.fromRGB(8, 20, 24), Element = Color3.fromRGB(15, 33, 39),
		Hover = Color3.fromRGB(22, 46, 54), Stroke = Color3.fromRGB(35, 68, 78),
		Text = Color3.fromRGB(228, 246, 248), Muted = Color3.fromRGB(128, 168, 176),
		Accent = Color3.fromRGB(72, 214, 204), OnAccent = Color3.fromRGB(4, 28, 28),
	},
	Amethyst = {
		Background = Color3.fromRGB(18, 12, 28), Element = Color3.fromRGB(32, 22, 48),
		Hover = Color3.fromRGB(45, 31, 66), Stroke = Color3.fromRGB(66, 47, 94),
		Text = Color3.fromRGB(242, 234, 252), Muted = Color3.fromRGB(166, 145, 196),
		Accent = Color3.fromRGB(179, 136, 255), OnAccent = Color3.fromRGB(22, 8, 42),
	},
	Rose = {
		Background = Color3.fromRGB(26, 13, 19), Element = Color3.fromRGB(43, 23, 32),
		Hover = Color3.fromRGB(59, 32, 44), Stroke = Color3.fromRGB(86, 49, 65),
		Text = Color3.fromRGB(252, 236, 242), Muted = Color3.fromRGB(196, 146, 164),
		Accent = Color3.fromRGB(255, 154, 190), OnAccent = Color3.fromRGB(40, 6, 18),
	},
	Dark = {
		Background = Color3.fromRGB(8, 8, 9), Element = Color3.fromRGB(20, 20, 22),
		Hover = Color3.fromRGB(30, 30, 33), Stroke = Color3.fromRGB(42, 42, 46),
		Text = Color3.fromRGB(244, 244, 246), Muted = Color3.fromRGB(138, 138, 146),
		Accent = Color3.fromRGB(255, 255, 255), OnAccent = Color3.fromRGB(0, 0, 0),
	},
	Light = {
		Background = Color3.fromRGB(253, 253, 253), Element = Color3.fromRGB(241, 241, 243),
		Hover = Color3.fromRGB(231, 231, 234), Stroke = Color3.fromRGB(214, 214, 219),
		Text = Color3.fromRGB(12, 12, 14), Muted = Color3.fromRGB(108, 108, 116),
		Accent = Color3.fromRGB(0, 0, 0), OnAccent = Color3.fromRGB(255, 255, 255),
	},
}

local function make(class, props, children)
	local obj = Instance.new(class)
	for key, value in pairs(props or {}) do
		if key ~= "Parent" then obj[key] = value end
	end
	for _, child in ipairs(children or {}) do child.Parent = obj end
	if props and props.Parent then obj.Parent = props.Parent end
	return obj
end

local function corner(r)
	return make("UICorner", { CornerRadius = UDim.new(0, r or 10) })
end

local function round()
	return make("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function tween(obj, props, time, style, direction)
	TweenService:Create(obj, TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quint,
		direction or Enum.EasingDirection.Out), props):Play()
end

local function fire(callback, ...)
	if callback then task.spawn(callback, ...) end
end

local function blank(value)
	if value == nil or value == false then return true end
	if type(value) ~= "string" then return false end
	local v = string.lower((string.match(value, "^%s*(.-)%s*$")))
	return v == "" or v == "none" or v == "nil"
end

local function assetUrl(value)
	if blank(value) then return "" end
	if type(value) ~= "string" and type(value) ~= "number" then return "" end
	if type(value) == "number" then return "rbxassetid://" .. value end
	if string.find(value, "^rbx") then return value end
	local key = string.gsub(value, "^lucide%-", "")
	if FULL["lucide-" .. key] then return FULL["lucide-" .. key] end
	if ICONS[key] then return "rbxassetid://" .. ICONS[key] end
	warn("Cresent: unknown icon '" .. value .. "'")
	return "rbxassetid://" .. ICONS.circle
end

local function getGuiParent()
	local ok, hidden = pcall(function() return gethui() end)
	if ok and typeof(hidden) == "Instance" then return hidden end
	local coreOk, core = pcall(function()
		local service = game:GetService("CoreGui")
		local probe = Instance.new("Folder")
		probe.Parent = service
		probe:Destroy()
		return service
	end)
	if coreOk then return core end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function drawLogo(parent, size, position, asset, backdrop)
	if asset then
		return make("ImageLabel", {
			Image = assetUrl(asset), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(size, size), Position = position, Parent = parent,
		})
	end
	local holder = make("Frame", {
		BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Position = position, Parent = parent,
	})
	local moon = make("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = holder,
	}, {
		round(),
		make("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(253, 178, 208)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(204, 140, 219)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 100, 218)),
			}),
		}),
	})
	local cut = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.612, 0.414),
		Size = UDim2.fromScale(0.798, 0.867), BackgroundColor3 = backdrop, BorderSizePixel = 0,
		ZIndex = 2, Parent = holder,
	}, { round() })
	return holder, moon, cut
end

function Cresent:DestroyAll()
	for _, window in ipairs(self.Windows) do window:Destroy() end
	table.clear(self.Windows)
end

function Cresent:CreateWindow(config)
	config = table.clone(type(config) == "table" and config or {})
	if config.Music == true then config.Music = {} elseif type(config.Music) ~= "table" then config.Music = nil end
	if type(config.KeySystem) ~= "table" then config.KeySystem = nil end
	if type(config.Loading) ~= "table" then config.Loading = nil end
	if config.Title ~= nil then config.Title = tostring(config.Title) end
	if blank(config.Logo) then config.Logo = nil end
	local title = config.Title or "Cresent"
	local toggleKey = config.ToggleKey or Enum.KeyCode.RightShift
	local theme = table.clone(THEMES[config.Theme or "Dark"] or THEMES.Dark)
	local noPaint = {}
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local ROW = touch and 42 or 38
	local player = Players.LocalPlayer
	local connections = {}
	local Window = {}
	local Music
	local mini, miniTitle, miniPrevious, miniPlay, miniPlayIcon, miniNext

	local hooks = {}
	local function bounds(opts, top)
		local min, max, step = tonumber(opts.Min) or 0, tonumber(opts.Max) or top, tonumber(opts.Increment) or 1
		if min > max then min, max = max, min end
		if not (step > 0) then step = 1 end
		return min, max, step
	end

	local function fire(callback, ...)
		if not callback then return end
		task.spawn(function(...)
			local ok, problem = pcall(callback, ...)
			if not ok then
				warn("Cresent callback error: " .. tostring(problem))
				for _, handler in ipairs(hooks.Error or {}) do task.spawn(handler, tostring(problem)) end
				if Window.Notify then
					Window:Notify({ Title = "Script error", Content = tostring(problem), Icon = "alert-triangle", Duration = 6 })
				end
			end
		end, ...)
	end

	local passed = {}
	local function emit(name, ...)
		if name == "Loaded" or name == "Unlock" then passed[name] = true end
		for _, fn in ipairs(table.clone(hooks[name] or {})) do fire(fn, ...) end
	end
	function Window:On(name, fn)
		hooks[name] = hooks[name] or {}
		table.insert(hooks[name], fn)
		if passed[name] then fire(fn) end
		return {
			Disconnect = function()
				local i = table.find(hooks[name], fn)
				if i then table.remove(hooks[name], i) end
			end,
		}
	end
	table.insert(Cresent.Windows, Window)

	local locked = false
	local loadingNow = true
	local popupQueue, waitingToasts, deferred = {}, {}, {}
	local backdrop
	local function setBackdrop(value)
		local size = value == false and 0 or tonumber(value) or 24
		if size > 0 then
			if not backdrop then
				backdrop = make("BlurEffect", { Name = "CresentBackdrop", Size = 0, Parent = game:GetService("Lighting") })
			end
			tween(backdrop, { Size = math.clamp(size, 0, 56) }, 0.5)
		elseif backdrop then
			local old = backdrop
			backdrop = nil
			tween(old, { Size = 0 }, 0.4)
			task.delay(0.45, function() old:Destroy() end)
		end
	end
	local shortcutCount = 0
	local floaters = {}
	local activeTip
	local function hideTip()
		if activeTip then activeTip:Destroy(); activeTip = nil end
	end
	Window:On("TabChanged", hideTip)
	Window:On("Close", hideTip)
	local function showFloaters(on)
		for item in pairs(floaters) do item.Visible = on end
	end
	local records
	local bell, bellDot
	local updateBlur
	Window.Notifications, Window.Unread = {}, 0

	local function allowed(tier)
		if blank(tier) or not config.KeySystem then return true end
		local mine = Window.KeyInfo and Window.KeyInfo.Tier
		if mine == "Whitelisted" or mine == tier then return true end
		local order = config.KeySystem.Tiers
		if not order then return false end
		local need, have = table.find(order, tier), table.find(order, mine)
		return need ~= nil and have ~= nil and have >= need
	end
	local function applyTiers()
		for _, r in pairs(records) do
			if r.api and not blank(r.tier) then r.api:SetLocked(not allowed(r.tier), r.tier .. " only") end
		end
	end
	if config.KeySystem then
		local ks = config.KeySystem
		local list = ks.Keys or ks.Key
		if type(list) ~= "table" or list.Key then list = { list } end
		for _, k in ipairs(list) do
			if not blank(type(k) == "table" and k.Key or k) then locked = true end
		end
		if not blank(ks.KeyUrl) or ks.Validate or ks.API then locked = true end
		if not locked then warn("Cresent: KeySystem has no Key, so the menu opens without one.") end
	end
	local needsKey = locked
	local function keyFile()
		return "Cresent_" .. (string.gsub(title, "[^%w_%-]", "_")) .. "_key.txt"
	end
	local capturing, closing = false, false

	local function connect(signal, fn)
		local c = signal:Connect(fn)
		table.insert(connections, c)
		return c
	end

	local parent = getGuiParent()
	local old = parent:FindFirstChild("Cresent_" .. title)
	if old then old:Destroy() end

	local gui = make("ScreenGui", {
		Name = "Cresent_" .. title, ResetOnSpawn = false, DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = parent,
	})
	gui.Destroying:Connect(function()
		closing = true
		for _, c in ipairs(connections) do c:Disconnect() end
		table.clear(connections)
	end)

	local function screenSize()
		local s = gui.AbsoluteSize
		if s.X > 0 and s.Y > 0 then return s end
		return workspace.CurrentCamera.ViewportSize
	end

	local function text(props)
		local base = {
			BackgroundTransparency = 1, Font = Enum.Font.BuilderSansMedium,
			TextColor3 = theme.Text, TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}
		for k, v in pairs(props) do base[k] = v end
		if base.Text ~= nil then base.Text = tostring(base.Text) end
		return make("TextLabel", base)
	end

	local function button(props, radius)
		local base = {
			BackgroundColor3 = theme.Element, AutoButtonColor = false, BorderSizePixel = 0,
			Text = "", Font = Enum.Font.BuilderSansMedium, TextColor3 = theme.Text, TextSize = 15,
			ClipsDescendants = true,
		}
		for k, v in pairs(props) do base[k] = v end
		base.Text = tostring(base.Text)
		return make("TextButton", base, { corner(radius) })
	end

	local function logo(parentObj, size, position)
		local made, moon, carved = drawLogo(parentObj, size, position, config.Logo, theme.Background)
		if moon then noPaint[moon] = "self" end
		return made, carved
	end

	local function icon(name, parentObj, position, size, color)
		return make("ImageLabel", {
			Image = assetUrl(name), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ImageColor3 = color or theme.Text,
			Position = position, Size = UDim2.fromOffset(size or 18, size or 18), Parent = parentObj,
		})
	end

	local function outline(obj, color)
		return make("UIStroke", {
			Color = color or theme.Stroke, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = obj,
		})
	end

	local sheens = {}
	local lowPower = config.Performance == true
	local starList = {}
	local function sheenColors()
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme.Stroke),
			ColorSequenceKeypoint.new(0.5, theme.Accent),
			ColorSequenceKeypoint.new(1, theme.Stroke),
		})
	end
	local function sheen(obj)
		local stroke = outline(obj, Color3.new(1, 1, 1))
		stroke.Thickness = 1.5
		noPaint[stroke] = "all"
		local gradient = make("UIGradient", {
			Color = sheenColors(),
			Parent = stroke,
		})
		table.insert(sheens, gradient)
	end
	local angle, since = 0, 0
	connect(RunService.Heartbeat, function(dt)
		since = since + dt
		if lowPower or since < 0.033 then return end
		angle = (angle + since * 45) % 360
		since = 0
		for i = #sheens, 1, -1 do
			local gradient = sheens[i]
			local holder = gradient.Parent and gradient.Parent.Parent
			if not holder then
				table.remove(sheens, i)
			elseif holder.Visible then
				gradient.Rotation = angle
			end
		end
	end)

	local held = nil
	local function drag(handle, onStart, onMove, onEnd)
		local active
		local function mouse(input, kind)
			return active.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == kind
		end
		connect(handle.InputBegan, function(input)
			local t = input.UserInputType
			if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
			if held or input.UserInputState ~= Enum.UserInputState.Begin then return end
			if onStart(input) == false then return end
			active, held = input, handle
		end)
		local moving = connect(UserInputService.InputChanged, function(input)
			if active and held == handle and (input == active or mouse(input, Enum.UserInputType.MouseMovement)) then
				onMove(input)
			end
		end)
		local ending = connect(UserInputService.InputEnded, function(input)
			if active and (input == active or mouse(input, Enum.UserInputType.MouseButton1)) then
				active, held = nil, nil
				if onEnd then onEnd() end
			end
		end)
		handle.Destroying:Connect(function()
			if held == handle then held = nil end
			active = nil
			moving:Disconnect()
			ending:Disconnect()
		end)
	end
	connect(UserInputService.WindowFocusReleased, function() held = nil end)

	local main = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = theme.Background, BorderSizePixel = 0, ClipsDescendants = true,
		Visible = false, Active = true, Parent = gui,
	}, { corner(16) })
	sheen(main)
	local scale = make("UIScale", { Scale = 0.05, Parent = main })

	local function lively(btn, base, hover)
		btn.MouseEnter:Connect(function() tween(btn, { BackgroundColor3 = theme[hover or "Hover"] }, 0.15) end)
		btn.MouseLeave:Connect(function() tween(btn, { BackgroundColor3 = theme[base or "Element"] }, 0.25) end)
		btn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then tween(btn, { BackgroundColor3 = theme[base or "Element"] }, 0.25) end
		end)
		btn.InputBegan:Connect(function(input)
			local t = input.UserInputType
			if lowPower then return end
			if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
			local s = math.max(scale.Scale, 0.1)
			local at = btn.AbsolutePosition
			local dot = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = theme.Muted,
				BackgroundTransparency = 0.7, BorderSizePixel = 0,
				Position = UDim2.fromOffset((input.Position.X - at.X) / s, (input.Position.Y - at.Y) / s),
				Size = UDim2.fromOffset(0, 0), Parent = btn,
			}, { round() })
			tween(dot, { Size = UDim2.fromOffset(260, 260), BackgroundTransparency = 1 }, 0.55)
			task.delay(0.6, function() dot:Destroy() end)
		end)
	end

	do
		local stars = {}
		if config.Stars ~= false then
			for i = 1, 30 do
				local size = i % 4 == 0 and 3 or 2
				stars[i] = make("Frame", {
					Position = UDim2.fromScale((i * 0.618034) % 1, (i * 0.754878) % 1), Size = UDim2.fromOffset(size, size),
					BackgroundColor3 = theme.Muted, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 0, Parent = main,
				}, { round() })
			end
		end
		local line = make("Frame", { Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3, Parent = main })
		noPaint[line] = "all"
		local glow = make("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(253, 178, 208), Color3.fromRGB(150, 100, 218)),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1) }),
			Parent = line,
		})
		starList = stars
		for _, star in ipairs(stars) do star.Visible = not lowPower end
		local time, glowGap, starGap = 0, 0, 0
		connect(RunService.Heartbeat, function(dt)
			if lowPower or not main.Visible then return end
			time, glowGap, starGap = time + dt, glowGap + dt, starGap + dt
			if glowGap >= 0.033 then
				glowGap = 0
				glow.Offset = Vector2.new(math.sin(time * 0.7) * 0.5, 0)
			end
			if starGap >= 0.12 then
				starGap = 0
				for i, star in ipairs(stars) do
					star.BackgroundTransparency = 0.65 + 0.3 * math.sin(time * 1.8 + i * 2.1)
				end
			end
		end)
	end

	local topbar = make("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true, Parent = main })
	logo(topbar, 28, UDim2.fromOffset(16, 12))
	local titleLabel = text({ Text = title, Font = Enum.Font.BuilderSansBold, TextSize = 17, Position = UDim2.fromOffset(56, 0), Size = UDim2.new(1, -150, 1, 0), Parent = topbar })
	bell = button({ Position = UDim2.new(1, -122, 0, 10), Size = UDim2.fromOffset(32, 32), Parent = topbar }, 16)
	icon("bell", bell, UDim2.fromOffset(8, 8), 16)
	bellDot = make("Frame", { Position = UDim2.fromOffset(21, 5), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.fromRGB(255, 130, 170), BorderSizePixel = 0, Visible = false, Parent = bell }, { make("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	local minimize = button({ Position = UDim2.new(1, -84, 0, 10), Size = UDim2.fromOffset(32, 32), Parent = topbar }, 16)
	local close = button({ Position = UDim2.new(1, -44, 0, 10), Size = UDim2.fromOffset(32, 32), Parent = topbar }, 16)
	icon("minus", minimize, UDim2.fromOffset(8, 8), 16)
	icon("x", close, UDim2.fromOffset(8, 8), 16)
	lively(minimize)
	local searchBox = make("TextBox", {
		BackgroundColor3 = theme.Element, BorderSizePixel = 0, Text = "", PlaceholderText = "Search...",
		PlaceholderColor3 = theme.Muted, TextColor3 = theme.Text, Font = Enum.Font.BuilderSans, TextSize = 13,
		ClearTextOnFocus = false, ClipsDescendants = true, Parent = topbar,
	}, { corner(15) })
	lively(close)
	make("Frame", { Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = main })

	local sidebar = make("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 53), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 0, CanvasSize = UDim2.new(), Parent = main,
	})
	local profile, profileName, profileUser
	if config.Profile ~= false and player then
		profile = make("Frame", { BackgroundTransparency = 1, Parent = main })
		make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = profile })
		make("ImageLabel", {
			Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=150&h=150",
			Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = theme.Element, BorderSizePixel = 0, Parent = profile,
		}, { round() })
		profileName = text({ Text = player.DisplayName, TextSize = 14, Position = UDim2.fromOffset(54, 11), Size = UDim2.new(1, -60, 0, 17), Parent = profile })
		profileUser = text({ Text = "@" .. tostring(player.Name), TextSize = 12, TextColor3 = theme.Muted, Position = UDim2.fromOffset(54, 28), Size = UDim2.new(1, -60, 0, 16), Parent = profile })
	end
	if config.Music and config.Music.MiniPlayer ~= false then
		mini = make("Frame", { BackgroundTransparency = 1, Parent = main })
		make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = mini })
		miniTitle = text({ Text = "Nothing playing", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(8, 5), Size = UDim2.new(1, -16, 0, 18), Parent = mini })
		local function miniButton(x, iconName)
			local b = button({ Position = UDim2.new(0.5, x, 1, -32), Size = UDim2.fromOffset(28, 26), BackgroundColor3 = theme.Element, Parent = mini }, 8)
			return b, icon(iconName, b, UDim2.fromOffset(7, 6), 14)
		end
		miniPrevious = miniButton(-48, "skip-back")
		miniPlay, miniPlayIcon = miniButton(-14, "play")
		miniNext = miniButton(20, "skip-forward")
	end
	local categories, sideCount = {}, 0
	local divider = make("Frame", { BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = main })
	local indicator = make("Frame", { Position = UDim2.fromOffset(8, 10), BackgroundColor3 = theme.Element, BorderSizePixel = 0, Parent = sidebar }, { corner(9) })
	local accentBar = make("Frame", { Position = UDim2.new(0, 0, 0.5, -9), Size = UDim2.fromOffset(3, 18), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = indicator }, {
		round(), make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(253, 178, 208), Color3.fromRGB(150, 100, 218)) }),
	})
	noPaint[accentBar] = "all"

	local opener = button({ Visible = false, BackgroundColor3 = theme.Background, Size = UDim2.fromOffset(52, 52), Parent = gui }, 26)
	opener.ClipsDescendants = false
	sheen(opener)
	logo(opener, 32, UDim2.fromOffset(10, 10))
	local openerScale = make("UIScale", { Scale = 0, Parent = opener })

	local tabs, current = {}, nil
	local designW, designH, fit = 660, 430, 1
	local autoFit = 1
	local userScale = math.clamp(tonumber(config.Scale) or 1, 0.7, 1.3)
	local wantWidth, wantHeight = tonumber(config.Width), tonumber(config.Height)
	local flags = {}
	records = {}
	local applySearch
	local sideW = 148
	local offset = Vector2.new(0, 0)
	local openerAt
	local isOpen, token = false, 0

	local function clampOffset(v)
		local s = screenSize()
		local lx = math.max(0, (s.X - designW * fit) / 2)
		local ly = math.max(0, (s.Y - designH * fit) / 2)
		return Vector2.new(math.clamp(v.X, -lx, lx), math.clamp(v.Y, -ly, ly))
	end

	local function home()
		local s = screenSize()
		return UDim2.fromOffset(math.floor(s.X / 2 + offset.X + 0.5), math.floor(s.Y / 2 + offset.Y + 0.5))
	end

	local function placeOpener(x, y)
		local s = screenSize()
		openerAt = Vector2.new(math.clamp(x, 0, math.max(0, s.X - 52)), math.clamp(y, 0, math.max(0, s.Y - 52)))
		opener.AnchorPoint = Vector2.new(0.5, 0.5)
		opener.Position = UDim2.fromOffset(openerAt.X + 26, openerAt.Y + 26)
	end

	local toastScale

	function applySearch()
		for holder, r in pairs(records) do
			holder.Visible = r.shown and not (r.section and r.section.closed)
				and not (r.group and r.group.pages.Active ~= r.group.name)
		end
		if current and current.measure then current.measure() end
	end

	local function layout()
		if closing then return end
		local s = screenSize()
		local portrait = s.Y > s.X
		if portrait then
			designW, designH = math.clamp(wantWidth or 400, 320, 440), math.clamp(wantHeight or 600, 360, 800)
		elseif touch then
			designW, designH = math.clamp(wantWidth or 600, 420, 1000), math.clamp(wantHeight or 350, 280, 700)
		else
			designW, designH = math.clamp(wantWidth or 660, 420, 1000), math.clamp(wantHeight or 430, 280, 700)
		end
		local auto = math.min(s.X * 0.94 / designW, s.Y * 0.94 / designH)
		local limit = math.min(s.X * 0.98 / designW, s.Y * 0.98 / designH)
		autoFit = config.AutoScale == false and 1 or math.clamp(auto, 0.45, 1.25)
		fit = math.clamp(math.min(autoFit * userScale, limit), 0.4, 1.5)
		fit = math.floor(fit * designW / 2 + 0.5) * 2 / designW
		sideW = portrait and 58 or 156
		local searchW = portrait and 120 or 180
		searchBox.Size = UDim2.fromOffset(searchW, 30)
		searchBox.Position = UDim2.new(1, -132 - searchW, 0, 11)
		titleLabel.Size = UDim2.new(1, -198 - searchW, 1, 0)
		offset = clampOffset(offset)
		main.Size = UDim2.fromOffset(designW, designH)
		local foot = (profile and 56 or 0) + (mini and 58 or 0)
		if mini then
			mini.Position = UDim2.new(0, 0, 1, -foot)
			mini.Size = UDim2.fromOffset(sideW, 58)
			miniTitle.Visible, miniPrevious.Visible, miniNext.Visible = not portrait, not portrait, not portrait
		end
		sidebar.Size = UDim2.new(0, sideW, 1, -53 - foot)
		if profile then
			profile.Position = UDim2.new(0, 0, 1, -56)
			profile.Size = UDim2.fromOffset(sideW, 56)
			profileName.Visible, profileUser.Visible = not portrait, not portrait
		end
		for _, c in ipairs(categories) do c.label.Visible = not portrait end
		divider.Position = UDim2.fromOffset(sideW, 53)
		divider.Size = UDim2.new(0, 1, 1, -53)
		indicator.Size = UDim2.fromOffset(sideW - 16, ROW)
		for _, t in ipairs(tabs) do
			t.button.Size = UDim2.fromOffset(sideW - 16, ROW)
			t.label.Visible = not portrait
			t.page.Position = UDim2.fromOffset(sideW + 1, 53)
			t.page.Size = UDim2.new(1, -sideW - 1, 1, -53)
		end
		if isOpen then
			scale.Scale = fit
			main.Position = home()
		end
		if toastScale then toastScale.Scale = math.min(fit, 1) end
		for item in pairs(floaters) do
			item.Position = UDim2.fromOffset(math.clamp(item.Position.X.Offset, 0, math.max(0, s.X - 54)), math.clamp(item.Position.Y.Offset, 0, math.max(0, s.Y - 54)))
		end
		placeOpener(openerAt and openerAt.X or 14, openerAt and openerAt.Y or s.Y * 0.3)
	end
	layout()
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), layout)

	function Window:SetOpen(open)
		if closing or open == isOpen or (open and (locked or loadingNow)) then return end
		isOpen = open
		emit(open and "Open" or "Close")
		if open and #popupQueue > 0 then
			local waiting = table.remove(popupQueue, 1)
			task.delay(0.3, function() Window:Popup(waiting) end)
		end
		token = token + 1
		local mine = token
		local s = screenSize()
		local atMoon = UDim2.new(0.5, openerAt.X + 26 - s.X / 2, 0.5, openerAt.Y + 26 - s.Y / 2)
		if open then
			main.Visible = true
			main.Position = opener.Visible and atMoon or home()
			tween(openerScale, { Scale = 0 }, 0.2)
			tween(main, { Position = home() }, 0.45)
			tween(scale, { Scale = fit }, 0.45, Enum.EasingStyle.Back)
			task.delay(0.2, function()
				if token == mine then opener.Visible = false end
			end)
		else
			tween(main, { Position = atMoon }, 0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
			tween(scale, { Scale = 0.05 }, 0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
			task.delay(0.33, function()
				if token ~= mine then return end
				main.Visible = false
				opener.Visible = true
				tween(openerScale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
			end)
		end
	end

	function Window:SetSize(multiplier)
		multiplier = tonumber(multiplier)
		if not multiplier then return end
		local before = scale.Scale
		userScale = math.clamp(multiplier, 0.7, 1.3)
		layout()
		if isOpen then
			scale.Scale = before
			tween(scale, { Scale = fit }, 0.35, Enum.EasingStyle.Back)
		end
	end

	function Window:SetTitle(value)
		titleLabel.Text = tostring(value or "")
	end

	Window.Flags = flags

	local function configFile(name)
		return "Cresent_" .. (string.gsub(title .. "_" .. (name or "default"), "[^%w_%-]", "_")) .. ".json"
	end

	local function collect()
		local data = {}
		for flag, api in pairs(flags) do
			local v = api:Get()
			if typeof(v) == "Color3" then
				v = { color = v:ToHex() }
			elseif typeof(v) == "EnumItem" then
				v = { key = v.Name }
			end
			data[flag] = v
		end
		return data
	end

	local function apply(data)
		local function one(flag, v)
			local api = flags[flag]
			if not api then return end
			pcall(function()
				if type(v) == "table" and v.color then
					api:Set(Color3.fromHex(v.color))
				elseif type(v) == "table" and v.key then
					api:Set(Enum.KeyCode[v.key])
				else
					api:Set(v)
				end
			end)
		end
		if data.cresent_theme then one("cresent_theme", data.cresent_theme) end
		for flag, v in pairs(data) do
			if flag ~= "cresent_theme" then one(flag, v) end
		end
	end

	function Window:SaveConfig(name)
		if type(writefile) ~= "function" then return false end
		return (pcall(function() writefile(configFile(name), HttpService:JSONEncode(collect())) end))
	end

	function Window:LoadConfig(name)
		if type(readfile) ~= "function" then return false end
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(configFile(name))) end)
		if not ok or type(data) ~= "table" then return false end
		apply(data)
		return true
	end

	function Window:DeleteConfig(name)
		if type(delfile) ~= "function" then return false end
		return (pcall(delfile, configFile(name)))
	end

	function Window:ExportConfig()
		return HttpService:JSONEncode(collect())
	end

	function Window:ImportConfig(value)
		local ok, data = pcall(function() return HttpService:JSONDecode(value) end)
		if not ok or type(data) ~= "table" then return false end
		apply(data)
		return true
	end

	local accentToken = 0
	function Window:SetAccent(color)
		if typeof(color) ~= "Color3" then return end
		accentToken = accentToken + 1
		local mine = accentToken
		task.delay(0.1, function()
			if mine ~= accentToken or closing then return end
			for _, key in ipairs({ "Background", "Element", "Hover", "Stroke", "Text", "Muted" }) do
				if theme[key] == color then color = color:Lerp(Color3.new(0.5, 0.5, 0.5), 0.02) end
			end
			local bright = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B > 0.6
			self:SetTheme({ Accent = color, OnAccent = bright and Color3.fromRGB(3, 3, 4) or Color3.fromRGB(254, 254, 253) })
		end)
	end

	function Window:Copy(value)
		if type(setclipboard) ~= "function" then return false end
		return (pcall(setclipboard, tostring(value)))
	end

	local PROPERTIES = { "BackgroundColor3", "TextColor3", "ImageColor3", "Color", "PlaceholderColor3", "ScrollBarImageColor3" }
	local KEYS = { "Background", "Element", "Hover", "Stroke", "Text", "Muted", "Accent", "OnAccent" }
	local function paint(obj, old)
		if noPaint[obj] == "all" then return end
		if noPaint[obj] ~= "self" then
			for _, property in ipairs(PROPERTIES) do
				local ok, value = pcall(function() return obj[property] end)
				if ok and typeof(value) == "Color3" then
					for _, key in ipairs(KEYS) do
						if value == old[key] then
							tween(obj, { [property] = theme[key] }, 0.35)
							break
						end
					end
				end
			end
		end
		for _, child in ipairs(obj:GetChildren()) do paint(child, old) end
	end

	function Window:SetTheme(value)
		local new = type(value) == "string" and THEMES[value] or value
		if type(new) ~= "table" then return false end
		local old = table.clone(theme)
		for key, color in pairs(new) do
			if theme[key] ~= nil and typeof(color) == "Color3" then theme[key] = color end
		end
		paint(gui, old)
		for _, gradient in ipairs(sheens) do gradient.Color = sheenColors() end
		emit("ThemeChanged")
		return true
	end

	local closers = {}
	function Window:OnClose(callback)
		table.insert(closers, callback)
	end

	function Window:Bind(key, callback)
		local c = connect(UserInputService.InputBegan, function(input, processed)
			if input.KeyCode == key and not processed and not capturing and not locked then fire(callback) end
		end)
		return { Disconnect = function() c:Disconnect() end }
	end
	function Window:GetFlag(name)
		if flags[name] then return flags[name]:Get() end
		return nil
	end
	function Window:SetFlag(name, value)
		if not flags[name] then return false end
		flags[name]:Set(value)
		return true
	end

	local announced = false
	local function announce()
		if announced then return end
		announced = true
		emit("Destroy")
		for _, callback in ipairs(closers) do fire(callback) end
	end
	gui.Destroying:Connect(announce)
	gui.Destroying:Connect(function()
		if backdrop then backdrop:Destroy(); backdrop = nil end
	end)

	function Window:Destroy()
		if closing then return end
		closing = true
		announce()
		opener.Visible = false
		tween(main, { Size = UDim2.fromOffset(designW, 52) }, 0.3)
		task.delay(0.25, function()
			tween(scale, { Scale = 0.05 }, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		end)
		task.delay(0.52, function() gui:Destroy() end)
	end

	local startInput, startOffset, dragging
	local positionLocked = config.Draggable == false
	local function over(obj, p)
		local at, size = obj.AbsolutePosition, obj.AbsoluteSize
		return p.X >= at.X and p.X <= at.X + size.X and p.Y >= at.Y and p.Y <= at.Y + size.Y
	end
	drag(topbar, function(input)
		local p = input.Position
		if positionLocked or not isOpen or closing or over(searchBox, p) or over(minimize, p) or over(close, p) or over(bell, p) then
			return false
		end
		startInput, startOffset, dragging = p, offset, false
	end, function(input)
		local d = input.Position - startInput
		if not dragging and d.Magnitude < 6 then return end
		dragging = true
		offset = clampOffset(Vector2.new(startOffset.X + d.X, startOffset.Y + d.Y))
		tween(main, { Position = home() }, 0.12, Enum.EasingStyle.Sine)
	end)

	function Window:LockPosition(on)
		positionLocked = on == true
	end

	function Window:SetDimensions(width, height)
		wantWidth, wantHeight = tonumber(width), tonumber(height)
		layout()
	end
	function Window:SetWidth(width)
		self:SetDimensions(width, wantHeight)
	end

	function Window:ResetPosition()
		offset = Vector2.new(0, 0)
		if isOpen then tween(main, { Position = home() }, 0.4) end
	end

	local openInput, openFrom, moved
	drag(opener, function(input)
		openInput, openFrom, moved = input.Position, openerAt, false
	end, function(input)
		local d = input.Position - openInput
		if d.Magnitude > 8 then moved = true end
		if moved then placeOpener(openFrom.X + d.X, openFrom.Y + d.Y) end
	end, function()
		if not moved then Window:SetOpen(true) end
	end)

	connect(minimize.Activated, function() Window:SetOpen(false) end)
	connect(UserInputService.InputBegan, function(input, processed)
		if not processed and not capturing and input.KeyCode == toggleKey then
			Window:SetOpen(not isOpen)
		end
	end)

	local notify = type(config.Notifications) == "table" and config.Notifications or {}
	local PLACES = {
		top = { 1, 0 }, topright = { 1, 0 }, topleft = { 0, 0 }, topmiddle = { 0.5, 0 }, topcenter = { 0.5, 0 },
		bottom = { 1, 1 }, bottomright = { 1, 1 }, below = { 1, 1 }, bottomleft = { 0, 1 },
		bottommiddle = { 0.5, 1 }, bottomcenter = { 0.5, 1 }, belowmiddle = { 0.5, 1 },
	}
	local place = { 1, touch and 0 or 1 }
	local toastWidth = math.clamp(tonumber(notify.Width) or 270, 200, 420)
	local toastList = make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	local toasts = make("Frame", { BackgroundTransparency = 1, ZIndex = 50, Parent = gui }, { toastList })
	toastScale = make("UIScale", { Scale = math.min(fit, 1), Parent = toasts })

	local function arrange()
		local x, y = place[1], place[2]
		toasts.AnchorPoint = Vector2.new(x, y)
		toasts.Position = UDim2.new(x, x == 0 and 12 or x == 1 and -12 or 0, y, y == 0 and 12 or -12)
		toasts.Size = UDim2.new(0, toastWidth, 1, -24)
		toastList.VerticalAlignment = y == 0 and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
	end

	function Window:SetNotificationPosition(value)
		local key = string.gsub(string.lower(tostring(value or "")), "[^%a]", "")
		if not PLACES[key] then return false end
		place = PLACES[key]
		arrange()
		return true
	end
	arrange()
	Window:SetNotificationPosition(notify.Position or config.NotificationPosition)

	local shownToasts = {}
	local toast
	function Window:Notify(opts)
		if closing then return end
		if locked or loadingNow then
			table.insert(waitingToasts, opts)
			if #waitingToasts > 5 then table.remove(waitingToasts, 1) end
			return
		end
		toast(opts)
	end
	local function releaseQueued()
		local queued, held_ = waitingToasts, deferred
		waitingToasts, deferred = {}, {}
		for holder, run in pairs(held_) do
			if holder.Parent then fire(run) end
		end
		for i, item in ipairs(queued) do
			task.delay(0.2 + i * 0.35, function() toast(item) end)
		end
	end
	function toast(opts)
		if closing or not gui.Parent then return end
		opts = type(opts) == "table" and opts or { Title = opts }
		local content = tostring(opts.Content or "")
		table.insert(Window.Notifications, 1, { Title = tostring(opts.Title or "Notice"), Content = content, Type = opts.Type, Time = os.date("%H:%M") })
		if #Window.Notifications > 30 then table.remove(Window.Notifications) end
		Window.Unread = Window.Unread + 1
		if Window.RefreshBell then Window.RefreshBell() end
		local styles = {
			success = { "check", Color3.fromRGB(80, 210, 130) },
			warning = { "alert-triangle", Color3.fromRGB(255, 190, 70) },
			error = { "x", Color3.fromRGB(255, 95, 95) },
		}
		local style = styles[opts.Type or ""]
		local choices = type(opts.Buttons) == "table" and opts.Buttons or {}
		local extra = #choices > 0 and 34 or 0
		local height = 40 + math.clamp(math.ceil(#content / 30), 1, 3) * 16 + extra
		local duration = tonumber(opts.Duration) or tonumber(notify.Duration) or 4
		while #shownToasts >= math.max(1, tonumber(notify.Max) or 4) do table.remove(shownToasts, 1):Destroy() end
		local slot = make("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, Parent = toasts })
		table.insert(shownToasts, slot)
		slot.Destroying:Connect(function()
			local i = table.find(shownToasts, slot)
			if i then table.remove(shownToasts, i) end
		end)
		local function away()
			if place[1] == 0.5 then
				return UDim2.fromOffset(0, place[2] == 0 and -(height + 60) or height + 60)
			end
			return UDim2.fromScale(place[1] == 0 and -1.2 or 1.2, 0)
		end
		local card = button({ Position = away(), Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = theme.Background, ZIndex = 50, Parent = slot }, 12)
		outline(card)
		icon(not blank(opts.Icon) and opts.Icon or style and style[1] or "bell", card, UDim2.fromOffset(12, 12), 18, style and style[2])
		if style then
			local stripe = make("Frame", { Position = UDim2.new(0, 3, 0, 10), Size = UDim2.new(0, 3, 1, -20), BackgroundColor3 = style[2], BorderSizePixel = 0, Parent = card }, { round() })
			noPaint[stripe] = "all"
		end
		text({ Text = opts.Title or "Notice", Font = Enum.Font.BuilderSansBold, Position = UDim2.fromOffset(40, 11), Size = UDim2.new(1, -50, 0, 18), Parent = card })
		text({
			Text = content, TextColor3 = theme.Muted, TextSize = 13, TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(40, 31),
			Size = UDim2.new(1, -50, 1, -36 - extra), Parent = card,
		})
		local timer = make("Frame", { Position = UDim2.new(0, 12, 1, -4), Size = UDim2.new(1, -24, 0, 2), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = card })
		tween(slot, { Size = UDim2.new(1, 0, 0, height) }, 0.3)
		tween(card, { Position = UDim2.fromOffset(0, 0) }, 0.45)
		tween(timer, { Size = UDim2.fromOffset(0, 2) }, duration, Enum.EasingStyle.Linear)
		local gone = false
		local function dismiss()
			if gone then return end
			gone = true
			tween(card, { Position = away() }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			task.delay(0.26, function() tween(slot, { Size = UDim2.new(1, 0, 0, 0) }, 0.25) end)
			task.delay(0.55, function() slot:Destroy() end)
		end
		card.Activated:Connect(dismiss)
		for i, choice in ipairs(choices) do
			local b = button({ Text = choice.Text, TextSize = 13, Position = UDim2.new((i - 1) / #choices, 10, 1, -36), Size = UDim2.new(1 / #choices, -16, 0, 26), ZIndex = 50, Parent = card }, 8)
			b.Activated:Connect(function()
				dismiss()
				fire(choice.Callback)
			end)
		end
		task.delay(duration, dismiss)
	end

	local overlay

	function Window:Popup(opts)
		if closing then return end
		opts = type(opts) == "table" and opts or { Title = opts }
		if loadingNow or locked or (config.StartHidden and not isOpen) then
			table.insert(popupQueue, opts)
			if #popupQueue > 3 then table.remove(popupQueue, 1) end
			return
		end
		self:SetOpen(true)
		if overlay then overlay:Destroy() end
		local shade = button({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 10, Parent = main }, 16)
		overlay = shade
		local box = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(320, opts.Input and 208 or 164), BackgroundColor3 = theme.Background, Parent = shade,
		}, { corner(14) })
		outline(box)
		local boxScale = make("UIScale", { Scale = 0.6, Parent = box })
		tween(shade, { BackgroundTransparency = 0.3 }, 0.25)
		tween(boxScale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
		text({ Text = opts.Title or "Confirm", Font = Enum.Font.BuilderSansBold, TextSize = 16, Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -36, 0, 22), Parent = box })
		text({
			Text = opts.Content or "", TextColor3 = theme.Muted, TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(18, 44),
			Size = UDim2.new(1, -36, 0, opts.Input and 56 or 58), Parent = box,
		})
		local field
		if opts.Input then
			field = make("TextBox", {
				Position = UDim2.fromOffset(18, 108), Size = UDim2.new(1, -36, 0, 36), Text = opts.Default or "",
				PlaceholderText = opts.Placeholder or "Type here", PlaceholderColor3 = theme.Muted,
				TextColor3 = theme.Text, BackgroundColor3 = theme.Element, BorderSizePixel = 0,
				Font = Enum.Font.BuilderSans, TextSize = 15, ClearTextOnFocus = false, Parent = box,
			}, { corner(9) })
		end
		local choices = opts.Buttons or { { Text = "OK" } }
		local used = false
		for i, choice in ipairs(choices) do
			local primary = i == #choices
			local base = primary and theme.Accent or theme.Element
			local b = button({
				Text = choice.Text, Position = UDim2.new((i - 1) / #choices, 9, 1, -52),
				Size = UDim2.new(1 / #choices, -18, 0, 38), BackgroundColor3 = base,
				TextColor3 = primary and theme.OnAccent or theme.Text, Parent = box,
			})
			lively(b, primary and "Accent" or "Element", primary and "Muted" or "Hover")
			b.Activated:Connect(function()
				if used then return end
				used = true
				tween(shade, { BackgroundTransparency = 1 }, 0.2)
				tween(boxScale, { Scale = 0 }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				task.delay(0.22, function()
					shade:Destroy()
					fire(choice.Callback, field and field.Text)
					if #popupQueue > 0 then
						local waiting = table.remove(popupQueue, 1)
						task.delay(0.15, function() Window:Popup(waiting) end)
					end
				end)
			end)
		end
	end

	function Window:Prompt(opts)
		self:Popup({
			Title = opts.Title, Content = opts.Content, Input = true,
			Placeholder = opts.Placeholder, Default = opts.Default,
			Buttons = { { Text = "Cancel" }, { Text = "OK", Callback = opts.Callback } },
		})
	end

	connect(close.Activated, function()
		Window:Popup({
			Title = "Close " .. title .. "?",
			Content = "This unloads the menu. Use the minus button to hide it instead.",
			Buttons = { { Text = "Cancel" }, { Text = "Close", Callback = function() Window:Destroy() end } },
		})
	end)

	local function placeTabs()
		local ordered = {}
		for _, t in ipairs(tabs) do table.insert(ordered, t) end
		for _, c in ipairs(categories) do table.insert(ordered, c) end
		table.sort(ordered, function(a, b) return a.order < b.order end)
		local y = 10
		for _, item in ipairs(ordered) do
			if item.hidden then
			elseif item.button then
				item.y = y
				item.button.Position = UDim2.fromOffset(8, y)
				y = y + ROW + 6
			else
				item.label.Position = UDim2.fromOffset(14, y)
				y = y + 24
			end
		end
		sidebar.CanvasSize = UDim2.fromOffset(0, y + 6)
		if current then indicator.Position = UDim2.fromOffset(8, current.y) end
	end

	function Window:Category(value)
		sideCount = sideCount + 1
		local label = text({ Text = tostring(value or ""), TextColor3 = theme.Muted, TextSize = 12, Size = UDim2.fromOffset(130, 20), Parent = sidebar })
		table.insert(categories, { order = sideCount, label = label })
		placeTabs()
		layout()
	end

	local function selectTab(tab)
		local changed = current ~= tab
		current = tab
		tween(indicator, { Position = UDim2.fromOffset(8, tab.y) }, 0.35)
		for _, t in ipairs(tabs) do
			local on = t == tab
			t.page.Visible = on
			tween(t.label, { TextColor3 = on and theme.Text or theme.Muted }, 0.25)
			tween(t.icon, { ImageColor3 = on and theme.Text or theme.Muted }, 0.25)
			if on and changed then
				tween(t.icon, { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(0, 10, 0.5, -12) }, 0.14)
				task.delay(0.15, function()
					tween(t.icon, { Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, 12, 0.5, -10) }, 0.25, Enum.EasingStyle.Back)
				end)
			end
		end
		applySearch()
		task.delay(0.5, tab.measure)
		if changed then
			emit("TabChanged", tab.label.Text)
			for _, fn in ipairs(tab.selected or {}) do fire(fn) end
			tab.page.Position = UDim2.fromOffset(sideW + 1, 77)
			tween(tab.page, { Position = UDim2.fromOffset(sideW + 1, 53) }, 0.35)
		end
	end

	function Window:Tab(name, iconName, sortOrder)
		local about, tabTier
		if type(name) == "table" then
			local o = name
			name, iconName, sortOrder, about = o.Name or "Tab", o.Icon, o.Order, o.Description
			tabTier = o.Tier
		elseif type(sortOrder) == "table" then
			about, sortOrder = sortOrder.Description, sortOrder.Order
		end
		name = tostring(name or "Tab")
		local tabButton = button({ BackgroundTransparency = 1, ZIndex = 2, Parent = sidebar })
		local list = make("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder })
		if not sortOrder then sideCount = sideCount + 1 end
		local tab = {
			builtin = (sortOrder or 0) >= 996,
			order = sortOrder or sideCount, y = 10, button = tabButton,
			icon = icon(blank(iconName) and "circle" or iconName, tabButton, UDim2.new(0, 12, 0.5, -10), 20, theme.Muted),
			label = text({ Text = name, TextColor3 = theme.Muted, Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -44, 1, 0), Parent = tabButton }),
			page = make("ScrollingFrame", {
				BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
				ScrollBarImageColor3 = theme.Muted, ScrollingDirection = Enum.ScrollingDirection.Y,
				CanvasSize = UDim2.new(), Visible = false, ElasticBehavior = Enum.ElasticBehavior.Always, Parent = main,
			}, {
				list,
				make("UIPadding", {
					PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
				}),
			}),
		}
		local page = tab.page
		function tab.measure()
			local height = 16
			for holder, r in pairs(records) do
				if r.tab == tab and holder.Visible then height = height + holder.Size.Y.Offset + 7 end
			end
			page.CanvasSize = UDim2.fromOffset(0, height)
		end
		list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(tab.measure)
		tab.tier = tabTier
		table.insert(tabs, tab)
		connect(tabButton.Activated, function() selectTab(tab) end)
		placeTabs()
		layout()
		if not current or (current.builtin and not tab.builtin) then selectTab(tab) else selectTab(current) end

		local Tab = {}
		local order = 0
		local function prepare(options)
			local o = table.clone(options or {})
			o.Name = tostring(o.Name or "")
			o.Desc = o.Desc or o.Description
			return o
		end
		function Tab:OnSelected(fn)
			tab.selected = tab.selected or {}
			table.insert(tab.selected, fn)
		end
		local slideDrag
		local section
		local group
		local badge = text({ Text = "", Visible = false, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0, BackgroundColor3 = theme.Stroke, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(20, 14), ZIndex = 3, Parent = tabButton })
		make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = badge })

		function Tab:Select() selectTab(tab) end
		function Tab:SetName(value) tab.label.Text = tostring(value or "") end
		function Tab:SetIcon(value) tab.icon.Image = assetUrl(value) end
		function Tab:SetBadge(value)
			badge.Visible = value ~= nil
			badge.Text = value ~= nil and tostring(value) or ""
		end

		local function row(height, class)
			order = order + 1
			local holder = make(class or "Frame", {
				Size = UDim2.new(1, 0, 0, height or ROW), BackgroundColor3 = theme.Element,
				BorderSizePixel = 0, LayoutOrder = order, ClipsDescendants = true, Parent = page,
			}, { corner(10) })
			if class == "TextButton" then
				holder.Text = ""
				holder.AutoButtonColor = false
				lively(holder)
			end
			records[holder] = { name = "", shown = true, tab = tab, section = section, group = group }
			if (height or ROW) > 30 then
				local edge = make("UIStroke", { Color = theme.Stroke, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = holder })
				holder.MouseEnter:Connect(function() tween(edge, { Transparency = 0 }, 0.2) end)
				holder.MouseLeave:Connect(function() tween(edge, { Transparency = 0.45 }, 0.3) end)
			end
			return holder
		end

		local function tall(opts)
			return not blank(opts.Desc) and 16 or 0
		end

		local function finish(api, holder, label, opts)
			local cover
			function api:SetLocked(on, reason)
				if not records[holder] then return end
				records[holder].locked = on == true
				if cover then cover:Destroy(); cover = nil end
				if on then
					cover = make("TextButton", {
						Text = reason or "Locked", AutoButtonColor = false, BorderSizePixel = 0,
						BackgroundColor3 = theme.Background, BackgroundTransparency = 0.12,
						TextColor3 = theme.Muted, Font = Enum.Font.BuilderSansMedium, TextSize = 14,
						Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = holder,
					}, { corner(8) })
				end
			end
			function api:SetEnabled(on)
				self:SetLocked(on == false, "Disabled")
			end
			function api:SetVisible(v)
				if records[holder] then records[holder].shown = v; applySearch() end
			end
			function api:SetName(n)
				if records[holder] then records[holder].name = tostring(n or ""); if label and label.ClassName == "TextLabel" then label.Text = tostring(n or "") end end
			end
			function api:Destroy()
				records[holder] = nil
				if opts.Flag then flags[opts.Flag] = nil end
				holder:Destroy()
			end
			if opts.Flag then flags[opts.Flag] = api end
			local original, watchers = opts.Callback, {}
			opts.Callback = function(...)
				if locked then
					local args = table.pack(...)
					deferred[holder] = function() opts.Callback(table.unpack(args, 1, args.n)) end
					return
				end
				if records[holder] and not allowed(records[holder].tier) then return end
				for _, watcher in ipairs(watchers) do fire(watcher, ...) end
				if opts.Flag then emit("FlagChanged", opts.Flag, ...) end
				if original then original(...) end
			end
			function api:OnChanged(fn) table.insert(watchers, fn) end
			local record = records[holder]
			if record then
				record.api = api
				record.tier = not opts.NoTier and (opts.Tier or tab.tier) or nil
			end
			local default = api.Get and api.Get()
			function api:GetName() return records[holder] and records[holder].name end
			function api:GetHolder() return holder end
			function api:Fire(...) fire(opts.Callback, ...) end
			function api:SetCallback(fn) original = fn end
			function api:Reset()
				if api.Set and default ~= nil then api:Set(default) end
			end
			function api:Flash()
				local flash = make("UIStroke", { Color = theme.Accent, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = holder })
				tween(flash, { Transparency = 1 }, 1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				task.delay(1.3, function() flash:Destroy() end)
			end

			local floating
			function api:SetShortcut(on)
				if floating then floating:Destroy(); floating = nil end
				if not on then return end
				shortcutCount = shortcutCount + 1
				local s = screenSize()
				floating = button({ Position = UDim2.fromOffset(s.X - 68, 70 + ((shortcutCount - 1) % 5) * 62), Size = UDim2.fromOffset(54, 54), BackgroundColor3 = theme.Background, Parent = gui }, 27)
				local ring = outline(floating)
				local me_ = floating
				floaters[me_] = true
				me_.Visible = not locked
				me_.Destroying:Connect(function() floaters[me_] = nil end)
				ring.Thickness = 2
				local face
				if not blank(opts.Icon) then
					face = icon(opts.Icon, floating, UDim2.fromOffset(16, 16), 22)
				else
					face = text({ Text = string.upper(string.sub(opts.Name ~= "" and opts.Name or "GO", 1, 2)), Font = Enum.Font.BuilderSansBold, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = floating })
				end
				local function paintState()
					if not floating then return end
					local active = api.Get and api.Get() == true
					ring.Color = active and theme.Accent or theme.Stroke
					floating.BackgroundColor3 = active and theme.Accent or theme.Background
					local color = active and theme.OnAccent or theme.Text
					if face.ClassName == "ImageLabel" then face.ImageColor3 = color else face.TextColor3 = color end
				end
				paintState()
				table.insert(watchers, paintState)
				local me, start, from, moved = floating, nil, nil, false
				drag(me, function(input)
					start, from, moved = input.Position, me.Position, false
				end, function(input)
					local d = input.Position - start
					if d.Magnitude > 8 then moved = true end
					if moved then
						local area = screenSize()
						me.Position = UDim2.fromOffset(math.clamp(from.X.Offset + d.X, 0, math.max(0, area.X - 54)), math.clamp(from.Y.Offset + d.Y, 0, math.max(0, area.Y - 54)))
					end
				end, function()
					if moved or locked or (records[holder] and records[holder].locked) then return end
					if api.Get and type(api.Get()) == "boolean" then api:Set(not api.Get()) else api:Fire() end
					paintState()
				end)
			end
			local oldDestroy = api.Destroy
			function api:Destroy()
				api:SetShortcut(false)
				oldDestroy(api)
			end
			if opts.Shortcut then api:SetShortcut(true) end
			if record and not allowed(record.tier) then api:SetLocked(true, record.tier .. " only") end
			if not blank(opts.Tooltip) and not touch then
				local tipText = tostring(opts.Tooltip)
				holder.Destroying:Connect(hideTip)
				holder.MouseEnter:Connect(function()
					hideTip()
					local at, area = holder.AbsolutePosition, holder.AbsoluteSize
					activeTip = make("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(at.X + area.X / 2, at.Y - 4),
						Size = UDim2.fromOffset(math.clamp(#tipText * 7 + 24, 80, 320), 28), BackgroundColor3 = theme.Accent,
						TextColor3 = theme.OnAccent, Text = tipText, Font = Enum.Font.BuilderSansMedium, TextSize = 13,
						BorderSizePixel = 0, ZIndex = 30, Parent = gui,
					}, { corner(8) })
				end)
				holder.MouseLeave:Connect(hideTip)
			end
			return api
		end

		local function heading(holder, opts, width)
			local x = 14
			if not blank(opts.Icon) then
				icon(opts.Icon, holder, UDim2.fromOffset(12, (ROW + tall(opts) - 18) / 2), 18)
				x = 40
			end
			local record = records[holder] or records[holder.Parent]
			record.name = opts.Name
			if not blank(opts.Desc) then
				text({ Text = opts.Desc, TextColor3 = theme.Muted, TextSize = 12, Position = UDim2.fromOffset(x, 25), Size = UDim2.new(width or 0.6, -x, 0, 16), Parent = holder })
			end
			return text({
				Text = opts.Name, Position = UDim2.fromOffset(x, not blank(opts.Desc) and 6 or 0),
				Size = UDim2.new(width or 0.6, -x, 0, not blank(opts.Desc) and 20 or ROW), Parent = holder,
			})
		end

		function Tab:Section(str)
			local about_
			if type(str) == "table" then str, about_ = str.Name or "Section", str.Description end
			local sectionHandle
			section = nil
			local holder = row(not blank(about_) and 46 or 28, "TextButton")
			holder.BackgroundTransparency = 1
			str = tostring(str or "")
			records[holder].name = str
			local caption = text({ Text = str, Font = Enum.Font.BuilderSansBold, TextSize = 15, Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -30, 0, 28), Parent = holder })
			if not blank(about_) then
				text({ Text = about_, TextColor3 = theme.Muted, TextSize = 12, Position = UDim2.fromOffset(2, 26), Size = UDim2.new(1, -30, 0, 16), Parent = holder })
			end
			local state = { closed = false, arrow = icon("chevron-down", holder, UDim2.new(1, -22, 0.5, -7), 14, theme.Muted) }
			connect(holder.Activated, function()
				state.closed = not state.closed
				tween(state.arrow, { Rotation = state.closed and -90 or 0 }, 0.25)
				applySearch()
			end)
			sectionHandle = finish({}, holder, caption, { NoTier = true })
			section = state
			return sectionHandle
		end

		function Tab:Paragraph(opts)
			opts = prepare(opts)
			local body = tostring(opts.Content or "")
			local lines = math.clamp(math.ceil(#body / 40), 1, 14)
			local holder = row(38 + lines * 16)
			records[holder].name = tostring(opts.Title or "")
			local titleText = text({ Text = opts.Title, Font = Enum.Font.BuilderSansBold, Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 16), Parent = holder })
			local label = text({
				Text = body, TextColor3 = theme.Muted, TextSize = 13, TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(14, 30),
				Size = UDim2.new(1, -28, 1, -36), Parent = holder,
			})
			return finish({ Set = function(_, v)
				v = tostring(v)
				label.Text = v
				holder.Size = UDim2.new(1, 0, 0, 38 + math.clamp(math.ceil(#v / 40), 1, 14) * 16)
			end }, holder, titleText, {})
		end

		function Tab:Stat(opts)
			opts = prepare(opts)
			local holder = row(ROW + tall(opts))
			local name = heading(holder, opts, 0.5)
			local value = text({
				Text = tostring(opts.Value or "..."), TextColor3 = theme.Muted,
				TextXAlignment = Enum.TextXAlignment.Right,
				Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.5, -14, 1, 0), Parent = holder,
			})
			return finish({ Set = function(_, v) value.Text = tostring(v) end }, holder, name, opts)
		end

		function Tab:Button(opts)
			opts = prepare(opts)
			local holder = row(ROW + tall(opts), "TextButton")
			local name = heading(holder, opts, 1)
			local mark = icon("chevron-right", holder, UDim2.new(1, -28, 0.5, -7), 14, theme.Muted)
			local waiting = text({ Text = "", TextSize = 13, TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -54, 0, 0), Size = UDim2.new(0, 42, 1, 0), Parent = holder })
			local tints = {
				Primary = { Color3.fromRGB(253, 178, 208), Color3.fromRGB(150, 100, 218) },
				Danger = { Color3.fromRGB(255, 80, 80), Color3.fromRGB(190, 40, 60) },
				Success = { Color3.fromRGB(90, 220, 150), Color3.fromRGB(30, 140, 110) },
			}
			local tint
			local function paintStyle(style)
				if tint then tint:Destroy(); tint = nil end
				local colors = tints[style or ""]
				if not colors then return end
				tint = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 0, Parent = holder }, {
					corner(10), make("UIGradient", { Color = ColorSequence.new(colors[1], colors[2]) }),
				})
				noPaint[tint] = "all"
			end
			paintStyle(opts.Style)

			local busy, coolUntil = false, 0
			local cooldown = tonumber(opts.Cooldown) or 0
			local function rest()
				mark.Visible = true
				waiting.Text = ""
				mark.Rotation = 0
				mark.Image = assetUrl("chevron-right")
			end
			local function startCooldown()
				if cooldown <= 0 then return end
				coolUntil = os.clock() + cooldown
				mark.Visible = false
				task.spawn(function()
					while holder.Parent and os.clock() < coolUntil do
						waiting.Text = math.ceil(coolUntil - os.clock()) .. "s"
						task.wait(0.2)
					end
					if holder.Parent and not busy then rest() end
				end)
			end
			local function press()
				local record = records[holder]
				if not record or record.locked or busy or os.clock() < coolUntil then return end
				busy = true
				mark.Visible = true
				mark.Image = assetUrl("repeat")
				local spin
				spin = RunService.Heartbeat:Connect(function(dt)
					if not holder.Parent then spin:Disconnect() return end
					mark.Rotation = (mark.Rotation + dt * 360) % 360
				end)
				fire(function()
					local ran, problem = pcall(opts.Callback)
					busy = false
					spin:Disconnect()
					if holder.Parent then
						mark.Rotation = 0
						mark.Image = assetUrl(ran and "check" or "x")
						task.delay(0.8, function()
							if holder.Parent and not busy and os.clock() >= coolUntil then rest() end
						end)
						startCooldown()
					end
					if not ran then error(problem, 0) end
				end)
			end

			if opts.Hold then
				local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = theme.Accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = holder }, { corner(8) })
				local held_, start = 0, nil
				local function release()
					held_ = held_ + 1
					tween(fill, { Size = UDim2.fromScale(0, 1) }, 0.2)
				end
				drag(holder, function(input)
					if records[holder] and records[holder].locked then return false end
					held_ = held_ + 1
					local mine = held_
					start = input.Position
					tween(fill, { Size = UDim2.fromScale(1, 1) }, opts.Hold, Enum.EasingStyle.Linear)
					task.delay(opts.Hold, function()
						if held_ == mine then
							release()
							press()
						end
					end)
				end, function(input)
					if (input.Position - start).Magnitude > 12 then release() end
				end, release)
			end
			connect(holder.Activated, function()
				if opts.Hold then return end
				if opts.Confirm then
					local record = records[holder]
					if not record or record.locked or busy or os.clock() < coolUntil then return end
					Window:Popup({ Title = opts.Name ~= "" and opts.Name or "Confirm", Content = opts.Confirm, Buttons = {
						{ Text = "Cancel" }, { Text = "Confirm", Callback = press },
					} })
				else
					press()
				end
			end)
			local api = {}
			function api:Press() press() end
			function api:SetStyle(style) paintStyle(style) end
			function api:SetCooldown(seconds) cooldown = tonumber(seconds) or 0 end
			return finish(api, holder, name, opts)
		end

		function Tab:Toggle(opts)
			opts = prepare(opts)
			local holder = row(ROW + tall(opts), "TextButton")
			local name = heading(holder, opts, 0.75)
			local state = opts.Default == true
			local pill = make("Frame", { Position = UDim2.new(1, -56, 0.5, -11), Size = UDim2.fromOffset(44, 22), BorderSizePixel = 0, Parent = holder }, { round() })
			local knob = make("Frame", { Size = UDim2.fromOffset(16, 16), BorderSizePixel = 0, Parent = pill }, { round() })
			local function render()
				tween(pill, { BackgroundColor3 = state and theme.Accent or theme.Stroke }, 0.25)
				tween(knob, {
					Position = UDim2.fromOffset(state and 25 or 3, 3),
					BackgroundColor3 = state and theme.OnAccent or theme.Text,
				}, 0.3, Enum.EasingStyle.Back)
			end
			render()
			local api = {}
			function api:Set(v)
				state = v == true
				render()
				fire(opts.Callback, state)
			end
			function api.Get() return state end
			connect(holder.Activated, function() api:Set(not state) end)
			local key = opts.Keybind
			if key and not touch then
				local chip = text({ Text = key.Name, TextSize = 12, TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0, BackgroundColor3 = theme.Background, Position = UDim2.new(1, -104, 0.5, -10), Size = UDim2.fromOffset(42, 20), Parent = holder })
				make("UICorner", { CornerRadius = UDim.new(0, 6), Parent = chip })
				function api:SetKeybind(value)
					key = value
					chip.Text = value and value.Name or "None"
				end
				connect(UserInputService.InputBegan, function(input, processed)
					local record = records[holder]
					if record and key and input.KeyCode == key and not processed and not capturing and not locked and not record.locked then
						api:Set(not state)
					end
				end)
			end
			return finish(api, holder, name, opts)
		end

		function Tab:Slider(opts)
			opts = prepare(opts)
			local min, max, step = bounds(opts, 100)
			local value = math.clamp(tonumber(opts.Default) or min, min, max)
			local holder = row(ROW + 20 + tall(opts))
			local name = heading(holder, opts, 0.7)
			local readout = text({ TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -94, 0, 0), Size = UDim2.fromOffset(80, ROW), Parent = holder })
			local bar = make("Frame", { Position = UDim2.new(0, 16, 1, -15), Size = UDim2.new(1, -32, 0, 5), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = holder }, { round() })
			local fill = make("Frame", { BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = bar }, { round() })
			local knob = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(13, 13), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = bar }, { round() })
			local hit = make("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.new(0, 8, 1, -28), Size = UDim2.new(1, -16, 0, 28), Parent = holder })
			local function render()
				local alpha = max > min and (value - min) / (max - min) or 0
				tween(fill, { Size = UDim2.fromScale(alpha, 1) }, 0.12)
				tween(knob, { Position = UDim2.fromScale(alpha, 0.5) }, 0.12)
				readout.Text = tostring(math.floor(value * 1000 + 0.5) / 1000) .. (opts.Suffix or "")
			end
			render()
			local api = {}
			function api:Set(v)
				v = tonumber(v)
				if not v then return end
				v = math.clamp(min + math.floor((v - min) / step + 0.5) * step, min, max)
				if v ~= value then
					value = v
					render()
					fire(opts.Callback, value)
				end
			end
			function api:Get() return value end
			slideDrag(holder, hit, bar, function()
				tween(knob, { Size = UDim2.fromOffset(19, 19) }, 0.2, Enum.EasingStyle.Back)
			end, function(alpha)
				api:Set(min + (max - min) * alpha)
			end, function()
				tween(knob, { Size = UDim2.fromOffset(13, 13) }, 0.2)
			end)
			return finish(api, holder, name, opts)
		end

		function Tab:Dropdown(opts)
			opts = prepare(opts)
			local multi = opts.Multi == true
			local H = ROW + tall(opts)
			local holder = row(H)
			local header = button({ Size = UDim2.new(1, 0, 0, H), Parent = holder })
			lively(header)
			local name = heading(header, opts, 0.5)
			local shown = text({
				TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Right,
				Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.5, -38, 1, 0), Parent = header,
			})
			local arrow = icon("chevron-down", header, UDim2.new(1, -30, 0.5, -8), 16, theme.Muted)
			local list = make("ScrollingFrame", {
				Position = UDim2.fromOffset(6, H + 4), BackgroundTransparency = 1, BorderSizePixel = 0,
				ScrollBarThickness = 2, CanvasSize = UDim2.new(), Parent = holder,
			}, { make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })

			local options, chosen, marks, open = {}, {}, {}, false
			local rows, render = {}, nil
			local find = make("TextBox", {
				Position = UDim2.fromOffset(6, H + 4), Size = UDim2.new(1, -12, 0, ROW - 10), Text = "",
				PlaceholderText = "Search options", PlaceholderColor3 = theme.Muted, TextColor3 = theme.Text,
				BackgroundColor3 = theme.Background, BorderSizePixel = 0, Font = Enum.Font.BuilderSans,
				TextSize = 14, ClearTextOnFocus = false, Visible = false, Parent = holder,
			}, { corner(8) })
			local function value()
				local result = {}
				for _, o in ipairs(options) do
					if chosen[o] then table.insert(result, o) end
				end
				if multi then return result end
				return result[1]
			end
			function render()
				local names = {}
				for _, o in ipairs(options) do
					if chosen[o] then table.insert(names, tostring(o)) end
					if marks[o] then tween(marks[o], { ImageTransparency = chosen[o] and 0 or 1 }, 0.2) end
				end
				shown.Text = #names > 0 and table.concat(names, ", ") or "None"
				local searching = opts.Search or #options > 6
				local extra = searching and ROW - 6 or 0
				local q, visible = string.lower(find.Text), 0
				for option, button_ in pairs(rows) do
					button_.Visible = q == "" or string.find(string.lower(tostring(option)), q, 1, true) ~= nil
					if button_.Visible then visible = visible + 1 end
				end
				local listHeight = math.min(#options * (ROW - 2), 140)
				find.Visible = searching
				list.Position = UDim2.fromOffset(6, H + 4 + extra)
				list.Size = UDim2.new(1, -12, 0, listHeight)
				list.CanvasSize = UDim2.fromOffset(0, visible * (ROW - 2))
				tween(holder, { Size = UDim2.new(1, 0, 0, open and H + extra + listHeight + 8 or H) }, 0.3)
				tween(arrow, { Rotation = open and 180 or 0 }, 0.3)
			end

			local api = {}
			function api:Set(v)
				chosen = {}
				if multi then
					for _, o in ipairs(type(v) == "table" and v or { v }) do chosen[o] = true end
				elseif v ~= nil then
					chosen[v] = true
				end
				render()
				fire(opts.Callback, value())
			end
			function api:Get() return value() end
			function api:Refresh(newOptions)
				options, marks, rows = type(newOptions) == "table" and newOptions or {}, {}, {}
				for _, child in ipairs(list:GetChildren()) do
					if child:IsA("TextButton") then child:Destroy() end
				end
				for i, option in ipairs(options) do
					local b = button({ LayoutOrder = i, BackgroundColor3 = theme.Background, Size = UDim2.new(1, -4, 0, ROW - 6), Parent = list }, 8)
					lively(b, "Background")
					text({ Text = tostring(option), Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -42, 1, 0), Parent = b })
					rows[option] = b
					marks[option] = icon("check", b, UDim2.new(1, -26, 0.5, -7), 14)
					b.Activated:Connect(function()
						if multi then
							chosen[option] = not chosen[option] or nil
						else
							chosen, open = { [option] = true }, false
						end
						render()
						fire(opts.Callback, value())
					end)
				end
				render()
			end

			if multi then
				local start = opts.Default
				for _, o in ipairs(type(start) == "table" and start or { start }) do chosen[o] = true end
			elseif opts.Default ~= nil then
				chosen[opts.Default] = true
			end
			api:Refresh(opts.Options)
			connect(find:GetPropertyChangedSignal("Text"), function() render() end)
			connect(header.Activated, function()
				open = not open
				render()
			end)
			return finish(api, holder, name, opts)
		end

		function Tab:Textbox(opts)
			opts = prepare(opts)
			local holder = row(ROW + tall(opts))
			local name = heading(holder, opts, 0.45)
			local box = make("TextBox", {
				Position = UDim2.new(0.45, 0, 0, 6), Size = UDim2.new(0.55, -8, 1, -12),
				BackgroundColor3 = theme.Background, TextColor3 = theme.Text,
				PlaceholderText = opts.Placeholder or "Type here", PlaceholderColor3 = theme.Muted,
				Text = tostring(opts.Default or ""), Font = Enum.Font.BuilderSans, TextSize = 14,
				ClearTextOnFocus = false, ClipsDescendants = true, Parent = holder,
			}, { corner(8) })
			local edge = outline(box)
			connect(box.Focused, function() tween(edge, { Color = theme.Accent }) end)
			connect(box.FocusLost, function(enter)
				tween(edge, { Color = theme.Stroke })
				fire(opts.Callback, box.Text, enter)
			end)
			return finish({
				Get = function() return box.Text end,
				Set = function(_, v) box.Text = v == nil and "" or tostring(v); fire(opts.Callback, box.Text, false) end,
			}, holder, name, opts)
		end

		function Tab:Keybind(opts)
			opts = prepare(opts)
			local holder = row(ROW + tall(opts))
			local name = heading(holder, opts, 0.6)
			local function toKey(value)
				if type(value) == "string" then
					local ran, code = pcall(function() return Enum.KeyCode[value] end)
					return ran and code or nil
				end
				return value
			end
			local key, listening = toKey(opts.Default), false
			local function label()
				if touch then return "Tap to run" end
				return key and key.Name or "None"
			end
			local b = button({
				Text = label(), BackgroundColor3 = theme.Background, TextSize = 13,
				Position = UDim2.new(1, -112, 0, 6), Size = UDim2.new(0, 104, 1, -12), Parent = holder,
			}, 8)
			lively(b, "Background")
			connect(b.Activated, function()
				if touch then
					fire(opts.Callback, key)
				else
					listening, capturing = true, true
					b.Text = "Press a key"
				end
			end)
			connect(UserInputService.InputBegan, function(input, processed)
				if not holder.Parent then return end
				if listening and input.UserInputType == Enum.UserInputType.Keyboard then
					listening, capturing = false, false
					key = input.KeyCode ~= Enum.KeyCode.Backspace and input.KeyCode or nil
					b.Text = label()
					fire(opts.Changed, key)
				elseif not processed and not capturing and not locked and key and input.KeyCode == key then
					fire(opts.Callback, key)
				end
			end)
			return finish({
				Get = function() return key end,
				Set = function(_, v) key = toKey(v); b.Text = label(); fire(opts.Changed, key) end,
			}, holder, name, opts)
		end

		function Tab:Divider(options)
			local o = type(options) == "table" and options or { Text = options }
			local words = not blank(o.Text) and tostring(o.Text) or nil
			local style = o.Style or "Line"
			local holder = row(words and 22 or 10)
			holder.BackgroundTransparency = 1
			records[holder].name = words or ""
			local function piece(position, size)
				if style == "Dots" then
					local strip = make("Frame", { Position = position, Size = size, BackgroundTransparency = 1, Parent = holder })
					for i = 0, 9 do
						make("Frame", { Position = UDim2.new(i / 9, -1, 0, -1), Size = UDim2.fromOffset(3, 3), BackgroundColor3 = theme.Muted, BorderSizePixel = 0, Parent = strip }, { round() })
					end
					return
				end
				local line = make("Frame", { Position = position, Size = size, BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = holder })
				if style == "Glow" then
					line.BackgroundColor3 = Color3.new(1, 1, 1)
					line.Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 2)
					noPaint[line] = "all"
					make("UIGradient", {
						Color = ColorSequence.new(Color3.fromRGB(253, 178, 208), Color3.fromRGB(150, 100, 218)),
						Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }),
						Parent = line,
					})
				end
			end
			local caption
			if words then
				local half = math.min(#words * 4 + 10, 110)
				caption = text({ Text = words, TextSize = 13, TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0.5, -half, 0, 0), Size = UDim2.new(0, half * 2, 1, 0), Parent = holder })
				piece(UDim2.new(0, 0, 0.5, 0), UDim2.new(0.5, -half - 4, 0, 1))
				piece(UDim2.new(0.5, half + 4, 0.5, 0), UDim2.new(0.5, -half - 4, 0, 1))
			else
				piece(UDim2.new(0, 0, 0.5, 0), UDim2.new(1, 0, 0, 1))
			end
			return finish({}, holder, caption, { NoTier = true })
		end

		function Tab:Spacer(height)
			local holder = row(math.clamp(tonumber(height) or 12, 2, 200))
			holder.BackgroundTransparency = 1
			return finish({}, holder, nil, { NoTier = true })
		end

		function Tab:Progress(opts)
			opts = prepare(opts)
			local holder = row(ROW + 14 + tall(opts))
			local name = heading(holder, opts, 0.7)
			local readout = text({ TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -94, 0, 0), Size = UDim2.fromOffset(80, ROW), Parent = holder })
			local bar = make("Frame", { Position = UDim2.new(0, 14, 1, -13), Size = UDim2.new(1, -28, 0, 6), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = holder }, { round() })
			local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = bar }, { round() })
			local value = 0
			local api = {}
			function api:Set(v)
				v = tonumber(v)
				if not v then return end
				value = math.clamp(v, 0, 100)
				tween(fill, { Size = UDim2.fromScale(value / 100, 1) }, 0.4)
				readout.Text = math.floor(value + 0.5) .. "%"
			end
			function api:Get() return value end
			api:Set(opts.Value or 0)
			return finish(api, holder, name, opts)
		end

		function Tab:Segmented(opts)
			opts = prepare(opts)
			local options = opts.Options or {}
			local count = math.max(#options, 1)
			local holder = row(ROW * 2 - 4 + tall(opts))
			local name = heading(holder, opts, 1)
			local strip = make("Frame", { Position = UDim2.new(0, 10, 1, -ROW + 2), Size = UDim2.new(1, -20, 0, ROW - 10), BackgroundColor3 = theme.Background, BorderSizePixel = 0, Parent = holder }, { corner(9) })
			local pill = make("Frame", { Size = UDim2.new(1 / count, -6, 1, -6), Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = strip }, { corner(7) })
			local selected, labels = opts.Default or options[1], {}
			local function render()
				for i, option in ipairs(options) do
					local on = option == selected
					if on then tween(pill, { Position = UDim2.new((i - 1) / count, 3, 0, 3) }, 0.3) end
					tween(labels[i], { TextColor3 = on and theme.OnAccent or theme.Muted }, 0.2)
				end
			end
			local api = {}
			function api:Set(v)
				if not table.find(options, v) then return end
				selected = v
				render()
				fire(opts.Callback, v)
			end
			function api:Get() return selected end
			for i, option in ipairs(options) do
				local b = make("TextButton", {
					Text = tostring(option), BackgroundTransparency = 1, Font = Enum.Font.BuilderSansMedium,
					TextSize = 13, TextColor3 = theme.Muted, ZIndex = 2,
					Position = UDim2.fromScale((i - 1) / count, 0), Size = UDim2.fromScale(1 / count, 1), Parent = strip,
				})
				labels[i] = b
				connect(b.Activated, function() api:Set(option) end)
			end
			render()
			return finish(api, holder, name, opts)
		end

		function Tab:ColorPicker(opts)
			opts = prepare(opts)
			local H = ROW + tall(opts)
			local holder = row(H)
			local header = button({ Size = UDim2.new(1, 0, 0, H), Parent = holder })
			lively(header)
			local name = heading(header, opts, 0.7)
			local swatch = make("Frame", { Position = UDim2.new(1, -50, 0.5, -11), Size = UDim2.fromOffset(36, 22), BorderSizePixel = 0, Parent = header }, { corner(7) })
			outline(swatch)
			noPaint[swatch] = "all"

			local function area(y, height)
				return make("TextButton", {
					Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1),
					Position = UDim2.fromOffset(12, H + y), Size = UDim2.new(1, -24, 0, height), Parent = holder,
				}, { corner(7) })
			end
			local square = area(6, 110)
			noPaint[square] = "all"
			local function shade(color, rotation, from, to)
				make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BorderSizePixel = 0, Parent = square }, {
					corner(7), make("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new(from, to) }),
				})
			end
			shade(Color3.new(1, 1, 1), 0, 0, 1)
			shade(Color3.new(0, 0, 0), 90, 1, 0)
			local cursor = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, ZIndex = 3, Parent = square }, { round() })
			make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Parent = cursor })

			local hueBar = area(124, 16)
			noPaint[hueBar] = "all"
			local keys = {}
			for i = 0, 6 do
				table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
			end
			make("UIGradient", { Color = ColorSequence.new(keys), Parent = hueBar })
			local marker = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 22), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = hueBar }, { round() })
			make("UIStroke", { Color = Color3.new(0, 0, 0), Parent = marker })

			local hex = make("TextBox", {
				Position = UDim2.fromOffset(12, H + 148), Size = UDim2.new(1, -24, 0, 30),
				BackgroundColor3 = theme.Background, BorderSizePixel = 0, TextColor3 = theme.Text,
				Font = Enum.Font.Code, TextSize = 14, ClearTextOnFocus = false, Parent = holder,
			}, { corner(8) })

			local h, s, v = (typeof(opts.Default) == "Color3" and opts.Default or Color3.new(1, 1, 1)):ToHSV()
			local open = false
			local function render(notify)
				local color = Color3.fromHSV(h, s, v)
				swatch.BackgroundColor3 = color
				square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				cursor.Position = UDim2.fromScale(s, 1 - v)
				marker.Position = UDim2.fromScale(h, 0.5)
				hex.Text = "#" .. string.upper(color:ToHex())
				if notify then fire(opts.Callback, color) end
			end
			render(false)

			local function alpha(input, target, axis)
				return math.clamp((input.Position[axis] - target.AbsolutePosition[axis]) / math.max(target.AbsoluteSize[axis], 1), 0, 1)
			end
			local function dragger(target, apply)
				drag(target, function(input)
					if records[holder] and records[holder].locked then return false end
					page.ScrollingEnabled = false
					apply(input)
				end, apply, function()
					page.ScrollingEnabled = true
				end)
			end
			dragger(square, function(input)
				s, v = alpha(input, square, "X"), 1 - alpha(input, square, "Y")
				render(true)
			end)
			dragger(hueBar, function(input)
				h = alpha(input, hueBar, "X")
				render(true)
			end)

			local api = {}
			function api:Set(color)
				if typeof(color) ~= "Color3" then return end
				h, s, v = color:ToHSV()
				render(true)
			end
			function api:Get() return Color3.fromHSV(h, s, v) end
			connect(hex.FocusLost, function()
				local ok, color = pcall(Color3.fromHex, hex.Text)
				if ok then api:Set(color) else render(false) end
			end)
			connect(header.Activated, function()
				open = not open
				tween(holder, { Size = UDim2.new(1, 0, 0, open and H + 186 or H) }, 0.3)
			end)
			return finish(api, holder, name, opts)
		end

		function Tab:Label(opts)
			opts = prepare(opts)
			local holder = row(ROW + tall(opts))
			local name = heading(holder, opts, 1)
			name.TextColor3 = theme.Muted
			return finish({ Set = function(_, v) name.Text = tostring(v) end }, holder, name, opts)
		end

		function Tab:ButtonRow(opts)
			opts = prepare(opts)
			local holder = row(ROW)
			holder.BackgroundTransparency = 1
			local names, count = {}, math.max(#(opts.Buttons or {}), 1)
			for i, item in ipairs(opts.Buttons or {}) do
				table.insert(names, tostring(item.Name or ""))
				local b = button({ Position = UDim2.new((i - 1) / count, i == 1 and 0 or 3, 0, 0), Size = UDim2.new(1 / count, -4, 1, 0), Parent = holder })
				lively(b)
				local hasIcon = not blank(item.Icon)
				if hasIcon then icon(item.Icon, b, UDim2.new(0, 10, 0.5, -8), 16) end
				text({ Text = item.Name, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(hasIcon and 26 or 4, 0), Size = UDim2.new(1, hasIcon and -30 or -8, 1, 0), Parent = b })
				local busy = false
				connect(b.Activated, function()
					if busy or not item.Callback or (records[holder] and records[holder].locked) then return end
					busy = true
					fire(function()
						local ran, problem = pcall(item.Callback)
						busy = false
						if not ran then error(problem, 0) end
					end)
				end)
			end
			records[holder].name = table.concat(names, " ")
			return finish({}, holder, nil, opts)
		end

		function Tab:Code(opts)
			opts = prepare(opts)
			local source = tostring(opts.Code or "")
			local _, breaks = string.gsub(source, "\n", "")
			local holder = row(46 + math.min(breaks + 1, 12) * 15)
			records[holder].name = tostring(opts.Title or "Code")
			local caption = text({ Text = opts.Title or "Code", Font = Enum.Font.BuilderSansBold, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -60, 0, 22), Parent = holder })
			local copy = button({ Position = UDim2.new(1, -38, 0, 6), Size = UDim2.fromOffset(30, 26), BackgroundColor3 = theme.Background, Parent = holder }, 7)
			lively(copy, "Background")
			icon("copy", copy, UDim2.fromOffset(7, 5), 16)
			local label = text({
				Text = source, Font = Enum.Font.Code, TextSize = 13, TextColor3 = theme.Muted,
				TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(14, 36),
				Size = UDim2.new(1, -28, 1, -42), Parent = holder,
			})
			connect(copy.Activated, function()
				local ok = Window:Copy(source)
				Window:Notify({ Title = ok and "Copied" or "Copy not supported", Icon = "copy", Duration = 2 })
			end)
			return finish({ Set = function(_, v) source = tostring(v); label.Text = source end }, holder, caption, opts)
		end

		function Tab:Stepper(opts)
			opts = prepare(opts)
			local min, max, step = bounds(opts, 10)
			local value = math.clamp(tonumber(opts.Default) or min, min, max)
			local holder = row(ROW + tall(opts))
			local name = heading(holder, opts, 0.55)
			local function side(x, iconName)
				local b = button({ Position = UDim2.new(1, x, 0.5, -13), Size = UDim2.fromOffset(28, 26), BackgroundColor3 = theme.Background, Parent = holder }, 8)
				lively(b, "Background")
				icon(iconName, b, UDim2.fromOffset(7, 6), 14)
				return b
			end
			local less, more = side(-112, "minus"), side(-36, "plus")
			local readout = text({ TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(1, -82, 0, 0), Size = UDim2.new(0, 44, 1, 0), Parent = holder })
			readout.Text = tostring(value)
			local api = {}
			function api:Set(v)
				v = tonumber(v)
				if not v then return end
				v = math.clamp(v, min, max)
				if v == value then return end
				value = v
				readout.Text = tostring(value)
				fire(opts.Callback, value)
			end
			function api:Get() return value end
			connect(less.Activated, function() api:Set(value - step) end)
			connect(more.Activated, function() api:Set(value + step) end)
			return finish(api, holder, name, opts)
		end

		function slideDrag(holder, hit, bar, onBegin, onAlpha, onDone)
			local mode, origin
			local function alpha(x)
				return math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
			end
			local function begin()
				mode = "slide"
				page.ScrollingEnabled = false
				onBegin(alpha(origin.X))
				onAlpha(alpha(origin.X))
			end
			drag(hit, function(input)
				if records[holder] and records[holder].locked then return false end
				origin, mode = input.Position, "wait"
				if input.UserInputType == Enum.UserInputType.MouseButton1 then begin() end
			end, function(input)
				if mode == "wait" then
					local d = input.Position - origin
					if math.abs(d.X) > 6 and math.abs(d.X) >= math.abs(d.Y) then
						begin()
					elseif math.abs(d.Y) > 6 then
						mode = "scroll"
					end
				end
				if mode == "slide" then onAlpha(alpha(input.Position.X)) end
			end, function()
				if mode == "wait" then begin() end
				mode = nil
				page.ScrollingEnabled = true
				onDone()
			end)
		end

		function Tab:RangeSlider(opts)
			opts = prepare(opts)
			local min, max, step = bounds(opts, 100)
			local default = type(opts.Default) == "table" and opts.Default or { min, max }
			default = { tonumber(default[1]) or min, tonumber(default[2]) or max }
			local low, high = math.clamp(default[1], min, max), math.clamp(default[2], min, max)
			local holder = row(ROW + 20 + tall(opts))
			local name = heading(holder, opts, 0.65)
			local readout = text({ TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -134, 0, 0), Size = UDim2.fromOffset(120, ROW), Parent = holder })
			local bar = make("Frame", { Position = UDim2.new(0, 16, 1, -15), Size = UDim2.new(1, -32, 0, 5), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = holder }, { round() })
			local fill = make("Frame", { BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = bar }, { round() })
			local function newKnob()
				return make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, ZIndex = 2, Parent = bar }, { round() })
			end
			local first, second = newKnob(), newKnob()
			local hit = make("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.new(0, 8, 1, -28), Size = UDim2.new(1, -16, 0, 28), Parent = holder })
			local function ratio(v)
				return max > min and (v - min) / (max - min) or 0
			end
			local function render()
				local a, b = ratio(low), ratio(high)
				tween(first, { Position = UDim2.fromScale(a, 0.5) }, 0.1)
				tween(second, { Position = UDim2.fromScale(b, 0.5) }, 0.1)
				tween(fill, { Position = UDim2.fromScale(a, 0), Size = UDim2.fromScale(b - a, 1) }, 0.1)
				readout.Text = low .. " - " .. high .. (opts.Suffix or "")
			end
			render()
			local function snap(v)
				return math.clamp(min + math.floor((v - min) / step + 0.5) * step, min, max)
			end
			local api = {}
			function api:Set(range)
				if type(range) ~= "table" or not tonumber(range[1]) or not tonumber(range[2]) then return end
				range = { tonumber(range[1]), tonumber(range[2]) }
				low, high = snap(math.min(range[1], range[2])), snap(math.max(range[1], range[2]))
				render()
				fire(opts.Callback, low, high)
			end
			function api:Get() return { low, high } end
			local lower
			slideDrag(holder, hit, bar, function(a)
				lower = math.abs(a - ratio(low)) <= math.abs(a - ratio(high))
			end, function(a)
				local v = snap(min + (max - min) * a)
				if lower then v = math.min(v, high) else v = math.max(v, low) end
				if v ~= (lower and low or high) then
					if lower then low = v else high = v end
					render()
					fire(opts.Callback, low, high)
				end
			end, function() end)
			return finish(api, holder, name, opts)
		end

		function Tab:MusicPlayer()
			local function clock(seconds)
				return string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds % 60))
			end
			local card = row(236)
			records[card].name = "music player"
			local disc = make("Frame", { Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(80, 80), BackgroundColor3 = theme.Background, BorderSizePixel = 0, Parent = card }, { round() })
			sheen(disc)
			logo(disc, 46, UDim2.fromOffset(17, 17))
			local songName = text({ Text = "Nothing playing", Font = Enum.Font.BuilderSansBold, TextSize = 17, Position = UDim2.fromOffset(108, 14), Size = UDim2.new(1, -122, 0, 22), Parent = card })
			local status = text({ Text = "", TextColor3 = theme.Muted, TextSize = 13, Position = UDim2.fromOffset(108, 36), Size = UDim2.new(1, -122, 0, 16), Parent = card })
			local strip = make("Frame", { Position = UDim2.fromOffset(108, 56), Size = UDim2.new(1, -122, 0, 36), BackgroundTransparency = 1, Parent = card })
			local bars = {}
			for i = 1, 28 do
				bars[i] = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / 28, 1, 1, 0), Size = UDim2.new(1 / 28, -3, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = strip }, {
					make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(253, 178, 208), Color3.fromRGB(150, 100, 218)) }),
				})
				noPaint[bars[i]] = "all"
			end

			local function track(y, x, width)
				local bar = make("Frame", { Position = UDim2.new(0, x, 0, y), Size = UDim2.new(1, width, 0, 5), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = card }, { round() })
				local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = bar }, { round() })
				local hit = make("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.new(0, x, 0, y - 10), Size = UDim2.new(1, width, 0, 25), Parent = card })
				return bar, fill, hit
			end
			local seekBar, seekFill, seekHit = track(108, 14, -28)
			local elapsed = text({ Text = "0:00", TextColor3 = theme.Muted, TextSize = 12, Position = UDim2.fromOffset(14, 118), Size = UDim2.fromOffset(60, 14), Parent = card })
			local length = text({ Text = "0:00", TextColor3 = theme.Muted, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -74, 0, 118), Size = UDim2.fromOffset(60, 14), Parent = card })
			local seeking = false
			slideDrag(card, seekHit, seekBar, function() seeking = true end, function(a)
				seekFill.Size = UDim2.fromScale(a, 1)
				Music:Seek(a)
			end, function() seeking = false end)

			local function control(x, size, iconName, accent)
				local base = accent and theme.Accent or theme.Background
				local b = button({ Position = UDim2.new(0.5, x, 0, 156 - size / 2), Size = UDim2.fromOffset(size, size), BackgroundColor3 = base, Parent = card }, size / 2)
				lively(b, accent and "Accent" or "Background", accent and "Muted" or "Hover")
				local image = icon(iconName, b, UDim2.fromOffset(size / 2 - 8, size / 2 - 8), 16, accent and theme.OnAccent or theme.Text)
				return b, image
			end
			local shuffle, shuffleIcon = control(-116, 32, "shuffle")
			local previous = control(-72, 36, "skip-back")
			local play, playIcon = control(-24, 48, "play", true)
			local following = control(36, 36, "skip-forward")
			local loop, loopIcon = control(84, 32, "repeat")
			connect(shuffle.Activated, function() Music:SetShuffle(not Music.Shuffle) end)
			connect(previous.Activated, function() Music:Previous() end)
			connect(play.Activated, function() Music:Toggle() end)
			connect(following.Activated, function() Music:Next() end)
			connect(loop.Activated, function()
				Music:SetLoop(Music.Loop == "All" and "One" or Music.Loop == "One" and "Off" or "All")
			end)

			local mute = button({ Position = UDim2.fromOffset(8, 196), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Parent = card }, 8)
			local muteIcon = icon("volume-2", mute, UDim2.fromOffset(6, 6), 16, theme.Muted)
			connect(mute.Activated, function() Music:ToggleMute() end)
			local volumeBar, volumeFill, volumeHit = track(208, 40, -54)
			slideDrag(card, volumeHit, volumeBar, function() end, function(a) Music:SetVolume(a) end, function() end)

			local searchCard = row(ROW + 12)
			records[searchCard].name = "search songs"
			local query = make("TextBox", {
				Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -56, 0, ROW), BackgroundColor3 = theme.Background, BorderSizePixel = 0,
				Text = "", PlaceholderText = "Search songs", PlaceholderColor3 = theme.Muted, TextColor3 = theme.Text,
				Font = Enum.Font.BuilderSans, TextSize = 15, ClearTextOnFocus = false, ClipsDescendants = true, Parent = searchCard,
			}, { corner(8) })
			local go = button({ Position = UDim2.new(1, -44, 0, 6), Size = UDim2.fromOffset(36, ROW), BackgroundColor3 = theme.Accent, Parent = searchCard }, 8)
			lively(go, "Accent", "Muted")
			icon("search", go, UDim2.fromOffset(10, ROW / 2 - 8), 16, theme.OnAccent)
			local results = make("ScrollingFrame", { Position = UDim2.fromOffset(8, ROW + 12), Size = UDim2.new(1, -16, 0, 176), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), Parent = searchCard }, {
				make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local searching = 0
			local function search()
				if query.Text == "" then
					searching = searching + 1
					tween(searchCard, { Size = UDim2.new(1, 0, 0, ROW + 12) }, 0.25)
					return
				end
				searching = searching + 1
				local mine = searching
				task.spawn(function()
					for _, child in ipairs(results:GetChildren()) do
						if not child:IsA("UIListLayout") then child:Destroy() end
					end
					tween(searchCard, { Size = UDim2.new(1, 0, 0, ROW + 196) }, 0.3)
					local wait_ = text({ Text = "Searching...", TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 30), Parent = results })
					local found, reason = Music:Search(query.Text)
					if mine ~= searching or not searchCard.Parent then return end
					if not found or #found == 0 then
						wait_.Text = reason or "No songs found."
						return
					end
					wait_:Destroy()
					results.CanvasSize = UDim2.fromOffset(0, #found * 46)
					for i, song in ipairs(found) do
						local b = button({ LayoutOrder = i, Size = UDim2.new(1, -4, 0, 42), BackgroundColor3 = theme.Background, Parent = results }, 8)
						lively(b, "Background")
						text({ Text = tostring(song.Name), TextSize = 14, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -52, 0, 18), Parent = b })
						local seconds = math.floor(song.Duration or 0)
						text({ Text = tostring(song.Artist or "Unknown") .. "  |  " .. string.format("%d:%02d", math.floor(seconds / 60), seconds % 60), TextColor3 = theme.Muted, TextSize = 12, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -52, 0, 16), Parent = b })
						local add = button({ Position = UDim2.new(1, -36, 0.5, -15), Size = UDim2.fromOffset(30, 30), Parent = b }, 15)
						icon("plus", add, UDim2.fromOffset(8, 8), 14)
						b.Activated:Connect(function() Music:PlayNow(song) end)
						add.Activated:Connect(function()
							Music:Add(song)
							Window:Notify({ Title = "Added", Content = tostring(song.Name), Icon = "music", Duration = 2 })
						end)
					end
				end)
			end
			connect(go.Activated, search)
			connect(query.FocusLost, function(enter) if enter then search() end end)

			local listHolder = row(ROW)
			records[listHolder].name = "playlist"
			local list = make("ScrollingFrame", { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), Parent = listHolder }, {
				make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local shownKey
			local drawList
			function drawList()
				local parts = { tostring(Music.Index) }
				for _, t in ipairs(Music.Tracks) do table.insert(parts, tostring(t.Name) .. (t.Favorite and "*" or "")) end
				local key = table.concat(parts, "|")
				if key == shownKey then return end
				shownKey = key
				for _, child in ipairs(list:GetChildren()) do
					if not child:IsA("UIListLayout") then child:Destroy() end
				end
				local count = #Music.Tracks
				listHolder.Size = UDim2.new(1, 0, 0, math.clamp(count, 1, 4) * (ROW - 2) + 12)
				list.CanvasSize = UDim2.fromOffset(0, count * (ROW - 2))
				if count == 0 then
					text({ Text = "No songs yet. Add one below.", TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, ROW - 6), Parent = list })
				end
				for i, t in ipairs(Music.Tracks) do
					local on = i == Music.Index
					local b = button({ LayoutOrder = i, Size = UDim2.new(1, -4, 0, ROW - 6), BackgroundColor3 = on and theme.Hover or theme.Background, Parent = list }, 8)
					lively(b, on and "Hover" or "Background")
					icon(on and "play" or "music", b, UDim2.new(0, 10, 0.5, -7), 14, on and theme.Text or theme.Muted)
					text({ Text = tostring(t.Name), TextColor3 = on and theme.Text or theme.Muted, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -124, 1, 0), Parent = b })
					local heart = button({ Position = UDim2.new(1, -88, 0.5, -13), Size = UDim2.fromOffset(28, 26), BackgroundTransparency = 1, Parent = b }, 8)
					icon("heart", heart, UDim2.fromOffset(7, 6), 14, t.Favorite and Color3.fromRGB(255, 130, 170) or theme.Stroke)
					heart.Activated:Connect(function()
						shownKey = nil
						Music:ToggleFavorite(i)
					end)
					local grip = button({ Position = UDim2.new(1, -60, 0.5, -13), Size = UDim2.fromOffset(28, 26), BackgroundTransparency = 1, Parent = b }, 8)
					icon("grip-vertical", grip, UDim2.fromOffset(7, 6), 14, theme.Muted)
					grip.Destroying:Connect(function()
						if held == grip then held = nil end
					end)
					grip.InputBegan:Connect(function(input)
						local kind = input.UserInputType
						if held or input.UserInputState ~= Enum.UserInputState.Begin then return end
						if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
						held = grip
						page.ScrollingEnabled, list.ScrollingEnabled = false, false
						b.BackgroundColor3 = theme.Stroke
						local startY, target = input.Position.Y, i
						local moving, ending
						moving = UserInputService.InputChanged:Connect(function(now)
							if now == input or (kind == Enum.UserInputType.MouseButton1 and now.UserInputType == Enum.UserInputType.MouseMovement) then
								local step = (ROW - 2) * math.max(scale.Scale, 0.1)
								target = math.clamp(i + math.floor((now.Position.Y - startY) / step + 0.5), 1, math.max(1, #Music.Tracks))
								for _, other in ipairs(list:GetChildren()) do
									if other:IsA("TextButton") then
										other.BackgroundColor3 = other.LayoutOrder == target and theme.Stroke or theme.Background
									end
								end
								status.Text = "Move to position " .. target
							end
						end)
						ending = UserInputService.InputEnded:Connect(function(now)
							if now == input or (kind == Enum.UserInputType.MouseButton1 and now.UserInputType == kind) then
								moving:Disconnect()
								ending:Disconnect()
								held = nil
								page.ScrollingEnabled, list.ScrollingEnabled = true, true
								shownKey = nil
								Music:Move(i, target)
								drawList()
							end
						end)
					end)
					local remove = button({ Position = UDim2.new(1, -30, 0.5, -12), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Parent = b }, 12)
					icon("x", remove, UDim2.fromOffset(6, 6), 12, theme.Muted)
					b.Activated:Connect(function() Music:Play(i) end)
					remove.Activated:Connect(function() Music:Remove(i) end)
				end
			end

			Music:OnChanged(function()
				if not card.Parent then return end
				local current = Music:Current()
				songName.Text = current and current.Name or "Nothing playing"
				status.Text = current and (current.Artist or Music.Status) or "Pick a song"
				playIcon.Image = assetUrl(Music.Playing and "pause" or "play")
				shuffleIcon.ImageColor3 = Music.Shuffle and theme.Text or theme.Stroke
				loopIcon.Image = assetUrl(Music.Loop == "One" and "repeat-1" or "repeat")
				loopIcon.ImageColor3 = Music.Loop == "Off" and theme.Stroke or theme.Text
				volumeFill.Size = UDim2.fromScale(Music.Volume, 1)
				muteIcon.Image = assetUrl(Music.Volume > 0 and "volume-2" or "volume-x")
				drawList()
			end)

			local time, gap = 0, 0
			connect(RunService.Heartbeat, function(dt)
				if not page.Visible or not main.Visible then return end
				gap = gap + dt
				if gap < 0.033 then return end
				time, gap = time + gap, 0
				local sound = Music.Sound
				local loud = Music.Playing and math.clamp((sound.PlaybackLoudness or 0) / 350, 0, 1) or 0
				for i, bar in ipairs(bars) do
					local wave = math.abs(math.sin(time * 5 + i * 0.55) * math.cos(time * 2.3 + i * 0.27))
					local height = 3 + loud * (8 + 25 * wave)
					bar.Size = UDim2.new(1 / 28, -3, 0, height)
				end
				local total = sound.TimeLength or 0
				local position = sound.TimePosition or 0
				elapsed.Text, length.Text = clock(position), clock(total)
				if not seeking then
					seekFill.Size = UDim2.fromScale(total > 0 and math.clamp(position / total, 0, 1) or 0, 1)
				end
			end)

			self:ButtonRow({ Buttons = {
				{ Name = "Back 10s", Icon = "skip-back", Callback = function() Music:SeekBy(-10) end },
				{ Name = "Like", Icon = "heart", Callback = function() Music:ToggleFavorite() end },
				{ Name = "Ahead 10s", Icon = "skip-forward", Callback = function() Music:SeekBy(10) end },
			} })
			self:Textbox({
				Name = "Add song", Icon = "music", Placeholder = "Audio ID or link",
				Callback = function(value, entered)
					value = string.match(value, "^%s*(.-)%s*$")
					if not entered or value == "" then return end
					local _, entry = Music:Add(value)
					if not entry then return end
					Window:Notify({ Title = "Added", Content = entry.Name, Icon = "music", Duration = 2 })
				end,
			})
			self:ButtonRow({ Buttons = {
				{ Name = "Speed", Icon = "activity", Callback = function()
					local following_ = { [1] = 1.25, [1.25] = 1.5, [1.5] = 0.75, [0.75] = 1 }
					Music:SetSpeed(following_[Music.Speed] or 1)
					Window:Notify({ Title = "Speed " .. Music.Speed .. "x", Icon = "activity", Duration = 1.5 })
				end },
				{ Name = "Save list", Icon = "check", Callback = function()
					Window:Notify({ Title = Music:SaveList() and "Playlist saved" or "Saving not supported", Icon = "music", Duration = 2 })
				end },
				{ Name = "Load list", Icon = "clock", Callback = function()
					Window:Notify({ Title = Music:LoadList() and "Playlist loaded" or "No saved playlist", Icon = "music", Duration = 2 })
				end },
			} })
			self:Textbox({
				Name = "Playlist link", Icon = "link", Placeholder = "Paste a list link",
				Callback = function(value, entered)
					if not entered or value == "" then return end
					task.spawn(function()
						local added, reason = Music:Fetch(value)
						Window:Notify({ Title = added .. " songs added", Content = reason or "", Icon = "music", Duration = 3 })
					end)
				end,
			})
			self:Segmented({
				Name = "Sound", Options = { "Normal", "Bass", "Vocal", "Soft", "Echo" }, Default = "Normal",
				Callback = function(value) Music:SetEffect(value) end,
			})
			self:Segmented({
				Name = "Sleep timer", Options = { "Off", "15 min", "30 min", "60 min" }, Default = "Off",
				Callback = function(value) Music:SetSleep(tonumber(string.match(value, "%d+")) or 0) end,
			})
			self:ButtonRow({ Buttons = {
				{ Name = "Mix list", Icon = "shuffle", Callback = function() Music:ShuffleList() end },
				{ Name = "Folder", Icon = "search", Callback = function()
					local added, reason = Music:LoadFolder("songs")
					Window:Notify({ Title = added .. " songs added", Content = reason or "From the songs folder.", Icon = "music", Duration = 3 })
				end },
				{ Name = "Clear", Icon = "trash", Callback = function() Music:Clear() end },
			} })
		end

		function Tab:PlayerList()
			local holder = row(286)
			records[holder].name = "players"
			local heading_ = text({ Text = "Players", Font = Enum.Font.BuilderSansBold, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 20), Parent = holder })
			local query = make("TextBox", { Position = UDim2.fromOffset(10, 34), Size = UDim2.new(1, -20, 0, 30), BackgroundColor3 = theme.Background, BorderSizePixel = 0, Text = "", PlaceholderText = "Find a player", PlaceholderColor3 = theme.Muted, TextColor3 = theme.Text, Font = Enum.Font.BuilderSans, TextSize = 14, ClearTextOnFocus = false, Parent = holder }, { corner(8) })
			local list = make("ScrollingFrame", { Position = UDim2.fromOffset(8, 72), Size = UDim2.new(1, -16, 1, -80), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), Parent = holder }, {
				make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local friends = {}
			local function draw()
				if not holder.Parent then return end
				for _, child in ipairs(list:GetChildren()) do
					if not child:IsA("UIListLayout") then child:Destroy() end
				end
				local q, shown = string.lower(query.Text), 0
				local everyone = Players:GetPlayers()
				heading_.Text = "Players (" .. #everyone .. ")"
				for _, who in ipairs(everyone) do
					local match = q == "" or string.find(string.lower(who.DisplayName .. " " .. who.Name), q, 1, true)
					if match then
						shown = shown + 1
						local b = button({ LayoutOrder = shown, Size = UDim2.new(1, -4, 0, 44), BackgroundColor3 = theme.Background, Parent = list }, 9)
						lively(b, "Background")
						make("ImageLabel", { Image = "rbxthumb://type=AvatarHeadShot&id=" .. who.UserId .. "&w=150&h=150", Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = theme.Element, BorderSizePixel = 0, Parent = b }, { round() })
						text({ Text = who.DisplayName, TextSize = 14, Position = UDim2.fromOffset(48, 5), Size = UDim2.new(1, -120, 0, 18), Parent = b })
						text({ Text = "@" .. who.Name, TextSize = 12, TextColor3 = theme.Muted, Position = UDim2.fromOffset(48, 23), Size = UDim2.new(1, -120, 0, 16), Parent = b })
						local tag = who == player and "You" or (friends[who.UserId] and "Friend" or "")
						local since = Window.Activity.Since[who.UserId]
						local minutes = since and math.floor((os.time() - since) / 60) or 0
						text({ Text = tag ~= "" and tag or (minutes .. " min"), TextSize = 12, TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -70, 0, 0), Size = UDim2.new(0, 60, 1, 0), Parent = b })
						b.Activated:Connect(function()
							local copied = Window:Copy(who.Name)
							Window:Notify({ Title = who.DisplayName, Content = copied and "Username copied." or ("@" .. who.Name), Icon = "user", Duration = 3 })
						end)
					end
				end
				list.CanvasSize = UDim2.fromOffset(0, shown * 48)
			end
			connect(query:GetPropertyChangedSignal("Text"), draw)
			Window.Activity:OnChanged(draw)
			local function lookUp(who)
				if not player or who == player then return end
				task.spawn(function()
					local ran, result = pcall(function() return player:IsFriendsWith(who.UserId) end)
					if ran and result then
						friends[who.UserId] = true
						draw()
					end
				end)
			end
			for _, who in ipairs(Players:GetPlayers()) do lookUp(who) end
			connect(Players.PlayerAdded, lookUp)
		end

		function Tab:ActivityLog()
			local holder = row(190)
			records[holder].name = "activity log"
			text({ Text = "Recent activity", Font = Enum.Font.BuilderSansBold, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 20), Parent = holder })
			local list = make("ScrollingFrame", { Position = UDim2.fromOffset(10, 32), Size = UDim2.new(1, -20, 1, -40), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), Parent = holder }, {
				make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			Window.Activity:OnChanged(function()
				if not holder.Parent then return end
				for _, child in ipairs(list:GetChildren()) do
					if not child:IsA("UIListLayout") then child:Destroy() end
				end
				local log = Window.Activity.Log
				list.CanvasSize = UDim2.fromOffset(0, #log * 22)
				if #log == 0 then
					text({ Text = "Nobody has joined or left yet.", TextColor3 = theme.Muted, TextSize = 13, Size = UDim2.new(1, 0, 0, 20), Parent = list })
				end
				for i, entry in ipairs(log) do
					text({ Text = entry.Time .. "   " .. entry.Name .. (entry.Joined and " joined" or " left"), LayoutOrder = i, TextSize = 13, TextColor3 = entry.Joined and theme.Text or theme.Muted, Size = UDim2.new(1, -4, 0, 20), Parent = list })
				end
			end)
		end

		function Tab:Graph(opts)
			opts = prepare(opts)
			local COUNT = 40
			local holder = row(112)
			records[holder].name = opts.Name
			local caption = text({ Text = opts.Name, Font = Enum.Font.BuilderSansBold, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(0.6, 0, 0, 20), Parent = holder })
			local readout = text({ Text = "", TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(0.6, 0, 0, 8), Size = UDim2.new(0.4, -14, 0, 20), Parent = holder })
			local strip = make("Frame", { Position = UDim2.fromOffset(12, 36), Size = UDim2.new(1, -24, 1, -46), BackgroundTransparency = 1, Parent = holder })
			local bars, values = {}, {}
			for i = 1, COUNT do
				bars[i] = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / COUNT, 1, 1, 0), Size = UDim2.new(1 / COUNT, -2, 0, 2), BackgroundColor3 = theme.Accent, BackgroundTransparency = 0.7 - 0.7 * i / COUNT, BorderSizePixel = 0, Parent = strip })
			end
			local api = {}
			function api:Push(value)
				value = tonumber(value)
				if not value then return end
				table.insert(values, value)
				if #values > COUNT then table.remove(values, 1) end
				local top = tonumber(opts.Max) or 1
				for _, v in ipairs(values) do top = math.max(top, v) end
				for i = 1, COUNT do
					local v = values[#values - COUNT + i]
					tween(bars[i], { Size = UDim2.new(1 / COUNT, -2, v and math.clamp(v / top, 0, 1) or 0, 2) }, 0.25)
				end
				readout.Text = tostring(math.floor(value * 10 + 0.5) / 10) .. (opts.Suffix or "")
			end
			if opts.Sample then
				local elapsed = 0
				connect(RunService.Heartbeat, function(dt)
					elapsed = elapsed + dt
					if elapsed < (opts.Interval or 0.5) or not holder.Parent then return end
					elapsed = 0
					local ran, value = pcall(opts.Sample)
					if ran and type(value) == "number" then api:Push(value) end
				end)
			end
			return finish(api, holder, caption, opts)
		end

		function Tab:Console(opts)
			opts = prepare(opts)
			local heading_ = blank(opts.Name) and "Console" or opts.Name
			local holder = row(opts.Height or 160)
			records[holder].name = heading_
			local caption = text({ Text = heading_, Font = Enum.Font.BuilderSansBold, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -60, 0, 20), Parent = holder })
			local clear = button({ Position = UDim2.new(1, -36, 0, 6), Size = UDim2.fromOffset(28, 24), BackgroundColor3 = theme.Background, Parent = holder }, 7)
			lively(clear, "Background")
			icon("trash", clear, UDim2.fromOffset(7, 5), 14, theme.Muted)
			local list = make("ScrollingFrame", { Position = UDim2.fromOffset(10, 34), Size = UDim2.new(1, -20, 1, -42), BackgroundColor3 = theme.Background, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), Parent = holder }, {
				corner(8), make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local lines, count = {}, 0
			local api = {}
			function api:Print(value, kind)
				count = count + 1
				local color = kind == "error" and Color3.fromRGB(255, 100, 100) or kind == "warn" and Color3.fromRGB(255, 200, 80) or theme.Muted
				local line = text({ Text = "  " .. os.date("%H:%M:%S") .. "  " .. tostring(value), Font = Enum.Font.Code, TextSize = 13, TextColor3 = color, LayoutOrder = count, Size = UDim2.new(1, -4, 0, 18), Parent = list })
				table.insert(lines, line)
				if #lines > 60 then table.remove(lines, 1):Destroy() end
				list.CanvasSize = UDim2.fromOffset(0, #lines * 18)
				list.CanvasPosition = Vector2.new(0, #lines * 18)
			end
			function api:Clear()
				for _, line in ipairs(lines) do line:Destroy() end
				lines = {}
				list.CanvasSize = UDim2.new()
			end
			connect(clear.Activated, function() api:Clear() end)
			return finish(api, holder, caption, opts)
		end

		function Tab:Dashboard()
			local hero = row(92)
			records[hero].name = "dashboard"
			make("ImageLabel", { Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player and player.UserId or 1) .. "&w=150&h=150", Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = theme.Background, BorderSizePixel = 0, Parent = hero }, { round() })
			local hour = tonumber(os.date("%H")) or 12
			local greeting = hour < 12 and "Good morning" or hour < 18 and "Good afternoon" or "Good evening"
			text({ Text = greeting, TextColor3 = theme.Muted, TextSize = 14, Position = UDim2.fromOffset(92, 14), Size = UDim2.new(1, -106, 0, 18), Parent = hero })
			text({ Text = player and player.DisplayName or "Player", Font = Enum.Font.BuilderSansBold, TextSize = 22, Position = UDim2.fromOffset(92, 33), Size = UDim2.new(1, -106, 0, 26), Parent = hero })
			local ks = config.KeySystem
			local function status()
				local info, left = Window.KeyInfo, Window:GetKeyTimeLeft()
				if not info then return "Press the minus button to hide the menu." end
				local tier = info.Tier or "Key active"
				if not left then return tier end
				return tier .. "  |  " .. math.floor(left / 3600) .. "h " .. math.floor(left / 60) % 60 .. "m left"
			end
			local keyLine = text({ Text = status(), Name = "KeyStatus", TextColor3 = theme.Muted, TextSize = 12, Position = UDim2.fromOffset(92, 61), Size = UDim2.new(1, -106, 0, 16), Parent = hero })

			local tiles = row(120)
			tiles.BackgroundTransparency = 1
			records[tiles].name = "server stats"
			local values = {}
			for i, info in ipairs({ { "FPS", "activity" }, { "Ping", "wifi" }, { "Players", "users" }, { "Session", "clock" } }) do
				local column, line = (i - 1) % 2, math.floor((i - 1) / 2)
				local tile = make("Frame", { Position = UDim2.new(column * 0.5, column * 3, 0, line * 62), Size = UDim2.new(0.5, -3, 0, 56), BackgroundColor3 = theme.Element, BorderSizePixel = 0, Parent = tiles }, { corner(10) })
				outline(tile)
				icon(info[2], tile, UDim2.fromOffset(12, 18), 20, theme.Muted)
				text({ Text = info[1], TextColor3 = theme.Muted, TextSize = 12, Position = UDim2.fromOffset(42, 8), Size = UDim2.new(1, -48, 0, 16), Parent = tile })
				values[i] = text({ Text = "...", Font = Enum.Font.BuilderSansBold, TextSize = 19, Position = UDim2.fromOffset(42, 26), Size = UDim2.new(1, -48, 0, 22), Parent = tile })
			end
			local graph = self:Graph({ Name = "Frame rate", Max = 60, Suffix = " fps" })
			local frames, elapsed, total = 0, 0, 0
			connect(RunService.Heartbeat, function(dt)
				frames, elapsed, total = frames + 1, elapsed + dt, total + dt
				if elapsed < 0.5 then return end
				local rate = math.floor(frames / elapsed + 0.5)
				frames, elapsed = 0, 0
				if not (main.Visible and page.Visible) then return end
				graph:Push(rate)
				values[1].Text = tostring(rate)
				values[2].Text = player and (math.floor(player:GetNetworkPing() * 1000) .. " ms") or "n/a"
				values[3].Text = tostring(#Players:GetPlayers())
				values[4].Text = string.format("%d:%02d", math.floor(total / 60), math.floor(total % 60))
				keyLine.Text = status()
			end)

			local buttons = {
				{ Name = "Hide menu", Icon = "eye", Callback = function() Window:SetOpen(false) end },
				{ Name = "Copy job ID", Icon = "copy", Callback = function()
					local copied = Window:Copy(game.JobId)
					Window:Notify({ Title = copied and "Job ID copied" or "Copy not supported", Type = copied and "success" or "warning" })
				end },
			}
			local discord = config.Discord or (ks and ks.Discord)
			if not blank(discord) then
				table.insert(buttons, { Name = "Discord", Icon = "users", Callback = function()
					Window:Copy(discord)
					Window:Notify({ Title = "Discord invite", Content = discord, Icon = "users", Duration = 8 })
				end })
			end
			self:ButtonRow({ Buttons = buttons })
		end

		function Tab:Radio(opts)
			opts = prepare(opts)
			local options = opts.Options or {}
			local top = ROW + tall(opts)
			local holder = row(top + #options * 34 + 6)
			local name = heading(holder, opts, 1)
			local selected, dots = opts.Default or options[1], {}
			local function render()
				for i, option in ipairs(options) do
					tween(dots[i], { Size = option == selected and UDim2.fromOffset(10, 10) or UDim2.fromOffset(0, 0) }, 0.2, Enum.EasingStyle.Back)
				end
			end
			local api = {}
			function api:Set(v)
				if not table.find(options, v) then return end
				selected = v
				render()
				fire(opts.Callback, v)
			end
			function api.Get() return selected end
			for i, option in ipairs(options) do
				local b = button({ Position = UDim2.new(0, 8, 0, top + (i - 1) * 34), Size = UDim2.new(1, -16, 0, 30), BackgroundColor3 = theme.Background, Parent = holder }, 8)
				lively(b, "Background")
				local ring = make("Frame", { Position = UDim2.new(0, 10, 0.5, -8), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Parent = b }, { round() })
				outline(ring, theme.Muted)
				dots[i] = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = ring }, { round() })
				text({ Text = tostring(option), TextSize = 14, Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -44, 1, 0), Parent = b })
				connect(b.Activated, function() api:Set(option) end)
			end
			render()
			return finish(api, holder, name, opts)
		end

		function Tab:Status(opts)
			opts = prepare(opts)
			local holder = row(ROW + tall(opts))
			local name = heading(holder, opts, 0.55)
			local colors = { online = { 80, 210, 130 }, good = { 80, 210, 130 }, idle = { 255, 190, 70 }, warning = { 255, 190, 70 }, offline = { 255, 95, 95 }, bad = { 255, 95, 95 } }
			local label = text({ TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = theme.Muted, Position = UDim2.new(0.55, 0, 0, 0), Size = UDim2.new(0.45, -32, 1, 0), Parent = holder })
			local light = make("Frame", { Position = UDim2.new(1, -22, 0.5, -5), Size = UDim2.fromOffset(10, 10), BorderSizePixel = 0, Parent = holder }, { round() })
			noPaint[light] = "all"
			local current
			local api = {}
			function api:Set(state, color)
				current = tostring(state)
				label.Text = current
				local rgb = colors[string.lower(current)] or { 150, 150, 158 }
				light.BackgroundColor3 = color or Color3.fromRGB(rgb[1], rgb[2], rgb[3])
			end
			function api.Get() return current end
			api:Set(opts.State or "Online", opts.Color)
			return finish(api, holder, name, opts)
		end

		function Tab:Table(opts)
			opts = prepare(opts)
			local columns = opts.Columns or { "Name", "Value" }
			local holder = row(opts.Height or 180)
			records[holder].name = opts.Name
			local caption = text({ Text = opts.Name, Font = Enum.Font.BuilderSansBold, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 20), Parent = holder })
			local function line(cells, parentObj, color, bold)
				for i = 1, #columns do
					text({ Text = tostring(cells[i] == nil and "" or cells[i]), TextSize = 13, TextColor3 = color, Font = bold and Enum.Font.BuilderSansBold or Enum.Font.BuilderSansMedium, Position = UDim2.new((i - 1) / #columns, 4, 0, 0), Size = UDim2.new(1 / #columns, -8, 1, 0), Parent = parentObj })
				end
			end
			local header = make("Frame", { Position = UDim2.fromOffset(10, 32), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = theme.Background, BorderSizePixel = 0, Parent = holder }, { corner(6) })
			line(columns, header, theme.Text, true)
			local list = make("ScrollingFrame", { Position = UDim2.fromOffset(10, 60), Size = UDim2.new(1, -20, 1, -68), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), Parent = holder }, {
				make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local rows, frames = {}, {}
			local function draw()
				for _, frame in ipairs(frames) do frame:Destroy() end
				frames = {}
				for i, cells in ipairs(rows) do
					local frame = make("Frame", { LayoutOrder = i, Size = UDim2.new(1, -4, 0, 22), BackgroundTransparency = 1, Parent = list })
					line(type(cells) == "table" and cells or { cells }, frame, theme.Muted)
					frames[i] = frame
				end
				list.CanvasSize = UDim2.fromOffset(0, #rows * 22)
			end
			local api = {}
			function api:SetRows(value) rows = type(value) == "table" and table.clone(value) or {}; draw() end
			function api:AddRow(cells) table.insert(rows, type(cells) == "table" and cells or { cells }); draw() end
			function api:Clear() rows = {}; draw() end
			function api:GetRows() return rows end
			api:SetRows(opts.Rows)
			return finish(api, holder, caption, opts)
		end

		function Tab:Card(opts)
			opts = prepare(opts)
			local content = tostring(opts.Content or "")
			local buttons = opts.Buttons or {}
			local x = not blank(opts.Image) and 92 or 14
			local lines = math.clamp(math.ceil(#content / 34), 1, 8)
			local bodyHeight = math.max(not blank(opts.Image) and 82 or 0, 36 + lines * 16)
			local holder = row(bodyHeight + (#buttons > 0 and 46 or 8))
			records[holder].name = tostring(opts.Title or opts.Name)
			if not blank(opts.Image) then
				make("ImageLabel", { Image = assetUrl(opts.Image), Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(68, 68), BackgroundColor3 = theme.Background, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop, Parent = holder }, { corner(10) })
			end
			local heading_ = text({ Text = opts.Title or opts.Name, Font = Enum.Font.BuilderSansBold, TextSize = 16, Position = UDim2.fromOffset(x, 10), Size = UDim2.new(1, -x - 12, 0, 20), Parent = holder })
			local body = text({ Text = content, TextColor3 = theme.Muted, TextSize = 13, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(x, 33), Size = UDim2.new(1, -x - 12, 0, lines * 16), Parent = holder })
			for i, item in ipairs(buttons) do
				local b = button({ Text = item.Name, TextSize = 14, Position = UDim2.new((i - 1) / #buttons, 10, 1, -40), Size = UDim2.new(1 / #buttons, -16, 0, 32), BackgroundColor3 = theme.Background, Parent = holder }, 8)
				lively(b, "Background")
				connect(b.Activated, function() fire(item.Callback) end)
			end
			local api = {}
			function api:Set(value) body.Text = tostring(value) end
			return finish(api, holder, heading_, opts)
		end

		function Tab:Image(opts)
			opts = prepare(opts)
			local holder = row(opts.Height or 140)
			records[holder].name = opts.Name ~= "" and opts.Name or "image"
			local picture = make("ImageLabel", { Image = assetUrl(opts.Image), Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Parent = holder }, { corner(8) })
			local api = {}
			function api:Set(value) picture.Image = assetUrl(value) end
			return finish(api, holder, nil, opts)
		end

		function Tab:SubTabs(names)
			names = type(names) == "table" and names or {}
			group, section = nil, nil
			local holder = row(ROW)
			records[holder].name = table.concat(names, " ")
			local count = math.max(#names, 1)
			local pill = make("Frame", { Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(1 / count, -8, 1, -8), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = holder }, { corner(8) })
			local pages, labels = { Active = names[1] }, {}
			function pages:Select(name)
				local index = table.find(names, name)
				if not index then return false end
				self.Active = name
				tween(pill, { Position = UDim2.new((index - 1) / count, 4, 0, 4) }, 0.3)
				for i, label in ipairs(labels) do tween(label, { TextColor3 = i == index and theme.OnAccent or theme.Muted }, 0.2) end
				applySearch()
				return true
			end
			function pages:Open(name)
				group, section = { pages = self, name = name }, nil
			end
			function pages:Done()
				group, section = nil, nil
				applySearch()
			end
			for i, name in ipairs(names) do
				local b = make("TextButton", { Text = name, BackgroundTransparency = 1, Font = Enum.Font.BuilderSansMedium, TextSize = 14, TextColor3 = theme.Muted, ZIndex = 2, Position = UDim2.fromScale((i - 1) / count, 0), Size = UDim2.fromScale(1 / count, 1), Parent = holder })
				labels[i] = b
				connect(b.Activated, function() pages:Select(name) end)
			end
			pages:Select(names[1])
			return pages
		end

		function Tab:KeyInfo()
			local holder = row(92)
			records[holder].name = "key info"
			icon("shield", holder, UDim2.fromOffset(14, 14), 22)
			local tierText = text({ Font = Enum.Font.BuilderSansBold, TextSize = 17, Position = UDim2.fromOffset(46, 12), Size = UDim2.new(1, -60, 0, 22), Parent = holder })
			local timeText = text({ TextColor3 = theme.Muted, TextSize = 13, Position = UDim2.fromOffset(46, 34), Size = UDim2.new(1, -60, 0, 18), Parent = holder })
			local change = button({ Text = "Change key", TextSize = 14, Position = UDim2.new(0, 12, 1, -36), Size = UDim2.new(1, -24, 0, 28), BackgroundColor3 = theme.Background, Parent = holder }, 8)
			lively(change, "Background")
			local function update()
				local info, left = Window.KeyInfo, Window:GetKeyTimeLeft()
				if not config.KeySystem then
					tierText.Text, timeText.Text = "No key needed", ""
				else
					tierText.Text = info and (info.Tier or "Key active") or "Locked"
					timeText.Text = left and string.format("Expires in %dh %dm %ds", math.floor(left / 3600), math.floor(left / 60) % 60, left % 60) or "Does not expire"
				end
			end
			update()
			local elapsed = 0
			connect(RunService.Heartbeat, function(dt)
				elapsed = elapsed + dt
				if elapsed >= 1 and page.Visible then elapsed = 0; update() end
			end)
			connect(change.Activated, function()
				Window:Popup({ Title = "Change key?", Content = "You will need to enter a key again.", Buttons = {
					{ Text = "Cancel" }, { Text = "Change", Callback = function() Window:Logout() end },
				} })
			end)
		end

		function Tab:GetControls()
			local list = {}
			for _, r in pairs(records) do
				if r.tab == tab and r.api then table.insert(list, r.api) end
			end
			return list
		end
		function Tab:Clear()
			for holder, r in pairs(table.clone(records)) do
				if r.tab == tab then
					if r.api then r.api:Destroy() else records[holder] = nil; holder:Destroy() end
				end
			end
			section, group = nil, nil
		end
		function Tab:SetVisible(on)
			tabButton.Visible = on == true
			tab.hidden = not on
			placeTabs()
			if not on and current == tab then
				for _, other in ipairs(tabs) do
					if not other.hidden then selectTab(other); break end
				end
			end
		end
		tab.api = Tab

		if not blank(about) then
			local header = row(58)
			records[header].name = name
			text({ Text = name, Font = Enum.Font.BuilderSansBold, TextSize = 18, Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -28, 0, 22), Parent = header })
			text({ Text = about, TextColor3 = theme.Muted, TextSize = 13, Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -28, 0, 18), Parent = header })
		end

		return Tab
	end

	local mark, markText
	function Window:SetWatermark(on)
		if on and not mark then
			mark = button({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(250, 30), BackgroundColor3 = theme.Background, Parent = gui }, 15)
			sheen(mark)
			logo(mark, 18, UDim2.fromOffset(12, 6))
			markText = text({ Text = title, TextSize = 13, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -46, 1, 0), Parent = mark })
			local start, from
			drag(mark, function(input)
				start, from = input.Position, mark.Position
			end, function(input)
				local d = input.Position - start
				mark.Position = UDim2.new(from.X.Scale, from.X.Offset + d.X, from.Y.Scale, from.Y.Offset + d.Y)
			end)
		end
		if mark then mark.Visible = on == true end
	end
	do
		local frames, elapsed = 0, 0
		connect(RunService.Heartbeat, function(dt)
			frames, elapsed = frames + 1, elapsed + dt
			if elapsed < 0.5 then return end
			if mark and mark.Visible then
				local ping = player and math.floor(player:GetNetworkPing() * 1000) or 0
				markText.Text = title .. "  |  " .. math.floor(frames / elapsed + 0.5) .. " fps  |  " .. ping .. " ms"
			end
			frames, elapsed = 0, 0
		end)
	end

	function Window:Confetti()
		if lowPower or closing or not gui.Parent then return end
		local s = screenSize()
		local colors = { Color3.fromRGB(253, 178, 208), Color3.fromRGB(150, 100, 218), Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 200, 255) }
		for i = 1, 36 do
			local x = math.random(0, math.max(1, math.floor(s.X)))
			local bit = make("Frame", { Position = UDim2.fromOffset(x, -20), Size = UDim2.fromOffset(6, 10), Rotation = math.random(0, 180), BackgroundColor3 = colors[(i - 1) % #colors + 1], BorderSizePixel = 0, ZIndex = 60, Parent = gui })
			local seconds = 1.1 + math.random() * 0.9
			tween(bit, { Position = UDim2.fromOffset(x + math.random(-60, 60), s.Y + 20), Rotation = math.random(-360, 360) }, seconds, Enum.EasingStyle.Linear)
			task.delay(seconds + 0.05, function() bit:Destroy() end)
		end
	end

	local function hashKey(value)
		if config.KeySystem.IgnoreCase then value = string.lower(value) end
		local h = 5381
		for i = 1, #value do h = (h * 33 + string.byte(value, i)) % 2147483647 end
		return tostring(h)
	end
	local function sideFile(suffix)
		return (string.gsub(keyFile(), "_key%.txt$", suffix))
	end
	local function readText(path)
		if type(readfile) ~= "function" then return "" end
		local ran, data = pcall(readfile, path)
		return ran and type(data) == "string" and data or ""
	end
	local function writeText(path, data)
		if type(writefile) == "function" then pcall(writefile, path, data) end
	end

	local function usedAt(value)
		local mark = hashKey(value)
		for name, stamp in string.gmatch(readText(sideFile("_used.txt")), "(%d+) (%d+)") do
			if name == mark then return tonumber(stamp) end
		end
		return nil
	end
	local function markUsed(value)
		local stamp = usedAt(value)
		if stamp then return stamp end
		stamp = os.time()
		writeText(sideFile("_used.txt"), readText(sideFile("_used.txt")) .. hashKey(value) .. " " .. stamp .. "\n")
		return stamp
	end
	local function ranOut(value, info)
		local hours = info and info.Hours or config.KeySystem.ExpireHours
		local first = usedAt(value)
		return hours ~= nil and first ~= nil and os.time() - first >= hours * 3600
	end

	local function cleanKey(value)
		value = string.gsub(tostring(value or ""), "^[%s\"'`]+", "")
		return (string.gsub(value, "[%s\"'`]+$", ""))
	end

	local function keyList(ks)
		local list = ks.Keys or ks.Key
		if type(list) ~= "table" or list.Key then list = { list } end
		return list
	end

	local function listed(list)
		for _, who in ipairs(list or {}) do
			if player and (who == player.UserId or who == player.Name) then return true end
		end
		return false
	end

	local function askServer(value)
		local api = config.KeySystem.API
		if type(api) == "string" then api = { Url = api } end
		if type(api) ~= "table" then return false, "The key server is not set up." end
		local url = tostring(api.Url or "")
		if not string.match(url, "^https://") then return false, "The key server needs an https address." end
		local Http = game:GetService("HttpService")
		local payload = { key = value, userId = player and player.UserId or 0, username = player and player.Name or "", placeId = game.PlaceId }
		if api.SendHWID and type(gethwid) == "function" then
			local ran, id = pcall(gethwid)
			if ran then payload.hwid = id end
		end
		for k, v in pairs(type(api.Extra) == "table" and api.Extra or {}) do payload[k] = v end
		local send = (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
			or (type(syn) == "table" and syn.request) or (type(http) == "table" and http.request) or nil
		local ran, body, status = pcall(function()
			if send and string.upper(tostring(api.Method or "POST")) == "POST" then
				local headers = { ["Content-Type"] = "application/json" }
				for k, v in pairs(type(api.Headers) == "table" and api.Headers or {}) do headers[k] = v end
				local reply = send({ Url = url, Method = "POST", Headers = headers, Body = Http:JSONEncode(payload) })
				return reply.Body, reply.StatusCode
			end
			local parts = {}
			for k, v in pairs(payload) do table.insert(parts, k .. "=" .. Http:UrlEncode(tostring(v))) end
			local joiner = string.find(url, "?", 1, true) and "&" or "?"
			return game:HttpGet(url .. joiner .. table.concat(parts, "&")), 200
		end)
		if not ran or type(body) ~= "string" then return false, "Could not reach the key server." end
		if tonumber(status) and tonumber(status) >= 500 then return false, "The key server has a problem. Try again." end
		if type(api.Parse) == "function" then
			local parsed, valid, message, info = pcall(api.Parse, body, status)
			if not parsed then return false, "Could not read the key server's reply." end
			return valid == true, message, info
		end
		local decoded, data = pcall(function() return Http:JSONDecode(body) end)
		if decoded and type(data) == "table" then
			return data.valid == true, type(data.message) == "string" and data.message or nil,
				{ Tier = data.tier, Hours = tonumber(data.hours), Reply = data }
		end
		local word = string.lower((string.match(body, "^%s*(.-)%s*$")))
		return word == "valid" or word == "true"
	end

	local function checkKey(value)
		local ks = config.KeySystem
		value = cleanKey(value)
		if value == "" then return false, "Enter a key first." end
		local function same(a, b)
			if ks.IgnoreCase then return string.lower(tostring(a)) == string.lower(tostring(b)) end
			return a == b
		end
		if ks.API then return askServer(value) end
		if ks.Validate then
			local ran, valid, message, info = pcall(ks.Validate, value)
			if not ran then return false, "Could not check the key. Try again." end
			return valid == true, message, info
		end
		for _, entry in ipairs(keyList(ks)) do
			local data = type(entry) == "table" and entry or { Key = entry }
			if not blank(data.Key) and same(value, data.Key) then
				if data.UserId and player and data.UserId ~= player.UserId then
					return false, "That key belongs to another player."
				end
				return true, nil, { Tier = data.Tier, Hours = data.Hours }
			end
		end
		if not blank(ks.KeyUrl) then
			local ran, body = pcall(function() return game:HttpGet(ks.KeyUrl) end)
			if not ran then return false, "Could not reach the key list." end
			for line in string.gmatch(body, "[^\r\n]+") do
				local parts = {}
				for part in string.gmatch(line, "[^|]+") do table.insert(parts, (string.match(part, "^%s*(.-)%s*$"))) end
				if parts[1] and same(value, parts[1]) then
					return true, nil, { Hours = tonumber(parts[2]), Tier = parts[3] }
				end
			end
		end
		return false, "That key is not valid."
	end

	local function remember(info, stamp)
		local ks = config.KeySystem
		info = info or {}
		Window.KeyInfo = { Tier = info.Tier, Hours = info.Hours or ks.ExpireHours, Stamp = stamp or os.time() }
	end
	function Window:GetKeyTimeLeft()
		local info = self.KeyInfo
		if not info or not info.Hours then return nil end
		return math.max(0, info.Stamp + info.Hours * 3600 - os.time())
	end
	function Window:ResetKey()
		if type(writefile) ~= "function" or not config.KeySystem then return false end
		writeText(keyFile(), "")
		return true
	end

	local savedReply
	local function useSavedKey()
		local ks = config.KeySystem
		if not ks.SaveKey then return false end
		local value, stamp, owner = string.match(readText(keyFile()), "^([^\n]*)\n?(%d*)\n?(%d*)")
		if not value or value == "" then return false end
		if owner ~= "" and player and tonumber(owner) ~= player.UserId then return false end
		local valid, _, info = checkKey(value)
		if not valid or (not ks.API and ranOut(value, info)) then return false end
		savedReply = info and (info.Reply or info)
		remember(info, ks.API and os.time() or usedAt(value) or tonumber(stamp) or 0)
		local left = Window:GetKeyTimeLeft()
		return left == nil or left > 0
	end

	local SERVICES = {
		{ "Discord", "Discord", "users", { 110, 125, 245 } },
		{ "YouTube", "YouTube", "play", { 255, 60, 60 } },
		{ "Telegram", "Telegram", "wifi", { 60, 175, 230 } },
		{ "GitHub", "GitHub", "code", { 200, 200, 205 } },
	}

	local function showKey(onUnlock)
		local ks = config.KeySystem
		local providers = {}
		for _, service in ipairs(SERVICES) do
			local link = ks[service[1]]
			if type(link) == "string" and not blank(link) then
				table.insert(providers, { Name = service[2], Link = link, Icon = service[3], Color = Color3.fromRGB(service[4][1], service[4][2], service[4][3]) })
			end
		end
		for _, extra in ipairs(ks.Providers or {}) do
			if not blank(extra.Link) then table.insert(providers, extra) end
		end
		if not blank(ks.Link) then table.insert(providers, { Name = "Get key", Link = ks.Link }) end

		local columns = #providers > 4 and 3 or math.max(1, math.min(2, #providers))
		local rows = math.ceil(#providers / columns)
		local gridHeight = math.min(rows, 3) * 46
		setBackdrop(ks.Blur)
		local extra = ks.SaveKey and 26 or 0
		local website = not blank(ks.Website) and tostring(ks.Website) or nil
		local siteRow = website and 50 or 0
		local remembering = true
		local width, height = columns == 3 and 460 or 380, 232 + gridHeight + extra + siteRow
		width = math.clamp(tonumber(ks.Width) or width, 320, 640)
		local card = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(width, height), BackgroundColor3 = theme.Background, Active = true, Parent = gui }, { corner(20) })
		sheen(card)
		local s = screenSize()
		local cardScale = make("UIScale", { Scale = 0.5, Parent = card })
		tween(cardScale, { Scale = math.min(1.15, s.X * 0.94 / width, s.Y * 0.94 / height) }, 0.55, Enum.EasingStyle.Back)
		logo(card, 38, UDim2.fromOffset(18, 16))
		text({ Text = ks.Title or title, Font = Enum.Font.BuilderSansBold, TextSize = 21, Position = UDim2.fromOffset(68, 14), Size = UDim2.new(1, -118, 0, 24), Parent = card })
		text({ Text = ks.Note or "Get a key from our website, then paste it.", TextColor3 = theme.Muted, TextSize = 14, Position = UDim2.fromOffset(68, 39), Size = UDim2.new(1, -86, 0, 18), Parent = card })
		if ks.CloseButton == true then
			local x = button({ Position = UDim2.new(1, -44, 0, 14), Size = UDim2.fromOffset(30, 30), Parent = card }, 15)
			lively(x)
			icon("x", x, UDim2.fromOffset(7, 7), 16)
			connect(x.Activated, function() Window:Destroy() end)
		end

		local input = make("TextBox", {
			Position = UDim2.fromOffset(18, 70), Size = UDim2.new(1, -36, 0, 46), BackgroundColor3 = theme.Element,
			BorderSizePixel = 0, Text = "", PlaceholderText = "Paste your key", PlaceholderColor3 = theme.Muted,
			TextColor3 = theme.Text, Font = Enum.Font.Code, TextSize = 16, ClearTextOnFocus = false, ClipsDescendants = true, Parent = card,
		}, { corner(12) })
		local edge = outline(input)
		if type(getclipboard) == "function" then
			input.Size = UDim2.new(1, -108, 0, 46)
			local paste = button({ Position = UDim2.new(1, -84, 0, 70), Size = UDim2.fromOffset(66, 46), Text = "Paste", Parent = card }, 12)
			lively(paste)
			connect(paste.Activated, function()
				local ran, value = pcall(getclipboard)
				if ran then input.Text = tostring(value) end
			end)
		end
		connect(input.Focused, function() tween(edge, { Color = theme.Accent }) end)
		local note = text({ Text = "", TextColor3 = theme.Muted, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(18, 120), Size = UDim2.new(1, -36, 0, 18), Parent = card })
		local unlock = button({ Position = UDim2.fromOffset(18, 142), Size = UDim2.new(1, -36, 0, 46), BackgroundColor3 = theme.Accent, Text = "Unlock", TextSize = 17, Font = Enum.Font.BuilderSansBold, TextColor3 = theme.OnAccent, Parent = card }, 12)
		lively(unlock, "Accent", "Muted")
		text({ Text = #providers > 0 and "Our links" or "", TextColor3 = theme.Muted, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(18, 196 + extra + siteRow), Size = UDim2.new(1, -36, 0, 16), Parent = card })
		if website then
			local site = button({ Position = UDim2.fromOffset(18, 194 + extra), Size = UDim2.new(1, -36, 0, 42), Text = "Get key", TextSize = 16, Font = Enum.Font.BuilderSansBold, Parent = card }, 12)
			lively(site)
			local ring = outline(site, Color3.fromRGB(203, 140, 219))
			noPaint[ring] = "all"
			icon("link", site, UDim2.new(0, 14, 0.5, -9), 18)
			connect(site.Activated, function()
				local copied = Window:Copy(website)
				note.Text = copied and "Website link copied. Open it in your browser." or "Open the website shown in the notice."
				if copied then
					site.Text = "Copied!"
					task.delay(1.5, function()
						if site.Parent then site.Text = "Get key" end
					end)
				else
					toast({ Title = "Get your key", Content = website, Icon = "link", Duration = 10 })
				end
			end)
		end
		if ks.SaveKey then
			local keep = button({ Position = UDim2.new(0.5, -80, 0, 192), Size = UDim2.fromOffset(160, 24), BackgroundTransparency = 1, Parent = card }, 8)
			local square = make("Frame", { Position = UDim2.fromOffset(10, 4), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = keep }, { corner(5) })
			outline(square, theme.Muted)
			local tick = icon("check", square, UDim2.fromOffset(2, 2), 12, theme.OnAccent)
			text({ Text = "Remember my key", TextSize = 13, TextColor3 = theme.Muted, Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -36, 1, 0), Parent = keep })
			connect(keep.Activated, function()
				remembering = not remembering
				tick.Visible = remembering
				tween(square, { BackgroundTransparency = remembering and 0 or 1 }, 0.15)
			end)
		end

		local grid = make("ScrollingFrame", { Position = UDim2.fromOffset(14, 218 + extra + siteRow), Size = UDim2.new(1, -28, 0, gridHeight), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.fromOffset(0, rows * 46), Parent = card })
		for i, provider in ipairs(providers) do
			local column, line = (i - 1) % columns, math.floor((i - 1) / columns)
			local get = button({ Position = UDim2.new(column / columns, 4, 0, line * 46), Size = UDim2.new(1 / columns, -8, 0, 40), Parent = grid }, 10)
			lively(get)
			local stripe = make("Frame", { Position = UDim2.new(0, 0, 0.5, -10), Size = UDim2.fromOffset(3, 20), BackgroundColor3 = provider.Color or theme.Accent, BorderSizePixel = 0, Parent = get }, { round() })
			noPaint[stripe] = "all"
			icon(blank(provider.Icon) and "link" or provider.Icon, get, UDim2.new(0, 12, 0.5, -8), 16, provider.Color)
			local caption = text({ Text = provider.Name, TextSize = 14, Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -40, 1, 0), Parent = get })
			connect(get.Activated, function()
				local copied = Window:Copy(provider.Link)
				note.Text = copied and (provider.Name .. " link copied") or (provider.Name .. " link is in the notice")
				if copied then
					caption.Text = "Copied!"
					task.delay(1.5, function()
						if caption.Parent then caption.Text = provider.Name end
					end)
				end
				if not copied then
					toast({ Title = provider.Name, Content = provider.Link, Icon = "link", Duration = 10 })
				end
			end)
		end

		local busy, tries, attempt = false, 0, 0
		local waitUntil = tonumber(readText(sideFile("_wait.txt"))) or 0
		local spinner = icon("repeat", unlock, UDim2.new(1, -36, 0.5, -10), 20, theme.OnAccent)
		spinner.Visible = false
		local spin
		local function working(on)
			busy = on
			unlock.Text = on and "Checking..." or "Unlock"
			spinner.Visible = on
			if spin then spin:Disconnect(); spin = nil end
			if on then
				spin = connect(RunService.Heartbeat, function(dt) spinner.Rotation = (spinner.Rotation + dt * 360) % 360 end)
			end
		end
		local function countdown()
			if os.time() >= waitUntil then return end
			task.spawn(function()
				while card.Parent and not closing and os.time() < waitUntil do
					note.Text = "Locked for " .. (waitUntil - os.time()) .. " seconds"
					task.wait(0.5)
				end
				if card.Parent then note.Text = "You can try again." end
			end)
		end
		local function reject(value, message)
			working(false)
			tries = tries + 1
			if tries >= (tonumber(ks.MaxAttempts) or 5) then
				tries, waitUntil = 0, os.time() + (tonumber(ks.Cooldown) or 30)
				writeText(sideFile("_wait.txt"), tostring(waitUntil))
			end
			local left = (tonumber(ks.MaxAttempts) or 5) - tries
			note.Text = (message or "That key is not valid.") .. (tries > 0 and ("  (" .. left .. " tries left)") or "")
			tween(edge, { Color = Color3.fromRGB(255, 95, 95) })
			input.Text = ""
			for i, offsetX in ipairs({ -12, 10, -6, 0 }) do
				task.delay((i - 1) * 0.06, function() tween(card, { Position = UDim2.new(0.5, offsetX, 0.5, 0) }, 0.06) end)
			end
			fire(ks.OnFail, value, message)
			countdown()
		end
		local function accept(value, info)
			local stamp = ks.API and os.time() or markUsed(value)
			if config.Confetti ~= false then Window:Confetti() end
			if ks.SaveKey and remembering then
				writeText(keyFile(), value .. "\n" .. stamp .. "\n" .. tostring(player and player.UserId or ""))
			else
				writeText(keyFile(), "")
			end
			remember(info, stamp)
			tween(edge, { Color = Color3.fromRGB(80, 210, 130) })
			note.Text = info and info.Tier and ("Key accepted: " .. info.Tier) or "Key accepted"
			working(false)
			busy = true
			unlock.Text = "Welcome"
			task.delay(0.6, function()
				if closing then return end
				locked = false
				card:Destroy()
				setBackdrop(false)
				fire(ks.OnUnlock, info and (info.Reply or info))
				emit("Unlock")
				onUnlock()
			end)
		end
		local function submit()
			if busy then return end
			if os.time() < waitUntil then
				note.Text = "Too many tries. Wait " .. (waitUntil - os.time()) .. " seconds."
				return
			end
			local value = cleanKey(input.Text)
			if value == "" then
				note.Text = "Enter a key first."
				return
			end
			working(true)
			note.Text = ""
			tween(edge, { Color = theme.Stroke })
			attempt = attempt + 1
			local mine, finished = attempt, false
			task.spawn(function()
				local valid, message, info = checkKey(value)
				if finished or mine ~= attempt or closing or not card.Parent then return end
				finished = true
				if valid and not ks.API and ranOut(value, info) then
					valid, message = false, "That key has expired. Get a new one."
				end
				if valid then accept(value, info) else reject(value, message) end
			end)
			task.delay(tonumber(ks.Timeout) or 15, function()
				if finished or mine ~= attempt or closing or not card.Parent then return end
				finished = true
				working(false)
				note.Text = "The check took too long. Try again."
			end)
		end
		countdown()
		connect(unlock.Activated, submit)
		connect(input.FocusLost, function(enter)
			tween(edge, { Color = theme.Stroke })
			if enter then submit() end
		end)
	end

	local function opened()
		if closing then return end
		applyTiers()
		setBackdrop(false)
		showFloaters(true)
		if config.StartHidden then
			opener.Visible = true
			tween(openerScale, { Scale = 1 }, 0.45, Enum.EasingStyle.Back)
		else
			Window:SetOpen(true)
		end
		updateBlur()
		if config.Watermark then Window:SetWatermark(true) end
		if config.ActiveList then Window:SetActiveList(true) end
		releaseQueued()
		emit("Loaded")
		if config.KeySystem then
			local elapsed = 0
			connect(RunService.Heartbeat, function(dt)
				elapsed = elapsed + dt
				if elapsed < 2 then return end
				elapsed = 0
				if not locked and Window:GetKeyTimeLeft() == 0 then
					Window:Logout()
					toast({ Title = "Key expired", Content = "Enter a new key to continue.", Type = "warning", Duration = 8 })
				end
			end)
		end
		local music = type(config.Music) == "table" and config.Music or {}
		if music.Widget then Window:SetMusicWidget(true) end
		if music.AutoPlay then Music:Play(1) end
		if config.AutoSave then
			task.delay(1.5, function()
				Window:LoadConfig(config.ConfigName)
				local elapsed = 0
				connect(RunService.Heartbeat, function(dt)
					elapsed = elapsed + dt
					if elapsed >= 3 and not closing then
						elapsed = 0
						Window:SaveConfig(config.ConfigName)
					end
				end)
			end)
		end
	end

	local function reveal()
		loadingNow = false
		if not locked then
			opened()
			return
		end
		if listed(config.KeySystem.Blacklist) then
			toast({ Title = "Access denied", Content = "You cannot use this menu.", Type = "error", Duration = 8 })
			return
		end
		task.spawn(function()
			local free = listed(config.KeySystem.Whitelist)
			if closing then return end
			if free then remember({ Tier = "Whitelisted" }); Window.KeyInfo.Hours = nil end
			if free or useSavedKey() then
				locked = false
				fire(config.KeySystem.OnUnlock, savedReply)
				emit("Unlock")
				opened()
			else
				showKey(opened)
			end
		end)
	end

	do
		local sound = make("Sound", { Name = "CresentMusic", Volume = 0.5, Looped = false, Parent = game:GetService("SoundService") })
		gui.Destroying:Connect(function() sound:Destroy() end)
		Music = { Tracks = {}, Index = 0, Volume = 0.5, Loop = "All", Shuffle = false, Playing = false, Status = "Nothing playing", Sound = sound }
		local listeners, token = {}, 0

		local function changed()
			for _, listener in ipairs(listeners) do listener() end
		end
		function Music:OnChanged(listener)
			table.insert(listeners, listener)
			listener()
		end
		function Music:Current()
			return self.Tracks[self.Index]
		end

		local function hash(value)
			local h = 5381
			for i = 1, #value do h = (h * 33 + string.byte(value, i)) % 2147483647 end
			return h
		end
		local function resolve(track)
			if track.Id then
				return "rbxassetid://" .. tostring(string.match(tostring(track.Id), "%d+"))
			end
			if type(getcustomasset) ~= "function" then
				return nil, "Links and files are not supported here. Use an audio Id."
			end
			if track.File then return getcustomasset(track.File) end
			if track.Url then
				local extension = string.match(string.lower(track.Url), "%.ogg") and ".ogg" or ".mp3"
				local file = "Cresent_song_" .. hash(track.Url) .. extension
				if not isfile(file) then writefile(file, game:HttpGet(track.Url)) end
				return getcustomasset(file)
			end
			return nil, "This track has no Id, Url or File."
		end

		local function fail(message)
			Music.Playing, Music.Status = false, "Couldn't play"
			changed()
			Window:Notify({ Title = "Music", Content = message, Type = "error", Duration = 6 })
			for _, handler in ipairs(Music.ErrorHandlers) do fire(handler, message) end
		end

		function Music:Play(index)
			if #self.Tracks == 0 then return end
			index = tonumber(index)
			self.Index = ((index or math.max(self.Index, 1)) - 1) % #self.Tracks + 1
			token = token + 1
			local mine, track = token, self.Tracks[self.Index]
			self.Paused = false
			if self.Last and self.Last ~= track then
				table.insert(self.History, self.Last)
				if #self.History > 50 then table.remove(self.History, 1) end
			end
			self.Last = track
			sound.Volume = self.Volume
			sound:Stop()
			self.Playing, self.Status = true, "Loading..."
			changed()
			task.spawn(function()
				local ok, asset, reason = pcall(resolve, track)
				if mine ~= token or closing then return end
				if not ok or not asset then
					fail(reason or "That song could not be downloaded.")
					return
				end
				sound.SoundId = asset
				sound.TimePosition = 0
				if Music.FadeTime > 0 then
					sound.Volume = 0
					tween(sound, { Volume = Music.Volume }, Music.FadeTime, Enum.EasingStyle.Linear)
				end
				sound:Play()
				if not self.Playing then sound:Pause() end
				self.Status = "Now playing"
				changed()
				task.delay(8, function()
					if mine == token and not closing and not sound.IsLoaded then
						fail("Couldn't load. The audio may be private or removed.")
					end
				end)
			end)
		end
		Music.FadeOut, Music.Paused = 0.25, false
		function Music:Pause()
			self.Playing, self.Paused = false, true
			local mine = token
			if self.FadeOut > 0 then
				tween(sound, { Volume = 0 }, self.FadeOut, Enum.EasingStyle.Linear)
				task.delay(self.FadeOut, function()
					if mine == token and Music.Paused then sound:Pause() end
				end)
			else
				sound:Pause()
			end
			changed()
		end
		function Music:Toggle()
			if self.Playing then
				self:Pause()
			elseif self.Paused and self.Index > 0 then
				self.Playing, self.Paused = true, false
				sound:Resume()
				tween(sound, { Volume = self.Volume }, 0.25, Enum.EasingStyle.Linear)
				changed()
			else
				self:Play()
			end
		end
		function Music:Stop()
			token = token + 1
			self.Paused = false
			sound:Stop()
			self.Playing, self.Status = false, "Stopped"
			changed()
		end
		function Music:Next(automatic)
			local count = #self.Tracks
			if count == 0 then return end
			while #self.UpNext > 0 do
				local queued = table.find(self.Tracks, table.remove(self.UpNext, 1))
				if queued then self:Play(queued); return end
			end
			if self.Shuffle and count > 1 then
				local pick = math.random(1, count - 1)
				if pick >= self.Index then pick = pick + 1 end
				self:Play(pick)
			elseif automatic and self.Loop == "Off" and self.Index >= count then
				self:Stop()
			else
				self:Play(self.Index + 1)
			end
		end
		function Music:Previous()
			if sound.TimePosition > 3 then
				sound.TimePosition = 0
				return
			end
			if self.Shuffle then
				while #self.History > 0 do
					local earlier = table.find(self.Tracks, table.remove(self.History))
					if earlier then
						self.Last = nil
						self:Play(earlier)
						return
					end
				end
			end
			self:Play(self.Index - 1)
		end
		function Music:SetVolume(value)
			value = tonumber(value)
			if not value then return end
			self.Volume = math.clamp(value, 0, 1)
			tween(sound, { Volume = self.Volume }, 0.1)
			changed()
		end
		function Music:Seek(alpha)
			alpha = tonumber(alpha)
			if not alpha then return end
			if sound.TimeLength > 0 then sound.TimePosition = math.clamp(alpha, 0, 1) * sound.TimeLength end
		end
		function Music:SetShuffle(on)
			self.Shuffle = on == true
			changed()
		end
		function Music:SetLoop(mode)
			self.Loop = mode
			changed()
		end
		function Music:Remove(index)
			index = tonumber(index)
			if not index then return end
			if not self.Tracks[index] then return end
			if index == self.Index then
				self:Stop()
				self.Index = 0
			elseif index < self.Index then
				self.Index = self.Index - 1
			end
			table.remove(self.Tracks, index)
			changed()
		end

		function Music:Move(from, to)
			from, to = tonumber(from), tonumber(to)
			if not from or not to then return end
			local count = #self.Tracks
			if not self.Tracks[from] or count < 2 then return end
			to = math.clamp(to, 1, count)
			local current = self.Tracks[self.Index]
			table.insert(self.Tracks, to, table.remove(self.Tracks, from))
			self.Index = current and table.find(self.Tracks, current) or 0
			changed()
		end
		function Music:SetSpeed(value)
			value = tonumber(value)
			if not value then return end
			self.Speed = math.clamp(value, 0.5, 2)
			sound.PlaybackSpeed = self.Speed
			changed()
		end
		function Music:ToggleMute()
			if self.Volume > 0 then
				self.Before = self.Volume
				self:SetVolume(0)
			else
				self:SetVolume(self.Before or 0.5)
			end
		end
		Music.Speed = 1
		local listFile = "Cresent_playlist_" .. (string.gsub(title, "[^%w_%-]", "_")) .. ".json"
		function Music:SaveList()
			if type(writefile) ~= "function" then return false end
			return (pcall(function() writefile(listFile, game:GetService("HttpService"):JSONEncode(self.Tracks)) end))
		end
		function Music:LoadList()
			if type(readfile) ~= "function" then return false end
			local ran, data = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(listFile)) end)
			if not ran or type(data) ~= "table" then return false end
			self:Stop()
			self.Tracks, self.Index = data, 0
			changed()
			return true
		end

		local function toTrack(value)
			if type(value) == "table" then
				local track = {
					Name = value.Name or value.name, Artist = value.Artist or value.artist,
					Id = value.Id or value.id, Url = value.Url or value.url, File = value.File or value.file,
				}
				for key, field in pairs(track) do
					if blank(field) then track[key] = nil end
				end
				if track.Id and not string.match(tostring(track.Id), "%d+") then track.Id = nil end
				if track.Id or track.Url or track.File then return track end
				return nil
			end
			local s = string.match(tostring(value or ""), "^%s*(.-)%s*$")
			if string.match(s, "^https?://") then
				return { Name = string.match(s, "([^/%?]+)%??[^/]*$"), Url = s }
			end
			if string.match(string.lower(s), "%.mp3$") or string.match(string.lower(s), "%.ogg$") then
				return { Name = string.match(s, "([^/\\]+)$"), File = s }
			end
			local id = string.match(s, "^%d+$") or string.match(s, "rbxassetid://(%d+)")
			if id then return { Id = id } end
			return nil
		end

		function Music:GetInfo(id)
			local ran, info = pcall(function()
				return game:GetService("MarketplaceService"):GetProductInfo(tonumber(id))
			end)
			if not ran or type(info) ~= "table" then return nil end
			return { Name = info.Name, Artist = info.Creator and info.Creator.Name, Id = tonumber(id) }
		end

		function Music:Add(value)
			local track = toTrack(value)
			if not track then return nil end
			local needsName = track.Id and not track.Name
			track.Name = track.Name or (track.Id and ("Audio " .. tostring(track.Id))) or "Song"
			table.insert(self.Tracks, track)
			changed()
			if needsName then
				task.spawn(function()
					local info = Music:GetInfo(track.Id)
					if info and info.Name then
						track.Name, track.Artist = info.Name, track.Artist or info.Artist
						changed()
					end
				end)
			end
			return #self.Tracks, track
		end
		function Music:AddMany(list)
			local added = 0
			for _, value in ipairs(list or {}) do
				if self:Add(value) then added = added + 1 end
			end
			return added
		end
		function Music:PlayNow(value)
			local index = self:Add(value)
			if index then self:Play(index) end
			return index
		end
		function Music:Find(query)
			local q = string.lower(tostring(query))
			for i, track in ipairs(self.Tracks) do
				if string.find(string.lower(tostring(track.Name)), q, 1, true) then return i, track end
			end
			return nil
		end
		function Music:PlayByName(query)
			local i = self:Find(query)
			if i then self:Play(i) end
			return i ~= nil
		end
		function Music:GetTracks() return self.Tracks end
		function Music:GetPosition() return sound.TimePosition or 0 end
		function Music:GetDuration() return sound.TimeLength or 0 end
		function Music:Clear()
			self:Stop()
			self.Tracks, self.Index = {}, 0
			changed()
		end
		function Music:ShuffleList()
			local current = self.Tracks[self.Index]
			for i = #self.Tracks, 2, -1 do
				local j = math.random(1, i)
				self.Tracks[i], self.Tracks[j] = self.Tracks[j], self.Tracks[i]
			end
			self.Index = current and table.find(self.Tracks, current) or 0
			changed()
		end

		function Music:Search(keyword, limit)
			local ran, results = pcall(function()
				local assets = game:GetService("AssetService")
				local params = Instance.new("AudioSearchParams")
				params.SearchKeyword = tostring(keyword)
				local ok, pages = pcall(function() return assets:SearchAudioAsync(params) end)
				if not ok then pages = assets:SearchAudio(params) end
				local found = {}
				for _, audio in ipairs(pages:GetCurrentPage()) do
					table.insert(found, { Name = audio.Title, Artist = audio.Artist, Id = audio.Id, Duration = audio.Duration })
					if #found >= (limit or 20) then break end
				end
				return found
			end)
			if not ran then return nil, "Song search is not available here." end
			return results
		end

		function Music:Fetch(url)
			local ran, body = pcall(function() return game:HttpGet(url) end)
			if not ran then return 0, "Could not download the list." end
			if string.match(body, "^%s*%[") then
				local ok, list = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end)
				if ok and type(list) == "table" then return self:AddMany(list) end
				return 0, "That list is not valid JSON."
			end
			local added = 0
			for line in string.gmatch(body, "[^\r\n]+") do
				local name, source = string.match(line, "^%s*(.-)%s*|%s*(.-)%s*$")
				local track = toTrack(source or line)
				if track then
					if name and name ~= "" then track.Name = name end
					self:Add(track)
					added = added + 1
				end
			end
			return added
		end

		function Music:LoadFolder(path)
			if type(listfiles) ~= "function" then return 0, "Folders are not supported here." end
			local ran, files = pcall(listfiles, path or "")
			if not ran then return 0, "Folder not found." end
			local added = 0
			for _, file in ipairs(files) do
				local lower = string.lower(file)
				if string.match(lower, "%.mp3$") or string.match(lower, "%.ogg$") then
					self:Add({ Name = string.match(file, "([^/\\]+)%.%w+$"), File = file })
					added = added + 1
				end
			end
			return added
		end

		local effect
		Music.Effect = "Normal"
		function Music:SetEffect(name)
			if effect then effect:Destroy(); effect = nil end
			local bands = { Bass = { 9, 0, -2 }, Vocal = { -6, 5, 1 }, Soft = { -2, -3, -10 } }
			if bands[name] then
				effect = make("EqualizerSoundEffect", { LowGain = bands[name][1], MidGain = bands[name][2], HighGain = bands[name][3], Parent = sound })
			elseif name == "Echo" then
				effect = make("EchoSoundEffect", { Delay = 0.25, Feedback = 0.35, WetLevel = -8, Parent = sound })
			else
				name = "Normal"
			end
			self.Effect = name
			changed()
		end

		local sleepToken = 0
		function Music:SetSleep(minutes)
			minutes = tonumber(minutes)
			sleepToken = sleepToken + 1
			local mine = sleepToken
			if not minutes or minutes <= 0 then return end
			task.delay(minutes * 60, function()
				if mine == sleepToken and not closing then
					Music:Pause()
					Window:Notify({ Title = "Sleep timer", Content = "Music paused.", Icon = "clock" })
				end
			end)
		end

		Music.FadeTime = 0.8
		function Music:SetFade(seconds)
			self.FadeTime = math.max(0, tonumber(seconds) or 0)
		end

		function Music:On(event, callback)
			local readers = {
				TrackChanged = function() return Music:Current() end,
				StateChanged = function() return Music.Playing end,
				VolumeChanged = function() return Music.Volume end,
				QueueChanged = function() return #(Music.UpNext or {}) end,
			}
			local direct = { Ended = Music.EndedHandlers, Error = Music.ErrorHandlers }
			if direct[event] then
				local list = direct[event]
				table.insert(list, callback)
				return { Disconnect = function()
					local i = table.find(list, callback)
					if i then table.remove(list, i) end
				end }
			end
			local read = readers[event]
			if not read then return false end
			local last = read()
			local function listener()
				local now = read()
				if now ~= last then
					last = now
					fire(callback, now)
				end
			end
			table.insert(listeners, listener)
			return { Disconnect = function()
				local i = table.find(listeners, listener)
				if i then table.remove(listeners, i) end
			end }
		end

		Music.UpNext, Music.History = {}, {}
		local endedHandlers, errorHandlers = {}, {}
		Music.ErrorHandlers, Music.EndedHandlers = errorHandlers, endedHandlers

		function Music:Queue(value)
			local track = type(value) == "number" and self.Tracks[value] or nil
			if not track then
				local _, added = self:Add(value)
				track = added
			end
			if not track then return false end
			table.insert(self.UpNext, track)
			changed()
			return true
		end
		function Music:GetQueue() return self.UpNext end
		function Music:ClearQueue()
			self.UpNext = {}
			changed()
		end
		function Music:ToggleFavorite(index)
			local track = self.Tracks[index or self.Index]
			if not track then return false end
			track.Favorite = not track.Favorite or nil
			changed()
			return track.Favorite == true
		end
		function Music:GetFavorites()
			local list = {}
			for _, track in ipairs(self.Tracks) do
				if track.Favorite then table.insert(list, track) end
			end
			return list
		end
		function Music:Rename(index, name)
			local track = self.Tracks[index]
			if not track or blank(name) then return false end
			track.Name = tostring(name)
			changed()
			return true
		end
		function Music:SeekBy(seconds)
			seconds = tonumber(seconds)
			if not seconds then return end
			if (sound.TimeLength or 0) > 0 then
				sound.TimePosition = math.clamp(sound.TimePosition + seconds, 0, sound.TimeLength)
			end
		end
		function Music:GetState()
			return {
				Track = self:Current(), Index = self.Index, Playing = self.Playing, Position = self:GetPosition(),
				Duration = self:GetDuration(), Volume = self.Volume, Loop = self.Loop, Shuffle = self.Shuffle,
				Speed = self.Speed, Effect = self.Effect, Queued = #self.UpNext,
			}
		end
		function Music:FormatTime(seconds)
			seconds = math.max(0, math.floor(seconds or 0))
			return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
		end
		function Music:Export()
			return game:GetService("HttpService"):JSONEncode(self.Tracks)
		end
		function Music:Import(value)
			local ran, list = pcall(function() return game:GetService("HttpService"):JSONDecode(value) end)
			if not ran or type(list) ~= "table" then return 0 end
			return self:AddMany(list)
		end

		connect(sound.Ended, function()
			for _, handler in ipairs(endedHandlers) do fire(handler, Music:Current()) end
			if Music.Loop == "One" then
				sound.TimePosition = 0
				sound:Play()
			else
				Music:Next(true)
			end
		end)
		Window.Music = Music
	end

	if mini then
		connect(miniPrevious.Activated, function() Music:Previous() end)
		connect(miniPlay.Activated, function() Music:Toggle() end)
		connect(miniNext.Activated, function() Music:Next() end)
		Music:OnChanged(function()
			local track = Music:Current()
			miniTitle.Text = track and track.Name or "Nothing playing"
			miniPlayIcon.Image = assetUrl(Music.Playing and "pause" or "play")
		end)
	end

	do
		local widget
		function Window:SetMusicWidget(on)
			Window.WidgetOn = on == true
			if on and not widget and Music then
				widget = make("Frame", { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(272, 78), BackgroundColor3 = theme.Background, BorderSizePixel = 0, Active = true, Parent = gui }, { corner(16) })
				sheen(widget)
				local disc = make("Frame", { Position = UDim2.fromOffset(10, 13), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = theme.Background, BorderSizePixel = 0, Parent = widget }, { round() })
				outline(disc)
				logo(disc, 30, UDim2.fromOffset(11, 11))
				local songName = text({ Text = "Nothing playing", TextSize = 14, Position = UDim2.fromOffset(72, 8), Size = UDim2.new(1, -106, 0, 18), Parent = widget })
				local hide = button({ Position = UDim2.new(1, -30, 0, 6), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, Parent = widget }, 11)
				icon("x", hide, UDim2.fromOffset(5, 5), 12, theme.Muted)
				local function control(x, iconName)
					local b = button({ Position = UDim2.fromOffset(x, 32), Size = UDim2.fromOffset(34, 28), Parent = widget }, 9)
					lively(b)
					return b, icon(iconName, b, UDim2.fromOffset(10, 7), 14)
				end
				local previous = control(72, "skip-back")
				local play, playIcon = control(112, "play")
				local following = control(152, "skip-forward")
				local timeText = text({ Text = "0:00", TextColor3 = theme.Muted, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -74, 0, 37), Size = UDim2.fromOffset(62, 18), Parent = widget })
				local bar = make("Frame", { Position = UDim2.new(0, 72, 1, -10), Size = UDim2.new(1, -86, 0, 3), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = widget }, { round() })
				local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = bar }, { round() })
				connect(previous.Activated, function() Music:Previous() end)
				connect(play.Activated, function() Music:Toggle() end)
				connect(following.Activated, function() Music:Next() end)
				connect(hide.Activated, function() Window:SetMusicWidget(false) end)
				local start, from, moving
				drag(widget, function(input)
					start, from, moving = input.Position, widget.Position, false
				end, function(input)
					local d = input.Position - start
					if not moving and d.Magnitude < 8 then return end
					moving = true
					local s = screenSize()
					widget.Position = UDim2.fromOffset(math.clamp(from.X.Offset + d.X, 0, math.max(0, s.X - 272)), math.clamp(from.Y.Offset + d.Y, 0, math.max(0, s.Y - 78)))
				end)
				Music:OnChanged(function()
					local track = Music:Current()
					songName.Text = track and track.Name or "Nothing playing"
					playIcon.Image = assetUrl(Music.Playing and "pause" or "play")
				end)
				local widgetGap = 0
				connect(RunService.Heartbeat, function(dt)
					widgetGap = widgetGap + dt
					if not widget.Visible or widgetGap < 0.2 then return end
					widgetGap = 0
					local sound = Music.Sound
					local total, position = sound.TimeLength or 0, sound.TimePosition or 0
					fill.Size = UDim2.fromScale(total > 0 and math.clamp(position / total, 0, 1) or 0, 1)
					timeText.Text = string.format("%d:%02d", math.floor(position / 60), math.floor(position % 60))
				end)
			end
			if widget then widget.Visible = on == true end
		end
	end

	do
		local activity = { Log = {}, Since = {}, Notify = false }
		local listeners = {}
		function activity:OnChanged(listener)
			table.insert(listeners, listener)
			listener()
		end
		local function changed()
			for _, listener in ipairs(listeners) do listener() end
		end
		local function record(who, joined)
			activity.Since[who.UserId] = joined and os.time() or nil
			table.insert(activity.Log, 1, { Name = who.DisplayName, User = who.Name, Joined = joined, Time = os.date("%H:%M") })
			if #activity.Log > 40 then table.remove(activity.Log) end
			if activity.Notify then
				Window:Notify({ Title = who.DisplayName, Content = joined and "joined the server" or "left the server", Icon = "users", Duration = 3 })
			end
			changed()
		end
		for _, who in ipairs(Players:GetPlayers()) do activity.Since[who.UserId] = os.time() end
		connect(Players.PlayerAdded, function(who) record(who, true) end)
		connect(Players.PlayerRemoving, function(who)
			record(who, false)
			task.delay(0.1, changed)
		end)
		Window.Activity = activity
	end

	do
		local panel = make("ScrollingFrame", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -132, 0, 46), Size = UDim2.fromOffset(250, 0),
			BackgroundColor3 = theme.Background, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(),
			Visible = false, ZIndex = 8, Active = true, Parent = main,
		}, { corner(12), make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }), make("UIStroke", { Color = theme.Stroke }) })

		local function jump(holder, record)
			searchBox.Text = ""
			panel.Visible = false
			if record.section then record.section.closed = false; record.section.arrow.Rotation = 0 end
			if record.group then record.group.pages:Select(record.group.name) end
			selectTab(record.tab)
			applySearch()
			task.delay(0.4, function()
				if not holder.Parent then return end
				local page = record.tab.page
				local y = (holder.AbsolutePosition.Y - page.AbsolutePosition.Y) / math.max(scale.Scale, 0.1) + page.CanvasPosition.Y - 10
				tween(page, { CanvasPosition = Vector2.new(0, math.max(0, y)) }, 0.35)
				local flash = make("UIStroke", { Color = theme.Accent, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = holder })
				tween(flash, { Transparency = 1 }, 1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				task.delay(1.5, function() flash:Destroy() end)
			end)
		end

		connect(searchBox:GetPropertyChangedSignal("Text"), function()
			for _, child in ipairs(panel:GetChildren()) do
				if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
			end
			local q = string.lower(searchBox.Text)
			if q == "" then
				panel.Visible = false
				return
			end
			local found = {}
			for holder, record in pairs(records) do
				if record.shown and type(record.name) == "string" and record.name ~= "" and not record.tab.hidden and string.find(string.lower(record.name), q, 1, true) then
					table.insert(found, { holder = holder, record = record })
				end
			end
			table.sort(found, function(a, b) return a.record.name < b.record.name end)
			local total = math.min(#found, 12)
			for i = 1, total do
				local item = found[i]
				local b = button({ LayoutOrder = i, Size = UDim2.new(1, -4, 0, 42), BackgroundColor3 = theme.Background, ZIndex = 8, Parent = panel }, 9)
				lively(b, "Background")
				text({ Text = item.record.name, TextSize = 14, Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -20, 0, 18), Parent = b })
				text({ Text = item.record.tab.label.Text, TextSize = 12, TextColor3 = theme.Muted, Position = UDim2.fromOffset(12, 22), Size = UDim2.new(1, -20, 0, 16), Parent = b })
				b.Activated:Connect(function() jump(item.holder, item.record) end)
			end
			if total == 0 then
				text({ Text = "Nothing found", TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 36), Parent = panel })
			end
			panel.Visible = true
			panel.CanvasSize = UDim2.fromOffset(0, total * 45)
			panel.Size = UDim2.fromOffset(250, math.clamp(total * 45, 36, 230))
		end)

		connect(UserInputService.InputBegan, function(input)
			if input.KeyCode == Enum.KeyCode.K and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and isOpen then
				searchBox:CaptureFocus()
			end
		end)
	end

	do
		local grip = make("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, Text = "", ZIndex = 9, Parent = main })
		for _, dot in ipairs({ { 16, 8 }, { 12, 12 }, { 16, 12 }, { 8, 16 }, { 12, 16 }, { 16, 16 } }) do
			make("Frame", { Position = UDim2.fromOffset(dot[1], dot[2]), Size = UDim2.fromOffset(2, 2), BackgroundColor3 = theme.Muted, BorderSizePixel = 0, Parent = grip })
		end
		local center
		drag(grip, function()
			if positionLocked or not isOpen then return false end
			center = main.AbsolutePosition + main.AbsoluteSize / 2
		end, function(input)
			local factor = math.max((input.Position.X - center.X) / (designW / 2), (input.Position.Y - center.Y) / (designH / 2))
			userScale = math.clamp(factor / autoFit, 0.7, 1.3)
			layout()
		end)
	end

	function Window:IsOpen() return isOpen end
	function Window:Toggle() self:SetOpen(not isOpen) end
	function Window:GetTabs()
		local list = {}
		for _, t in ipairs(tabs) do table.insert(list, t.api) end
		return list
	end
	function Window:SelectTab(name)
		for _, t in ipairs(tabs) do
			if t.label.Text == name then
				selectTab(t)
				return true
			end
		end
		return false
	end
	function Window:Find(name)
		for _, r in pairs(records) do
			if r.name == name and r.api then return r.api end
		end
		return nil
	end
	function Window:ResetAll()
		for _, api in pairs(flags) do api:Reset() end
	end
	function Window:SetTransparency(value)
		tween(main, { BackgroundTransparency = math.clamp(tonumber(value) or 0, 0, 0.6) }, 0.2)
	end

	local blur, blurOn = nil, config.Blur == true
	function updateBlur()
		if blurOn and not blur then
			blur = make("BlurEffect", { Name = "CresentBlur", Size = 0, Parent = game:GetService("Lighting") })
		end
		if blur then tween(blur, { Size = (blurOn and isOpen) and 16 or 0 }, 0.35) end
	end
	function Window:SetBlur(on)
		blurOn = on == true
		updateBlur()
	end
	Window:On("Open", updateBlur)
	Window:On("Close", updateBlur)
	gui.Destroying:Connect(function()
		if blur then blur:Destroy() end
	end)

	do
		local panel = make("ScrollingFrame", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -90, 0, 46), Size = UDim2.fromOffset(270, 240),
			BackgroundColor3 = theme.Background, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(),
			Visible = false, ZIndex = 8, Active = true, Parent = main,
		}, { corner(12), make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }), make("UIStroke", { Color = theme.Stroke }) })
		local entries = {}
		local function draw()
			for _, frame in ipairs(entries) do frame:Destroy() end
			entries = {}
			local log = Window.Notifications
			if #log == 0 then
				entries[1] = text({ Text = "No notifications yet", TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8, Size = UDim2.new(1, 0, 0, 44), Parent = panel })
			end
			for i, item in ipairs(log) do
				local frame = make("Frame", { LayoutOrder = i, Size = UDim2.new(1, -6, 0, 46), BackgroundColor3 = theme.Element, BorderSizePixel = 0, ZIndex = 8, Parent = panel }, { corner(8) })
				text({ Text = item.Title, TextSize = 14, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -58, 0, 18), Parent = frame })
				text({ Text = item.Time, TextSize = 11, TextColor3 = theme.Muted, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -50, 0, 6), Size = UDim2.fromOffset(42, 14), Parent = frame })
				text({ Text = item.Content, TextSize = 12, TextColor3 = theme.Muted, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -18, 0, 16), Parent = frame })
				entries[i] = frame
			end
			panel.CanvasSize = UDim2.fromOffset(0, #log * 50)
		end
		local function refresh()
			bellDot.Visible = Window.Unread > 0
			if panel.Visible then draw() end
		end
		Window.RefreshBell = refresh
		connect(bell.Activated, function()
			panel.Visible = not panel.Visible
			if panel.Visible then
				Window.Unread = 0
				refresh()
			end
		end)
		Window:On("TabChanged", function() panel.Visible = false end)
		function Window:ClearNotifications()
			self.Notifications, self.Unread = {}, 0
			refresh()
		end
	end

	local activeFrame, activeOn, activeShown = nil, false, nil
	local function drawActive()
		if not activeFrame then return end
		local names = {}
		for _, r in pairs(records) do
			if r.api and r.api.Get and r.name ~= "" and not r.locked and r.api:Get() == true and not string.find(r.name, "Performance", 1, true) and r.name ~= "Active list" then
				table.insert(names, r.name)
			end
		end
		table.sort(names, function(a, b) return #a > #b end)
		activeFrame.Visible = activeOn and not locked and #names > 0
		local joined = table.concat(names, "\n")
		if joined == activeShown then return end
		activeShown = joined
		for _, child in ipairs(activeFrame:GetChildren()) do
			if child:IsA("TextLabel") then child:Destroy() end
		end
		for i, entry in ipairs(names) do
			local line = text({ Text = entry .. "  ", LayoutOrder = i, TextSize = 14, BackgroundTransparency = 0.25, BackgroundColor3 = theme.Background, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(math.clamp(#entry * 8 + 24, 70, 220), 22), Parent = activeFrame })
			local bar = make("Frame", { Position = UDim2.new(1, -3, 0, 0), Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = Color3.fromRGB(203, 140, 219), BorderSizePixel = 0, Parent = line })
			noPaint[bar] = "all"
		end
	end
	function Window:SetActiveList(on)
		activeOn = on == true
		if activeOn and not activeFrame then
			activeFrame = make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.new(0, 220, 0.6, 0), BackgroundTransparency = 1, Visible = false, Parent = gui }, {
				make("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local gap = 0
			connect(RunService.Heartbeat, function(dt)
				gap = gap + dt
				if gap < 0.4 then return end
				gap = 0
				drawActive()
			end)
		end
		activeShown = nil
		drawActive()
	end

	function Window:SetPerformanceMode(on)
		lowPower = on == true
		for _, star in ipairs(starList) do star.Visible = not lowPower end
	end

	function Window:Logout()
		if not needsKey or closing or locked then return false end
		self:ResetKey()
		self.KeyInfo = nil
		locked, isOpen = true, false
		token = token + 1
		main.Visible, opener.Visible = false, false
		updateBlur()
		showFloaters(false)
		drawActive()
		local hadWidget = self.WidgetOn
		self:SetMusicWidget(false)
		if Music.Playing then Music:Pause() end
		emit("Logout")
		showKey(function()
			Window:SetOpen(true)
			applyTiers()
			showFloaters(true)
			releaseQueued()
			if hadWidget then Window:SetMusicWidget(true) end
		end)
		return true
	end

	if config.Dashboard ~= false then
		Window:Tab("Dashboard", "monitor", 0):Dashboard()
	end

	if config.InfoTab ~= false then
		local Info = Window:Tab("Info", "info", 1000)
		Info:Paragraph({ Title = title, Content = config.Description or "Made with the Cresent UI library." })
		Info:Stat({ Name = "User", Icon = "user", Value = player and player.DisplayName or "Studio" })
		local fps = Info:Stat({ Name = "FPS", Icon = "activity" })
		local ping = Info:Stat({ Name = "Ping", Icon = "wifi" })
		local count = Info:Stat({ Name = "Players", Icon = "users" })
		local uptime = Info:Stat({ Name = "Open for", Icon = "clock" })
		Info:Stat({ Name = "Place ID", Icon = "hash", Value = game.PlaceId })
		Info:Stat({ Name = "Version", Icon = "code", Value = Cresent.Version })
		Info:Paragraph({ Title = "MADE BY CRESENT TEAM", Content = "Cresent UI library" })

		local frames, elapsed, total = 0, 0, 0
		connect(RunService.Heartbeat, function(dt)
			frames, elapsed, total = frames + 1, elapsed + dt, total + dt
			if elapsed < 0.5 then return end
			if not main.Visible then
				frames, elapsed = 0, 0
				return
			end
			fps:Set(math.floor(frames / elapsed + 0.5))
			ping:Set(player and (math.floor(player:GetNetworkPing() * 1000) .. " ms") or "n/a")
			count:Set(#Players:GetPlayers())
			uptime:Set(string.format("%d:%02d", math.floor(total / 60), math.floor(total % 60)))
			frames, elapsed = 0, 0
		end)
	end

	if config.ConfigTab ~= false then
		local Config = Window:Tab("Config", "sliders", 999)
		Config:Section("Interface")
		Config:Segmented({
			Name = "Window size", Options = { "Small", "Normal", "Large" }, Default = "Normal",
			Callback = function(v) Window:SetSize(({ Small = 0.8, Normal = 1, Large = 1.15 })[v]) end,
		})
		if not touch then
			Config:Keybind({
				Name = "Show / hide key", Default = toggleKey,
				Changed = function(k) if k then toggleKey = k end end,
			})
		end
		Config:Dropdown({
			Name = "Theme", Icon = "palette", Flag = "cresent_theme", Default = config.Theme or "Dark",
			Options = { "Dark", "Light", "Midnight", "Ocean", "Amethyst", "Rose" },
			Callback = function(v) Window:SetTheme(v) end,
		})
		Config:ColorPicker({
			Name = "Accent color", Icon = "palette", Flag = "cresent_accent", Default = theme.Accent,
			Callback = function(color) Window:SetAccent(color) end,
		})
		Config:Toggle({
			Name = "Watermark", Icon = "activity", Flag = "cresent_watermark", Default = config.Watermark == true,
			Callback = function(v) Window:SetWatermark(v) end,
		})
		Config:Toggle({ Name = "Lock position", Icon = "shield", Flag = "cresent_lock", Callback = function(v) Window:LockPosition(v) end })
		Config:Button({ Name = "Center window", Icon = "monitor", Callback = function() Window:ResetPosition() end })
		if config.Music then
			Config:Toggle({
				Name = "Floating player", Icon = "music", Flag = "cresent_widget",
				Default = type(config.Music) == "table" and config.Music.Widget == true,
				Callback = function(v) Window:SetMusicWidget(v) end,
			})
		end
		if needsKey then
			Config:Section("Your key")
			Config:KeyInfo()
		end
		Config:Section("Layout")
		Config:Dropdown({
			Name = "Notifications", Icon = "bell", Flag = "cresent_notify",
			Options = { "Top", "TopMiddle", "TopLeft", "Bottom", "BottomMiddle", "BottomLeft" },
			Callback = function(v) Window:SetNotificationPosition(v) end,
		})
		Config:Segmented({
			Name = "Window width", Options = { "Narrow", "Normal", "Wide" }, Default = "Normal", Flag = "cresent_width",
			Callback = function(v)
				if v == "Narrow" then Window:SetWidth(540) elseif v == "Wide" then Window:SetWidth(820) else Window:SetWidth(tonumber(config.Width)) end
			end,
		})
		Config:Section("Effects")
		Config:Toggle({ Name = "Performance mode", Icon = "zap", Flag = "cresent_performance", Default = config.Performance == true, Callback = function(v) Window:SetPerformanceMode(v) end })
		Config:Toggle({ Name = "Active list", Icon = "activity", Flag = "cresent_active", Default = config.ActiveList == true, Callback = function(v) Window:SetActiveList(v) end })
		Config:Toggle({ Name = "Background blur", Icon = "eye", Flag = "cresent_blur", Default = config.Blur == true, Callback = function(v) Window:SetBlur(v) end })
		Config:Slider({ Name = "Transparency", Icon = "sliders", Flag = "cresent_clear", Min = 0, Max = 60, Suffix = "%", Callback = function(v) Window:SetTransparency(v / 100) end })
		Config:Section("Profiles")
		local function report(ok, good)
			Window:Notify({ Title = ok and good or "Not available", Content = ok and "Done." or "No saved file, or file access is not supported here.", Type = ok and "success" or "warning" })
		end
		local profileBox = Config:Textbox({ Name = "Profile name", Icon = "edit", Default = config.ConfigName or "default" })
		Config:ButtonRow({ Buttons = {
			{ Name = "Save", Icon = "check", Callback = function() report(Window:SaveConfig(profileBox.Get()), "Saved") end },
			{ Name = "Load", Icon = "clock", Callback = function() report(Window:LoadConfig(profileBox.Get()), "Loaded") end },
			{ Name = "Delete", Icon = "trash", Callback = function() report(Window:DeleteConfig(profileBox.Get()), "Deleted") end },
		} })
		Config:ButtonRow({ Buttons = {
			{ Name = "Export", Icon = "copy", Callback = function() report(Window:Copy(Window:ExportConfig()), "Settings copied") end },
			{ Name = "Import", Icon = "plus", Callback = function()
				Window:Prompt({ Title = "Import settings", Placeholder = "Paste settings text", Callback = function(value)
					report(Window:ImportConfig(value), "Imported")
				end })
			end },
		} })
		Config:Button({ Name = "Unload UI", Icon = "power", Callback = function() Window:Destroy() end })
	end

	if config.Music then
		local settings = type(config.Music) == "table" and config.Music or {}
		Music:AddMany(settings.Tracks)
		if not blank(settings.Playlist) then task.spawn(function() Music:Fetch(settings.Playlist) end) end
		Music:SetVolume(settings.Volume or 0.5)
		if settings.Tab ~= false then
			Window:Tab("Music", "music", 997):MusicPlayer()
		end
	end

	if config.PlayersTab ~= false then
		local People = Window:Tab("Players", "users", 998)
		People:Toggle({ Name = "Join and leave alerts", Icon = "bell", Flag = "cresent_alerts", Callback = function(v) Window.Activity.Notify = v end })
		People:PlayerList()
		People:ActivityLog()
	end

	local loading = type(config.Loading) == "table" and config.Loading or {}
	local steps = { { Text = "Preparing interface" } }
	for _, item in ipairs(type(loading.Steps) == "table" and loading.Steps or {}) do
		if type(item) == "function" then item = { Run = item } end
		if type(item) == "table" then table.insert(steps, item) end
	end
	table.insert(steps, { Text = "Ready" })

	if config.Intro == false then
		task.spawn(function()
			for _, item in ipairs(steps) do
				if item.Run then
					local ran, problem = pcall(item.Run)
					if not ran then warn("Cresent loading step failed: " .. tostring(problem)) end
				end
			end
			reveal()
		end)
	else
		setBackdrop(loading.Blur)
		local cardWidth = math.clamp(tonumber(loading.Width) or 330, 280, 600)
		local middle = math.floor(cardWidth / 2)
		local card = button({
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(cardWidth, 290), BackgroundColor3 = theme.Background, Parent = gui,
		}, 22)
		card.ClipsDescendants = false
		sheen(card)
		local cardScale = make("UIScale", { Scale = 0.6, Parent = card })
		local size = screenSize()
		local target = math.min(1.15, size.X * 0.94 / cardWidth, size.Y * 0.94 / 290)
		tween(cardScale, { Scale = target }, 0.6, Enum.EasingStyle.Back)

		local mark, cut = logo(card, 76, UDim2.fromOffset(middle - 38, 34))
		if cut then
			cut.Position, cut.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1.02, 1.02)
			tween(cut, { Position = UDim2.fromScale(0.612, 0.414), Size = UDim2.fromScale(0.798, 0.867) }, 1.3, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
		end
		local dots = {}
		for i = 1, 16 do
			local angle = i / 16 * math.pi * 2
			dots[i] = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(middle + math.cos(angle) * 56, 72 + math.sin(angle) * 56), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Parent = card }, { round() })
		end
		text({ Text = loading.Title or config.LoadingTitle or title, Font = Enum.Font.BuilderSansBold, TextSize = 23, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(20, 140), Size = UDim2.new(1, -40, 0, 28), Parent = card })
		text({ Text = loading.Description or config.Description or "", TextColor3 = theme.Muted, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(20, 168), Size = UDim2.new(1, -40, 0, 18), Parent = card })
		local track = make("Frame", { Position = UDim2.fromOffset(34, 205), Size = UDim2.new(1, -68, 0, 5), BackgroundColor3 = theme.Stroke, BorderSizePixel = 0, Parent = card }, { round() })
		local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = track }, {
			round(), make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(253, 178, 208), Color3.fromRGB(150, 100, 218)) }),
		})
		noPaint[fill] = "all"
		local status = text({ Text = config.LoadingText or "Starting", TextColor3 = theme.Muted, TextSize = 13, Position = UDim2.fromOffset(34, 218), Size = UDim2.new(1, -120, 0, 18), Parent = card })
		local percent = text({ Text = "0%", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -84, 0, 218), Size = UDim2.fromOffset(50, 18), Parent = card })
		text({ Text = loading.Skippable == false and "" or "Tap to skip", TextColor3 = theme.Stroke, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0, 20, 1, -46), Size = UDim2.new(1, -40, 0, 16), Parent = card })
		text({ Text = "MADE BY CRESENT TEAM", Font = Enum.Font.BuilderSansBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0, 20, 1, -28), Size = UDim2.new(1, -40, 0, 18), Parent = card })

		local goal, shown, time, skipped = 0, 0, 0, false
		local spin = RunService.Heartbeat:Connect(function(dt)
			time = time + dt
			shown = shown + (goal - shown) * math.min(1, dt * 7)
			fill.Size = UDim2.fromScale(shown, 1)
			percent.Text = math.floor(shown * 100 + 0.5) .. "%"
			for i, dot in ipairs(dots) do
				local phase = (time * 1.4 - i / 16) % 1
				dot.BackgroundTransparency = 0.1 + phase * 0.88
			end
		end)
		table.insert(connections, spin)
		connect(card.Activated, function()
			if loading.Skippable ~= false then skipped = true end
		end)

		task.spawn(function()
			for i, item in ipairs(steps) do
				if closing then return end
				status.Text = item.Text or "Loading"
				goal = i / #steps
				local started = os.clock()
				if item.Run then
					local ran, problem = pcall(item.Run)
					if not ran then warn("Cresent loading step failed: " .. tostring(problem)) end
				end
				while not skipped and not closing and os.clock() - started < (item.Time or 0.55) do
					task.wait()
				end
			end
			if closing then return end
			task.wait(skipped and 0 or 0.35)
			tween(cardScale, { Scale = 0 }, 0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			task.wait(0.36)
			spin:Disconnect()
			card:Destroy()
			if not closing then
				if not locked then setBackdrop(false) end
				reveal()
			end
		end)
	end

	return Window
end

return Cresent
