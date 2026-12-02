
-- HoangNamCuToHub v6.1
-- Delta Android GUI Fix
-- PS99 Edition

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove old GUI
local old = playerGui:FindFirstChild("HoangNamCuToHubV6")
if old then old:Destroy() end

local running = true
local connections = {}

local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections,c)
    return c
end

local function cleanup()
    if not running then return end
    running = false

    for _,c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end

    table.clear(connections)

    if GUI then
        GUI:Destroy()
    end
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "HoangNamCuToHubV6"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 999
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = playerGui

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,radius)
    c.Parent = obj
end

local purple = Color3.fromRGB(125,75,255)
local dark = Color3.fromRGB(22,17,45)
local panel = Color3.fromRGB(42,32,76)
local white = Color3.fromRGB(255,255,255)
local green = Color3.fromRGB(60,220,140)

-- MAIN
local main = create("Frame",{
    Name = "Main",
    Size = UDim2.fromOffset(350,460),
    Position = UDim2.new(.5,-175,.5,-230),
    BackgroundColor3 = dark,
    BorderSizePixel = 0,
    Active = true,
    Visible = true,
    ZIndex = 2
},GUI)
corner(main,16)

local stroke = Instance.new("UIStroke")
stroke.Color = purple
stroke.Thickness = 2
stroke.Parent = main

-- HEADER
local header = create("Frame",{
    Size = UDim2.new(1,0,0,62),
    BackgroundColor3 = Color3.fromRGB(60,40,115),
    BorderSizePixel = 0,
    ZIndex = 3
},main)
corner(header,16)

create("TextLabel",{
    Size = UDim2.new(1,-100,0,32),
    Position = UDim2.fromOffset(12,5),
    BackgroundTransparency = 1,
    Text = "HoangNamCuToHub",
    TextColor3 = white,
    Font = Enum.Font.GothamBlack,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4
},header)

create("TextLabel",{
    Size = UDim2.new(1,-100,0,18),
    Position = UDim2.fromOffset(12,36),
    BackgroundTransparency = 1,
    Text = "PS99 EDITION | V6.1",
    TextColor3 = Color3.fromRGB(205,185,255),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4
},header)

local close = create("TextButton",{
    Size = UDim2.fromOffset(34,34),
    Position = UDim2.new(1,-43,0,13),
    BackgroundColor3 = Color3.fromRGB(245,70,90),
    Text = "X",
    TextColor3 = white,
    Font = Enum.Font.GothamBlack,
    TextSize = 17,
    ZIndex = 5
},header)
corner(close,9)

-- MOBILE DRAG
do
    local dragging = false
    local dragStart, startPosition

    connect(header.InputBegan,function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPosition = main.Position
        end
    end)

    connect(UIS.InputChanged,function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local delta = input.Position-dragStart
            main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset+delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset+delta.Y
            )
        end
    end)

    connect(UIS.InputEnded,function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

-- FLOATING BUTTON
local floating = create("TextButton",{
    Size = UDim2.fromOffset(55,55),
    Position = UDim2.new(0,15,.5,0),
    BackgroundColor3 = purple,
    Text = "HN",
    TextColor3 = white,
    Font = Enum.Font.GothamBlack,
    TextSize = 20,
    Visible = false,
    ZIndex = 10
},GUI)
corner(floating,30)

connect(close.Activated,function()
    main.Visible = false
    floating.Visible = true
end)

connect(floating.Activated,function()
    main.Visible = true
    floating.Visible = false
end)

-- TABS
local tabbar = create("Frame",{
    Size = UDim2.new(1,-16,0,42),
    Position = UDim2.fromOffset(8,70),
    BackgroundTransparency = 1
},main)

local content = create("Frame",{
    Size = UDim2.new(1,-16,1,-125),
    Position = UDim2.fromOffset(8,120),
    BackgroundTransparency = 1,
    ClipsDescendants = true
},main)

local pages = {}

local function newPage(name)
    local p = create("ScrollingFrame",{
        Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = purple,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0,0,0,0),
        Visible = false
    },content)

    create("UIListLayout",{
        Padding = UDim.new(0,9),
        SortOrder = Enum.SortOrder.LayoutOrder
    },p)

    pages[name] = p
    return p
end

local function selectPage(name)
    for n,p in pairs(pages) do
        p.Visible = n == name
    end
end

local function tab(name,x)
    local b = create("TextButton",{
        Size = UDim2.fromOffset(78,36),
        Position = UDim2.fromOffset(x,2),
        BackgroundColor3 = panel,
        Text = name,
        TextColor3 = white,
        Font = Enum.Font.GothamBold,
        TextSize = 12
    },tabbar)
    corner(b,8)
    connect(b.Activated,function()
        selectPage(name)
    end)
end

tab("PET",0)
tab("TAP",85)
tab("AFK",170)
tab("INFO",255)

local pet = newPage("PET")
local tap = newPage("TAP")
local afk = newPage("AFK")
local info = newPage("INFO")

-- CARD
local function card(parent,title,description)
    local f = create("Frame",{
        Size = UDim2.new(1,-5,0,85),
        BackgroundColor3 = panel,
        BorderSizePixel = 0
    },parent)
    corner(f,10)

    create("TextLabel",{
        Size = UDim2.new(1,-15,0,28),
        Position = UDim2.fromOffset(10,8),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = white,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)

    create("TextLabel",{
        Size = UDim2.new(1,-15,0,20),
        Position = UDim2.fromOffset(10,39),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Color3.fromRGB(170,160,200),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)

    return f
end

-- PET SPEED CONFIGURATION
local speedCard = card(pet,"PET SPEED MONITOR","Local configuration only")
local speedBox = create("TextBox",{
    Size = UDim2.fromOffset(100,30),
    Position = UDim2.new(1,-112,0,43),
    BackgroundColor3 = dark,
    Text = "75",
    TextColor3 = green,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    ClearTextOnFocus = false
},speedCard)
corner(speedBox,7)

local speedStatus = create("TextLabel",{
    Size = UDim2.new(1,-15,0,20),
    Position = UDim2.fromOffset(10,61),
    BackgroundTransparency = 1,
    Text = "Configured: 75%",
    TextColor3 = green,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
},speedCard)

connect(speedBox.FocusLost,function()
    local value = tonumber(speedBox.Text)
    if value and value >= 1 and value <= 100000 then
        speedStatus.Text = "Configured: "..math.floor(value).."%"
    else
        speedBox.Text = "75"
        speedStatus.Text = "Invalid value"
    end
end)

-- MULTIPLE TAP
local tapCard = card(tap,"MULTIPLE TAP","Choose configuration")
local tapButton = create("TextButton",{
    Size = UDim2.fromOffset(110,34),
    Position = UDim2.new(1,-122,0,43),
    BackgroundColor3 = purple,
    Text = "1x",
    TextColor3 = white,
    Font = Enum.Font.GothamBold,
    TextSize = 14
},tapCard)
corner(tapButton,8)

local tapOptions = {1,2,5,10}
local tapIndex = 1

connect(tapButton.Activated,function()
    tapIndex = tapIndex % #tapOptions + 1
    tapButton.Text = tapOptions[tapIndex].."x"
end)

-- AFK WARNING
local afkCard = card(afk,"AFK MONITOR","Activity warning")
local afkStatus = create("TextLabel",{
    Size = UDim2.new(1,-15,0,22),
    Position = UDim2.fromOffset(10,58),
    BackgroundTransparency = 1,
    Text = "Status: ACTIVE",
    TextColor3 = green,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left
},afkCard)

local afkEnabled = false
local lastInput = os.clock()

local afkButton = create("TextButton",{
    Size = UDim2.fromOffset(110,30),
    Position = UDim2.new(1,-122,0,43),
    BackgroundColor3 = purple,
    Text = "OFF",
    TextColor3 = white,
    Font = Enum.Font.GothamBold,
    TextSize = 13
},afkCard)
corner(afkButton,8)

connect(afkButton.Activated,function()
    afkEnabled = not afkEnabled
    afkButton.Text = afkEnabled and "ON" or "OFF"
end)

connect(UIS.InputBegan,function()
    lastInput = os.clock()
end)

-- INFO
card(info,"PLAYER","@"..player.Name)
card(info,"GAME","Pet Simulator 99")
card(info,"VERSION","HoangNamCuToHub v6.1")

local stop = create("TextButton",{
    Size = UDim2.new(1,-5,0,44),
    BackgroundColor3 = Colors and Colors.Red or Color3.fromRGB(235,60,80),
    Text = "STOP SCRIPT",
    TextColor3 = white,
    Font = Enum.Font.GothamBlack,
    TextSize = 15
},info)
corner(stop,9)

connect(stop.Activated,cleanup)

-- LIVE UPDATE
connect(RunService.Heartbeat,function()
    if not running then return end

    if afkEnabled then
        local elapsed = math.floor(os.clock()-lastInput)
        if elapsed >= 60 then
            afkStatus.Text = "WARNING: INACTIVE "..elapsed.."s"
            afkStatus.TextColor3 = Color3.fromRGB(255,175,60)
        else
            afkStatus.Text = "Status: ACTIVE"
            afkStatus.TextColor3 = green
        end
    end
end)

selectPage("PET")

print("HoangNamCuToHub v6.1 loaded")
