-- menu.luau
-- Meridian menu shell, GTA VI palette: black-violet base, pink to amber gradient, vertical tab rail.
-- Client-side GUI only: PlayerGui is not read by the game's anti-cheat (recon doc, section 10).

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local okEnv, env = pcall(getgenv)
if not okEnv or type(env) ~= "table" then
    env = _G
end
if env.meridian and type(env.meridian) == "table" and env.meridian.cleanup then
    pcall(env.meridian.cleanup)
end

local COLORS = {
    bg = Color3.fromRGB(12, 10, 15),
    panel = Color3.fromRGB(22, 19, 27),
    stroke = Color3.fromRGB(44, 39, 53),
    text = Color3.fromRGB(242, 238, 247),
    muted = Color3.fromRGB(142, 134, 152),
    pink = Color3.fromRGB(255, 79, 154),
    orange = Color3.fromRGB(255, 154, 60),
}

local TABS = { "Visuals", "Settings" }
local RAIL = 150

local function new(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props) do
        object[key] = value
    end
    if parent then
        object.Parent = parent
    end
    return object
end

local function round(object, radius)
    return new("UICorner", { CornerRadius = UDim.new(0, math.min(radius, 2)) }, object)
end

local function outline(object, color, thickness)
    return new("UIStroke", { Color = color, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object)
end

local function gradient(object, from, to, rotation)
    return new("UIGradient", {
        Color = ColorSequence.new(from, to),
        Rotation = rotation or 0,
    }, object)
end

local old = LocalPlayer.PlayerGui:FindFirstChild("MeridianUI")
while old do
    old:Destroy()
    old = LocalPlayer.PlayerGui:FindFirstChild("MeridianUI")
end

local gui = new("ScreenGui", {
    Name = "MeridianUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 200,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LocalPlayer.PlayerGui)

local root = new("CanvasGroup", {
    Size = UDim2.fromOffset(620, 400),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    GroupTransparency = 1,
}, gui)
round(root, 8)

-- edges are thin frames, not a UIStroke: strokes were lingering as a red outline while the menu faded

local borderBottom = new("Frame", {
    Position = UDim2.new(0, 0, 1, -1),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = COLORS.stroke,
    BorderSizePixel = 0,
}, root)

new("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = COLORS.stroke,
    BorderSizePixel = 0,
}, root)

new("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = COLORS.stroke,
    BorderSizePixel = 0,
}, root)

-- pink to amber hairline across the very top

local strip = new("Frame", {
    Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = COLORS.pink,
    BorderSizePixel = 0,
}, root)
gradient(strip, COLORS.pink, COLORS.orange, 0)

-- header: burger and centered wordmark

local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 50),
    Position = UDim2.new(0, 0, 0, 2),
    BackgroundTransparency = 1,
}, root)

local dragArea = new("TextButton", {
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Text = "",
}, header)

new("Frame", {
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 0, 1, 0),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = COLORS.stroke,
    BorderSizePixel = 0,
}, header)

local burger = new("TextButton", {
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 12, 0.5, 0),
    Size = UDim2.fromOffset(34, 30),
    Text = "",
}, header)

local bars = {}
for index = 1, 3 do
    bars[index] = new("Frame", {
        BackgroundColor3 = COLORS.pink,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 8, 0.5, (index - 2) * 6),
        Size = UDim2.fromOffset(18, 2),
    }, burger)
    round(bars[index], 1)
    gradient(bars[index], COLORS.pink, COLORS.orange, 0)
end

local title = new("TextLabel", {
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 0),
    Size = UDim2.new(0, 220, 1, 0),
    FontFace = Font.new("rbxasset://fonts/families/Garamond.json", Enum.FontWeight.Medium, Enum.FontStyle.Italic),
    Text = "Meridian",
    TextSize = 26,
    TextColor3 = Color3.new(1, 1, 1),
}, header)
gradient(title, COLORS.pink, COLORS.orange, 10)

-- body: left rail with tabs, right panel with content

local body = new("Frame", {
    Position = UDim2.new(0, 0, 0, 52),
    Size = UDim2.new(1, 0, 1, -84),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
}, root)

local rail = new("Frame", {
    Size = UDim2.new(0, RAIL, 1, 0),
    BackgroundColor3 = COLORS.panel,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, body)

local railLine = new("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = COLORS.stroke,
    BorderSizePixel = 0,
}, rail)

local PILL_TOP = 10
local PILL_STEP = 34

local indicator = new("Frame", {
    Position = UDim2.new(0, 8, 0, PILL_TOP),
    Size = UDim2.new(0, RAIL - 16, 0, 32),
    BackgroundColor3 = COLORS.panel,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Visible = false,
}, rail)
round(indicator, 5)

local indicatorMark = new("Frame", {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 8, 0.5, 0),
    Size = UDim2.fromOffset(2, 12),
    BackgroundColor3 = COLORS.pink,
    BorderSizePixel = 0,
}, indicator)
round(indicatorMark, 1)
gradient(indicatorMark, COLORS.pink, COLORS.orange, 90)

local railList = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
}, rail)

new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 2),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, railList)
new("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
}, railList)

local content = new("ScrollingFrame", {
    Position = UDim2.new(0, RAIL, 0, 0),
    Size = UDim2.new(1, -RAIL, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.pink,
    ScrollBarImageTransparency = 0.55,
}, body)
new("UIPadding", {
    PaddingLeft = UDim.new(0, 16),
    PaddingRight = UDim.new(0, 16),
    PaddingTop = UDim.new(0, 12),
    PaddingBottom = UDim.new(0, 12),
}, content)
new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
}, content)

-- footer

local footer = new("Frame", {
    Position = UDim2.new(0, 0, 1, -32),
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
}, root)

local versionLabel = new("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 0),
    Size = UDim2.new(1, -28, 1, 0),
    Font = Enum.Font.Gotham,
    Text = "Version 0.4",
    TextSize = 11,
    TextColor3 = COLORS.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
}, footer)
versionLabel:SetAttribute("ru_text", "Версия 0.4")

-- resize grip: bottom-right arrow, drag to reshape the window

local resizeStart, resizeFrom, resizePos

local grip = new("TextButton", {
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -1, 1, -1),
    Size = UDim2.fromOffset(24, 24),
    Text = "",
    ZIndex = 11,
}, root)

local gripArrow = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(18, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "↘",
    TextSize = 16,
    TextColor3 = COLORS.muted,
}, grip)

grip.MouseEnter:Connect(function()
    gripArrow.TextColor3 = COLORS.pink
end)
grip.MouseLeave:Connect(function()
    gripArrow.TextColor3 = COLORS.muted
end)

grip.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizeStart = input.Position
        resizeFrom = Vector2.new(root.Size.X.Offset, root.Size.Y.Offset)
        resizePos = root.Position
    end
end)

-- behavior

local shown = true
local dragStart, dragFrom
local railOpen = true

local function setShown(value)
    shown = value
    if value then
        root.Visible = true
        TweenService:Create(root, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            GroupTransparency = 0,
        }):Play()
    else
        local tween = TweenService:Create(root, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            GroupTransparency = 1,
        })
        tween.Completed:Once(function()
            if not shown then
                root.Visible = false
            end
        end)
        tween:Play()
    end
end

local tabButtons = {}
local tabLabels = {}
local activeTab = nil
local settingsPage = nil

local function selectTab(name, instant)
    activeTab = name
    local index = table.find(TABS, name) or 1
    local target = UDim2.new(0, 8, 0, PILL_TOP + (index - 1) * PILL_STEP)

    if instant then
        indicator.Position = target
    else
        TweenService:Create(indicator, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = target,
        }):Play()
    end
    indicator.Visible = true

    content.Visible = name == "Visuals"
    if settingsPage then
        settingsPage.Visible = name == "Settings"
    end

    for tabName in pairs(tabButtons) do
        local on = tabName == name
        local targetColor = on and COLORS.text or COLORS.muted
        if instant then
            tabLabels[tabName].TextColor3 = targetColor
        else
            TweenService:Create(tabLabels[tabName], TweenInfo.new(0.12), {
                TextColor3 = targetColor,
            }):Play()
        end
    end
end

for index, name in ipairs(TABS) do
    local button = new("TextButton", {
        Name = name,
        AutoButtonColor = false,
        BackgroundColor3 = COLORS.panel,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32),
        LayoutOrder = index,
        Text = "",
    }, railList)
    round(button, 5)

    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 20, 0, 0),
        Size = UDim2.new(1, -28, 1, 0),
        Font = Enum.Font.GothamMedium,
        Text = name,
        TextSize = 12,
        TextColor3 = COLORS.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, button)

    label:SetAttribute("ru_text", name == "Visuals" and "Визуал" or "Настройки")
    tabLabels[name] = label

    button.MouseEnter:Connect(function()
        if activeTab ~= name then
            button.BackgroundTransparency = 0.55
            label.TextColor3 = COLORS.text
        end
    end)
    button.MouseLeave:Connect(function()
        if activeTab ~= name then
            button.BackgroundTransparency = 1
            label.TextColor3 = COLORS.muted
        end
    end)
    button.MouseButton1Click:Connect(function()
        selectTab(name)
    end)

    tabButtons[name] = button
end

-- settings page

settingsPage = new("ScrollingFrame", {
    Position = UDim2.new(0, RAIL, 0, 0),
    Size = UDim2.new(1, -RAIL, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.pink,
    ScrollBarImageTransparency = 0.55,
    Visible = false,
}, body)
new("UIPadding", {
    PaddingLeft = UDim.new(0, 16),
    PaddingRight = UDim.new(0, 16),
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
}, settingsPage)
new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
}, settingsPage)

local HttpService = game:GetService("HttpService")
local CONFIG_FILE = "meridian_config.json"
local LANG = "en"
local THEME = {}
for key, value in pairs(COLORS) do
    THEME[key] = value
end

local ROLES = {
    { key = "bg", name = "Фон" },
    { key = "panel", name = "Панель" },
    { key = "stroke", name = "Обводка" },
    { key = "text", name = "Текст" },
    { key = "muted", name = "Вторичный" },
    { key = "pink", name = "Акцент 1" },
    { key = "orange", name = "Акцент 2" },
}

local PRESETS = {
    {
        name = "GTA VI",
        colors = {
            bg = Color3.fromRGB(12, 10, 15),
            panel = Color3.fromRGB(22, 19, 27),
            stroke = Color3.fromRGB(44, 39, 53),
            text = Color3.fromRGB(242, 238, 247),
            muted = Color3.fromRGB(142, 134, 152),
            pink = Color3.fromRGB(255, 79, 154),
            orange = Color3.fromRGB(255, 154, 60),
        },
    },
    {
        name = "Ice",
        colors = {
            bg = Color3.fromRGB(8, 10, 14),
            panel = Color3.fromRGB(17, 21, 28),
            stroke = Color3.fromRGB(34, 42, 54),
            text = Color3.fromRGB(236, 244, 252),
            muted = Color3.fromRGB(128, 142, 160),
            pink = Color3.fromRGB(96, 196, 255),
            orange = Color3.fromRGB(120, 120, 255),
        },
    },
    {
        name = "Blood",
        colors = {
            bg = Color3.fromRGB(14, 8, 9),
            panel = Color3.fromRGB(26, 15, 17),
            stroke = Color3.fromRGB(52, 28, 32),
            text = Color3.fromRGB(250, 240, 240),
            muted = Color3.fromRGB(160, 128, 132),
            pink = Color3.fromRGB(255, 60, 60),
            orange = Color3.fromRGB(255, 140, 40),
        },
    },
}

local SCALES = { 0.9, 1, 1.1, 1.2 }
local scaleIndex = 2
local keyCode = Enum.KeyCode.X
local listening = false

-- esp state

local BOX_STYLES = { "2d", "corner", "3d" }
local BOX_STYLE_NAMES = { "2D", "углы", "3D" }
local TRACER_SIDES = { "top", "center", "bottom" }
local TRACER_NAMES = { "сверху", "центра", "снизу" }
local TEXT_SIZES = { 10, 12, 14, 16 }
local DISTANCES = { 200, 500, 1000, 2000, 5000 }
local THICKNESSES = { 1, 2, 3 }
local BOX_PADDINGS = { 0, 2, 4, 6 }
local DOT_SIZES = { 1, 1.4, 1.8 }
local ALPHAS = { 100, 85, 70, 50 }
local SKELETON_RANGES = { 100, 200, 400, 700 }
local TARGET_LIMITS = { 8, 16, 24, 32, 48 }
local REFRESH_RATES = { 60, 30, 20 }
local DISTANCE_UNITS = { "studs", "meters" }
local DISTANCE_UNIT_NAMES = { "студы", "метры" }
local NAME_FORMATS = { "name", "display" }
local NAME_FORMAT_NAMES = { "ник", "DisplayName" }
local LABEL_SIDES = { "top", "bottom" }
local LABEL_SIDE_NAMES = { "сверху", "снизу" }
local HEALTH_STYLES = { "gradient", "accent" }
local HEALTH_STYLE_NAMES = { "градиент", "акцент" }
local HEALTH_FORMATS = { "value", "percent" }
local HEALTH_FORMAT_NAMES = { "число", "%" }

local COLOR_KEYS = { "theme", "pink", "red", "orange", "yellow", "green", "cyan", "blue", "white", "grey" }
local COLOR_NAMES = { "тема", "розовый", "красный", "оранжевый", "жёлтый", "зелёный", "голубой", "синий", "белый", "серый" }
local COLOR_VALUES = {
    pink = Color3.fromRGB(255, 92, 162),
    red = Color3.fromRGB(255, 70, 70),
    orange = Color3.fromRGB(255, 150, 60),
    yellow = Color3.fromRGB(255, 210, 90),
    green = Color3.fromRGB(120, 235, 140),
    cyan = Color3.fromRGB(110, 210, 255),
    blue = Color3.fromRGB(110, 150, 255),
    white = Color3.fromRGB(245, 245, 250),
    grey = Color3.fromRGB(175, 175, 185),
}

local ESP_VALUES = {
    boxStyle = BOX_STYLES,
    boxPadding = BOX_PADDINGS,
    skeletonRange = SKELETON_RANGES,
    tracerSide = TRACER_SIDES,
    tracerThickness = THICKNESSES,
    headDotSize = DOT_SIZES,
    colorVisible = COLOR_KEYS,
    colorUnseen = COLOR_KEYS,
    colorSkeleton = COLOR_KEYS,
    colorTracer = COLOR_KEYS,
    alpha = ALPHAS,
    nameFormat = NAME_FORMATS,
    labelSide = LABEL_SIDES,
    distanceUnit = DISTANCE_UNITS,
    healthStyle = HEALTH_STYLES,
    healthFormat = HEALTH_FORMATS,
    textSize = TEXT_SIZES,
    maxDistance = DISTANCES,
    maxTargets = TARGET_LIMITS,
    refreshRate = REFRESH_RATES,
    thickness = THICKNESSES,
}

local ESP_DEFAULTS = {
    enabled = true,
    box = true,
    boxStyle = "2d",
    boxPadding = 0,
    contrast = true,
    skeleton = true,
    skeletonRange = 400,
    tracer = false,
    tracerSide = "bottom",
    tracerThickness = 1,
    headDot = true,
    headDotSize = 1,
    headDotFilled = false,
    visibleOnly = false,
    visibleCheck = true,
    colorVisible = "theme",
    colorUnseen = "theme",
    colorSkeleton = "theme",
    colorTracer = "theme",
    alpha = 100,
    name = true,
    nameFormat = "name",
    labelSide = "top",
    textOutline = true,
    distance = true,
    distanceUnit = "studs",
    healthBar = true,
    healthText = false,
    healthStyle = "gradient",
    healthFormat = "value",
    textSize = 12,
    maxDistance = 2000,
    maxTargets = 24,
    nearestFirst = true,
    refreshRate = 60,
    thickness = 1,
}

local ESP = {}
for key, value in pairs(ESP_DEFAULTS) do
    ESP[key] = value
end

local function resetESP()
    for key, value in pairs(ESP_DEFAULTS) do
        ESP[key] = value
    end
end

-- world state: client-side only, nothing is written to the character or sent to remotes

local WORLD_DEFAULTS = {
    bright = false,
    clearFog = false,
    radar = false,
}

local WORLD = {}
for key, value in pairs(WORLD_DEFAULTS) do
    WORLD[key] = value
end

local function resetWorld()
    for key, value in pairs(WORLD_DEFAULTS) do
        WORLD[key] = value
    end
end

local applyWorld = function() end

local MIN_WIDTH, MAX_WIDTH = 480, 1100
local MIN_HEIGHT, MAX_HEIGHT = 280, 900
local BASE_WIDTH, BASE_HEIGHT = 620, 400

local roleFields = {}
local refreshPalette = function() end

local function toHex(color)
    return string.format("%02X%02X%02X",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5))
end

local function hexToColor3(text)
    local clean = string.gsub(text, "[^%x]", "")
    if #clean ~= 6 then
        return nil
    end
    return Color3.fromRGB(
        tonumber(string.sub(clean, 1, 2), 16),
        tonumber(string.sub(clean, 3, 4), 16),
        tonumber(string.sub(clean, 5, 6), 16))
end

local function applyTheme(nextColors)
    local map = {}
    for key, value in pairs(THEME) do
        if nextColors[key] then
            map[toHex(value)] = nextColors[key]
        end
    end

    for _, object in ipairs(gui:GetDescendants()) do
        if object:IsA("GuiObject") then
            local background = map[toHex(object.BackgroundColor3)]
            if background then
                object.BackgroundColor3 = background
            end
            if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                local textColor = map[toHex(object.TextColor3)]
                if textColor then
                    object.TextColor3 = textColor
                end
            end
            if object:IsA("TextBox") then
                local placeholder = map[toHex(object.PlaceholderColor3)]
                if placeholder then
                    object.PlaceholderColor3 = placeholder
                end
            end
            if object:IsA("ScrollingFrame") then
                local scroll = map[toHex(object.ScrollBarImageColor3)]
                if scroll then
                    object.ScrollBarImageColor3 = scroll
                end
            end
        elseif object:IsA("UIStroke") then
            local stroke = map[toHex(object.Color)]
            if stroke then
                object.Color = stroke
            end
        elseif object:IsA("UIGradient") then
            local points = {}
            local changed = false
            for _, point in ipairs(object.Color.Keypoints) do
                local mapped = map[toHex(point.Value)]
                if mapped then
                    changed = true
                    points[#points + 1] = ColorSequenceKeypoint.new(point.Time, mapped)
                else
                    points[#points + 1] = ColorSequenceKeypoint.new(point.Time, point.Value)
                end
            end
            if changed then
                object.Color = ColorSequence.new(points)
            end
        end
    end

    for key, value in pairs(nextColors) do
        COLORS[key] = value
        THEME[key] = value
    end

    if activeTab then
        selectTab(activeTab, true)
    end
end

local function saveConfig()
    if type(writefile) ~= "function" then
        return
    end
    pcall(function()
        local theme = {}
        for _, role in ipairs(ROLES) do
            theme[role.key] = toHex(THEME[role.key])
        end
        local esp = {}
        for key, value in pairs(ESP) do
            esp[key] = value
        end
        writefile(CONFIG_FILE, HttpService:JSONEncode({
            key = keyCode.Name,
            lang = LANG,
            scale = SCALES[scaleIndex],
            size = {
                w = math.floor(root.Size.X.Offset + 0.5),
                h = math.floor(root.Size.Y.Offset + 0.5),
            },
            theme = theme,
            esp = esp,
            world = {
                bright = WORLD.bright,
                clearFog = WORLD.clearFog,
                radar = WORLD.radar,
            },
        }))
    end)
end

local function groupTitle(text, parent)
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
    }, parent or settingsPage)
    new("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, -5),
        Size = UDim2.new(1, 0, 0, 14),
        Font = Enum.Font.GothamBold,
        Text = string.upper(text),
        TextSize = 10,
        TextColor3 = COLORS.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)
    new("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = COLORS.stroke,
        BorderSizePixel = 0,
    }, holder)
    return holder
end

local function line(parent)
    return new("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
    }, parent or settingsPage)
end

local function caption(parent, text)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -110, 1, 0),
        Font = Enum.Font.Gotham,
        Text = text,
        TextSize = 12,
        TextColor3 = COLORS.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function chip(parent, text, width)
    local button = new("TextButton", {
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(width, 22),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        Text = text,
        TextSize = 11,
        TextColor3 = COLORS.text,
    }, parent)
    round(button, 4)
    outline(button, COLORS.stroke)
    button.MouseEnter:Connect(function()
        button.BackgroundTransparency = 0.2
    end)
    button.MouseLeave:Connect(function()
        button.BackgroundTransparency = 0
    end)
    return button
end

local function field(parent, x, width, text, size)
    local box = new("TextBox", {
        BackgroundColor3 = COLORS.bg,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, x, 0.5, 0),
        Size = UDim2.fromOffset(width, 20),
        ClearTextOnFocus = false,
        Font = Enum.Font.Code,
        Text = text,
        TextSize = size or 10,
        TextColor3 = COLORS.text,
        TextXAlignment = Enum.TextXAlignment.Center,
    }, parent)
    round(box, 4)
    outline(box, COLORS.stroke)
    return box
end

local function toggleRow(row, value, onChange)
    local button = chip(row, "", 96)
    local state = value
    local function paint()
        button.Text = state and "вкл" or "выкл"
        button.TextColor3 = state and COLORS.pink or COLORS.muted
    end
    paint()
    button.MouseButton1Click:Connect(function()
        state = not state
        paint()
        if onChange then
            onChange(state)
        end
        saveConfig()
    end)
    return {
        set = function(nextValue)
            state = nextValue
            paint()
        end,
    }
end

local function toggle(parent, text, value, onChange)
    local row = line(parent)
    caption(row, text)
    return toggleRow(row, value, onChange)
end

local function cycleRow(row, options, index, onChange)
    local button = chip(row, tostring(options[index]), 96)
    local position = index
    button.MouseButton1Click:Connect(function()
        position = position % #options + 1
        button.Text = tostring(options[position])
        if onChange then
            onChange(position)
        end
        saveConfig()
    end)
    return {
        set = function(nextIndex)
            position = nextIndex
            button.Text = tostring(options[position])
        end,
    }
end

local function cycle(parent, text, options, index, onChange)
    local row = line(parent)
    caption(row, text)
    return cycleRow(row, options, index, onChange)
end

-- collapsible feature row: label + arrow, nested settings live in the returned body

local function feature(parent, text, open, hasChip)
    local wrap = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, parent)
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
    }, wrap)

    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
    }, wrap)

    new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, hasChip and -152 or -32, 1, 0),
        Font = Enum.Font.Gotham,
        Text = text,
        TextSize = 12,
        TextColor3 = COLORS.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local button = new("TextButton", {
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, hasChip and -98 or -2, 0.5, 0),
        Size = UDim2.fromOffset(20, 22),
        Text = "",
    }, row)

    local arrow = new("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = ">",
        TextSize = 13,
        TextColor3 = COLORS.muted,
    }, button)

    local body = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Visible = open == true,
    }, wrap)
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
    }, body)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
    }, body)

    local function paint()
        arrow.Rotation = body.Visible and 90 or 0
        arrow.TextColor3 = body.Visible and COLORS.pink or COLORS.muted
    end
    paint()
    button.MouseButton1Click:Connect(function()
        body.Visible = not body.Visible
        paint()
    end)

    return row, body
end

-- visuals page: esp

local espUI = {}

local function colorIndex(key)
    return table.find(COLOR_KEYS, key) or 1
end

local function colorCycle(parent, text, field)
    return cycle(parent, text, COLOR_NAMES, colorIndex(ESP[field]), function(index)
        ESP[field] = COLOR_KEYS[index]
    end)
end

groupTitle("ESP", content)

espUI.enabled = toggle(content, "Включить ESP", ESP.enabled, function(value)
    ESP.enabled = value
end)

local boxRow, boxBody = feature(content, "Боксы", true, true)
espUI.box = toggleRow(boxRow, ESP.box, function(value)
    ESP.box = value
end)
espUI.style = cycle(boxBody, "Стиль бокса", BOX_STYLE_NAMES, table.find(BOX_STYLES, ESP.boxStyle) or 1, function(index)
    ESP.boxStyle = BOX_STYLES[index]
end)
espUI.padding = cycle(boxBody, "Отступ бокса", BOX_PADDINGS, table.find(BOX_PADDINGS, ESP.boxPadding) or 1, function(index)
    ESP.boxPadding = BOX_PADDINGS[index]
end)
espUI.contrast = toggle(boxBody, "Тёмная обводка", ESP.contrast, function(value)
    ESP.contrast = value
end)

local skeletonRow, skeletonBody = feature(content, "Скелетон", false, true)
espUI.skeleton = toggleRow(skeletonRow, ESP.skeleton, function(value)
    ESP.skeleton = value
end)
espUI.skeletonRange = cycle(skeletonBody, "Скелетон до", SKELETON_RANGES, table.find(SKELETON_RANGES, ESP.skeletonRange) or 3, function(index)
    ESP.skeletonRange = SKELETON_RANGES[index]
end)
local dotRow, dotBody = feature(content, "Точка на голове", false, true)
espUI.headDot = toggleRow(dotRow, ESP.headDot, function(value)
    ESP.headDot = value
end)
espUI.headDotSize = cycle(dotBody, "Размер точки", DOT_SIZES, table.find(DOT_SIZES, ESP.headDotSize) or 1, function(index)
    ESP.headDotSize = DOT_SIZES[index]
end)
espUI.headDotFilled = toggle(dotBody, "Точка заливкой", ESP.headDotFilled, function(value)
    ESP.headDotFilled = value
end)

local tracerRow, tracerBody = feature(content, "Трейсер", false, true)
espUI.tracer = toggleRow(tracerRow, ESP.tracer, function(value)
    ESP.tracer = value
end)
espUI.tracerSide = cycle(tracerBody, "Трейсер от", TRACER_NAMES, table.find(TRACER_SIDES, ESP.tracerSide) or 3, function(index)
    ESP.tracerSide = TRACER_SIDES[index]
end)
espUI.tracerThickness = cycle(tracerBody, "Толщина трейсера", THICKNESSES, table.find(THICKNESSES, ESP.tracerThickness) or 1, function(index)
    ESP.tracerThickness = THICKNESSES[index]
end)

local nameRow, nameBody = feature(content, "Имя игрока", false, true)
espUI.name = toggleRow(nameRow, ESP.name, function(value)
    ESP.name = value
end)
espUI.nameFormat = cycle(nameBody, "Формат имени", NAME_FORMAT_NAMES, table.find(NAME_FORMATS, ESP.nameFormat) or 1, function(index)
    ESP.nameFormat = NAME_FORMATS[index]
end)
espUI.labelSide = cycle(nameBody, "Подписи", LABEL_SIDE_NAMES, table.find(LABEL_SIDES, ESP.labelSide) or 1, function(index)
    ESP.labelSide = LABEL_SIDES[index]
end)
espUI.textOutline = toggle(nameBody, "Обводка текста", ESP.textOutline, function(value)
    ESP.textOutline = value
end)
espUI.textSize = cycle(nameBody, "Размер текста", TEXT_SIZES, table.find(TEXT_SIZES, ESP.textSize) or 2, function(index)
    ESP.textSize = TEXT_SIZES[index]
end)

local distanceRow, distanceBody = feature(content, "Дистанция", false, true)
espUI.distance = toggleRow(distanceRow, ESP.distance, function(value)
    ESP.distance = value
end)
espUI.distanceUnit = cycle(distanceBody, "Единицы", DISTANCE_UNIT_NAMES, table.find(DISTANCE_UNITS, ESP.distanceUnit) or 1, function(index)
    ESP.distanceUnit = DISTANCE_UNITS[index]
end)

local healthRow, healthBody = feature(content, "Здоровье", false, true)
espUI.healthBar = toggleRow(healthRow, ESP.healthBar, function(value)
    ESP.healthBar = value
end)
espUI.healthStyle = cycle(healthBody, "Цвет полосы", HEALTH_STYLE_NAMES, table.find(HEALTH_STYLES, ESP.healthStyle) or 1, function(index)
    ESP.healthStyle = HEALTH_STYLES[index]
end)
espUI.healthText = toggle(healthBody, "Цифры здоровья", ESP.healthText, function(value)
    ESP.healthText = value
end)
espUI.healthFormat = cycle(healthBody, "Формат здоровья", HEALTH_FORMAT_NAMES, table.find(HEALTH_FORMATS, ESP.healthFormat) or 1, function(index)
    ESP.healthFormat = HEALTH_FORMATS[index]
end)

local colorsRow, colorsBody = feature(content, "Цвета", false, false)
espUI.colorVisible = colorCycle(colorsBody, "В поле зрения", "colorVisible")
espUI.colorUnseen = colorCycle(colorsBody, "За укрытием", "colorUnseen")
espUI.colorSkeleton = colorCycle(colorsBody, "Скелетон", "colorSkeleton")
espUI.colorTracer = colorCycle(colorsBody, "Трейсер", "colorTracer")
espUI.alpha = cycle(colorsBody, "Прозрачность, %", ALPHAS, table.find(ALPHAS, ESP.alpha) or 1, function(index)
    ESP.alpha = ALPHAS[index]
end)

local behaviorRow, behaviorBody = feature(content, "Поведение", false, false)
espUI.visibleCheck = toggle(behaviorBody, "Проверка видимости", ESP.visibleCheck, function(value)
    ESP.visibleCheck = value
end)
espUI.visibleOnly = toggle(behaviorBody, "Только в прямой видимости", ESP.visibleOnly, function(value)
    ESP.visibleOnly = value
end)
espUI.nearestFirst = toggle(behaviorBody, "Ближние первыми", ESP.nearestFirst, function(value)
    ESP.nearestFirst = value
end)
espUI.maxTargets = cycle(behaviorBody, "Максимум целей", TARGET_LIMITS, table.find(TARGET_LIMITS, ESP.maxTargets) or 3, function(index)
    ESP.maxTargets = TARGET_LIMITS[index]
end)
espUI.refreshRate = cycle(behaviorBody, "Обновление, Гц", REFRESH_RATES, table.find(REFRESH_RATES, ESP.refreshRate) or 1, function(index)
    ESP.refreshRate = REFRESH_RATES[index]
end)
espUI.thickness = cycle(behaviorBody, "Толщина линий", THICKNESSES, table.find(THICKNESSES, ESP.thickness) or 1, function(index)
    ESP.thickness = THICKNESSES[index]
end)
espUI.maxDistance = cycle(behaviorBody, "Максимальная дистанция", DISTANCES, table.find(DISTANCES, ESP.maxDistance) or 4, function(index)
    ESP.maxDistance = DISTANCES[index]
end)

local worldUI = {}

groupTitle("Мир", content)

worldUI.bright = toggle(content, "Полная яркость", WORLD.bright, function(value)
    WORLD.bright = value
    applyWorld()
end)
worldUI.clearFog = toggle(content, "Убрать туман", WORLD.clearFog, function(value)
    WORLD.clearFog = value
    applyWorld()
end)
worldUI.radar = toggle(content, "Радар игроков", WORLD.radar, function(value)
    WORLD.radar = value
end)

local syncESPUI = function()
    espUI.enabled.set(ESP.enabled)
    espUI.box.set(ESP.box)
    espUI.style.set(table.find(BOX_STYLES, ESP.boxStyle) or 1)
    espUI.padding.set(table.find(BOX_PADDINGS, ESP.boxPadding) or 1)
    espUI.contrast.set(ESP.contrast)
    espUI.skeleton.set(ESP.skeleton)
    espUI.skeletonRange.set(table.find(SKELETON_RANGES, ESP.skeletonRange) or 3)
    espUI.headDot.set(ESP.headDot)
    espUI.headDotSize.set(table.find(DOT_SIZES, ESP.headDotSize) or 1)
    espUI.headDotFilled.set(ESP.headDotFilled)
    espUI.tracer.set(ESP.tracer)
    espUI.tracerSide.set(table.find(TRACER_SIDES, ESP.tracerSide) or 3)
    espUI.tracerThickness.set(table.find(THICKNESSES, ESP.tracerThickness) or 1)
    espUI.name.set(ESP.name)
    espUI.nameFormat.set(table.find(NAME_FORMATS, ESP.nameFormat) or 1)
    espUI.labelSide.set(table.find(LABEL_SIDES, ESP.labelSide) or 1)
    espUI.textOutline.set(ESP.textOutline)
    espUI.distance.set(ESP.distance)
    espUI.distanceUnit.set(table.find(DISTANCE_UNITS, ESP.distanceUnit) or 1)
    espUI.healthBar.set(ESP.healthBar)
    espUI.healthStyle.set(table.find(HEALTH_STYLES, ESP.healthStyle) or 1)
    espUI.healthText.set(ESP.healthText)
    espUI.healthFormat.set(table.find(HEALTH_FORMATS, ESP.healthFormat) or 1)
    espUI.textSize.set(table.find(TEXT_SIZES, ESP.textSize) or 2)
    espUI.colorVisible.set(colorIndex(ESP.colorVisible))
    espUI.colorUnseen.set(colorIndex(ESP.colorUnseen))
    espUI.colorSkeleton.set(colorIndex(ESP.colorSkeleton))
    espUI.colorTracer.set(colorIndex(ESP.colorTracer))
    espUI.alpha.set(table.find(ALPHAS, ESP.alpha) or 1)
    espUI.visibleCheck.set(ESP.visibleCheck)
    espUI.visibleOnly.set(ESP.visibleOnly)
    espUI.nearestFirst.set(ESP.nearestFirst)
    espUI.maxTargets.set(table.find(TARGET_LIMITS, ESP.maxTargets) or 3)
    espUI.refreshRate.set(table.find(REFRESH_RATES, ESP.refreshRate) or 1)
    espUI.thickness.set(table.find(THICKNESSES, ESP.thickness) or 1)
    espUI.maxDistance.set(table.find(DISTANCES, ESP.maxDistance) or 4)
end

local dismissSplash, setLanguage

local uiScale = new("UIScale", { Scale = 1 }, root)

-- interface section

groupTitle("Интерфейс")

local keyLine = line()
caption(keyLine, "Клавиша открытия")
local keyChip = chip(keyLine, keyCode.Name, 96)

local function commitKey(code)
    keyCode = code
    keyChip.Text = code.Name
    saveConfig()
end

keyChip.MouseButton1Click:Connect(function()
    listening = true
    keyChip.Text = "..."
end)

local scaleLine = line()
caption(scaleLine, "Масштаб интерфейса")
local scaleChip = chip(scaleLine, "100%", 96)
scaleChip.MouseButton1Click:Connect(function()
    scaleIndex = scaleIndex % #SCALES + 1
    uiScale.Scale = SCALES[scaleIndex]
    scaleChip.Text = tostring(math.floor(SCALES[scaleIndex] * 100 + 0.5)) .. "%"
    saveConfig()
end)

local centerLine = line()
caption(centerLine, "Положение окна")
local centerChip = chip(centerLine, "в центр", 96)
centerChip.MouseButton1Click:Connect(function()
    root.Position = UDim2.new(0.5, 0, 0.5, 0)
end)

local sizeLine = line()
caption(sizeLine, "Размер окна")
local sizeChip = chip(sizeLine, "сброс", 96)
sizeChip.MouseButton1Click:Connect(function()
    root.Size = UDim2.fromOffset(BASE_WIDTH, BASE_HEIGHT)
    saveConfig()
end)

do
    local langLine = line()
    caption(langLine, "Язык")
    local langChip = chip(langLine, "RU / EN", 96)
    langChip.MouseButton1Click:Connect(function()
        if setLanguage then
            setLanguage(LANG == "en" and "ru" or "en")
        end
    end)
end

-- theme section

groupTitle("Тема")

local presetRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 24),
    BackgroundTransparency = 1,
}, settingsPage)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
}, presetRow)

local function applyPreset(preset)
    applyTheme(preset.colors)
    for _, role in ipairs(ROLES) do
        if roleFields[role.key] then
            roleFields[role.key].swatch.BackgroundColor3 = COLORS[role.key]
        end
    end
    refreshPalette()
    saveConfig()
end

for index, preset in ipairs(PRESETS) do
    local button = new("TextButton", {
        AutoButtonColor = false,
        LayoutOrder = index,
        Size = UDim2.new((1 - 0.036) / 3, 0, 1, 0),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        Text = preset.name,
        TextSize = 11,
        TextColor3 = COLORS.text,
    }, presetRow)
    round(button, 4)
    outline(button, COLORS.stroke)
    button.MouseButton1Click:Connect(function()
        applyPreset(preset)
    end)
end

for index, role in ipairs(ROLES) do
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
    }, settingsPage)

    local swatch = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = COLORS[role.key],
        BorderSizePixel = 0,
    }, row)
    round(swatch, 3)

    new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 20, 0, 0),
        Size = UDim2.new(0, 84, 1, 0),
        Font = Enum.Font.Gotham,
        Text = role.name,
        TextSize = 12,
        TextColor3 = COLORS.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local entry = {
        swatch = swatch,
        hex = field(row, 108, 62, toHex(COLORS[role.key])),
        r = field(row, 176, 30, tostring(math.floor(COLORS[role.key].R * 255 + 0.5))),
        g = field(row, 210, 30, tostring(math.floor(COLORS[role.key].G * 255 + 0.5))),
        b = field(row, 244, 30, tostring(math.floor(COLORS[role.key].B * 255 + 0.5))),
    }
    roleFields[role.key] = entry

    entry.hex.FocusLost:Connect(function()
        local color = hexToColor3(entry.hex.Text)
        if color then
            local nextColors = {}
            for key, value in pairs(THEME) do
                nextColors[key] = value
            end
            nextColors[role.key] = color
            applyTheme(nextColors)
            refreshPalette()
            saveConfig()
        else
            refreshPalette()
        end
    end)

    for _, box in ipairs({ entry.r, entry.g, entry.b }) do
        box.FocusLost:Connect(function()
            local current = COLORS[role.key]
            local function channel(text, fallback)
                local value = tonumber(text)
                if not value then
                    return fallback
                end
                return math.clamp(math.floor(value + 0.5), 0, 255)
            end
            local nextColors = {}
            for key, value in pairs(THEME) do
                nextColors[key] = value
            end
            nextColors[role.key] = Color3.fromRGB(
                channel(entry.r.Text, math.floor(current.R * 255 + 0.5)),
                channel(entry.g.Text, math.floor(current.G * 255 + 0.5)),
                channel(entry.b.Text, math.floor(current.B * 255 + 0.5)))
            applyTheme(nextColors)
            refreshPalette()
            saveConfig()
        end)
    end
end

refreshPalette = function()
    for key, entry in pairs(roleFields) do
        local color = COLORS[key]
        local r = math.floor(color.R * 255 + 0.5)
        local g = math.floor(color.G * 255 + 0.5)
        local b = math.floor(color.B * 255 + 0.5)
        if not entry.hex:IsFocused() then
            entry.hex.Text = toHex(color)
        end
        if not entry.r:IsFocused() then
            entry.r.Text = tostring(r)
        end
        if not entry.g:IsFocused() then
            entry.g.Text = tostring(g)
        end
        if not entry.b:IsFocused() then
            entry.b.Text = tostring(b)
        end
        entry.swatch.BackgroundColor3 = color
    end
end

-- system section

groupTitle("Система")

local resetLine = line()
caption(resetLine, "Сбросить настройки")
local resetChip = chip(resetLine, "сброс", 96)
resetChip.MouseButton1Click:Connect(function()
    local defaults = PRESETS[1].colors
    applyTheme(defaults)
    commitKey(Enum.KeyCode.X)
    scaleIndex = 2
    uiScale.Scale = SCALES[scaleIndex]
    scaleChip.Text = "100%"
    root.Size = UDim2.fromOffset(BASE_WIDTH, BASE_HEIGHT)
    resetWorld()
    worldUI.bright.set(WORLD.bright)
    worldUI.clearFog.set(WORLD.clearFog)
    worldUI.radar.set(WORLD.radar)
    applyWorld()
    refreshPalette()
    saveConfig()
end)

local espResetLine = line()
caption(espResetLine, "Сбросить настройки ESP")
local espResetChip = chip(espResetLine, "сброс", 96)
espResetChip.MouseButton1Click:Connect(function()
    resetESP()
    syncESPUI()
    saveConfig()
end)

local aboutLine = line()
caption(aboutLine, "Конфиг хранится в " .. CONFIG_FILE)

local function loadConfig()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return
    end
    local ok, data = pcall(function()
        if not isfile(CONFIG_FILE) then
            return nil
        end
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if not ok or type(data) ~= "table" then
        return
    end

    local key = type(data.key) == "string" and Enum.KeyCode[data.key] or nil
    if key and key ~= Enum.KeyCode.Unknown then
        keyCode = key
        keyChip.Text = keyCode.Name
    end

    if data.lang == "en" or data.lang == "ru" then
        LANG = data.lang
    end

    if type(data.scale) == "number" then
        for index, value in ipairs(SCALES) do
            if math.abs(value - data.scale) < 0.001 then
                scaleIndex = index
            end
        end
        uiScale.Scale = SCALES[scaleIndex]
        scaleChip.Text = tostring(math.floor(SCALES[scaleIndex] * 100 + 0.5)) .. "%"
    end

    if type(data.theme) == "table" then
        local nextColors = {}
        for key, value in pairs(THEME) do
            nextColors[key] = value
        end
        local any = false
        for _, role in ipairs(ROLES) do
            local color = type(data.theme[role.key]) == "string" and hexToColor3(data.theme[role.key]) or nil
            if color then
                nextColors[role.key] = color
                any = true
            end
        end
        if any then
            applyTheme(nextColors)
        end
    end
    if type(data.esp) == "table" then
        local source = data.esp
        for key, fallback in pairs(ESP_DEFAULTS) do
            local value = source[key]
            if value ~= nil then
                local allowed = ESP_VALUES[key]
                if allowed then
                    if table.find(allowed, value) then
                        ESP[key] = value
                    end
                elseif type(value) == type(fallback) then
                    ESP[key] = value
                end
            end
        end
    end

    if type(data.size) == "table" then
        local width = tonumber(data.size.w)
        local height = tonumber(data.size.h)
        if width and height then
            root.Size = UDim2.fromOffset(
                math.clamp(math.floor(width + 0.5), MIN_WIDTH, MAX_WIDTH),
                math.clamp(math.floor(height + 0.5), MIN_HEIGHT, MAX_HEIGHT))
        end
    end

    if type(data.world) == "table" then
        for key, fallback in pairs(WORLD_DEFAULTS) do
            if type(data.world[key]) == type(fallback) then
                WORLD[key] = data.world[key]
            end
        end
    end

    refreshPalette()
    syncESPUI()
    worldUI.bright.set(WORLD.bright)
    worldUI.clearFog.set(WORLD.clearFog)
    worldUI.radar.set(WORLD.radar)
    applyWorld()
end

loadConfig()

selectTab(TABS[1], true)

-- localization: ru by default, en picked on the splash screen

do
local STRINGS = {
    ["Визуал"] = "Visuals",
    ["Настройки"] = "Settings",
    ["Язык"] = "Language",
    ["Версия 0.4"] = "Version 0.4",
    ["МИР"] = "WORLD",
    ["ТЕМА"] = "THEME",
    ["СИСТЕМА"] = "SYSTEM",
    ["ИНТЕРФЕЙС"] = "INTERFACE",
    ["Мир"] = "WORLD",
    ["Тема"] = "THEME",
    ["Система"] = "SYSTEM",
    ["Интерфейс"] = "INTERFACE",
    ["Боксы"] = "Boxes",
    ["Скелетон"] = "Skeleton",
    ["Скелетон до"] = "Skeleton range",
    ["Точка на голове"] = "Head dot",
    ["Точка заливкой"] = "Filled dot",
    ["Размер точки"] = "Dot size",
    ["Трейсер"] = "Tracer",
    ["Трейсер от"] = "Tracer from",
    ["Толщина трейсера"] = "Tracer thickness",
    ["Имя игрока"] = "Player name",
    ["Формат имени"] = "Name format",
    ["Подписи"] = "Labels",
    ["Обводка текста"] = "Text outline",
    ["Размер текста"] = "Text size",
    ["Дистанция"] = "Distance",
    ["Единицы"] = "Units",
    ["Здоровье"] = "Health",
    ["Цвет полосы"] = "Bar color",
    ["Цифры здоровья"] = "Health numbers",
    ["Формат здоровья"] = "Health format",
    ["Цвета"] = "Colors",
    ["В поле зрения"] = "In view",
    ["За укрытием"] = "Behind cover",
    ["Прозрачность, %"] = "Opacity, %",
    ["Поведение"] = "Behavior",
    ["Проверка видимости"] = "Visibility check",
    ["Только в прямой видимости"] = "Line of sight only",
    ["Ближние первыми"] = "Nearest first",
    ["Максимум целей"] = "Max targets",
    ["Обновление, Гц"] = "Refresh rate",
    ["Толщина линий"] = "Line thickness",
    ["Максимальная дистанция"] = "Max distance",
    ["Включить ESP"] = "Enable ESP",
    ["Стиль бокса"] = "Box style",
    ["Отступ бокса"] = "Box padding",
    ["Тёмная обводка"] = "Dark outline",
    ["Полная яркость"] = "Full brightness",
    ["Убрать туман"] = "Clear fog",
    ["Радар игроков"] = "Player radar",
    ["Клавиша открытия"] = "Open key",
    ["Масштаб интерфейса"] = "UI scale",
    ["Положение окна"] = "Window position",
    ["в центр"] = "center",
    ["Размер окна"] = "Window size",
    ["сброс"] = "reset",
    ["Сбросить настройки"] = "Reset settings",
    ["Сбросить настройки ESP"] = "Reset ESP settings",
    ["Фон"] = "Background",
    ["Панель"] = "Panel",
    ["Обводка"] = "Border",
    ["Текст"] = "Text",
    ["Вторичный"] = "Secondary",
    ["Акцент 1"] = "Accent 1",
    ["Акцент 2"] = "Accent 2",
    ["тема"] = "theme",
    ["розовый"] = "pink",
    ["красный"] = "red",
    ["оранжевый"] = "orange",
    ["жёлтый"] = "yellow",
    ["зелёный"] = "green",
    ["голубой"] = "cyan",
    ["синий"] = "blue",
    ["белый"] = "white",
    ["серый"] = "grey",
    ["углы"] = "corners",
    ["сверху"] = "top",
    ["центра"] = "center",
    ["снизу"] = "bottom",
    ["студы"] = "studs",
    ["метры"] = "meters",
    ["ник"] = "nickname",
    ["градиент"] = "gradient",
    ["акцент"] = "accent",
    ["число"] = "value",
    ["вкл"] = "on",
    ["выкл"] = "off",
}

local BACK = {}
for ru, en in pairs(STRINGS) do
    if BACK[en] == nil then
        BACK[en] = ru
    end
end

local translating = false
local splash
local refreshLanguage

local CONFIG_PREFIX_RU = "Конфиг хранится в "
local CONFIG_PREFIX_EN = "Config stored in "

local function translateValue(text)
    if LANG == "en" then
        local mapped = STRINGS[text]
        if mapped then
            return mapped
        end
        if text:sub(1, #CONFIG_PREFIX_RU) == CONFIG_PREFIX_RU then
            return CONFIG_PREFIX_EN .. text:sub(#CONFIG_PREFIX_RU + 1)
        end
        return text
    end
    local mapped = BACK[text]
    if mapped then
        return mapped
    end
    if text:sub(1, #CONFIG_PREFIX_EN) == CONFIG_PREFIX_EN then
        return CONFIG_PREFIX_RU .. text:sub(#CONFIG_PREFIX_EN + 1)
    end
    return text
end

local function applyLanguage()
    translating = true
    for _, object in ipairs(gui:GetDescendants()) do
        local isText = object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")
        if isText and not (splash and object:IsDescendantOf(splash)) then
            local source = object:GetAttribute("ru_text") or object.Text
            local target = translateValue(source)
            object:SetAttribute("ru_text", source)
            if object.Text ~= target then
                object.Text = target
            end
        end
    end
    translating = false
    if refreshLanguage then
        refreshLanguage()
    end
end

local function watchText(object)
    if not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
        return
    end
    if object:GetAttribute("ru_watch") then
        return
    end
    object:SetAttribute("ru_watch", true)
    if not object:GetAttribute("ru_text") then
        object:SetAttribute("ru_text", object.Text)
    end
    object:GetPropertyChangedSignal("Text"):Connect(function()
        if translating then
            return
        end
        if splash and object:IsDescendantOf(splash) then
            return
        end
        local source = object.Text
        local mapped = translateValue(source)
        if mapped ~= source then
            object:SetAttribute("ru_text", source)
            translating = true
            object.Text = mapped
            translating = false
        elseif object:GetAttribute("ru_text") ~= source then
            object:SetAttribute("ru_text", source)
        end
    end)
end

setLanguage = function(value)
    LANG = value == "en" and "en" or "ru"
    saveConfig()
    applyLanguage()
end

-- splash: shown on every launch inside the menu window, dismissed by Get Started

local splashShown = true

splash = new("CanvasGroup", {
    Position = UDim2.new(0, 0, 0, 0),
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
    GroupTransparency = 0,
    ZIndex = 10,
}, root)

local blocker = new("TextButton", {
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Text = "",
}, splash)
blocker.Active = true

new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = COLORS.stroke,
    BorderSizePixel = 0,
}, splash)

local welcomeLabel = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, -44),
    Size = UDim2.new(1, -40, 0, 20),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "Welcome to",
    TextSize = 13,
    TextColor3 = COLORS.muted,
}, splash)

new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 2),
    Size = UDim2.new(1, -40, 0, 56),
    BackgroundTransparency = 1,
    FontFace = Font.new("rbxasset://fonts/families/Garamond.json", Enum.FontWeight.Medium, Enum.FontStyle.Italic),
    Text = "Meridian",
    TextSize = 44,
    TextColor3 = COLORS.text,
}, splash)

local welcomeRule = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 38),
    Size = UDim2.fromOffset(56, 1),
    BackgroundColor3 = COLORS.pink,
    BorderSizePixel = 0,
}, splash)
gradient(welcomeRule, COLORS.pink, COLORS.orange, 0)

local languageRow = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -72),
    Size = UDim2.fromOffset(190, 24),
    BackgroundTransparency = 1,
}, splash)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, languageRow)

local languageButtons = {}
local languageNames = { ru = "Русский", en = "English" }

for order, code in ipairs({ "ru", "en" }) do
    local button = new("TextButton", {
        AutoButtonColor = false,
        LayoutOrder = order,
        Size = UDim2.fromOffset(84, 24),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        Text = languageNames[code],
        TextSize = 11,
        TextColor3 = COLORS.muted,
    }, languageRow)
    round(button, 4)
    outline(button, COLORS.stroke)
    button.MouseButton1Click:Connect(function()
        setLanguage(code)
    end)
    languageButtons[code] = button
end

local startButton = new("TextButton", {
    AutoButtonColor = false,
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -26),
    Size = UDim2.fromOffset(170, 34),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    Text = "Get Started",
    TextSize = 12,
    TextColor3 = COLORS.pink,
}, splash)
round(startButton, 4)
outline(startButton, COLORS.pink, 1)

startButton.MouseEnter:Connect(function()
    startButton.BackgroundTransparency = 0.25
    startButton.TextColor3 = COLORS.orange
end)
startButton.MouseLeave:Connect(function()
    startButton.BackgroundTransparency = 0
    startButton.TextColor3 = COLORS.pink
end)

refreshLanguage = function()
    for code, button in pairs(languageButtons) do
        local active = LANG == code
        button.TextColor3 = active and COLORS.pink or COLORS.muted
        button.BackgroundTransparency = active and 0 or 0.5
    end
    welcomeLabel.Text = LANG == "en" and "Welcome to" or "Добро пожаловать в"
    startButton.Text = LANG == "en" and "Get Started" or "Начать"
end

for _, object in ipairs(gui:GetDescendants()) do
    watchText(object)
end
applyLanguage()

-- keep labels in the selected language even if something rewrites them later
task.spawn(function()
    while gui.Parent do
        task.wait(0.4)
        if root.Visible then
            applyLanguage()
        end
    end
end)

dismissSplash = function()
    if not splashShown then
        return
    end
    splashShown = false
    for _, object in ipairs(splash:GetDescendants()) do
        if object:IsA("UIStroke") then
            object.Transparency = 1
        end
    end
    TweenService:Create(splash, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        GroupTransparency = 1,
    }):Play()
    task.delay(0.2, function()
        if splash.Parent then
            splash:Destroy()
        end
    end)
end

startButton.MouseButton1Click:Connect(dismissSplash)
end

local function setRail(value)
    railOpen = value
    local width = value and RAIL or 0
    local info = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    TweenService:Create(rail, info, { Size = UDim2.new(0, width, 1, 0) }):Play()
    TweenService:Create(content, info, {
        Position = UDim2.new(0, width, 0, 0),
        Size = UDim2.new(1, -width, 1, 0),
    }):Play()
    TweenService:Create(settingsPage, info, {
        Position = UDim2.new(0, width, 0, 0),
        Size = UDim2.new(1, -width, 1, 0),
    }):Play()
    TweenService:Create(railLine, TweenInfo.new(0.12), {
        BackgroundTransparency = value and 0 or 1,
    }):Play()
end

burger.MouseButton1Click:Connect(function()
    setRail(not railOpen)
end)

burger.MouseEnter:Connect(function()
    for _, bar in ipairs(bars) do
        TweenService:Create(bar, TweenInfo.new(0.12), { Size = UDim2.fromOffset(22, 2) }):Play()
    end
end)
burger.MouseLeave:Connect(function()
    for _, bar in ipairs(bars) do
        TweenService:Create(bar, TweenInfo.new(0.12), { Size = UDim2.fromOffset(18, 2) }):Play()
    end
end)

dragArea.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart = input.Position
        dragFrom = root.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    if dragStart then
        local delta = input.Position - dragStart
        root.Position = UDim2.new(dragFrom.X.Scale, dragFrom.X.Offset + delta.X, dragFrom.Y.Scale, dragFrom.Y.Offset + delta.Y)
    end
    if resizeStart then
        local delta = input.Position - resizeStart
        local scale = math.max(uiScale.Scale, 0.1)
        local width = math.clamp(resizeFrom.X + delta.X / scale, MIN_WIDTH, MAX_WIDTH)
        local height = math.clamp(resizeFrom.Y + delta.Y / scale, MIN_HEIGHT, MAX_HEIGHT)
        local growX = (width - resizeFrom.X) * scale * 0.5
        local growY = (height - resizeFrom.Y) * scale * 0.5
        root.Size = UDim2.fromOffset(math.floor(width + 0.5), math.floor(height + 0.5))
        root.Position = UDim2.new(
            resizePos.X.Scale, math.floor(resizePos.X.Offset + growX),
            resizePos.Y.Scale, math.floor(resizePos.Y.Offset + growY))
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart = nil
        if resizeStart then
            resizeStart = nil
            saveConfig()
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if listening then
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            listening = false
            commitKey(input.KeyCode)
        end
        return
    end
    if input.KeyCode == keyCode and not processed and not UserInputService:GetFocusedTextBox() then
        setShown(not shown)
    end
end)

setShown(true)

-- esp overlay: drawing api only, read-only projections
-- (recon 2026-12-12: Drawing overlay is not detected, Highlight is checked every 2s)

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

-- world features: lighting is client-side only, the server never sees it

local worldSaved = nil
local fogSaved = nil

applyWorld = function()
    if WORLD.bright then
        if not worldSaved then
            worldSaved = {
                Brightness = Lighting.Brightness,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                GlobalShadows = Lighting.GlobalShadows,
            }
        end
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(170, 170, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 186)
    elseif worldSaved then
        Lighting.Brightness = worldSaved.Brightness
        Lighting.Ambient = worldSaved.Ambient
        Lighting.OutdoorAmbient = worldSaved.OutdoorAmbient
        Lighting.GlobalShadows = worldSaved.GlobalShadows
        worldSaved = nil
    end

    if WORLD.clearFog then
        if not fogSaved then
            fogSaved = { Start = Lighting.FogStart, End = Lighting.FogEnd }
            for _, item in ipairs(Lighting:GetChildren()) do
                if item:IsA("Atmosphere") then
                    fogSaved[item] = item.Density
                end
            end
        end
        Lighting.FogEnd = 20000
        for _, item in ipairs(Lighting:GetChildren()) do
            if item:IsA("Atmosphere") then
                item.Density = 0
            end
        end
    elseif fogSaved then
        Lighting.FogStart = fogSaved.Start
        Lighting.FogEnd = fogSaved.End
        for item, density in pairs(fogSaved) do
            if typeof(item) == "Instance" and item.Parent then
                item.Density = density
            end
        end
        fogSaved = nil
    end
end

local BOUND_REFRESH = 0.4
local VISIBLE_REFRESH = 0.25
local Z_BOX, Z_BONE, Z_TEXT, Z_DOT = 1, 2, 3, 4

local EDGES = {
    { 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 },
    { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 },
    { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}

local HEALTH_LOW = Color3.fromRGB(255, 84, 84)
local HEALTH_MID = Color3.fromRGB(255, 206, 72)
local HEALTH_HIGH = Color3.fromRGB(92, 230, 120)

local rigs = {}
local targets = {}
local radarTexts = {}
local espConnection = nil
local removingConnection = nil
local espError = nil

local rayParams = RaycastParams.new()
local okExclude, excludeType = pcall(function()
    return Enum.RaycastFilterType.Exclude
end)
rayParams.FilterType = (okExclude and excludeType) or Enum.RaycastFilterType.Blacklist

local function blend(from, to, alpha)
    return Color3.new(
        from.R + (to.R - from.R) * alpha,
        from.G + (to.G - from.G) * alpha,
        from.B + (to.B - from.B) * alpha)
end

local function healthColor(fraction)
    if fraction < 0.5 then
        return blend(HEALTH_LOW, HEALTH_MID, fraction / 0.5)
    end
    return blend(HEALTH_MID, HEALTH_HIGH, (fraction - 0.5) / 0.5)
end

local function buildRig(model)
    local parts = {}
    for _, item in ipairs(model:GetDescendants()) do
        if item:IsA("BasePart") and item.Parent == model then
            parts[#parts + 1] = item
        end
    end
    if #parts == 0 then
        return nil
    end

    local root = model:FindFirstChild("HumanoidRootPart")
    if not (root and root:IsA("BasePart")) then
        root = model.PrimaryPart or parts[1]
    end

    local motors = {}
    for _, item in ipairs(model:GetDescendants()) do
        if item:IsA("Motor6D") and item.Part0 and item.Part1 then
            motors[#motors + 1] = item
        end
    end

    local children = {}
    for _, motor in ipairs(motors) do
        local list = children[motor.Part0]
        if not list then
            list = {}
            children[motor.Part0] = list
        end
        list[#list + 1] = motor
    end

    -- every motor becomes one edge: joint to the child joint, leaves end at the part center
    local bones = {}
    for _, motor in ipairs(motors) do
        local list = children[motor.Part1]
        if list then
            for _, child in ipairs(list) do
                bones[#bones + 1] = { motor.Part0, motor.C0, child.Part0, child.C0 }
            end
        else
            bones[#bones + 1] = { motor.Part0, motor.C0, motor.Part1, nil }
        end
    end

    return {
        model = model,
        root = root,
        parts = parts,
        bones = bones,
        at = 0,
        low = nil,
        high = nil,
        radius = 0,
    }
end

local function refreshBounds(rig)
    local root = rig.root
    if not root or not root.Parent then
        return
    end

    local inverse = root.CFrame:Inverse()
    local low, high
    for _, part in ipairs(rig.parts) do
        if part.Parent == rig.model then
            local relative = inverse * part.CFrame
            local half = part.Size * 0.5
            local axisX = relative.XVector * half.X
            local axisY = relative.YVector * half.Y
            local axisZ = relative.ZVector * half.Z
            local dx = math.abs(axisX.X) + math.abs(axisY.X) + math.abs(axisZ.X)
            local dy = math.abs(axisX.Y) + math.abs(axisY.Y) + math.abs(axisZ.Y)
            local dz = math.abs(axisX.Z) + math.abs(axisY.Z) + math.abs(axisZ.Z)
            local center = relative.Position
            local partLow = Vector3.new(center.X - dx, center.Y - dy, center.Z - dz)
            local partHigh = Vector3.new(center.X + dx, center.Y + dy, center.Z + dz)
            if low then
                low = Vector3.new(math.min(low.X, partLow.X), math.min(low.Y, partLow.Y), math.min(low.Z, partLow.Z))
                high = Vector3.new(math.max(high.X, partHigh.X), math.max(high.Y, partHigh.Y), math.max(high.Z, partHigh.Z))
            else
                low, high = partLow, partHigh
            end
        end
    end

    if low then
        rig.low, rig.high = low, high
        rig.radius = math.max(low.Magnitude, high.Magnitude)
    end
    rig.at = os.clock()
end

local function rigFor(model, now)
    local rig = rigs[model]
    if not rig then
        rig = buildRig(model)
        if not rig then
            return nil
        end
        rigs[model] = rig
    end
    if now - rig.at > BOUND_REFRESH then
        refreshBounds(rig)
    end
    if not rig.low then
        return nil
    end
    return rig
end

local function objectAt(entry, class, key, index)
    local list = entry[key]
    local item = list[index]
    if not item then
        item = Drawing.new(class)
        list[index] = item
    end
    return item
end

local function drawLine(entry, x1, y1, x2, y2, color, alpha, z, thickness, shadow)
    if shadow then
        entry.lineCount += 1
        local back = objectAt(entry, "Line", "lines", entry.lineCount)
        back.From = Vector2.new(x1, y1)
        back.To = Vector2.new(x2, y2)
        back.Color = COLORS.bg
        back.Transparency = math.min(alpha, 0.6)
        back.Thickness = thickness + 2
        back.ZIndex = z - 0.5
        back.Visible = true
    end
    entry.lineCount += 1
    local item = objectAt(entry, "Line", "lines", entry.lineCount)
    item.From = Vector2.new(x1, y1)
    item.To = Vector2.new(x2, y2)
    item.Color = color
    item.Transparency = alpha
    item.Thickness = thickness
    item.ZIndex = z
    item.Visible = true
end

local function drawText(entry, x, y, text, color, size, z, outline)
    entry.textCount += 1
    local item = objectAt(entry, "Text", "texts", entry.textCount)
    item.Text = text
    item.Position = Vector2.new(x, y)
    item.Color = color
    item.Size = size
    item.Center = true
    item.Outline = outline ~= false
    item.OutlineColor = COLORS.bg
    item.ZIndex = z
    item.Visible = true
end

local function drawSquare(entry, x, y, width, height, color, alpha, z)
    entry.squareCount += 1
    local item = objectAt(entry, "Square", "squares", entry.squareCount)
    item.Position = Vector2.new(x, y)
    item.Size = Vector2.new(width, height)
    item.Color = color
    item.Transparency = alpha
    item.Filled = true
    item.ZIndex = z
    item.Visible = true
end

local function drawCircle(entry, x, y, radius, color, z, filled)
    entry.circleCount += 1
    local item = objectAt(entry, "Circle", "circles", entry.circleCount)
    item.Position = Vector2.new(x, y)
    item.Radius = radius
    item.Color = color
    item.Thickness = 1
    item.Filled = filled == true
    item.ZIndex = z
    item.Visible = true
end

local function resetEntry(entry)
    entry.lineCount, entry.textCount, entry.squareCount, entry.circleCount = 0, 0, 0, 0
end

local function hideExtras(entry)
    for index = entry.lineCount + 1, #entry.lines do
        entry.lines[index].Visible = false
    end
    for index = entry.textCount + 1, #entry.texts do
        entry.texts[index].Visible = false
    end
    for index = entry.squareCount + 1, #entry.squares do
        entry.squares[index].Visible = false
    end
    for index = entry.circleCount + 1, #entry.circles do
        entry.circles[index].Visible = false
    end
end

local function destroyEntry(entry)
    for _, list in ipairs({ entry.lines, entry.texts, entry.squares, entry.circles }) do
        for _, item in ipairs(list) do
            pcall(function()
                item:Remove()
            end)
        end
    end
end

local function espCleanup()
    if espConnection then
        espConnection:Disconnect()
        espConnection = nil
    end
    if removingConnection then
        removingConnection:Disconnect()
        removingConnection = nil
    end
    for _, entry in pairs(targets) do
        destroyEntry(entry)
    end
    targets = {}
    rigs = {}
    for _, item in ipairs(radarTexts) do
        pcall(function()
            item:Remove()
        end)
    end
    radarTexts = {}
end

local nextClean = 0
local espStats = { targets = 0, lines = 0, texts = 0, at = 0 }

local function renderESP()
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end

    local now = os.clock()
    local interval = 1 / math.max(ESP.refreshRate, 1)
    if now - espStats.at < interval * 0.9 then
        return
    end
    if now > nextClean then
        nextClean = now + 5
        for model in pairs(rigs) do
            if not model.Parent then
                rigs[model] = nil
            end
        end
    end

    local viewport = camera.ViewportSize
    local inverse = camera.CFrame:Inverse()
    local eye = camera.CFrame.Position
    local centerX, centerY = viewport.X * 0.5, viewport.Y * 0.5
    local focal = centerY / math.tan(math.rad(camera.FieldOfView) * 0.5)
    local thickness = ESP.thickness
    local tracerThickness = ESP.tracerThickness
    local textSize = ESP.textSize + 2
    local alpha = ESP.alpha / 100
    local localCharacter = LocalPlayer.Character
    local colorVisible = COLOR_VALUES[ESP.colorVisible] or COLORS.pink
    local colorUnseen = COLOR_VALUES[ESP.colorUnseen] or COLORS.orange
    local colorSkeleton = COLOR_VALUES[ESP.colorSkeleton] or COLORS.text
    local colorTracer = COLOR_VALUES[ESP.colorTracer]
    local contrast = ESP.contrast
    local outlineText = ESP.textOutline
    local labelsBelow = ESP.labelSide == "bottom"
    local meters = ESP.distanceUnit == "meters"
    local displayNames = ESP.nameFormat == "display"
    local accentHealth = ESP.healthStyle == "accent"
    local percentHealth = ESP.healthFormat == "percent"
    local dotScale = ESP.headDotSize
    local dotFilled = ESP.headDotFilled
    local padding = ESP.boxPadding

    local function project(position)
        local relative = inverse * position
        local depth = -relative.Z
        if depth <= 0 then
            return nil, nil
        end
        local factor = focal / depth
        return centerX + relative.X * factor, centerY - relative.Y * factor
    end

    local pool = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if character and humanoid and humanoid.Health > 0 then
                local rootPart = character:FindFirstChild("HumanoidRootPart")
                local distance = rootPart and (rootPart.Position - eye).Magnitude or 0
                if distance <= ESP.maxDistance then
                    pool[#pool + 1] = { player = player, distance = distance }
                end
            end
        end
    end
    if ESP.nearestFirst then
        table.sort(pool, function(left, right)
            return left.distance < right.distance
        end)
    end

    local drawn = 0

    for index = 1, math.min(#pool, ESP.maxTargets) do
        local player = pool[index].player
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        local distance = pool[index].distance
        local entry = targets[player]

        if character and humanoid and humanoid.Health > 0 then
            drawn += 1
            if not entry then
                entry = {
                    lines = {}, texts = {}, squares = {}, circles = {},
                    lineCount = 0, textCount = 0, squareCount = 0, circleCount = 0,
                    cornerX = {}, cornerY = {},
                }
                targets[player] = entry
            end
            resetEntry(entry)

            entry.stamp = now

            if now - (entry.seenAt or 0) > VISIBLE_REFRESH then
                entry.seenAt = now
                if ESP.visibleCheck then
                    local head = character:FindFirstChild("Head")
                    local aim = head and head.Position or (rootPart and rootPart.Position)
                    if aim then
                        rayParams.FilterDescendantsInstances = { character, localCharacter }
                        local hit = Workspace:Raycast(eye, aim - eye, rayParams)
                        entry.visible = hit == nil
                    end
                else
                    entry.visible = true
                end
            end

            local visible = entry.visible ~= false
            if not ESP.visibleOnly or visible then
                local base = visible and colorVisible or colorUnseen
                local head = character:FindFirstChild("Head")
                local headX, headY
                if head then
                    headX, headY = project(head.Position)
                end

                local rig = rigFor(character, now)
                local boxed = false
                local minX, minY, maxX, maxY
                local cornerX, cornerY = entry.cornerX, entry.cornerY

                if ESP.box and rig then
                    local low, high = rig.low, rig.high
                    local cf = rig.root.CFrame
                    local front = true
                    local index = 0
                    for ix = 0, 1 do
                        local x = ix == 0 and low.X or high.X
                        for iy = 0, 1 do
                            local y = iy == 0 and low.Y or high.Y
                            for iz = 0, 1 do
                                local z = iz == 0 and low.Z or high.Z
                                index += 1
                                local sx, sy = project(cf * Vector3.new(x, y, z))
                                if sx then
                                    cornerX[index], cornerY[index] = sx, sy
                                else
                                    front = false
                                end
                            end
                        end
                    end
                    if front then
                        minX, minY, maxX, maxY = cornerX[1], cornerY[1], cornerX[1], cornerY[1]
                        for i = 2, 8 do
                            local x, y = cornerX[i], cornerY[i]
                            if x < minX then
                                minX = x
                            end
                            if x > maxX then
                                maxX = x
                            end
                            if y < minY then
                                minY = y
                            end
                            if y > maxY then
                                maxY = y
                            end
                        end
                        if padding > 0 then
                            minX, minY = minX - padding, minY - padding
                            maxX, maxY = maxX + padding, maxY + padding
                        end
                        boxed = true
                    end
                end

                local lineAlpha = alpha

                if boxed then
                    local width = maxX - minX
                    local height = maxY - minY
                    if ESP.boxStyle == "3d" then
                        for _, edge in ipairs(EDGES) do
                            drawLine(entry, cornerX[edge[1]], cornerY[edge[1]], cornerX[edge[2]], cornerY[edge[2]], base, lineAlpha, Z_BOX, thickness, contrast)
                        end
                    elseif ESP.boxStyle == "corner" then
                        local len = math.clamp(math.min(width, height) * 0.3, 5, 40)
                        drawLine(entry, minX, minY, minX + len, minY, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, minX, minY, minX, minY + len, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, maxX, minY, maxX - len, minY, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, maxX, minY, maxX, minY + len, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, minX, maxY, minX + len, maxY, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, minX, maxY, minX, maxY - len, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, maxX, maxY, maxX - len, maxY, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, maxX, maxY, maxX, maxY - len, base, lineAlpha, Z_BOX, thickness, contrast)
                    else
                        drawLine(entry, minX, minY, maxX, minY, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, maxX, minY, maxX, maxY, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, maxX, maxY, minX, maxY, base, lineAlpha, Z_BOX, thickness, contrast)
                        drawLine(entry, minX, maxY, minX, minY, base, lineAlpha, Z_BOX, thickness, contrast)
                    end
                end

                local fraction = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                local barColor = accentHealth and base or healthColor(fraction)

                if ESP.healthBar and boxed then
                    local barHeight = math.max((maxY - minY) * fraction, 1)
                    drawSquare(entry, minX - 7, minY, 4, maxY - minY, COLORS.bg, 0.4, Z_BOX)
                    drawSquare(entry, minX - 6, maxY - barHeight, 2, barHeight, barColor, lineAlpha, Z_BOX)
                end

                if ESP.skeleton and rig and distance < ESP.skeletonRange then
                    for bone = 1, #rig.bones do
                        local data = rig.bones[bone]
                        local fromPart, fromC0, toPart, toC0 = data[1], data[2], data[3], data[4]
                        if fromPart.Parent and toPart.Parent then
                            local from = (fromPart.CFrame * fromC0).Position
                            local to = toPart.Position
                            if toC0 then
                                to = (toPart.CFrame * toC0).Position
                            end
                            local ax, ay = project(from)
                            local bx, by = project(to)
                            if ax and bx and (to - from).Magnitude < 20 then
                                drawLine(entry, ax, ay, bx, by, colorSkeleton, lineAlpha * 0.45, Z_BONE, 1, contrast)
                            end
                        end
                    end
                end

                if ESP.tracer then
                    local anchor = viewport.Y
                    if ESP.tracerSide == "top" then
                        anchor = 0
                    elseif ESP.tracerSide == "center" then
                        anchor = centerY
                    end
                    local tx, ty
                    if boxed then
                        tx, ty = (minX + maxX) * 0.5, labelsBelow and minY or maxY
                    elseif headX then
                        tx, ty = headX, headY
                    end
                    if tx then
                        drawLine(entry, centerX, anchor, tx, ty, colorTracer or base, lineAlpha * 0.6, Z_BOX, tracerThickness, contrast)
                    end
                end

                if ESP.headDot and head and headX then
                    local topX, topY = project(head.Position + camera.CFrame.UpVector * (head.Size.Y * 0.5))
                    if topX then
                        local radius = math.abs(headY - topY) * dotScale
                        if radius >= 3 then
                            drawCircle(entry, headX, headY, radius, base, Z_DOT, dotFilled)
                        end
                    end
                end

                if boxed or headX then
                    local anchorX = boxed and (minX + maxX) * 0.5 or headX
                    local edgeY = boxed and (labelsBelow and maxY or minY) or headY
                    local step = labelsBelow and 1 or -1
                    local cursor = edgeY + step * 6

                    if ESP.name then
                        cursor += step * textSize
                        local nameText = displayNames and player.DisplayName or player.Name
                        drawText(entry, anchorX, cursor, nameText, COLORS.text, textSize, Z_TEXT, outlineText)
                    end
                    if ESP.distance then
                        cursor += step * textSize
                        local distanceText
                        if meters then
                            distanceText = tostring(math.floor(distance * 0.28 + 0.5)) .. (LANG == "en" and " m" or " м")
                        else
                            distanceText = tostring(math.floor(distance)) .. (LANG == "en" and " studs" or " ст.")
                        end
                        drawText(entry, anchorX, cursor, distanceText, COLORS.muted, math.max(textSize - 1, 8), Z_TEXT, outlineText)
                    end
                    if ESP.healthText then
                        cursor += step * textSize
                        local healthText
                        if percentHealth then
                            healthText = tostring(math.floor(fraction * 100 + 0.5)) .. "%"
                        else
                            healthText = tostring(math.ceil(humanoid.Health))
                        end
                        drawText(entry, anchorX, cursor, healthText, barColor, math.max(textSize - 1, 8), Z_TEXT, outlineText)
                    end
                end
            end

            hideExtras(entry)
        end
    end

    for _, entry in pairs(targets) do
        if entry.stamp ~= now then
            resetEntry(entry)
            hideExtras(entry)
        end
    end

    local lineTotal, textTotal = 0, 0
    for _, entry in pairs(targets) do
        lineTotal += entry.lineCount
        textTotal += entry.textCount
    end
    espStats.targets = drawn
    espStats.lines = lineTotal
    espStats.texts = textTotal
    espStats.at = now
end

local function stepESP()
    local menuVisible = root.Visible and root.GroupTransparency < 0.8
    if not ESP.enabled or menuVisible then
        for _, entry in pairs(targets) do
            resetEntry(entry)
            hideExtras(entry)
        end
        return
    end
    renderESP()
end

-- radar: read-only list of nearest players, drawn with Drawing.Text

local RADAR_LIMIT = 8
local radarErrors = 0

local function radarText(index)
    local item = radarTexts[index]
    if not item then
        item = Drawing.new("Text")
        item.Center = false
        item.Outline = true
        item.OutlineColor = COLORS.bg
        item.Size = 13
        item.ZIndex = 5
        radarTexts[index] = item
    end
    return item
end

local function renderRadar()
    local used = 0
    if WORLD.radar and not (root.Visible and root.GroupTransparency < 0.8) then
        local camera = Workspace.CurrentCamera
        local eye = camera and camera.CFrame.Position or Vector3.zero
        local list = {}
        for _, player in ipairs(Players:GetPlayers()) do
            local character = player.Character
            if player ~= LocalPlayer and character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local root = character:FindFirstChild("HumanoidRootPart")
                if humanoid and root and humanoid.Health > 0 then
                    list[#list + 1] = {
                        name = player.Name,
                        distance = (root.Position - eye).Magnitude,
                        health = math.ceil(humanoid.Health),
                    }
                end
            end
        end
        table.sort(list, function(left, right)
            return left.distance < right.distance
        end)

        local header = radarText(1)
        header.Text = (LANG == "en" and "RADAR  " or "РАДАР  ") .. tostring(#list)
        header.Position = Vector2.new(14, 64)
        header.Color = COLORS.pink
        header.Visible = true
        used = 1

        for index = 1, math.min(#list, RADAR_LIMIT) do
            local data = list[index]
            local row = radarText(index + 1)
            row.Text = tostring(index) .. "  " .. data.name .. "  " .. tostring(math.floor(data.distance)) .. "  " .. tostring(data.health)
            row.Position = Vector2.new(14, 64 + index * 16)
            row.Color = data.health < 35 and COLORS.orange or COLORS.text
            row.Visible = true
            used = index + 1
        end
    end
    for index = used + 1, #radarTexts do
        radarTexts[index].Visible = false
    end
end

local espErrors = 0
local lastWorldApply = 0

espConnection = RunService.RenderStepped:Connect(function()
    local ok, message = pcall(stepESP)
    if not ok then
        espError = message
        espErrors += 1
        if espErrors > 120 then
            espCleanup()
        end
    end

    local now = os.clock()
    if (WORLD.bright or WORLD.clearFog) and now - lastWorldApply > 0.5 then
        lastWorldApply = now
        pcall(applyWorld)
    end

    if WORLD.radar or #radarTexts > 0 then
        local radarOk = pcall(renderRadar)
        if not radarOk then
            radarErrors += 1
            if radarErrors > 120 then
                WORLD.radar = false
            end
        end
    end
end)

removingConnection = Players.PlayerRemoving:Connect(function(player)
    local entry = targets[player]
    if entry then
        destroyEntry(entry)
        targets[player] = nil
    end
end)

env.meridian = {
    setShown = setShown,
    setRail = setRail,
    selectTab = selectTab,
    setLang = setLanguage,
    dismissSplash = dismissSplash,
    theme = THEME,
    setTheme = applyTheme,
    setKey = commitKey,
    esp = ESP,
    world = WORLD,
    applyWorld = function()
        applyWorld()
    end,
    espError = function()
        return espError
    end,
    espVisible = function()
        local visible = 0
        for _, entry in pairs(targets) do
            for _, item in ipairs(entry.lines) do
                if item.Visible then
                    visible += 1
                end
            end
            for _, item in ipairs(entry.texts) do
                if item.Visible then
                    visible += 1
                end
            end
        end
        return visible
    end,
    espTextSize = function()
        for _, entry in pairs(targets) do
            for _, item in ipairs(entry.texts) do
                if item.Visible then
                    return item.Size
                end
            end
        end
        return 0
    end,
    espStats = function()
        return espStats
    end,
    cleanup = function()
        espCleanup()
        pcall(function()
            gui:Destroy()
        end)
    end,
}
