--!strict
-- PNFLibrary: Obsidian-style Red & Black UI Library for PNF (Pure Roblox Luau)
-- Modeled on ObsidianExecutor visual architecture with PNF branding & tab image support.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Teams = game:GetService("Teams")

local LocalPlayer = Players.LocalPlayer

local Labels: { [string]: any } = {}
local Buttons: { [string]: any } = {}
local Toggles: { [string]: any } = {}
local Options: { [string]: any } = {}

local BuiltInAssets: { [string]: { Url: string, Custom: boolean? } } = {
	pnf = { Url = "rbxassetid://96005757124494", Custom = true },
	logo = { Url = "rbxassetid://96005757124494", Custom = true },
	["pnf-alt"] = { Url = "rbxassetid://87896812264658", Custom = true },
	check = { Url = "rbxassetid://97682394690683" },
	loading = { Url = "rbxassetid://97544096941083" },
	saturation = { Url = "rbxassetid://4155801252" },
	transparency = { Url = "rbxassetid://139785960036434" },
	home = { Url = "rbxthumb://type=Asset&id=129569945778888&w=150&h=150" },
	arsenal = { Url = "rbxthumb://type=Asset&id=7485051733&w=150&h=150" },
	sword = { Url = "rbxthumb://type=Asset&id=7485051733&w=150&h=150" },
	stats = { Url = "rbxthumb://type=Asset&id=3057073095&w=150&h=150" },
	star = { Url = "rbxthumb://type=Asset&id=3057073095&w=150&h=150" },
	settings = { Url = "rbxthumb://type=Asset&id=6720824672&w=150&h=150" },
	gear = { Url = "rbxthumb://type=Asset&id=6720824672&w=150&h=150" },
	about = { Url = "rbxthumb://type=Asset&id=11745872952&w=150&h=150" },
	info = { Url = "rbxthumb://type=Asset&id=11745872952&w=150&h=150" },
	warning = { Url = "rbxthumb://type=Asset&id=11745872952&w=150&h=150" },
	eye = { Url = "rbxthumb://type=Asset&id=105304408459017&w=150&h=150" },
	target = { Url = "rbxthumb://type=Asset&id=98130772094523&w=150&h=150" },
	teleport = { Url = "rbxthumb://type=Asset&id=6723742959&w=150&h=150" },
	audio = { Url = "rbxthumb://type=Asset&id=302250238&w=150&h=150" },
}

local GlyphIcons: { [string]: string } = {
	x = "X",
	close = "X",
	["chevron-up"] = "^",
	["chevron-down"] = "v",
	search = "?",
	move = "+",
	resize = "//",
	key = "K",
	sidebar = "=",
}

local Library: any = {
	LocalPlayer = LocalPlayer,
	IsMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled,

	ScreenGui = nil,
	Overlay = nil,
	Floats = nil,
	WindowContainer = nil,
	ActiveTab = nil,
	PreviousTab = nil,
	Tabs = {},
	TabButtons = {},
	DependencyBoxes = {},
	Notifications = {},
	NotifySide = "Right",

	SearchText = "",
	Searching = false,
	GlobalSearch = false,

	Toggled = false,
	Unloaded = false,

	Labels = Labels,
	Buttons = Buttons,
	Toggles = Toggles,
	Options = Options,

	ToggleKeybind = Enum.KeyCode.P,
	DPIScale = 1,
	CornerRadius = 6,
	OriginalMinSize = Vector2.new(480, 360),
	MinSize = Vector2.new(480, 360),

	TweenInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	TabTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	WindowAnimationInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	DropdownTransitionInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	NotifyTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	NotifyEnterInfo = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	WindowFadeInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	SidebarTransitionInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	TabSwipeOffset = 20,

	Signals = {},
	UnloadSignals = {},
	Registry = {},
	Corners = {},

	-- Red & Black Obsidian Scheme
	Scheme = {
		BackgroundColor = Color3.fromRGB(15, 15, 15),
		MainColor = Color3.fromRGB(24, 24, 24),
		AccentColor = Color3.fromRGB(220, 35, 35),
		AccentDark = Color3.fromRGB(145, 20, 20),
		OutlineColor = Color3.fromRGB(44, 44, 48),
		FontColor = Color3.fromRGB(255, 255, 255),
		MutedColor = Color3.fromRGB(165, 165, 172),
		RedColor = Color3.fromRGB(255, 55, 55),
		DestructiveColor = Color3.fromRGB(220, 38, 38),
		DarkColor = Color3.new(0, 0, 0),
		WhiteColor = Color3.new(1, 1, 1),
		Font = Font.fromEnum(Enum.Font.Code),
		BoldFont = Font.fromEnum(Enum.Font.GothamBold),
	},
}

--// Helpers \\
function Library:GiveSignal(conn: RBXScriptConnection): RBXScriptConnection
	table.insert(Library.Signals, conn)
	return conn
end

function Library:SafeCallback(fn: ((...any) -> ...any)?, ...: any)
	if typeof(fn) ~= "function" then
		return
	end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[PNFLibrary] Callback error:", err)
	end
end

function Library:GetBetterColor(color: Color3, add: number): Color3
	return Color3.fromRGB(
		math.clamp(math.round(color.R * 255 + add), 0, 255),
		math.clamp(math.round(color.G * 255 + add), 0, 255),
		math.clamp(math.round(color.B * 255 + add), 0, 255)
	)
end

function Library:GetDarkerColor(color: Color3): Color3
	local h, s, v = color:ToHSV()
	return Color3.fromHSV(h, s, math.max(0, v * 0.65))
end

function Library:GetTextBounds(text: string, fontFace: Font, size: number, width: number?): (number, number)
	local params = Instance.new("GetTextBoundsParams")
	params.Text = text
	params.Font = fontFace
	params.Size = size
	params.Width = width or 10000
	local ok, bounds = pcall(function()
		return TextService:GetTextBoundsAsync(params)
	end)
	if ok and bounds then
		return bounds.X, bounds.Y
	end
	return #text * size * 0.55, size + 2
end

function Library:Validate(tbl: { [string]: any }?, template: { [string]: any }): { [string]: any }
	local result: { [string]: any } = if typeof(tbl) == "table" then table.clone(tbl) else {}
	for k, v in pairs(template) do
		if typeof(k) == "number" then
			continue
		end
		if typeof(v) == "table" and typeof(result[k]) == "table" then
			result[k] = Library:Validate(result[k], v)
		elseif result[k] == nil then
			result[k] = if typeof(v) == "table" then table.clone(v) else v
		end
	end
	return result
end

local function getSchemeValue(val: any): any
	if typeof(val) == "string" and Library.Scheme[val] ~= nil then
		return Library.Scheme[val]
	end
	return nil
end

local Templates: { [string]: { [string]: any } } = {
	Frame = { BorderSizePixel = 0 },
	ImageLabel = { BackgroundTransparency = 1, BorderSizePixel = 0 },
	ImageButton = { AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0 },
	ScrollingFrame = { BorderSizePixel = 0 },
	TextLabel = { BorderSizePixel = 0, FontFace = "Font", RichText = true, TextColor3 = "FontColor" },
	TextButton = { AutoButtonColor = false, BorderSizePixel = 0, FontFace = "Font", RichText = true, TextColor3 = "FontColor" },
	TextBox = { BorderSizePixel = 0, FontFace = "Font", PlaceholderColor3 = "MutedColor", Text = "", TextColor3 = "FontColor" },
	UIListLayout = { SortOrder = Enum.SortOrder.LayoutOrder },
	UIStroke = { ApplyStrokeMode = Enum.ApplyStrokeMode.Border },

	Window = {
		Title = "PNF",
		Subtitle = "PROACTIVE NOTORIOUS FIGHTERS",
		Footer = "PNF GUI Library  |  Red & Black Edition",
		Icon = "pnf",
		IconSize = UDim2.fromOffset(30, 30),
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(720, 480),
		Center = true,
		AutoShow = false,
		Resizable = true,
		CornerRadius = 6,
		NotifySide = "Right",
		Font = Enum.Font.Code,
		ToggleKeybind = Enum.KeyCode.P,
		DisableSearch = false,
		GlobalSearch = true,
		SidebarCompacted = false,
		EnableCompacting = true,
		MinSidebarWidth = 164,
		SidebarCompactWidth = 50,
		MinContainerWidth = 280,
		ShowToggleButton = true,
		ToggleButtonText = "PNF",
		Parent = nil,
	},
	Groupbox = {
		Side = 1,
		Name = "Groupbox",
		IconName = nil,
		Description = nil,
		Visible = true,
		Collapsed = false,
		DisableCollapsing = false,
	},
	Toggle = {
		Text = "Toggle",
		Default = false,
		Callback = function() end,
		Changed = function() end,
		Risky = false,
		Disabled = false,
		Visible = true,
		Tooltip = nil,
	},
	Input = {
		Text = "Input",
		Default = "",
		Finished = false,
		Numeric = false,
		ClearTextOnFocus = false,
		Placeholder = "Enter text...",
		AllowEmpty = true,
		Callback = function() end,
		Changed = function() end,
		Disabled = false,
		Visible = true,
		Tooltip = nil,
	},
	Slider = {
		Text = "Slider",
		Default = 0,
		Min = 0,
		Max = 100,
		Rounding = 0,
		Prefix = "",
		Suffix = "",
		Compact = false,
		Callback = function() end,
		Changed = function() end,
		Disabled = false,
		Visible = true,
		Tooltip = nil,
	},
	Dropdown = {
		Text = "Dropdown",
		Values = {},
		DisabledValues = {},
		ValueImages = {},
		Default = nil,
		Multi = false,
		AllowNull = true,
		SpecialType = nil,
		ExcludeLocalPlayer = false,
		MaxVisibleDropdownItems = 7,
		Callback = function() end,
		Changed = function() end,
		Disabled = false,
		Visible = true,
		Tooltip = nil,
	},
	KeyPicker = {
		Text = "KeyPicker",
		Default = "None",
		Mode = "Toggle",
		SyncToggleState = false,
		Callback = function() end,
		ChangedCallback = function() end,
	},
	ColorPicker = {
		Default = Color3.fromRGB(220, 35, 35),
		Title = "Color Picker",
		Transparency = nil,
		Callback = function() end,
	},
}

local function fillInstance(props: { [string]: any }, inst: Instance)
	local reg = Library.Registry[inst] or {}
	for k, v in pairs(props) do
		if k == "Parent" then
			continue
		end
		if k ~= "Text" then
			local sv = getSchemeValue(v)
			if sv ~= nil or typeof(v) == "function" then
				reg[k] = v
				v = if sv ~= nil then sv else v()
			else
				reg[k] = nil
			end
		end
		(inst :: any)[k] = v
	end
	if next(reg) ~= nil then
		Library.Registry[inst] = reg
	end
	if props.Parent ~= nil then
		inst.Parent = props.Parent
	end
end

local function New(className: string, props: { [string]: any }): any
	local inst = Instance.new(className)
	if Templates[className] then
		fillInstance(Templates[className], inst)
	end
	if props.Parent and not props.ZIndex and inst:IsA("GuiObject") and props.Parent:IsA("GuiObject") then
		inst.ZIndex = props.Parent.ZIndex
	end
	fillInstance(props, inst)
	return inst
end

function Library:AddToRegistry(inst: Instance, props: { [string]: any })
	local reg = Library.Registry[inst] or {}
	for k, v in pairs(props) do
		reg[k] = v
	end
	Library.Registry[inst] = reg
end

function Library:RemoveFromRegistry(inst: Instance)
	Library.Registry[inst] = nil
end

function Library:UpdateColorsUsingRegistry()
	for inst, props in pairs(Library.Registry) do
		if not inst or not inst.Parent then
			Library.Registry[inst] = nil
			continue
		end
		for k, v in pairs(props) do
			local sv = getSchemeValue(v)
			if sv ~= nil then
				(inst :: any)[k] = sv
			elseif typeof(v) == "function" then
				(inst :: any)[k] = v()
			end
		end
	end
end

function Library:SetTheme(overrides: { [string]: any })
	for k, v in pairs(overrides) do
		Library.Scheme[k] = v
	end
	Library:UpdateColorsUsingRegistry()
end

function Library:AddOutline(frame: GuiObject, corner: number?): UIStroke
	local stroke = New("UIStroke", {
		Color = "OutlineColor",
		Thickness = 1,
		Parent = frame,
	})
	if corner then
		New("UICorner", {
			CornerRadius = UDim.new(0, corner),
			Parent = frame,
		})
	end
	return stroke
end

function Library:MakeLine(parent: GuiObject, props: { [string]: any }): Frame
	local lineProps = table.clone(props)
	lineProps.BackgroundColor3 = lineProps.BackgroundColor3 or "OutlineColor"
	lineProps.BorderSizePixel = 0
	lineProps.Parent = parent
	return New("Frame", lineProps)
end

--// Icons & Tab Images \\
function Library:RegisterIcon(name: string, urlOrId: string | number, preserveColors: boolean?)
	local url = if typeof(urlOrId) == "number" or tonumber(urlOrId)
		then ("rbxassetid://" .. tostring(urlOrId))
		else tostring(urlOrId)
	BuiltInAssets[name:lower()] = {
		Url = url,
		Custom = preserveColors == true,
	}
end

function Library:GetCustomIcon(iconName: any): { Url: string, Custom: boolean?, Glyph: string? }?
	if iconName == nil or iconName == "" then
		return nil
	end
	if typeof(iconName) == "table" and iconName.Url then
		return iconName
	end
	if typeof(iconName) == "number" or tonumber(iconName) then
		return { Url = "rbxassetid://" .. tostring(iconName), Custom = true }
	end
	local str = tostring(iconName)
	local lower = str:lower()
	if BuiltInAssets[lower] then
		return BuiltInAssets[lower]
	end
	if str:match("^rbxassetid://") or str:match("^rbxthumb://") or str:match("^rbxasset://") then
		return { Url = str, Custom = str:find("96005757124494", 1, true) ~= nil }
	end
	if GlyphIcons[lower] then
		return { Url = "", Glyph = GlyphIcons[lower] }
	end
	return nil
end

function Library:CreateIcon(icon: any, props: { [string]: any }?, isButton: boolean?): GuiObject
	local resolved = Library:GetCustomIcon(icon)
	local merged: { [string]: any } = {
		BackgroundTransparency = 1,
	}
	if props then
		for k, v in pairs(props) do
			merged[k] = v
		end
	end
	if resolved and resolved.Glyph then
		local className = if isButton then "TextButton" else "TextLabel"
		merged.Text = resolved.Glyph
		merged.TextColor3 = merged.ImageColor3 or "FontColor"
		merged.TextTransparency = merged.ImageTransparency or 0
		merged.TextScaled = true
		merged.FontFace = Library.Scheme.BoldFont
		merged.ImageColor3 = nil
		merged.ImageTransparency = nil
		merged.ScaleType = nil
		return New(className, merged)
	else
		local className = if isButton then "ImageButton" else "ImageLabel"
		merged.Image = if resolved then resolved.Url else ""
		merged.ImageColor3 = merged.ImageColor3 or "WhiteColor"
		merged.ScaleType = merged.ScaleType or Enum.ScaleType.Fit
		return New(className, merged)
	end
end

local function setIconTransparency(guiObj: GuiObject?, alpha: number)
	if not guiObj then return end
	if guiObj:IsA("ImageLabel") or guiObj:IsA("ImageButton") then
		TweenService:Create(guiObj, Library.TweenInfo, { ImageTransparency = alpha }):Play()
	elseif guiObj:IsA("TextLabel") or guiObj:IsA("TextButton") then
		TweenService:Create(guiObj, Library.TweenInfo, { TextTransparency = alpha }):Play()
	end
end

--// Dragging & Resizing \\
function Library:MakeDraggable(ui: GuiObject, dragTarget: GuiObject, callback: (() -> ())?)
	local dragging = false
	local dragInput: InputObject?
	local startMouse: Vector2 = Vector2.zero
	local startPos: UDim2 = ui.Position

	Library:GiveSignal(dragTarget.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = input
			startMouse = Vector2.new(input.Position.X, input.Position.Y)
			startPos = ui.Position
			local conn: RBXScriptConnection
			conn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					conn:Disconnect()
				end
			end)
		end
	end))

	Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startMouse
			local cam = workspace.CurrentCamera
			local vp = if cam then cam.ViewportSize else Vector2.new(1280, 720)
			local nextX = startPos.X.Offset + delta.X / Library.DPIScale
			local nextY = startPos.Y.Offset + delta.Y / Library.DPIScale
			if ui.Position.X.Scale == 0 and ui.Position.Y.Scale == 0 then
				nextX = math.clamp(nextX, 0, math.max(0, vp.X - ui.AbsoluteSize.X))
				nextY = math.clamp(nextY, 0, math.max(0, vp.Y - ui.AbsoluteSize.Y))
			end
			ui.Position = UDim2.new(startPos.X.Scale, nextX, startPos.Y.Scale, nextY)
			if callback then callback() end
			local _ = dragInput
		end
	end))
end

function Library:MakeResizable(ui: GuiObject, handle: GuiObject, onResize: (() -> ())?)
	local resizing = false
	local startMouse = Vector2.zero
	local startSize = ui.Size

	Library:GiveSignal(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			startMouse = Vector2.new(input.Position.X, input.Position.Y)
			startSize = ui.Size
			local conn: RBXScriptConnection
			conn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					resizing = false
					conn:Disconnect()
				end
			end)
		end
	end))

	Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
		if not resizing then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startMouse
			local cam = workspace.CurrentCamera
			local vp = if cam then cam.ViewportSize else Vector2.new(1280, 720)
			local w = math.clamp(startSize.X.Offset + delta.X / Library.DPIScale, Library.MinSize.X, vp.X - 32)
			local h = math.clamp(startSize.Y.Offset + delta.Y / Library.DPIScale, Library.MinSize.Y, vp.Y - 32)
			ui.Size = UDim2.fromOffset(w, h)
			if onResize then onResize() end
		end
	end))
end

--// Tooltip System \\
local TooltipFrame: Frame?
local TooltipLabel: TextLabel?
local ActiveTooltipOwner: GuiObject?

local function ensureTooltip(screenGui: ScreenGui)
	if TooltipFrame and TooltipFrame.Parent then return end
	TooltipFrame = New("Frame", {
		BackgroundColor3 = "MainColor",
		Size = UDim2.fromOffset(0, 0),
		Visible = false,
		ZIndex = 1000,
		Parent = Library.Overlay or screenGui,
	})
	New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = TooltipFrame })
	Library:AddOutline(TooltipFrame)
	New("UIPadding", {
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 4),
		Parent = TooltipFrame,
	})
	TooltipLabel = New("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Text = "",
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 1001,
		Parent = TooltipFrame,
	})
end

function Library:AddTooltip(text: string?, disabledText: string?, hoverInstance: GuiObject)
	if not text and not disabledText then return nil end
	local info = { Text = text, DisabledText = disabledText, Disabled = false }
	local function show()
		if not Library.ScreenGui then return end
		ensureTooltip(Library.ScreenGui)
		local msg = if info.Disabled and info.DisabledText then info.DisabledText else info.Text
		if not msg or msg == "" or not TooltipFrame or not TooltipLabel then return end
		ActiveTooltipOwner = hoverInstance
		TooltipLabel.Text = msg
		local w, h = Library:GetTextBounds(msg, Library.Scheme.Font, 13, 240)
		TooltipFrame.Size = UDim2.fromOffset(w + 16, h + 10)
		local loc = UserInputService:GetMouseLocation()
		TooltipFrame.Position = UDim2.fromOffset(loc.X + 14, loc.Y + 14)
		TooltipFrame.Visible = true
	end
	local function hide()
		if ActiveTooltipOwner == hoverInstance and TooltipFrame then
			TooltipFrame.Visible = false
			ActiveTooltipOwner = nil
		end
	end
	local c1 = hoverInstance.MouseEnter:Connect(show)
	local c2 = hoverInstance.MouseLeave:Connect(hide)
	local c3 = hoverInstance.MouseMoved:Connect(function(x, y)
		if ActiveTooltipOwner == hoverInstance and TooltipFrame and TooltipFrame.Visible then
			TooltipFrame.Position = UDim2.fromOffset(x + 14, y + 14)
		end
	end)
	return {
		SetDisabled = function(_, d: boolean) info.Disabled = d end,
		SetText = function(_, t: string?) info.Text = t end,
		Destroy = function() c1:Disconnect(); c2:Disconnect(); c3:Disconnect(); hide() end,
	}
end

--// Notifications \\
local NotificationArea: Frame?
local NotifyStack: { any } = {}
local OpenDropdowns: { any } = {}
local NotifyMaxStack = 5

local NotifyTypes: { [string]: { Color: any, Glyph: string } } = {
	Info = { Color = "AccentColor", Glyph = "i" },
	Success = { Color = Color3.fromRGB(74, 222, 128), Glyph = "+" },
	Warning = { Color = Color3.fromRGB(245, 185, 63), Glyph = "!" },
	Error = { Color = "RedColor", Glyph = "X" },
}

local function getNotifyEnterOffset(): number
	local side = tostring(Library.NotifySide):lower()
	local width = if NotificationArea then NotificationArea.AbsoluteSize.X else 290
	return if side:find("left", 1, true) then -(width + 16) else (width + 16)
end

local function notifyReflow()
	local y = 0
	for _, rec in ipairs(NotifyStack) do
		if not rec.Dismissed then
			if rec.Entered then
				TweenService:Create(rec.Group, Library.NotifyTweenInfo, {
					Position = UDim2.fromOffset(0, y),
				}):Play()
			else
				-- Not yet on screen: keep the off-screen X offset, only pin the Y target
				rec.Group.Position = UDim2.new(rec.Group.Position.X.Scale, rec.Group.Position.X.Offset, 0, y)
			end
			y += rec.Group.AbsoluteSize.Y + 6
		end
	end
end

function Library:SetNotifySide(side: string)
	Library.NotifySide = side
	if not NotificationArea then return end
	if side == "Left" or side == "TopLeft" then
		NotificationArea.AnchorPoint = Vector2.new(0, 0)
		NotificationArea.Position = UDim2.new(0, 10, 0, 10)
	else
		NotificationArea.AnchorPoint = Vector2.new(1, 0)
		NotificationArea.Position = UDim2.new(1, -10, 0, 10)
	end
end

function Library:Notify(...: any)
	if not NotificationArea then return nil end
	local title, desc, duration, notifType = "PNF", "", 4, "Info"
	local first = select(1, ...)
	if typeof(first) == "table" then
		title = first.Title or "PNF"
		desc = first.Description or first.Text or ""
		duration = first.Time or first.Duration or 4
		notifType = first.Type or first.Style or "Info"
	else
		title = tostring(first or "PNF")
		local second = select(2, ...)
		if typeof(second) == "number" then
			duration = second
		else
			desc = if second then tostring(second) else ""
			duration = select(3, ...) or 4
		end
	end

	local typeKey = tostring(notifType):lower()
	local style
	if typeKey:find("succ", 1, true) then
		style = NotifyTypes.Success
	elseif typeKey:find("warn", 1, true) then
		style = NotifyTypes.Warning
	elseif typeKey:find("err", 1, true) then
		style = NotifyTypes.Error
	else
		style = NotifyTypes.Info
	end

	-- CanvasGroup so the whole card (text, outline, accent bar, timer) fades as one unit.
	-- The background must be a CHILD frame: CanvasGroup's own BackgroundColor3 is not
	-- composited into the group texture, so it would ignore GroupTransparency and linger.
	local group = New("CanvasGroup", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		GroupTransparency = 1,
		Position = UDim2.fromOffset(getNotifyEnterOffset(), 0),
		Size = UDim2.new(1, 0, 0, 0),
		ZIndex = 201,
		Parent = NotificationArea,
	})
	local cardBg = New("Frame", {
		BackgroundColor3 = "BackgroundColor",
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 201,
		Parent = group,
	})
	New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = cardBg })
	Library:AddOutline(cardBg)

	New("Frame", {
		BackgroundColor3 = style.Color,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 3, 1, 0),
		ZIndex = 202,
		Parent = group,
	})

	local inner = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(3, 0),
		Size = UDim2.new(1, -3, 0, 0),
		ZIndex = 202,
		Parent = group,
	})
	New("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 9),
		PaddingBottom = UDim.new(0, 11),
		Parent = inner,
	})
	New("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 8),
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = inner,
	})

	New("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = Library.Scheme.BoldFont,
		Size = UDim2.fromOffset(16, 16),
		Text = style.Glyph,
		TextColor3 = style.Color,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 203,
		Parent = inner,
	})

	local texts = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -24, 0, 0),
		ZIndex = 203,
		Parent = inner,
	})
	New("UIListLayout", { Padding = UDim.new(0, 3), Parent = texts })

	New("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = Library.Scheme.BoldFont,
		Size = UDim2.fromScale(1, 0),
		Text = title,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 204,
		Parent = texts,
	})

	if desc ~= "" then
		New("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			Text = desc,
			TextColor3 = "MutedColor",
			TextSize = 13,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 204,
			Parent = texts,
		})
	end

	local timerBar = New("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = style.Color,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		ZIndex = 204,
		Parent = group,
	})

	local clickZone = New("TextButton", {
		BackgroundTransparency = 1,
		FontFace = Library.Scheme.Font,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 0,
		ZIndex = 205,
		Parent = group,
	})

	local rec: any = {
		Group = group,
		Entered = false,
		Dismissed = false,
		Paused = false,
		Remaining = duration,
		Connections = {},
	}

	local function dismiss()
		if rec.Dismissed then return end
		rec.Dismissed = true
		local idx = table.find(NotifyStack, rec)
		if idx then table.remove(NotifyStack, idx) end
		for _, c in ipairs(rec.Connections) do
			if c.Connected then c:Disconnect() end
		end
		table.clear(rec.Connections)
		-- Slide out toward the notification side while fading the whole card
		TweenService:Create(group, Library.NotifyTweenInfo, { GroupTransparency = 1 }):Play()
		TweenService:Create(group, Library.NotifyTweenInfo, {
			Position = UDim2.fromOffset(getNotifyEnterOffset(), group.Position.Y.Offset),
		}):Play()
		task.delay(Library.NotifyTweenInfo.Time + 0.06, function()
			if group.Parent then group:Destroy() end
		end)
		notifyReflow()
	end

	rec.Dismiss = dismiss

	-- Cap the stack: gracefully drop the oldest notifications beyond the limit
	while #NotifyStack >= NotifyMaxStack do
		local oldest = NotifyStack[#NotifyStack]
		if oldest.Dismiss then oldest.Dismiss() end
	end

	table.insert(NotifyStack, 1, rec)
	notifyReflow()

	-- Entrance: fade in + slide in from the notification side with a soft overshoot
	task.defer(function()
		if rec.Dismissed then return end
		rec.Entered = true
		TweenService:Create(group, Library.NotifyTweenInfo, { GroupTransparency = 0 }):Play()
		TweenService:Create(group, Library.NotifyEnterInfo, {
			Position = UDim2.fromOffset(0, group.Position.Y.Offset),
		}):Play()
	end)

	-- Re-layout the stack as the card's automatic height settles
	local sizeConn = group:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if not rec.Dismissed then notifyReflow() end
	end)
	table.insert(rec.Connections, sizeConn)

	-- Hovering pauses the countdown; leaving resumes it
	local enterConn = group.MouseEnter:Connect(function()
		rec.Paused = true
	end)
	local leaveConn = group.MouseLeave:Connect(function()
		rec.Paused = false
	end)
	table.insert(rec.Connections, enterConn)
	table.insert(rec.Connections, leaveConn)

	local clickConn = clickZone.MouseButton1Click:Connect(dismiss)
	table.insert(rec.Connections, clickConn)

	-- Real-time countdown driving the timer bar (tracks true remaining time, pausable)
	local tickConn
	tickConn = RunService.Heartbeat:Connect(function(dt)
		if rec.Dismissed or not group.Parent then
			if tickConn.Connected then tickConn:Disconnect() end
			return
		end
		if not rec.Paused then
			rec.Remaining -= dt
			local alpha = math.clamp(rec.Remaining / duration, 0, 1)
			timerBar.Size = UDim2.new(alpha, 0, 0, 2)
			if rec.Remaining <= 0 then
				dismiss()
			end
		end
	end)
	table.insert(rec.Connections, tickConn)

	return { Destroy = dismiss }
end

--// Element Mixin Factory \\
local function buildElementFuncs()
	local Funcs: { [string]: any } = {}

	function Funcs:AddDivider(...: any)
		if self.Destroyed then return nil end
		local params = select(1, ...)
		local text: string?
		local margin = 2
		if typeof(params) == "table" then
			text = params.Text
			margin = params.Margin or 2
		elseif typeof(params) == "string" then
			text = params
		end

		local holder = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, (if text then 16 else 4) + margin * 2),
			Parent = self.Container,
		})

		if text and text ~= "" then
			New("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = "OutlineColor",
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, 0, 0, 1),
				Parent = holder,
			})
			local lbl = New("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = "BackgroundColor",
				BackgroundTransparency = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(0, 16),
				Text = "  " .. text .. "  ",
				TextColor3 = "MutedColor",
				TextSize = 12,
				Parent = holder,
			})
			local _ = lbl
		else
			New("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = "OutlineColor",
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, 0, 0, 1),
				Parent = holder,
			})
		end

		local obj = { Holder = holder, Type = "Divider" }
		function obj:SetVisible(v: boolean) holder.Visible = v end
		return obj
	end

	function Funcs:AddLabel(...: any)
		if self.Destroyed then return nil end
		local first = select(1, ...)
		local second = select(2, ...)
		local text = ""
		local doesWrap = false
		local size = 14
		local visible = true
		local idx: string? = nil
		local color: any = "FontColor"

		if typeof(first) == "table" or typeof(second) == "table" then
			local p = if typeof(first) == "table" then first else second
			text = p.Text or ""
			doesWrap = p.DoesWrap == true
			size = p.Size or 14
			visible = if typeof(p.Visible) == "boolean" then p.Visible else true
			color = p.Color or "FontColor"
			idx = if typeof(second) == "table" then first else p.Idx
		else
			text = tostring(first or "")
			doesWrap = second == true
			idx = select(3, ...)
		end

		local holder = New("Frame", {
			AutomaticSize = if doesWrap then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 18),
			Visible = visible,
			Parent = self.Container,
		})
		local textLabel = New("TextLabel", {
			AutomaticSize = if doesWrap then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, if doesWrap then 0 else 1, 0),
			Text = text,
			TextColor3 = color,
			TextSize = size,
			TextWrapped = doesWrap,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = holder,
		})
		local addonsHolder = New("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(0, 18),
			Parent = holder,
		})
		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			Parent = addonsHolder,
		})

		local labelObj: any = {
			Text = text,
			Holder = holder,
			TextLabel = textLabel,
			AddonsHolder = addonsHolder,
			Type = "Label",
		}
		function labelObj:SetText(newText: string)
			labelObj.Text = newText
			textLabel.Text = newText
		end
		function labelObj:SetVisible(v: boolean)
			holder.Visible = v
		end
		function labelObj:AddKeyPicker(kIdx: string, kInfo: { [string]: any })
			return Funcs._AddKeyPicker(labelObj, kIdx, kInfo)
		end
		function labelObj:AddColorPicker(cIdx: string, cInfo: { [string]: any })
			return Funcs._AddColorPicker(labelObj, cIdx, cInfo)
		end
		if idx then Labels[idx] = labelObj end
		return labelObj
	end

	function Funcs:AddButton(...: any)
		if self.Destroyed then return nil end
		local first = select(1, ...)
		local second = select(2, ...)
		local info: { [string]: any } = {
			Text = "Button",
			Func = function() end,
			DoubleClick = false,
			Risky = false,
			Disabled = false,
			Visible = true,
			Icon = nil,
			Tooltip = nil,
			Idx = nil,
		}
		if typeof(first) == "table" or typeof(second) == "table" then
			local p = if typeof(first) == "table" then first else second
			info.Text = p.Text or "Button"
			info.Func = p.Func or p.Callback or info.Func
			info.DoubleClick = p.DoubleClick == true
			info.Risky = p.Risky == true
			info.Disabled = p.Disabled == true
			info.Visible = if typeof(p.Visible) == "boolean" then p.Visible else true
			info.Icon = p.Icon or p.IconName
			info.Tooltip = p.Tooltip
			info.Idx = if typeof(second) == "table" then first else p.Idx
		else
			info.Text = tostring(first or "Button")
			info.Func = second or info.Func
			info.Idx = select(3, ...)
		end

		local rowHolder = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 24),
			Visible = info.Visible,
			Parent = self.Container,
		})
		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			Padding = UDim.new(0, 6),
			Parent = rowHolder,
		})

		local function makeSubButton(bInfo: { [string]: any })
			local btn = New("TextButton", {
				Active = not bInfo.Disabled,
				BackgroundColor3 = "MainColor",
				Size = UDim2.new(1, 0, 1, 0),
				Text = "",
				Parent = rowHolder,
			})
			New("UICorner", { CornerRadius = UDim.new(0, math.max(2, Library.CornerRadius - 2)), Parent = btn })
			local stroke = New("UIStroke", {
				Color = if bInfo.Risky then "DestructiveColor" else "OutlineColor",
				Parent = btn,
			})

			local content = New("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Parent = btn,
			})
			New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 5),
				Parent = content,
			})

			if bInfo.Icon then
				Library:CreateIcon(bInfo.Icon, {
					ImageColor3 = if bInfo.Risky then "RedColor" else "AccentColor",
					Size = UDim2.fromOffset(14, 14),
					Parent = content,
				})
			end

			local lbl = New("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 20),
				Text = bInfo.Text,
				TextColor3 = if bInfo.Risky then "RedColor" else "FontColor",
				TextSize = 13,
				TextTransparency = if bInfo.Disabled then 0.5 else 0,
				Parent = content,
			})

			local armed = false
			btn.MouseEnter:Connect(function()
				if bInfo.Disabled then return end
				TweenService:Create(btn, Library.TweenInfo, {
					BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 7),
				}):Play()
				TweenService:Create(stroke, Library.TweenInfo, {
					Color = Library.Scheme.AccentColor,
				}):Play()
			end)
			btn.MouseLeave:Connect(function()
				TweenService:Create(btn, Library.TweenInfo, {
					BackgroundColor3 = Library.Scheme.MainColor,
				}):Play()
				TweenService:Create(stroke, Library.TweenInfo, {
					Color = if bInfo.Risky then Library.Scheme.DestructiveColor else Library.Scheme.OutlineColor,
				}):Play()
			end)
			btn.MouseButton1Click:Connect(function()
				if bInfo.Disabled then return end
				if bInfo.DoubleClick and not armed then
					armed = true
					lbl.Text = "Confirm?"
					task.delay(1.8, function()
						if armed then
							armed = false
							lbl.Text = bInfo.Text
						end
					end)
					return
				end
				armed = false
				lbl.Text = bInfo.Text
				Library:SafeCallback(bInfo.Func)
			end)

			local bObj: any = { Holder = rowHolder, Button = btn, Label = lbl, Text = bInfo.Text, Type = "Button" }
			if bInfo.Tooltip then Library:AddTooltip(bInfo.Tooltip, nil, btn) end
			function bObj:SetText(t: string) bInfo.Text = t; bObj.Text = t; lbl.Text = t end
			function bObj:SetVisible(v: boolean) rowHolder.Visible = v end
			function bObj:SetDisabled(d: boolean) bInfo.Disabled = d; btn.Active = not d; lbl.TextTransparency = if d then 0.5 else 0 end
			function bObj:AddButton(...: any)
				local s1, s2 = select(1, ...), select(2, ...)
				local sInfo = table.clone(bInfo)
				if typeof(s1) == "table" or typeof(s2) == "table" then
					local p = if typeof(s1) == "table" then s1 else s2
					sInfo.Text = p.Text or "Button"
					sInfo.Func = p.Func or p.Callback or function() end
					sInfo.Risky = p.Risky == true
					sInfo.DoubleClick = p.DoubleClick == true
					sInfo.Icon = p.Icon or p.IconName
					sInfo.Tooltip = p.Tooltip
				else
					sInfo.Text = tostring(s1 or "Button")
					sInfo.Func = s2 or function() end
					sInfo.DoubleClick = false
					sInfo.Risky = false
					sInfo.Icon = nil
					sInfo.Tooltip = nil
				end
				return makeSubButton(sInfo)
			end
			return bObj
		end

		local obj = makeSubButton(info)
		if info.Idx then Buttons[info.Idx] = obj end
		return obj
	end

	function Funcs:AddToggle(idx: string, info: { [string]: any })
		if self.Destroyed then return nil end
		info = Library:Validate(info, Templates.Toggle)

		local toggle: any = {
			Text = info.Text,
			Value = info.Default == true,
			Risky = info.Risky == true,
			Disabled = info.Disabled == true,
			Visible = info.Visible ~= false,
			Callback = info.Callback,
			Changed = info.Changed,
			Type = "Toggle",
		}

		local row = New("TextButton", {
			Active = not toggle.Disabled,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 20),
			Text = "",
			Visible = toggle.Visible,
			Parent = self.Container,
		})
		local label = New("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -40, 1, 0),
			Text = toggle.Text,
			TextColor3 = if toggle.Risky then "RedColor" else "FontColor",
			TextSize = 14,
			TextTransparency = 0.35,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		local addonsHolder = New("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -38, 0.5, 0),
			Size = UDim2.fromOffset(0, 18),
			Parent = row,
		})
		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			Parent = addonsHolder,
		})

		local switch = New("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = "MainColor",
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(32, 18),
			Parent = row,
		})
		New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = switch })
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
			PaddingTop = UDim.new(0, 2),
			Parent = switch,
		})
		local switchStroke = New("UIStroke", { Color = "OutlineColor", Parent = switch })
		local ball = New("Frame", {
			BackgroundColor3 = "FontColor",
			Size = UDim2.fromScale(1, 1),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Parent = switch,
		})
		New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ball })

		toggle.Holder = row
		toggle.AddonsHolder = addonsHolder

		function toggle:Display()
			local on = toggle.Value
			TweenService:Create(switch, Library.TweenInfo, {
				BackgroundColor3 = if on then Library.Scheme.AccentColor else Library.Scheme.MainColor,
			}):Play()
			TweenService:Create(switchStroke, Library.TweenInfo, {
				Color = if on then Library.Scheme.AccentColor else Library.Scheme.OutlineColor,
			}):Play()
			TweenService:Create(ball, Library.TweenInfo, {
				Position = if on then UDim2.fromOffset(14, 0) else UDim2.fromOffset(0, 0),
			}):Play()
			TweenService:Create(label, Library.TweenInfo, {
				TextTransparency = if toggle.Disabled then 0.6 elseif on then 0 else 0.35,
			}):Play()
		end

		function toggle:SetValue(val: boolean)
			val = val == true
			if toggle.Value == val then
				toggle:Display()
				return
			end
			toggle.Value = val
			toggle:Display()
			Library:SafeCallback(toggle.Callback, val)
			Library:SafeCallback(toggle.Changed, val)
			for _, fn in ipairs(Library.DependencyBoxes) do
				pcall(fn)
			end
		end

		function toggle:OnChanged(fn: (boolean) -> ())
			toggle.Changed = fn
		end
		function toggle:SetText(t: string) toggle.Text = t; label.Text = t end
		function toggle:SetVisible(v: boolean) row.Visible = v end
		function toggle:SetDisabled(d: boolean) toggle.Disabled = d; row.Active = not d; toggle:Display() end
		function toggle:AddKeyPicker(kIdx: string, kInfo: { [string]: any })
			return Funcs._AddKeyPicker(toggle, kIdx, kInfo)
		end
		function toggle:AddColorPicker(cIdx: string, cInfo: { [string]: any })
			return Funcs._AddColorPicker(toggle, cIdx, cInfo)
		end

		row.MouseButton1Click:Connect(function()
			if toggle.Disabled then return end
			toggle:SetValue(not toggle.Value)
		end)

		if info.Tooltip then Library:AddTooltip(info.Tooltip, nil, row) end
		toggle:Display()
		if idx then Toggles[idx] = toggle end
		return toggle
	end

	function Funcs:AddCheckbox(idx: string, info: { [string]: any })
		if self.Destroyed then return nil end
		info = Library:Validate(info, Templates.Toggle)
		local cb: any = {
			Text = info.Text,
			Value = info.Default == true,
			Disabled = info.Disabled == true,
			Callback = info.Callback,
			Changed = info.Changed,
			Type = "Checkbox",
		}
		local row = New("TextButton", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 18),
			Text = "",
			Visible = info.Visible ~= false,
			Parent = self.Container,
		})
		local box = New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = "MainColor",
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(15, 15),
			Parent = row,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = box })
		local boxStroke = New("UIStroke", { Color = "OutlineColor", Parent = box })
		local checkImg = Library:CreateIcon("check", {
			ImageColor3 = "WhiteColor",
			ImageTransparency = 1,
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.new(1, -4, 1, -4),
			Parent = box,
		})
		local label = New("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(22, 0),
			Size = UDim2.new(1, -22, 1, 0),
			Text = cb.Text,
			TextColor3 = if info.Risky then "RedColor" else "FontColor",
			TextSize = 14,
			TextTransparency = 0.35,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})

		cb.Holder = row
		function cb:Display()
			local on = cb.Value
			TweenService:Create(box, Library.TweenInfo, {
				BackgroundColor3 = if on then Library.Scheme.AccentColor else Library.Scheme.MainColor,
			}):Play()
			TweenService:Create(boxStroke, Library.TweenInfo, {
				Color = if on then Library.Scheme.AccentColor else Library.Scheme.OutlineColor,
			}):Play()
			setIconTransparency(checkImg, if on then 0 else 1)
			TweenService:Create(label, Library.TweenInfo, { TextTransparency = if on then 0 else 0.35 }):Play()
		end
		function cb:SetValue(v: boolean)
			v = v == true
			cb.Value = v
			cb:Display()
			Library:SafeCallback(cb.Callback, v)
			Library:SafeCallback(cb.Changed, v)
			for _, fn in ipairs(Library.DependencyBoxes) do
				pcall(fn)
			end
		end
		function cb:OnChanged(fn: (boolean) -> ()) cb.Changed = fn end
		function cb:SetVisible(v: boolean) row.Visible = v end
		row.MouseButton1Click:Connect(function()
			if not cb.Disabled then cb:SetValue(not cb.Value) end
		end)
		if info.Tooltip then Library:AddTooltip(info.Tooltip, nil, row) end
		cb:Display()
		if idx then Toggles[idx] = cb end
		return cb
	end

	function Funcs:AddSlider(idx: string, info: { [string]: any })
		if self.Destroyed then return nil end
		info = Library:Validate(info, Templates.Slider)
		local slider: any = {
			Text = info.Text,
			Value = math.clamp(info.Default, info.Min, info.Max),
			Min = info.Min,
			Max = info.Max,
			Rounding = info.Rounding or 0,
			Prefix = info.Prefix or "",
			Suffix = info.Suffix or "",
			Disabled = info.Disabled == true,
			Callback = info.Callback,
			Changed = info.Changed,
			Type = "Slider",
		}

		local holder = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, if info.Compact then 17 else 35),
			Visible = info.Visible ~= false,
			Parent = self.Container,
		})
		local titleLabel: TextLabel?
		if not info.Compact then
			titleLabel = New("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 15),
				Text = slider.Text,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = holder,
			})
		end

		local bar = New("TextButton", {
			Active = not slider.Disabled,
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = "MainColor",
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 16),
			Text = "",
			ClipsDescendants = true,
			Parent = holder,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = bar })
		New("UIStroke", { Color = "OutlineColor", Parent = bar })

		local fill = New("Frame", {
			BackgroundColor3 = "AccentColor",
			Size = UDim2.fromScale(0, 1),
			ZIndex = bar.ZIndex + 1,
			Parent = bar,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = fill })

		local display = New("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = "",
			TextSize = 12,
			ZIndex = bar.ZIndex + 2,
			Parent = bar,
		})
		New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Color = "DarkColor", Thickness = 1, Parent = display })

		local function roundVal(v: number): number
			local mult = 10 ^ slider.Rounding
			return math.round(v * mult) / mult
		end

		slider.Holder = holder
		function slider:Display()
			local span = math.max(0.0001, slider.Max - slider.Min)
			local pct = math.clamp((slider.Value - slider.Min) / span, 0, 1)
			fill.Size = UDim2.fromScale(pct, 1)
			local fmt = if slider.Rounding > 0 then string.format("%." .. slider.Rounding .. "f", slider.Value) else tostring(math.round(slider.Value))
			display.Text = string.format("%s%s%s / %s", slider.Prefix, fmt, slider.Suffix, tostring(slider.Max))
		end

		function slider:SetValue(v: number)
			local clamped = math.clamp(roundVal(v), slider.Min, slider.Max)
			if slider.Value == clamped then slider:Display(); return end
			slider.Value = clamped
			slider:Display()
			Library:SafeCallback(slider.Callback, clamped)
			Library:SafeCallback(slider.Changed, clamped)
		end
		function slider:OnChanged(fn: (number) -> ()) slider.Changed = fn end
		function slider:SetText(t: string) slider.Text = t; if titleLabel then titleLabel.Text = t end end
		function slider:SetVisible(v: boolean) holder.Visible = v end

		local sliding = false
		local function updateFromX(x: number)
			local absPos = bar.AbsolutePosition.X
			local absSize = math.max(1, bar.AbsoluteSize.X)
			local pct = math.clamp((x - absPos) / absSize, 0, 1)
			slider:SetValue(slider.Min + (slider.Max - slider.Min) * pct)
		end

		bar.InputBegan:Connect(function(input)
			if slider.Disabled then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				updateFromX(input.Position.X)
				local conn: RBXScriptConnection
				conn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						sliding = false
						conn:Disconnect()
					end
				end)
			end
		end)
		Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end))

		if info.Tooltip then Library:AddTooltip(info.Tooltip, nil, holder) end
		slider:Display()
		if idx then Options[idx] = slider end
		return slider
	end

	function Funcs:AddInput(idx: string, info: { [string]: any })
		if self.Destroyed then return nil end
		info = Library:Validate(info, Templates.Input)
		local inp: any = {
			Text = info.Text,
			Value = tostring(info.Default or ""),
			Numeric = info.Numeric == true,
			Finished = info.Finished == true,
			Disabled = info.Disabled == true,
			Callback = info.Callback,
			Changed = info.Changed,
			Type = "Input",
		}
		local holder = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 39),
			Visible = info.Visible ~= false,
			Parent = self.Container,
		})
		local label = New("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 14),
			Text = inp.Text,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = holder,
		})
		local box = New("TextBox", {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = "MainColor",
			ClearTextOnFocus = not inp.Disabled and info.ClearTextOnFocus == true,
			PlaceholderText = info.Placeholder or "",
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 22),
			Text = inp.Value,
			TextEditable = not inp.Disabled,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClipsDescendants = true,
			Parent = holder,
		})
		New("UICorner", { CornerRadius = UDim.new(0, math.max(2, Library.CornerRadius - 2)), Parent = box })
		New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7), Parent = box })
		local boxStroke = New("UIStroke", { Color = "OutlineColor", Parent = box })

		inp.Holder = holder
		function inp:SetValue(v: string)
			if inp.Numeric then
				local num = tonumber(v)
				v = if num then tostring(num) else (if info.AllowEmpty then "" else "0")
			end
			inp.Value = v
			box.Text = v
			Library:SafeCallback(inp.Callback, v)
			Library:SafeCallback(inp.Changed, v)
		end
		function inp:OnChanged(fn: (string) -> ()) inp.Changed = fn end
		function inp:SetText(t: string) inp.Text = t; label.Text = t end
		function inp:SetVisible(v: boolean) holder.Visible = v end

		box.Focused:Connect(function()
			TweenService:Create(boxStroke, Library.TweenInfo, { Color = Library.Scheme.AccentColor }):Play()
		end)
		box.FocusLost:Connect(function()
			TweenService:Create(boxStroke, Library.TweenInfo, { Color = Library.Scheme.OutlineColor }):Play()
			if inp.Finished then inp:SetValue(box.Text) end
		end)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			if not inp.Finished then
				inp.Value = box.Text
				Library:SafeCallback(inp.Callback, box.Text)
				Library:SafeCallback(inp.Changed, box.Text)
			end
		end)

		if info.Tooltip then Library:AddTooltip(info.Tooltip, nil, holder) end
		if idx then Options[idx] = inp end
		return inp
	end

	function Funcs:AddDropdown(idx: string, info: { [string]: any })
		if self.Destroyed then return nil end
		info = Library:Validate(info, Templates.Dropdown)
		local dd: any = {
			Text = info.Text,
			Values = table.clone(info.Values or {}),
			Multi = info.Multi == true,
			Value = if info.Multi then {} else info.Default,
			Callback = info.Callback,
			Changed = info.Changed,
			Disabled = info.Disabled == true,
			Type = "Dropdown",
		}
		if info.Multi and typeof(info.Default) == "table" then
			for _, v in ipairs(info.Default) do
				dd.Value[v] = true
			end
		end

		local holder = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, if dd.Text and dd.Text ~= "" then 39 else 22),
			Visible = info.Visible ~= false,
			Parent = self.Container,
		})
		local label: TextLabel?
		if dd.Text and dd.Text ~= "" then
			label = New("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 14),
				Text = dd.Text,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = holder,
			})
		end

		local displayBtn = New("TextButton", {
			Active = not dd.Disabled,
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = "MainColor",
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 22),
			Text = "",
			Parent = holder,
		})
		New("UICorner", { CornerRadius = UDim.new(0, math.max(2, Library.CornerRadius - 2)), Parent = displayBtn })
		local ddStroke = New("UIStroke", { Color = "OutlineColor", Parent = displayBtn })

		local valLabel = New("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Text = "--",
			TextSize = 13,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = displayBtn,
		})
		local arrow = Library:CreateIcon("chevron-down", {
			AnchorPoint = Vector2.new(1, 0.5),
			ImageColor3 = "MutedColor",
			Position = UDim2.new(1, -6, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			Parent = displayBtn,
		})

		local menuOpen = false
		local menuFrame: Frame?
		local menuFollowConn: RBScriptConnection?

		local function refreshSpecial()
			if info.SpecialType == "Player" then
				local list = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if not (info.ExcludeLocalPlayer and p == LocalPlayer) then
						table.insert(list, p.Name)
					end
				end
				dd.Values = list
			elseif info.SpecialType == "Team" then
				local list = {}
				for _, t in ipairs(Teams:GetTeams()) do
					table.insert(list, t.Name)
				end
				dd.Values = list
			end
		end

		dd.Holder = holder
		function dd:Display()
			if dd.Multi then
				local chosen = {}
				for _, v in ipairs(dd.Values) do
					if dd.Value[v] then table.insert(chosen, tostring(v)) end
				end
				valLabel.Text = if #chosen > 0 then table.concat(chosen, ", ") else "--"
			else
				valLabel.Text = if dd.Value ~= nil then tostring(dd.Value) else "--"
			end
		end
		function dd:SetValue(val: any)
			if dd.Multi then
				dd.Value = if typeof(val) == "table" then val else {}
			else
				dd.Value = val
			end
			dd:Display()
			Library:SafeCallback(dd.Callback, dd.Value)
			Library:SafeCallback(dd.Changed, dd.Value)
		end
		function dd:SetValues(vals: { any })
			dd.Values = table.clone(vals)
			dd:Display()
		end
		function dd:OnChanged(fn: (any) -> ()) dd.Changed = fn end
		function dd:SetVisible(v: boolean) holder.Visible = v end
		function dd:Close()
			menuOpen = false
			arrow.Rotation = 0
			TweenService:Create(ddStroke, Library.TweenInfo, { Color = Library.Scheme.OutlineColor }):Play()
			if menuFollowConn then
				menuFollowConn:Disconnect()
				menuFollowConn = nil
			end
			local i = table.find(OpenDropdowns, dd)
			if i then table.remove(OpenDropdowns, i) end
			if menuFrame then menuFrame:Destroy(); menuFrame = nil end
		end

		function dd:Open()
			if dd.Disabled or not Library.Overlay then return end
			refreshSpecial()
			menuOpen = true
			arrow.Rotation = 180
			TweenService:Create(ddStroke, Library.TweenInfo, { Color = Library.Scheme.AccentColor }):Play()

			local absPos = displayBtn.AbsolutePosition
			local absSize = displayBtn.AbsoluteSize
			local count = math.min(#dd.Values, info.MaxVisibleDropdownItems or 7)
			local height = math.max(28, count * 24 + 8)

			local menu = New("Frame", {
				BackgroundColor3 = "BackgroundColor",
				Position = UDim2.fromOffset(absPos.X, absPos.Y + absSize.Y + 4),
				Size = UDim2.fromOffset(absSize.X, height),
				ZIndex = 500,
				Parent = Library.Overlay,
			})
			New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = menu })
			Library:AddOutline(menu)
			menuFrame = menu
			table.insert(OpenDropdowns, dd)
			-- Keep the menu glued to the dropdown while the window is dragged or resized
			menuFollowConn = RunService.RenderStepped:Connect(function()
				if menuFrame and displayBtn.Parent then
					local p = displayBtn.AbsolutePosition
					local s = displayBtn.AbsoluteSize
					menuFrame.Position = UDim2.fromOffset(p.X, p.Y + s.Y + 4)
				end
			end)

			local scroll = New("ScrollingFrame", {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				CanvasSize = UDim2.fromScale(0, 0),
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = "AccentColor",
				Size = UDim2.fromScale(1, 1),
				ZIndex = 501,
				Parent = menu,
			})
			New("UIListLayout", { Padding = UDim.new(0, 2), Parent = scroll })
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4),
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 4),
				Parent = scroll,
			})

			for _, item in ipairs(dd.Values) do
				local selected = if dd.Multi then (dd.Value[item] == true) else (dd.Value == item)
				local itemBtn = New("TextButton", {
					BackgroundColor3 = if selected then "AccentColor" else "MainColor",
					BackgroundTransparency = if selected then 0.75 else 1,
					Size = UDim2.new(1, 0, 0, 22),
					Text = "",
					ZIndex = 502,
					Parent = scroll,
				})
				New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = itemBtn })
				New("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(8, 0),
					Size = UDim2.new(1, -16, 1, 0),
					Text = tostring(item),
					TextColor3 = if selected then "AccentColor" else "FontColor",
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 503,
					Parent = itemBtn,
				})
				itemBtn.MouseEnter:Connect(function()
					itemBtn.BackgroundTransparency = 0.6
				end)
				itemBtn.MouseLeave:Connect(function()
					local sel = if dd.Multi then (dd.Value[item] == true) else (dd.Value == item)
					itemBtn.BackgroundTransparency = if sel then 0.75 else 1
				end)
				itemBtn.MouseButton1Click:Connect(function()
					if dd.Multi then
						dd.Value[item] = not dd.Value[item]
						dd:SetValue(dd.Value)
						dd:Close()
						dd:Open()
					else
						dd:SetValue(item)
						dd:Close()
					end
				end)
			end
		end

		displayBtn.MouseButton1Click:Connect(function()
			if menuOpen then dd:Close() else dd:Open() end
		end)

		refreshSpecial()
		dd:Display()
		if info.Tooltip then Library:AddTooltip(info.Tooltip, nil, holder) end
		if idx then Options[idx] = dd end
		local _ = label
		return dd
	end

	function Funcs._AddKeyPicker(parentObj: any, idx: string, info: { [string]: any })
		info = Library:Validate(info, Templates.KeyPicker)
		local kp: any = {
			Value = info.Default,
			Mode = info.Mode,
			Toggled = false,
			Picking = false,
			Callback = info.Callback,
			ChangedCallback = info.ChangedCallback,
			Type = "KeyPicker",
		}
		local chip = New("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = "MainColor",
			Size = UDim2.fromOffset(0, 18),
			Text = "",
			Parent = parentObj.AddonsHolder,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = chip })
		New("UIStroke", { Color = "OutlineColor", Parent = chip })
		New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = chip })
		local lbl = New("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 1),
			Text = "[" .. tostring(kp.Value) .. "]",
			TextColor3 = "MutedColor",
			TextSize = 12,
			Parent = chip,
		})
		function kp:SetValue(v: any)
			local keyName = if typeof(v) == "table" then tostring(v[1]) else tostring(v)
			kp.Value = keyName
			lbl.Text = "[" .. keyName .. "]"
		end
		chip.MouseButton1Click:Connect(function()
			kp.Picking = true
			lbl.Text = "[...]"
			lbl.TextColor3 = Library.Scheme.AccentColor
		end)
		Library:GiveSignal(UserInputService.InputBegan:Connect(function(input, gp)
			if kp.Picking then
				if input.KeyCode ~= Enum.KeyCode.Unknown then
					kp.Picking = false
					lbl.TextColor3 = Library.Scheme.MutedColor
					kp:SetValue(input.KeyCode.Name)
					Library:SafeCallback(kp.ChangedCallback, input.KeyCode)
				end
				return
			end
			if gp then return end
			if input.KeyCode.Name == kp.Value then
				kp.Toggled = not kp.Toggled
				if info.SyncToggleState and parentObj.SetValue then
					parentObj:SetValue(kp.Toggled)
				end
				Library:SafeCallback(kp.Callback, kp.Toggled)
			end
		end))
		if idx then Options[idx] = kp end
		return kp
	end

	function Funcs._AddColorPicker(parentObj: any, idx: string, info: { [string]: any })
		info = Library:Validate(info, Templates.ColorPicker)
		local cp: any = {
			Value = info.Default,
			Callback = info.Callback,
			Type = "ColorPicker",
		}
		local swatch = New("TextButton", {
			BackgroundColor3 = cp.Value,
			Size = UDim2.fromOffset(22, 14),
			Text = "",
			Parent = parentObj.AddonsHolder,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = swatch })
		New("UIStroke", { Color = "OutlineColor", Parent = swatch })
		function cp:SetValueRGB(col: Color3)
			cp.Value = col
			swatch.BackgroundColor3 = col
			Library:SafeCallback(cp.Callback, col)
		end
		swatch.MouseButton1Click:Connect(function()
			local palette = {
				Color3.fromRGB(220, 35, 35),
				Color3.fromRGB(255, 75, 75),
				Color3.fromRGB(165, 20, 20),
				Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(245, 165, 35),
			}
			local nextIdx = 1
			for i, c in ipairs(palette) do
				if c == cp.Value then nextIdx = (i % #palette) + 1; break end
			end
			cp:SetValueRGB(palette[nextIdx])
		end)
		if idx then Options[idx] = cp end
		return cp
	end

	function Funcs:AddImage(idx: string, info: { [string]: any })
		if self.Destroyed then return nil end
		local resolved = Library:GetCustomIcon(info.Image or "")
		local frame = New("Frame", {
			BackgroundColor3 = "MainColor",
			Size = UDim2.new(1, 0, 0, info.Height or 120),
			Visible = info.Visible ~= false,
			Parent = self.Container,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = frame })
		Library:AddOutline(frame)
		local img = New("ImageLabel", {
			BackgroundTransparency = 1,
			Image = if resolved then resolved.Url else tostring(info.Image or ""),
			ScaleType = info.ScaleType or Enum.ScaleType.Fit,
			Size = UDim2.new(1, -12, 1, -12),
			Position = UDim2.fromOffset(6, 6),
			Parent = frame,
		})
		local obj = {
			Holder = frame,
			SetImage = function(_, newImg: any)
				local r = Library:GetCustomIcon(newImg)
				img.Image = if r then r.Url else tostring(newImg)
			end,
			SetVisible = function(_, v: boolean) frame.Visible = v end,
		}
		if idx then Options[idx] = obj end
		return obj
	end

	function Funcs:AddDependencyBox()
		local depHolder = New("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			Visible = true,
			Parent = self.Container,
		})
		New("UIListLayout", { Padding = UDim.new(0, 8), Parent = depHolder })
		local box: any = {
			Container = depHolder,
			Holder = depHolder,
			Dependencies = {},
			Destroyed = false,
		}
		for k, v in pairs(Funcs) do box[k] = v end
		function box:SetupDependencies(deps: { { any } })
			box.Dependencies = deps
			local function refresh()
				local show = true
				for _, pair in ipairs(box.Dependencies) do
					local target, expected = pair[1], pair[2]
					if target and target.Value ~= expected then show = false; break end
				end
				depHolder.Visible = show
			end
			table.insert(Library.DependencyBoxes, refresh)
			refresh()
		end
		return box
	end

	return Funcs
end

local ElementFuncs = buildElementFuncs()

--// CreateWindow \\
function Library:CreateWindow(windowInfo: { [string]: any }?)
	local info = Library:Validate(windowInfo, Templates.Window)
	if typeof(info.Font) == "EnumItem" then
		Library.Scheme.Font = Font.fromEnum(info.Font)
	elseif info.Font then
		Library.Scheme.Font = info.Font
	end
	Library.CornerRadius = math.clamp(info.CornerRadius or 6, 0, 20)
	Library.ToggleKeybind = info.ToggleKeybind or Enum.KeyCode.P
	Library.GlobalSearch = info.GlobalSearch ~= false

	local screenGui: ScreenGui
	if typeof(info.ExistingScreenGui) == "Instance" and info.ExistingScreenGui:IsA("ScreenGui") then
		screenGui = info.ExistingScreenGui
		screenGui.DisplayOrder = 50
		screenGui.IgnoreGuiInset = false
		screenGui.ResetOnSpawn = false
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	else
		local targetParent = info.Parent or (LocalPlayer and LocalPlayer:WaitForChild("PlayerGui", 5))
		screenGui = New("ScreenGui", {
			Name = "PNFGUI",
			DisplayOrder = 50,
			IgnoreGuiInset = false,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = targetParent,
		})
	end
	Library.ScreenGui = screenGui

	local overlay = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 20,
		Active = false,
		Parent = screenGui,
	})
	Library.Overlay = overlay

	NotificationArea = New("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.new(0, 290, 1, -20),
		ZIndex = 200,
		Parent = screenGui,
	})
	New("UIListLayout", {
		Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Parent = NotificationArea,
	})
	Library:SetNotifySide(info.NotifySide or "Right")

	local cam = workspace.CurrentCamera
	local vp = if cam then cam.ViewportSize else Vector2.new(1280, 720)
	local winSize = UDim2.fromOffset(
		math.clamp(info.Size.X.Offset, Library.MinSize.X, math.max(Library.MinSize.X, vp.X - 48)),
		math.clamp(info.Size.Y.Offset, Library.MinSize.Y, math.max(Library.MinSize.Y, vp.Y - 48))
	)

	local sidebarWidth = if info.SidebarCompacted then info.SidebarCompactWidth else math.max(info.MinSidebarWidth, 164)

	-- CanvasGroup wrapper so the entire window can fade as one unit
	local windowGroup = New("CanvasGroup", {
		Name = "WindowGroup",
		BackgroundTransparency = 1,
		Position = if info.Center then UDim2.new(0.5, -winSize.X.Offset / 2, 0.5, -winSize.Y.Offset / 2) else info.Position,
		Size = winSize,
		Visible = info.AutoShow == true,
		GroupTransparency = if info.AutoShow then 0 else 1,
		ZIndex = 2,
		Parent = screenGui,
	})
	local mainFrame = New("TextButton", {
		Name = "Window",
		BackgroundColor3 = function() return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1) end,
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 1),
		Text = "",
		ClipsDescendants = true,
		Visible = true,
		ZIndex = 2,
		Parent = windowGroup,
	})
	New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = mainFrame })
	Library:AddOutline(mainFrame)
	local winScale = New("UIScale", { Scale = 1, Parent = mainFrame })

	-- TopBar (48px)
	local topBar = New("Frame", {
		Name = "TopBar",
		BackgroundColor3 = "MainColor",
		Size = UDim2.new(1, 0, 0, 48),
		ZIndex = 3,
		Parent = mainFrame,
	})
	Library:MakeLine(mainFrame, { Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 1), ZIndex = 4 })
	local dividerLine = Library:MakeLine(mainFrame, {
		Position = UDim2.fromOffset(sidebarWidth, 0),
		Size = UDim2.new(0, 1, 1, -21),
		ZIndex = 4,
	})
	Library:MakeDraggable(windowGroup, topBar)

	-- TitleHolder (left side of TopBar)
	local titleHolder = New("Frame", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		ZIndex = 4,
		Parent = topBar,
	})
	New("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		Parent = titleHolder,
	})
	New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8), Parent = titleHolder })

	local windowIcon = Library:CreateIcon(info.Icon, {
		Name = "Logo",
		Size = info.IconSize or UDim2.fromOffset(30, 30),
		ZIndex = 5,
		Parent = titleHolder,
	})
	local titleTexts = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		-- Fixed offset width: a scale-based size collapses to negative width while the
		-- sidebar tweens to compact width, which shifts the text upward. A fixed width
		-- simply gets clipped behind the closing edge instead.
		Size = UDim2.fromOffset(math.max(info.MinSidebarWidth, 164) - 58, 0),
		ZIndex = 5,
		Parent = titleHolder,
	})
	New("UIListLayout", { Padding = UDim.new(0, 0), Parent = titleTexts })
	local titleLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = Library.Scheme.BoldFont,
		Size = UDim2.new(1, 0, 0, 18),
		Text = info.Title,
		TextSize = 18,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
		Parent = titleTexts,
	})
	local subtitleLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 11),
		Text = info.Subtitle or "",
		TextColor3 = "AccentColor",
		TextSize = 9,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = (info.Subtitle ~= nil and info.Subtitle ~= ""),
		ZIndex = 5,
		Parent = titleTexts,
	})

	-- RightWrapper in TopBar: Tab Info + SearchBox + Close
	local rightWrapper = New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -38, 0.5, 0),
		Size = UDim2.new(1, -sidebarWidth - 48, 1, -14),
		ZIndex = 4,
		Parent = topBar,
	})
	New("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		Parent = rightWrapper,
	})

	local currentTabInfo = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0.45, 0, 1, 0),
		Visible = false,
		ZIndex = 5,
		Parent = rightWrapper,
	})
	New("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow, Parent = currentTabInfo })
	New("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Center, Parent = currentTabInfo })
	local currentTabLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Text = "",
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
		Parent = currentTabInfo,
	})
	local currentTabDesc = New("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 13),
		Text = "",
		TextColor3 = "MutedColor",
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
		Parent = currentTabInfo,
	})

	local searchHolder = New("Frame", {
		BackgroundColor3 = "BackgroundColor",
		Size = UDim2.new(0.55, 0, 1, 0),
		Visible = not info.DisableSearch,
		ZIndex = 5,
		Parent = rightWrapper,
	})
	New("UIFlexItem", { FlexMode = Enum.UIFlexMode.Shrink, Parent = searchHolder })
	New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = searchHolder })
	local searchStroke = New("UIStroke", { Color = "OutlineColor", Parent = searchHolder })
	local searchBox = New("TextBox", {
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		PlaceholderText = "Search controls...",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Text = "",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
		Parent = searchHolder,
	})
	searchBox.Focused:Connect(function()
		TweenService:Create(searchStroke, Library.TweenInfo, { Color = Library.Scheme.AccentColor }):Play()
	end)
	searchBox.FocusLost:Connect(function()
		TweenService:Create(searchStroke, Library.TweenInfo, { Color = Library.Scheme.OutlineColor }):Play()
	end)

	local closeBtn = New("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = "MainColor",
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		Text = "X",
		TextColor3 = "MutedColor",
		TextSize = 13,
		ZIndex = 5,
		Parent = topBar,
	})
	New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = closeBtn })
	local closeStroke = New("UIStroke", { Color = "OutlineColor", Parent = closeBtn })
	closeBtn.MouseEnter:Connect(function()
		TweenService:Create(closeBtn, Library.TweenInfo, { TextColor3 = Library.Scheme.RedColor }):Play()
		TweenService:Create(closeStroke, Library.TweenInfo, { Color = Library.Scheme.AccentColor }):Play()
	end)
	closeBtn.MouseLeave:Connect(function()
		TweenService:Create(closeBtn, Library.TweenInfo, { TextColor3 = Library.Scheme.MutedColor }):Play()
		TweenService:Create(closeStroke, Library.TweenInfo, { Color = Library.Scheme.OutlineColor }):Play()
	end)

	-- BottomBar (20px)
	local bottomBar = New("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = function() return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4) end,
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 20),
		ZIndex = 4,
		Parent = mainFrame,
	})
	Library:MakeLine(mainFrame, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -20),
		Size = UDim2.new(1, 0, 0, 1),
		ZIndex = 5,
	})
	local footerLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -36, 1, 0),
		Text = info.Footer,
		TextColor3 = "MutedColor",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
		Parent = bottomBar,
	})

	if info.Resizable then
		local resizeBtn = New("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -3, 0, 0),
			Size = UDim2.fromOffset(20, 20),
			Text = "//",
			TextColor3 = "MutedColor",
			TextSize = 11,
			ZIndex = 5,
			Parent = bottomBar,
		})
		Library:MakeResizable(windowGroup, resizeBtn)
	end

	-- Sidebar Tabs
	local tabsScroll = New("ScrollingFrame", {
		Name = "Tabs",
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = "BackgroundColor",
		CanvasSize = UDim2.fromScale(0, 0),
		Position = UDim2.fromOffset(0, 49),
		ScrollBarImageTransparency = 1,
		ScrollBarThickness = 0,
		Size = UDim2.new(0, sidebarWidth, 1, -70),
		ZIndex = 3,
		Parent = mainFrame,
	})
	New("UIListLayout", { Padding = UDim.new(0, 4), Parent = tabsScroll })
	New("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
		Parent = tabsScroll,
	})

	-- Content Container
	local container = New("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = function() return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1) end,
		ClipsDescendants = true,
		Position = UDim2.new(1, 0, 0, 49),
		Size = UDim2.new(1, -sidebarWidth - 1, 1, -70),
		ZIndex = 3,
		Parent = mainFrame,
	})
	New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = container })
	Library.WindowContainer = container

	-- Floating PNF Toggle Button (bottom-left)
	local togglePill: TextButton?
	if info.ShowToggleButton ~= false then
		togglePill = New("TextButton", {
			Name = "PNFToggle",
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = "BackgroundColor",
			Position = UDim2.new(0, 14, 1, -14),
			Size = UDim2.fromOffset(104, 34),
			Text = "",
			ZIndex = 30,
			Parent = screenGui,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = togglePill })
		local pillStroke = New("UIStroke", { Color = "AccentColor", Thickness = 1.5, Parent = togglePill })
		Library:CreateIcon("pnf", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			ZIndex = 31,
			Parent = togglePill,
		})
		New("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Library.Scheme.BoldFont,
			Position = UDim2.fromOffset(36, 0),
			Size = UDim2.new(1, -42, 1, 0),
			Text = info.ToggleButtonText or "PNF",
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 31,
			Parent = togglePill,
		})
		togglePill.MouseEnter:Connect(function()
			TweenService:Create(togglePill, Library.TweenInfo, { BackgroundColor3 = Library.Scheme.MainColor }):Play()
			TweenService:Create(pillStroke, Library.TweenInfo, { Color = Library.Scheme.RedColor }):Play()
		end)
		togglePill.MouseLeave:Connect(function()
			TweenService:Create(togglePill, Library.TweenInfo, { BackgroundColor3 = Library.Scheme.BackgroundColor }):Play()
			TweenService:Create(pillStroke, Library.TweenInfo, { Color = Library.Scheme.AccentColor }):Play()
		end)
	end

	local Window: any = {
		MainFrame = mainFrame,
		ScreenGui = screenGui,
		Tabs = {},
		SidebarCompacted = info.SidebarCompacted == true,
	}

	function Library:Toggle(value: boolean?)
		local nextState = if typeof(value) == "boolean" then value else not Library.Toggled
		if nextState == Library.Toggled then return end
		Library.Toggled = nextState
		if nextState then
			windowGroup.Visible = true
			windowGroup.GroupTransparency = 1
			TweenService:Create(windowGroup, Library.WindowFadeInfo, { GroupTransparency = 0 }):Play()
		else
			TweenService:Create(windowGroup, Library.WindowFadeInfo, { GroupTransparency = 1 }):Play()
			task.delay(Library.WindowFadeInfo.Time + 0.05, function()
				if not Library.Toggled and windowGroup.Parent then
					windowGroup.Visible = false
				end
			end)
		end
	end

	function Window:Toggle(value: boolean?)
		Library:Toggle(value)
	end

	function Window:SetCompact(compact: boolean)
		Window.SidebarCompacted = compact
		local w = if compact then info.SidebarCompactWidth else math.max(info.MinSidebarWidth, 164)
		local ti = Library.SidebarTransitionInfo
		TweenService:Create(tabsScroll, ti, { Size = UDim2.new(0, w, 1, -70) }):Play()
		TweenService:Create(dividerLine, ti, { Position = UDim2.fromOffset(w, 0) }):Play()
		TweenService:Create(titleHolder, ti, { Size = UDim2.new(0, w, 1, 0) }):Play()
		TweenService:Create(rightWrapper, ti, { Size = UDim2.new(1, -w - 48, 1, -14) }):Play()
		TweenService:Create(container, ti, { Size = UDim2.new(1, -w - 1, 1, -70) }):Play()

		-- Sidebar text (window title + tab labels): fades with the panel instead of popping in
		local texts = {
			{ titleLabel, 0 },
			{ subtitleLabel, 0 },
		}
		for _, tb in ipairs(Library.TabButtons) do
			if tb.Label then table.insert(texts, { tb.Label, 0.45 }) end
		end

		if compact then
			-- Text fades out behind the closing edge, then hides
			local fadeOut = TweenInfo.new(ti.Time * 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			for _, entry in ipairs(texts) do
				TweenService:Create(entry[1], fadeOut, { TextTransparency = 1 }):Play()
			end
			task.delay(fadeOut.Time, function()
				if Window.SidebarCompacted then
					titleTexts.Visible = false
					for _, tb in ipairs(Library.TabButtons) do
						if tb.Label then tb.Label.Visible = false end
					end
				end
			end)
		else
			-- Reveal: text starts fully transparent and fades in as the panel opens,
			-- so it reads as if it was always sitting behind the sidebar edge
			titleTexts.Visible = true
			for _, tb in ipairs(Library.TabButtons) do
				if tb.Label then tb.Label.Visible = true end
			end
			for _, entry in ipairs(texts) do
				entry[1].TextTransparency = 1
				TweenService:Create(entry[1], ti, { TextTransparency = entry[2] }):Play()
			end
		end
	end

	function Window:ShowTabInfo(name: string, desc: string?)
		currentTabInfo.Visible = true
		currentTabLabel.Text = name
		currentTabDesc.Text = desc or ""
		currentTabDesc.Visible = (desc ~= nil and desc ~= "")
	end

	function Window:HideTabInfo()
		currentTabInfo.Visible = false
	end

	function Window:ChangeTitle(newTitle: string) titleLabel.Text = newTitle end
	function Window:SetFooter(newFooter: string) footerLabel.Text = newFooter end

	closeBtn.MouseButton1Click:Connect(function()
		Library:Toggle(false)
	end)
	if togglePill then
		togglePill.MouseButton1Click:Connect(function()
			Library:Toggle()
		end)
	end

	Library:GiveSignal(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Library.ToggleKeybind or input.KeyCode == Enum.KeyCode.RightControl then
			Library:Toggle()
		end
	end))

	-- Live Search Filtering
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local q = searchBox.Text:lower()
		Library.SearchText = q
		Library.Searching = q ~= ""
		local tab = Library.ActiveTab
		if not tab then return end
		for _, gb in ipairs(tab.Groupboxes) do
			local anyMatch = (q == "")
			for _, el in ipairs(gb.Elements) do
				local txt = (el.Text or ""):lower()
				local match = (q == "") or (txt:find(q, 1, true) ~= nil)
				if el.Holder then el.Holder.Visible = match end
				if match then anyMatch = true end
			end
			if gb.BoxHolder then
				gb.BoxHolder.Visible = anyMatch or (gb.Name:lower():find(q, 1, true) ~= nil)
			end
		end
	end)

	-- AddTab
	function Window:AddTab(...: any)
		local name, icon, description, order
		local first = select(1, ...)
		if typeof(first) == "table" then
			name = first.Name or "Tab"
			icon = first.Icon or first.Image
			description = first.Description
			order = first.Order
		else
			name = tostring(first or "Tab")
			icon = select(2, ...)
			description = select(3, ...)
			order = select(4, ...)
		end
		order = order or (#Window.Tabs + 1)

		local tabBtn = New("TextButton", {
			BackgroundColor3 = "MainColor",
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 38),
			Text = "",
			ZIndex = 4,
			Parent = tabsScroll,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 5), Parent = tabBtn })
		local tabStroke = New("UIStroke", {
			Color = "OutlineColor",
			Transparency = 1,
			Parent = tabBtn,
		})

		local tabIndicator = New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = "AccentColor",
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(3, 20),
			ZIndex = 5,
			Parent = tabBtn,
		})
		New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = tabIndicator })

		local resolvedIcon = Library:GetCustomIcon(icon)
		local tabIcon: GuiObject?
		if resolvedIcon then
			tabIcon = Library:CreateIcon(resolvedIcon, {
				AnchorPoint = Vector2.new(0, 0.5),
				ImageColor3 = if resolvedIcon.Custom then "WhiteColor" else "AccentColor",
				ImageTransparency = 0.45,
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				ZIndex = 5,
				Parent = tabBtn,
			})
		end

		local tabLabel = New("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(if tabIcon then 38 else 14, 0),
			Size = UDim2.new(1, if tabIcon then -44 else -20, 1, 0),
			Text = name,
			TextSize = 15,
			TextTransparency = 0.45,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Visible = not Window.SidebarCompacted,
			ZIndex = 5,
			Parent = tabBtn,
		})

		table.insert(Library.TabButtons, { Button = tabBtn, Label = tabLabel, Icon = tabIcon })

		local tabContainer = New("Frame", {
			Name = "Tab_" .. name,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			ZIndex = 4,
			Parent = container,
		})

		local tabLeft = New("ScrollingFrame", {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			CanvasSize = UDim2.fromScale(0, 0),
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = "OutlineColor",
			Size = UDim2.new(0.5, -4, 1, 0),
			ZIndex = 4,
			Parent = tabContainer,
		})
		New("UIListLayout", { Padding = UDim.new(0, 6), Parent = tabLeft })
		New("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), Parent = tabLeft })

		local tabRight = New("ScrollingFrame", {
			AnchorPoint = Vector2.new(1, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			CanvasSize = UDim2.fromScale(0, 0),
			Position = UDim2.fromScale(1, 0),
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = "OutlineColor",
			Size = UDim2.new(0.5, -4, 1, 0),
			ZIndex = 4,
			Parent = tabContainer,
		})
		New("UIListLayout", { Padding = UDim.new(0, 6), Parent = tabRight })
		New("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), Parent = tabRight })

		-- Warning Banner (optional, shown via Tab:UpdateWarningBox)
		local warnBox = New("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(95, 14, 14),
			Position = UDim2.fromOffset(2, 6),
			Size = UDim2.new(1, -4, 0, 0),
			Visible = false,
			ZIndex = 5,
			Parent = tabContainer,
		})
		New("UICorner", { CornerRadius = UDim.new(0, 5), Parent = warnBox })
		local warnStroke = New("UIStroke", { Color = "RedColor", Parent = warnBox })
		New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), Parent = warnBox })
		New("UIListLayout", { Padding = UDim.new(0, 2), Parent = warnBox })
		local warnTitle = New("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Library.Scheme.BoldFont,
			Size = UDim2.fromScale(1, 0),
			Text = "WARNING",
			TextColor3 = "RedColor",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
			Parent = warnBox,
		})
		local warnText = New("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			Text = "",
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
			Parent = warnBox,
		})

		local Tab: any = {
			Name = name,
			Description = description,
			Button = tabBtn,
			Container = tabContainer,
			Sides = { tabLeft, tabRight },
			Groupboxes = {},
		}

		local function setActive(active: boolean)
			TweenService:Create(tabBtn, Library.TweenInfo, {
				BackgroundTransparency = if active then 0 else 1,
			}):Play()
			TweenService:Create(tabStroke, Library.TweenInfo, {
				Transparency = if active then 0 else 1,
				Color = if active then Library.Scheme.AccentColor else Library.Scheme.OutlineColor,
			}):Play()
			TweenService:Create(tabIndicator, Library.TweenInfo, {
				BackgroundTransparency = if active then 0 else 1,
			}):Play()
			TweenService:Create(tabLabel, Library.TweenInfo, {
				TextTransparency = if active then 0 else 0.45,
			}):Play()
			setIconTransparency(tabIcon, if active then 0 else 0.45)
		end

		function Tab:Show()
			if Library.ActiveTab == Tab then return end
			-- Close any open dropdown menus (their popups live outside the tab container)
			for _, openDD in ipairs(table.clone(OpenDropdowns)) do
				if openDD.Close then openDD:Close() end
			end
			if Library.ActiveTab then Library.ActiveTab:Hide() end
			Library.ActiveTab = Tab
			setActive(true)
			if description then
				Window:ShowTabInfo(name, description)
			else
				Window:HideTabInfo()
			end
			tabContainer.Position = UDim2.fromOffset(0, Library.TabSwipeOffset)
			tabContainer.Visible = true
			TweenService:Create(tabContainer, Library.TabTransitionInfo, { Position = UDim2.fromScale(0, 0) }):Play()
		end

		function Tab:Hide()
			setActive(false)
			tabContainer.Visible = false
			if Library.ActiveTab == Tab then Library.ActiveTab = nil end
		end

		function Tab:UpdateWarningBox(wInfo: { Visible: boolean?, Title: string?, Text: string?, IsNormal: boolean? })
			warnBox.Visible = wInfo.Visible == true
			if wInfo.Title then warnTitle.Text = wInfo.Title end
			if wInfo.Text then warnText.Text = wInfo.Text end
			if wInfo.IsNormal then
				warnBox.BackgroundColor3 = Library.Scheme.MainColor
				warnStroke.Color = Library.Scheme.OutlineColor
				warnTitle.TextColor3 = Library.Scheme.FontColor
			else
				warnBox.BackgroundColor3 = Color3.fromRGB(95, 14, 14)
				warnStroke.Color = Library.Scheme.RedColor
				warnTitle.TextColor3 = Library.Scheme.RedColor
			end
			task.defer(function()
				local offset = if warnBox.Visible then (warnBox.AbsoluteSize.Y + 12) else 0
				tabLeft.Position = UDim2.fromOffset(0, offset)
				tabLeft.Size = UDim2.new(0.5, -4, 1, -offset)
				tabRight.Position = UDim2.new(1, 0, 0, offset)
				tabRight.Size = UDim2.new(0.5, -4, 1, -offset)
			end)
		end

		function Tab:AddGroupbox(gInfo: { [string]: any })
			local cfg = Library:Validate(gInfo, Templates.Groupbox)
			local sideIdx = if cfg.Side == 2 or tostring(cfg.Side):lower() == "right" then 2 else 1

			local boxHolder = New("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = "BackgroundColor",
				Size = UDim2.fromScale(1, 0),
				Visible = cfg.Visible ~= false,
				ZIndex = 4,
				Parent = Tab.Sides[sideIdx],
			})
			New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = boxHolder })
			Library:AddOutline(boxHolder)
			New("UIListLayout", { Parent = boxHolder })

			local top = New("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0),
				ZIndex = 5,
				Parent = boxHolder,
			})
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 7),
				PaddingBottom = UDim.new(0, 7),
				Parent = top,
			})

			local boxIconObj: GuiObject?
			if cfg.IconName then
				local r = Library:GetCustomIcon(cfg.IconName)
				boxIconObj = Library:CreateIcon(cfg.IconName, {
					AnchorPoint = Vector2.new(0, 0.5),
					ImageColor3 = if r and r.Custom then "WhiteColor" else "AccentColor",
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.fromOffset(18, 18),
					ZIndex = 6,
					Parent = top,
				})
			end

			local textsFrame = New("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(if boxIconObj then 24 else 0, 0),
				Size = UDim2.new(1, (if boxIconObj then -24 else 0) - (if cfg.DisableCollapsing then 0 else 22), 0, 0),
				ZIndex = 6,
				Parent = top,
			})
			New("UIListLayout", { Padding = UDim.new(0, 1), Parent = textsFrame })
			local gTitle = New("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				FontFace = Library.Scheme.BoldFont,
				Size = UDim2.fromScale(1, 0),
				Text = cfg.Name,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 6,
				Parent = textsFrame,
			})
			if cfg.Description then
				New("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0),
					Text = cfg.Description,
					TextColor3 = "MutedColor",
					TextSize = 12,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6,
					Parent = textsFrame,
				})
			end

			local collapsed = cfg.Collapsed == true
			local collapseBtn: GuiObject?
			if not cfg.DisableCollapsing then
				collapseBtn = Library:CreateIcon("chevron-up", {
					AnchorPoint = Vector2.new(1, 0.5),
					ImageColor3 = "MutedColor",
					Position = UDim2.fromScale(1, 0.5),
					Rotation = if collapsed then 180 else 0,
					Size = UDim2.fromOffset(18, 18),
					ZIndex = 6,
					Parent = top,
				}, true)
			end

			local gLine = Library:MakeLine(boxHolder, { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 1), ZIndex = 5 })
			local gContainer = New("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.fromScale(1, 0),
				Visible = not collapsed,
				ZIndex = 5,
				Parent = boxHolder,
			})
			New("UIListLayout", { Padding = UDim.new(0, 8), Parent = gContainer })
			New("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				Parent = gContainer,
			})

			local Groupbox: any = {
				Name = cfg.Name,
				BoxHolder = boxHolder,
				Container = gContainer,
				Elements = {},
				Destroyed = false,
			}

			for fnName, fn in pairs(ElementFuncs) do
				if fnName:sub(1, 1) ~= "_" then
					Groupbox[fnName] = function(selfGb: any, ...: any)
						local el = fn(selfGb, ...)
						if el then table.insert(Groupbox.Elements, el) end
						return el
					end
				end
			end

			if collapseBtn and collapseBtn:IsA("GuiButton") then
				collapseBtn.MouseButton1Click:Connect(function()
					collapsed = not collapsed
					gContainer.Visible = not collapsed
					gLine.Visible = not collapsed
					collapseBtn.Rotation = if collapsed then 180 else 0
				end)
			end

			local _ = gTitle
			table.insert(Tab.Groupboxes, Groupbox)
			return Groupbox
		end

		function Tab:AddLeftGroupbox(gName: string, iconName: string?, visible: boolean?, collapsed: boolean?, disableCollapsing: boolean?)
			return Tab:AddGroupbox({
				Side = 1,
				Name = gName,
				IconName = iconName,
				Visible = visible,
				Collapsed = collapsed,
				DisableCollapsing = disableCollapsing,
			})
		end

		function Tab:AddRightGroupbox(gName: string, iconName: string?, visible: boolean?, collapsed: boolean?, disableCollapsing: boolean?)
			return Tab:AddGroupbox({
				Side = 2,
				Name = gName,
				IconName = iconName,
				Visible = visible,
				Collapsed = collapsed,
				DisableCollapsing = disableCollapsing,
			})
		end

		tabBtn.MouseEnter:Connect(function()
			if Library.ActiveTab == Tab then return end
			TweenService:Create(tabLabel, Library.TweenInfo, { TextTransparency = 0.15 }):Play()
			setIconTransparency(tabIcon, 0.15)
		end)
		tabBtn.MouseLeave:Connect(function()
			if Library.ActiveTab == Tab then return end
			TweenService:Create(tabLabel, Library.TweenInfo, { TextTransparency = 0.45 }):Play()
			setIconTransparency(tabIcon, 0.45)
		end)
		tabBtn.MouseButton1Click:Connect(function()
			Tab:Show()
		end)

		table.insert(Window.Tabs, Tab)
		Library.Tabs[name] = Tab
		if not Library.ActiveTab then Tab:Show() end
		return Tab
	end

	return Window
end

function Library:Unload()
	if Library.Unloaded then return end
	Library.Unloaded = true
	for _, conn in ipairs(Library.Signals) do
		if conn.Connected then conn:Disconnect() end
	end
	table.clear(Library.Signals)
	for _, rec in ipairs(table.clone(NotifyStack)) do
		if rec.Dismiss and not rec.Dismissed then rec.Dismiss() end
	end
	for _, cb in ipairs(Library.UnloadSignals) do
		Library:SafeCallback(cb)
	end
	if Library.ScreenGui then
		local gui = Library.ScreenGui
		Library.ScreenGui = nil
		-- Graceful fade-out: wrap the GUI contents in a CanvasGroup and fade before destroying
		local fadeGroup = Instance.new("CanvasGroup")
		fadeGroup.BackgroundTransparency = 1
		fadeGroup.BorderSizePixel = 0
		fadeGroup.Size = UDim2.fromScale(1, 1)
		fadeGroup.ZIndex = 10
		fadeGroup.Parent = gui
		for _, child in ipairs(gui:GetChildren()) do
			if child ~= fadeGroup and child:IsA("GuiObject") then
				child.Parent = fadeGroup
			end
		end
		TweenService:Create(fadeGroup, Library.WindowFadeInfo, { GroupTransparency = 1 }):Play()
		task.delay(Library.WindowFadeInfo.Time + 0.05, function()
			if gui.Parent then gui:Destroy() end
		end)
	end
end

return Library
