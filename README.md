# Cresent

**MADE BY CRESENT TEAM**

Cresent is a black and white Roblox UI library for PC and mobile, with a moon logo, a key system, a music player, a dashboard, player activity and a full set of controls. It scales to any screen and is built around simple `Name`, `Icon` and `Callback` settings.

## Setup

Run this first. The sections below use `Window` and `Tab` from it.

```lua
local Cresent = loadstring(game:HttpGet("https://raw.githubusercontent.com/waltyyx/Docs/refs/heads/main/esteke.lua"))()

local Window = Cresent:CreateWindow({
	Title = "Cresent",
	Theme = "Dark",
	ToggleKey = Enum.KeyCode.RightShift,
})

local Tab = Window:Tab("Home", "home")
```

## Section and Divider

```lua
Tab:Section("Main")
Tab:Divider()
```

## Paragraph

```lua
local note = Tab:Paragraph({
	Title = "Welcome",
	Content = "Thanks for using Cresent.",
})
note:Set("New text")
```

## Button

```lua
Tab:Button({
	Name = "Say hello",
	Desc = "Shows a notification",
	Icon = "bell",
	Callback = function()
		Window:Notify({
			Title = "Hello",
			Content = "It works.",
		})
	end,
})
```

## Toggle

```lua
local toggle = Tab:Toggle({
	Name = "Sprint",
	Icon = "zap",
	Default = false,
	Flag = "sprint",
	Callback = function(on) print("Sprint", on) end,
})
toggle:Set(true)
```

## Slider

```lua
Tab:Slider({
	Name = "Camera FOV",
	Icon = "eye",
	Min = 40,
	Max = 120,
	Default = 70,
	Increment = 1,
	Flag = "fov",
	Callback = function(value) workspace.CurrentCamera.FieldOfView = value end,
})
```

## Dropdown

```lua
local dropdown = Tab:Dropdown({
	Name = "Time of day",
	Icon = "sun",
	Flag = "time",
	Options = { "Morning", "Noon", "Night" },
	Default = "Noon",
	Callback = function(choice) print(choice) end,
})
dropdown:Refresh({ "Dawn", "Dusk" })
```

## Multi dropdown

```lua
Tab:Dropdown({
	Name = "Favorites",
	Icon = "star",
	Multi = true,
	Flag = "favorites",
	Options = { "Speed", "Jump", "Camera" },
	Callback = function(list) print(table.concat(list, ", ")) end,
})
```

## Segmented choice

```lua
Tab:Segmented({
	Name = "Quality",
	Options = { "Low", "Medium", "High" },
	Default = "Medium",
	Flag = "quality",
	Callback = function(choice) print(choice) end,
})
```

## Color picker

```lua
Tab:ColorPicker({
	Name = "Ambient light",
	Icon = "palette",
	Flag = "ambient",
	Default = Color3.fromRGB(128, 128, 128),
	Callback = function(color) game:GetService("Lighting").Ambient = color end,
})
```

## Textbox

```lua
Tab:Textbox({
	Name = "Message",
	Icon = "edit",
	Placeholder = "Type here",
	Flag = "message",
	Callback = function(text) print(text) end,
})
```

## Keybind

```lua
Tab:Keybind({
	Name = "Say hi",
	Icon = "keyboard",
	Default = Enum.KeyCode.H,
	Flag = "hikey",
	Callback = function() print("Hi") end,
	Changed = function(key) print("New key", key) end,
})
```

## Progress bar

```lua
local progress = Tab:Progress({
	Name = "Loading",
	Icon = "activity",
	Value = 25,
})
progress:Set(80)
```

## Stat

```lua
local stat = Tab:Stat({
	Name = "Score",
	Icon = "hash",
	Value = 0,
})
stat:Set(100)
```

## Change or remove a control

```lua
local button = Tab:Button({
	Name = "Temporary",
	Callback = function() end,
})
button:SetName("Renamed")
button:SetVisible(false)
button:SetVisible(true)
button:Destroy()
```

## Notification

```lua
Tab:Button({
	Name = "Show notification",
	Callback = function()
		Window:Notify({
			Title = "Saved",
			Content = "All done.",
			Icon = "check",
			Duration = 4,
		})
	end,
})
```

## Pop-up

```lua
Tab:Button({
	Name = "Open pop-up",
	Callback = function()
		Window:Popup({
			Title = "Are you sure?",
			Content = "Pick one.",
			Buttons = {
				{
					Text = "No",
				},
				{
					Text = "Yes",
					Callback = function() print("Yes") end,
				},
			},
		})
	end,
})
```

## Window controls

```lua
Window:SetTitle("My menu")
Window:SetSize(1.15)
Window:SetOpen(false)
Window:SetOpen(true)
```

## Save and load

```lua
Window:SaveConfig("main")
Window:LoadConfig("main")
```

## Tabs with icons

```lua
local Combat = Window:Tab("Combat", "sword")
local World = Window:Tab("World", "map-pin")
local Custom = Window:Tab("Custom", "rbxassetid://10723407389")

World:SetName("Map")
World:SetIcon("search")
World:SetBadge(3)
World:Select()
```

## Categories

```lua
Window:Category("Extra")
local Misc = Window:Tab("Misc", "code")
```

## Range slider

```lua
Tab:RangeSlider({
	Name = "Distance",
	Icon = "sliders",
	Min = 0,
	Max = 500,
	Default = { 50, 200 },
	Flag = "range",
	Callback = function(low, high) print(low, high) end,
})
```

## Hold button

```lua
Tab:Button({
	Name = "Hold to confirm",
	Icon = "power",
	Hold = 1.5,
	Callback = function() print("held") end,
})
```

## Searchable dropdown

```lua
Tab:Dropdown({
	Name = "Weapon",
	Icon = "sword",
	Search = true,
	Options = { "Sword", "Bow", "Staff", "Dagger" },
	Callback = function(choice) print(choice) end,
})
```

## Text prompt

```lua
Tab:Button({
	Name = "Ask for a name",
	Callback = function()
		Window:Prompt({
			Title = "Your name",
			Placeholder = "Type here",
			Callback = function(value) print(value) end,
		})
	end,
})
```

## Lock a control

```lua
local vip = Tab:Toggle({
	Name = "VIP option",
})
vip:SetLocked(true, "Locked")
vip:SetLocked(false)
```

## Position and close

```lua
Window:LockPosition(true)
Window:LockPosition(false)
Window:ResetPosition()
Window:OnClose(function() print("closed, undo your changes here") end)
```

## Label

```lua
Tab:Label({
	Name = "Made with Cresent",
	Icon = "heart",
})
```

## Button row

```lua
Tab:ButtonRow({
	Buttons = {
		{
			Name = "Start",
			Icon = "play",
			Callback = function() print("start") end,
		},
		{
			Name = "Stop",
			Icon = "power",
			Callback = function() print("stop") end,
		},
	},
})
```

## Confirm button

```lua
Tab:Button({
	Name = "Reset",
	Icon = "trash",
	Confirm = "This cannot be undone.",
	Callback = function() print("reset") end,
})
```

## Stepper

```lua
Tab:Stepper({
	Name = "Amount",
	Icon = "hash",
	Min = 1,
	Max = 20,
	Default = 5,
	Flag = "amount",
	Callback = function(n) print(n) end,
})
```

## Code box

```lua
Tab:Code({
	Title = "Example",
	Code = "print('hello')",
})
```

## Themes

```lua
Window:SetTheme("Midnight")
Window:SetTheme({
	Accent = Color3.fromRGB(255, 200, 80),
})
Window:SetTheme("Dark")
```

## Watermark and clipboard

```lua
Window:SetWatermark(true)
Window:Copy("text to copy")
```

## Graph

```lua
local graph = Tab:Graph({
	Name = "Speed",
	Max = 100,
	Suffix = " st",
	Sample = function() return 16 end,
})
graph:Push(50)
```

## Console

```lua
local console = Tab:Console({
	Name = "Log",
})
console:Print("Started")
console:Print("Careful", "warn")
console:Print("Failed", "error")
console:Clear()
```

## Notification types and buttons

```lua
Tab:Button({
	Name = "Show notifications",
	Callback = function()
		Window:Notify({
			Title = "Ready",
			Content = "All loaded.",
			Type = "success",
		})
		Window:Notify({
			Title = "Teleport?",
			Content = "Pick one.",
			Type = "warning",
			Buttons = {
				{
					Text = "Yes",
					Callback = function() print("yes") end,
				},
				{
					Text = "No",
				},
			},
		})
	end,
})
```

## Accent, profiles and sharing

```lua
Window:SetAccent(Color3.fromRGB(150, 120, 255))
Window:SaveConfig("pvp")
Window:LoadConfig("pvp")
Window:DeleteConfig("pvp")
local text = Window:ExportConfig()
Window:ImportConfig(text)
```

## Tabs and sections with descriptions

```lua
local Main = Window:Tab({
	Name = "Main",
	Icon = "home",
	Description = "Everyday tools",
})
Main:Section({
	Name = "Character",
	Description = "Movement settings",
})
Main:Toggle({
	Name = "Sprint",
	Description = "Run faster",
	Tooltip = "Hold nothing, just toggle",
})
Main:OnSelected(function() print("Main opened") end)
```

## Event handlers

```lua
Window:On("Loaded", function() print("ready") end)
Window:On("Unlock", function() print("key accepted") end)
Window:On("Open", function() print("shown") end)
Window:On("Close", function() print("hidden") end)
Window:On("TabChanged", function(name) print(name) end)
Window:On("FlagChanged", function(flag, value) print(flag, value) end)
Window:On("ThemeChanged", function() print("theme") end)
Window:On("Error", function(message) print(message) end)
local connection = Window:On("Destroy", function() print("closing") end)
connection:Disconnect()
```

## Control handlers, flags and hotkeys

```lua
local speed = Tab:Slider({
	Name = "Speed",
	Flag = "speed",
	Min = 16,
	Max = 50,
})
speed:OnChanged(function(value) print(value) end)
Window:SetFlag("speed", 30)
print(Window:GetFlag("speed"))
local hotkey = Window:Bind(Enum.KeyCode.J, function() print("J") end)
hotkey:Disconnect()
```

## Button styles

```lua
Tab:Button({
	Name = "Start",
	Style = "Primary",
	Callback = function() print("go") end,
})
Tab:Button({
	Name = "Delete",
	Style = "Danger",
	Confirm = "Are you sure?",
	Callback = function() print("gone") end,
})
```

## Toggle with hotkey and floating button

```lua
local fly = Tab:Toggle({
	Name = "Night mode",
	Icon = "moon",
	Keybind = Enum.KeyCode.N,
	Shortcut = true,
	Callback = function(on) print(on) end,
})
fly:SetShortcut(false)
```

## Radio group

```lua
Tab:Radio({
	Name = "Mode",
	Options = { "Easy", "Normal", "Hard" },
	Default = "Normal",
	Flag = "mode",
	Callback = function(v) print(v) end,
})
```

## Status light

```lua
local status = Tab:Status({
	Name = "Server",
	State = "Online",
})
status:Set("Idle")
```

## Table

```lua
local board = Tab:Table({
	Name = "Scores",
	Columns = { "Player", "Points" },
	Rows = { { "Alex", 10 } },
})
board:AddRow({ "Sam", 7 })
```

## Card

```lua
Tab:Card({
	Title = "Update",
	Content = "New features are here.",
	Image = "rbxassetid://10723415903",
	Buttons = {
		{
			Name = "Nice",
			Callback = function() print("nice") end,
		},
	},
})
```

## Image

```lua
local picture = Tab:Image({
	Image = "rbxassetid://10723415903",
	Height = 100,
})
picture:Set("rbxassetid://10723407389")
```

## Sub tabs

```lua
local pages = Tab:SubTabs({ "Combat", "Movement" })
pages:Open("Combat")
Tab:Toggle({
	Name = "Show range",
})
pages:Open("Movement")
Tab:Slider({
	Name = "Walk speed",
	Min = 16,
	Max = 50,
})
pages:Done()
pages:Select("Combat")
```

## Notification position

```lua
Tab:Button({
	Name = "Move notifications",
	Callback = function()
		Window:SetNotificationPosition("Top")
		Window:SetNotificationPosition("BottomMiddle")
		Window:SetNotificationPosition("Bottom")
	end,
})
```

## Window width

```lua
Window:SetWidth(800)
Window:SetDimensions(700, 450)
Window:SetDimensions()
```

## Button cooldown and control

```lua
local run = Tab:Button({
	Name = "Run",
	Style = "Success",
	Cooldown = 3,
	Callback = function() task.wait(1) end,
})
run:SetStyle("Primary")
run:SetCooldown(5)
run:SetEnabled(false)
run:SetEnabled(true)
```

## Dividers and spacing

```lua
Tab:Divider()
Tab:Divider("Settings")
Tab:Divider({
	Text = "Moon",
	Style = "Glow",
})
Tab:Divider({
	Style = "Dots",
})
Tab:Spacer(20)
```

## Performance, active list and confetti

```lua
Window:SetPerformanceMode(true)
Window:SetPerformanceMode(false)
Window:SetActiveList(true)
Window:Confetti()
```

## Key system

Set your key in `Key`. Add a link next to any service name and it gets its own button.

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	KeySystem = {
		Title = "Cresent Key",
		Note = "Get your key, then paste it here.",
		Key = "cresent-123",
		SaveKey = true,
		ExpireHours = 24,
		Linkvertise = "https://your-link",
		Lootlabs = "https://your-link",
		Workink = "https://your-link",
		Discord = "https://discord.gg/your-invite",
	},
})
```

Set a link to `""` or `"None"` to hide it. Only filled links show as ways to get the key. If `Key` is empty or `"None"` and there is no `KeyUrl`, the menu opens without a key.

**Service names:** `Linkvertise` `Lootlabs` `Workink` `Platoboost` `Rekonise` `Sub2Unlock` `SocialUnlock` `Discord` `YouTube` `Telegram` `Pastebin` `GitHub` `Website`

| Setting | What it does |
|---|---|
| `Key` | Your key, or a list of keys |
| `KeyUrl` | Raw link with one key per line |
| `SaveKey` | Remembers the key |
| `ExpireHours` | Asks again after this long |
| `Providers` | Your own buttons, each with `Name` and `Link` |

## Loading screen

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	Loading = {
		Title = "Cresent",
		Description = "Getting things ready",
		Skippable = true,
		Steps = {
			{
				Text = "Loading data",
				Run = function() task.wait(0.5) end,
			},
			{
				Text = "Checking game",
				Time = 0.8,
			},
		},
	},
})
```

`Run` does real work while the bar waits. `Intro = false` hides the screen but still runs your steps.

## Better keys

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	KeySystem = {
		Keys = { {
			Key = "vip-key",
			Tier = "VIP",
			Hours = 720,
		}, {
			Key = "free-key",
			Tier = "Free",
			Hours = 24,
		} },
		SaveKey = true,
		Whitelist = { "YourUsername" },
		Blacklist = {},
	},
})
print(Window.KeyInfo, Window:GetKeyTimeLeft())
Window:ResetKey()
```

A key can also have a `UserId` so only that player can use it. In a `KeyUrl` list, write lines as `key|hours|tier`. A **Paste** button appears where the clipboard can be read.

## Key safety settings

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	KeySystem = {
		Key = "my-key",
		SaveKey = true,
		ExpireHours = 24,
		IgnoreCase = false,
		MaxAttempts = 5,
		Cooldown = 30,
		Timeout = 15,
		OnFail = function(key, message) print(message) end,
	},
})
```

A key that has expired can't be typed in again on the same device, the wrong-try lock stays after running the script again, and a saved key only works for the player who saved it. These are saved in files, so they need an executor with `writefile`.

`StartHidden = true` loads the menu as a moon button that opens when you click it.

## Before the key

Until the key is accepted, your notifications and pop-ups wait in line, and your control callbacks don't run. They all run right after unlock.

## Your own key API

**Never put a secret, token or password in your Lua script.** Anyone can read a script, and hiding or scrambling it doesn't work. Keep the secret on your server. The script only sends the player's key and gets back yes or no.

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	KeySystem = {
		API = {
			Url = "https://your-worker.workers.dev/verify",
		},
		SaveKey = true,
		Linkvertise = "https://your-link",
		OnUnlock = function(reply)
			if reply and reply.script then
				loadstring(reply.script)()
			end
		end,
	},
})
```

**Why `reply.script` matters:** someone can edit your script to skip the key screen. If the important part is only sent by your server after a valid key, skipping the screen gets them nothing.

| `API` setting | What it does |
|---|---|
| `Url` | Your `https` address. It can be seen, so it must not contain secrets |
| `Method` | `POST` (default) or `GET`. Without a request function it uses `GET` |
| `Headers` | Extra headers, never secret ones |
| `Extra` | Extra values to send |
| `SendHWID` | `true` sends the device ID where available. Tell your users if you do |
| `Parse` | Your own reader: return `valid, message, info` |

The player's key, user ID, username and place ID are sent. Your server replies with `{"valid":true,"tier":"VIP","hours":24}` or `{"valid":false,"message":"..."}`.

### Set up your own key server (`keyserver.js`)

Players finish your checkpoints in order, in one browser, and only then get a key. Skipped, reused, rushed or made-up links are refused.

1. In Cloudflare, open **Workers & Pages**, create a Worker and paste in `keyserver.js`.
2. Create a KV namespace and bind it as `KEYS`.
3. Add the settings below. Store tokens and passwords as **secrets**.

| Name | Value |
|---|---|
| `ADMIN_SECRET` | A long random password for your team panel |
| `CHECKPOINTS` | Order of steps (default `linkvertise,lootlabs`) |
| `LINKVERTISE_LINK`, `LINKVERTISE_TOKEN` | Your link and anti-bypass token |
| `LOOTLABS_LINK`, `LOOTLABS_TOKEN` | Your link and API token |
| `KEY_HOURS`, `MAX_PER_DAY` | Key length (24) and keys per IP each day (5) |
| `MIN_SECONDS`, `MAX_TRIES` | Fastest step (10) and wrong tries before a block (20) |
| `STRICT_IP` | `true` requires the same IP through all steps |
| `ALLOWED_PLACES` | Place IDs where keys work, separated by commas |
| `PUBLIC_KEYS` | `off` means only your team can give out keys |

Set your Linkvertise link's target to `https://your-worker.workers.dev/done/linkvertise` and turn on **Anti-Bypassing**. Your LootLabs link can have any harmless target.

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	KeySystem = {
		API = {
			Url = "https://your-worker.workers.dev/verify",
		},
		SaveKey = true,
		Link = "https://your-worker.workers.dev/get",
	},
})
```

**Team panel:** open `https://your-worker.workers.dev/admin` to make, list and revoke keys and to ban or unban players.

## Keep it for your team only

1. Set `PUBLIC_KEYS` to `off`.
2. Add a KV entry named `library` and paste all of `esteke.lua` into it.
3. Delete `esteke.lua` from your public GitHub repo.
4. Make a key for each teammate in the team panel.
5. Teammates load the library with this instead of the GitHub link:

```lua
local KEY = "CR-paste-your-team-key"
local player = game:GetService("Players").LocalPlayer
local Http = game:GetService("HttpService")
local send = request or http_request or (syn and syn.request) or (http and http.request)
local reply = send({
	Url = "https://your-worker.workers.dev/load",
	Method = "POST",
	Headers = { ["Content-Type"] = "application/json" },
	Body = Http:JSONEncode({
		key = KEY,
		userId = player.UserId,
		placeId = game.PlaceId,
	}),
})
assert(reply.StatusCode == 200, reply.Body)
local Cresent = loadstring(reply.Body)()
```

Only people with a key get the code, and each key locks to one player. A teammate who has the code can still copy it, so give keys to people you trust.

In your own Roblox game, check keys on the server with a `RemoteFunction` and call it from `Validate`.

## Tier locks

A control or tab with `Tier` stays locked until the key has that tier or a higher one.

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	KeySystem = {
		Tiers = { "Free", "VIP" },
		Keys = { {
			Key = "free-key",
			Tier = "Free",
		}, {
			Key = "vip-key",
			Tier = "VIP",
		} },
		SaveKey = true,
	},
})
local Vip = Window:Tab({
	Name = "VIP",
	Icon = "star",
	Tier = "VIP",
})
Vip:Toggle({
	Name = "VIP option",
})
Vip:KeyInfo()
Window:Logout()
```

If a key runs out while the menu is open, it asks for a new one.

## Full API

| Window | Does |
|---|---|
| `Tab`, `Category`, `SelectTab`, `GetTabs` | Build and pick tabs |
| `SetOpen`, `Toggle`, `IsOpen`, `Destroy` | Show, hide, close |
| `Notify`, `Popup`, `Prompt`, `ClearNotifications` | Messages |
| `On`, `Bind`, `OnClose` | Events and hotkeys |
| `GetFlag`, `SetFlag`, `Find`, `ResetAll` | Reach any control |
| `SaveConfig`, `LoadConfig`, `DeleteConfig`, `ExportConfig`, `ImportConfig` | Settings |
| `SetTheme`, `SetAccent`, `SetBlur`, `SetTransparency`, `SetSize`, `SetTitle` | Looks |
| `LockPosition`, `ResetPosition`, `SetWatermark`, `SetMusicWidget`, `Copy` | Extras |
| `Logout`, `ResetKey`, `GetKeyTimeLeft`, `KeyInfo` | Keys |

| Every control | Does |
|---|---|
| `Set`, `Get`, `Reset` | Read and change the value |
| `OnChanged`, `Fire`, `SetCallback` | Handlers |
| `SetName`, `GetName`, `SetVisible`, `SetLocked` | Change how it shows |
| `SetShortcut`, `Flash`, `GetHolder`, `Destroy` | Extras |

| Tab | Does |
|---|---|
| `Select`, `SetName`, `SetIcon`, `SetBadge`, `SetVisible` | The tab button |
| `OnSelected`, `GetControls`, `Clear` | Handlers and contents |

`Set` and `Get` work on controls that hold a value.

## Screen setup

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	Width = 680,
	Height = 430,
	Scale = 1,
	AutoScale = true,
	Draggable = true,
	Loading = {
		Blur = 24,
		Width = 330,
		Skippable = true,
	},
	Notifications = {
		Position = "BottomMiddle",
		Width = 280,
		Duration = 4,
		Max = 4,
	},
	KeySystem = {
		Key = "my-key",
		Blur = 24,
		CloseButton = false,
	},
})
```

| Setting | Choices |
|---|---|
| `Loading.Blur`, `KeySystem.Blur` | A number up to 56, or `false` for no blur |
| `Notifications.Position` | `Top` `TopMiddle` `TopLeft` `Bottom` `BottomMiddle` `BottomLeft` |
| `Width`, `Height` | Window size. It still shrinks to fit small screens |
| `KeySystem.CloseButton` | `true` puts an X on the key screen |

## Music player

```lua
local Window = Cresent:CreateWindow({
	Title = "Cresent",
	Music = {
		Volume = 0.5,
		AutoPlay = false,
		Widget = false,
		Playlist = "https://your-raw-list",
	},
})
```

A playlist link is a text file with one song per line, written as `Name | audio ID or mp3 link`.

## Music API

```lua
local Music = Window.Music

Music:Add(123456789)
Music:Add("https://example.com/song.mp3")
Music:Add({
	Name = "My song",
	Artist = "Me",
	Id = 123456789,
})
Music:AddMany({ 123456789, 987654321 })
Music:PlayNow(123456789)

local results = Music:Search("chill")
if results and results[1] then
	Music:PlayNow(results[1])
end
Music:Fetch("https://your-raw-list")
Music:LoadFolder("songs")
local info = Music:GetInfo(123456789)

Music:Play(1)
Music:PlayByName("my song")
Music:Pause()
Music:Toggle()
Music:Next()
Music:Previous()
Music:Stop()
Music:Seek(0.5)
Music:SetVolume(0.7)
Music:ToggleMute()
Music:SetSpeed(1.25)
Music:SetShuffle(true)
Music:SetLoop("One")
Music:SetEffect("Bass")
Music:SetFade(1)
Music:SetSleep(30)

local track = Music:Current()
local all = Music:GetTracks()
local index = Music:Find("song")
Music:Move(1, 2)
Music:ShuffleList()
Music:Remove(1)
Music:SaveList()
Music:LoadList()
Music:Clear()

Music:Queue(123456789)
Music:ClearQueue()
Music:ToggleFavorite(1)
local favorites = Music:GetFavorites()
Music:Rename(1, "New name")
Music:SeekBy(10)
local state = Music:GetState()
print(state.Playing, Music:FormatTime(state.Position))
local saved = Music:Export()
Music:Import(saved)
Music.FadeOut = 0.5

Music:On("Ended", function(track) print("finished") end)
Music:On("Error", function(message) print(message) end)
Music:On("QueueChanged", function(count) print(count) end)
Music:On("TrackChanged", function(current) print(current and current.Name) end)
Music:On("StateChanged", function(playing) print(playing) end)
Music:On("VolumeChanged", function(volume) print(volume) end)
```

Search uses Roblox's audio library. Links, files and folders need an executor that supports them.

## Floating music player and player activity

```lua
Window:SetMusicWidget(true)
Window.Activity.Notify = true
Tab:PlayerList()
Tab:ActivityLog()
```

## Window options

| Option | What it does |
|---|---|
| `Theme` | Starting theme |
| `Music` | Music tab and mini player |
| `PlayersTab = false` | Hides the Players tab |
| `Dashboard = false` | Hides the Dashboard tab |
| `Discord` | Invite button on the dashboard |
| `Blur = true` | Blurs the game behind the menu |
| `Stars = false` | Turns off the twinkling background |
| `AutoSave = true` | Loads, then saves controls that have a `Flag` |
| `Watermark = true` | Title, FPS and ping bar |
| `LoadingTitle`, `LoadingText` | Loading screen words |
| `Profile = false` | Hides your avatar card |
| `ToggleKey` | Show/hide key |
| `Logo` | Your own image ID |
| `Intro`, `ConfigTab`, `InfoTab` | Set to `false` to turn off |

## Built-in tabs

The **bell** in the title bar keeps past notifications. **Dashboard** shows your avatar, live FPS, ping and a graph. Search finds controls in every tab (Ctrl+K on PC), tap a section heading to fold it, and drag the bottom-right corner to resize.

**Config** has accent color, profiles, theme, size, watermark, show/hide key, lock position, save and load. **Info** shows user, FPS and ping.

## Icons

Give any tab or control a Lucide name, such as `"rocket"` (browse names at lucide.dev/icons), or your own `"rbxassetid://..."` image. Very new Lucide icons may be missing.

## Full example

Nothing pops up when this runs. Notifications and pop-ups open only from their buttons.

```lua
local Players = game:GetService("Players")
local Cresent = loadstring(game:HttpGet("https://raw.githubusercontent.com/waltyyx/Docs/refs/heads/main/esteke.lua"))()

local Window = Cresent:CreateWindow({
	Title = "Cresent",
	Theme = "Dark",
	AutoSave = true,
	StartHidden = false,
	Loading = {
		Blur = 24,
	},
	Notifications = {
		Position = "BottomMiddle",
	},
	KeySystem = {
		Title = "Cresent Key",
		Key = "cresent-123",
		SaveKey = true,
		ExpireHours = 24,
		MaxAttempts = 5,
		Cooldown = 30,
		Linkvertise = "https://your-link",
		Lootlabs = "https://your-link",
		Discord = "https://discord.gg/your-invite",
	},
	Music = {
		Volume = 0.5,
		Tracks = {},
	},
})

local function humanoid()
	local character = Players.LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local Home = Window:Tab({
	Name = "Home",
	Icon = "home",
	Description = "Everyday tools",
})

Home:Section({
	Name = "Character",
	Description = "Movement and camera",
})
Home:Toggle({
	Name = "Sprint",
	Icon = "zap",
	Flag = "sprint",
	Callback = function(on)
		local h = humanoid()
		if h then
			h.WalkSpeed = on and 28 or 16
		end
	end,
})
Home:Slider({
	Name = "Camera view",
	Icon = "eye",
	Flag = "fov",
	Min = 40,
	Max = 120,
	Default = 70,
	Callback = function(value)
		workspace.CurrentCamera.FieldOfView = value
	end,
})

Home:Divider({
	Style = "Glow",
})
Home:Section("Buttons")
Home:Button({
	Name = "Show notification",
	Icon = "bell",
	Style = "Primary",
	Callback = function()
		Window:Notify({
			Title = "Hello",
			Content = "You pressed the button.",
			Type = "success",
		})
	end,
})
Home:Button({
	Name = "Open pop-up",
	Icon = "star",
	Callback = function()
		Window:Popup({
			Title = "Cresent",
			Content = "This only opens when you press it.",
			Buttons = {
				{
					Text = "Close",
				},
				{
					Text = "Nice",
					Callback = function() print("nice") end,
				},
			},
		})
	end,
})
Home:Button({
	Name = "Type your name",
	Icon = "edit",
	Callback = function()
		Window:Prompt({
			Title = "Your name",
			Placeholder = "Type here",
			Callback = function(value)
				Window:Notify({
					Title = "Hi",
					Content = value,
				})
			end,
		})
	end,
})
Home:Button({
	Name = "Reset character",
	Icon = "power",
	Style = "Danger",
	Confirm = "You will respawn.",
	Callback = function()
		local h = humanoid()
		if h then
			h.Health = 0
		end
	end,
})
Home:Button({
	Name = "Wait 5 seconds between presses",
	Icon = "clock",
	Cooldown = 5,
	Callback = function()
		print("pressed")
	end,
})

local Visuals = Window:Tab({
	Name = "Visuals",
	Icon = "eye",
	Description = "How the game looks",
})
Visuals:Dropdown({
	Name = "Time of day",
	Icon = "sun",
	Flag = "time",
	Options = { "Morning", "Noon", "Night" },
	Default = "Noon",
	Callback = function(choice)
		local hours = {
			Morning = 7,
			Noon = 12,
			Night = 0,
		}
		game:GetService("Lighting").ClockTime = hours[choice]
	end,
})
Visuals:Divider("Colors")
Visuals:ColorPicker({
	Name = "Ambient light",
	Icon = "palette",
	Flag = "ambient",
	Default = Color3.fromRGB(128, 128, 128),
	Callback = function(color)
		game:GetService("Lighting").Ambient = color
	end,
})
```
