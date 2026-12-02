
--[[
    HoangNamCuToHub v6 - PS99 Edition
    PC + Mobile
    Pet Speed Controller UI
    Multiple Tap Configuration
    AFK Warning
    Full Cleanup
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Cleanup previous version
local old = playerGui:FindFirstChild("HoangNamCuToHubV6")
if old then old:Destroy() end

local State = {
    Running = true,
    PetSpeed = 75,
    PetMonitor = false,
    MultipleTap = false,
    TapCount = 1,
    AFKWarning = false,
    LastInput = os.clock()
}

local Connections = {}

local function Connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(Connections, c)
    return c
end

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function Cleanup()
    if not State.Running then return end
    State.Running = false

    for _, c in ipairs(Connections) do
        pcall(function()
            c:Disconnect()
        end)
    end

    table.clear(Connections)

    local gui = playerGui:FindFirstChild("HoangNamCuToHubV6")
    if gui then gui:Destroy() end
end

local GUI = New("ScreenGui", {
    Name = "HoangNamCuToHubV6",
    ResetOnSpawn = false,
    DisplayOrder = 999,
}, playerGui)

local Colors = {
    Background = Color3.fromRGB(20,16,42),
    Panel = Color3.fromRGB(39,31,72),
    Purple = Color3.fromRGB(135,90,255),
    White = Color3.fromRGB(255,255,255),
    Green = Color3.fromRGB(65,220,145),
    Red = Color3.fromRGB(245,75,95),
    Gray = Color3.fromRGB(110,100,140)
}

-- MAIN WINDOW
local Main = New("Frame", {
    Size = UDim2.fromOffset(410,520),
    Position = UDim2.new(.5,-205,.5,-260),
    BackgroundColor3 = Colors.Background,
    BorderSizePixel = 0,
    Active = true,
}, GUI)

Round(Main,18)

local Border = New("UIStroke", {
    Color = Colors.Purple,
    Thickness = 2
},Main)

-- Responsive scale
local Scale = New("UIScale", {}, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local size = camera.ViewportSize
    Scale.Scale = math.min(1, size.X/440, size.Y/550)
end

UpdateScale()

if workspace.CurrentCamera then
    Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), UpdateScale)
end

-- HEADER
local Header = New("Frame", {
    Size = UDim2.new(1,0,0,68),
    BackgroundColor3 = Color3.fromRGB(57,39,110),
    BorderSizePixel = 0
},Main)

Round(Header,18)

New("TextLabel", {
    Size = UDim2.new(1,-100,0,35),
    Position = UDim2.fromOffset(15,5),
    BackgroundTransparency = 1,
    Text = "HoangNamCuToHub",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left
},Header)

New("TextLabel", {
    Size = UDim2.new(1,-100,0,20),
    Position = UDim2.fromOffset(15,40),
    BackgroundTransparency = 1,
    Text = "PET SIMULATOR 99 | V6",
    TextColor3 = Color3.fromRGB(200,180,255),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
},Header)

local Close = New("TextButton", {
    Size = UDim2.fromOffset(35,35),
    Position = UDim2.new(1,-45,0,15),
    BackgroundColor3 = Colors.Red,
    Text = "X",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 18
},Header)

Round(Close,10)

-- DRAG
do
    local dragging = false
    local startPos, origin

    Connect(Header.InputBegan,function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = input.Position
            origin = Main.Position
        end
    end)

    Connect(UIS.InputChanged,function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local d = input.Position-startPos
            Main.Position = UDim2.new(
                origin.X.Scale,origin.X.Offset+d.X,
                origin.Y.Scale,origin.Y.Offset+d.Y
            )
        end
    end)

    Connect(UIS.InputEnded,function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- HIDDEN BUTTON
local Float = New("TextButton", {
    Size = UDim2.fromOffset(58,58),
    Position = UDim2.new(0,15,.5,0),
    BackgroundColor3 = Colors.Purple,
    Text = "HN",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 22,
    Visible = false
},GUI)

Round(Float,30)

Connect(Close.Activated,function()
    Main.Visible = false
    Float.Visible = true
end)

Connect(Float.Activated,function()
    Main.Visible = true
    Float.Visible = false
end)

-- TAB BAR
local TabBar = New("Frame", {
    Size = UDim2.new(1,-20,0,45),
    Position = UDim2.fromOffset(10,78),
    BackgroundTransparency = 1
},Main)

local Content = New("Frame", {
    Size = UDim2.new(1,-20,1,-145),
    Position = UDim2.fromOffset(10,133),
    BackgroundTransparency = 1,
    ClipsDescendants = true
},Main)

local Pages = {}

local function CreatePage(name)
    local page = New("ScrollingFrame", {
        Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Colors.Purple,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0,0,0,0),
        Visible = false
    },Content)

    New("UIListLayout", {
        Padding = UDim.new(0,12),
        SortOrder = Enum.SortOrder.LayoutOrder
    },page)

    Pages[name] = page
    return page
end

local function SelectPage(name)
    for n,p in pairs(Pages) do
        p.Visible = n == name
    end
end

local function CreateTab(name,x)
    local b = New("TextButton", {
        Size = UDim2.fromOffset(90,38),
        Position = UDim2.fromOffset(x,3),
        BackgroundColor3 = Colors.Panel,
        Text = name,
        TextColor3 = Colors.White,
        Font = Enum.Font.GothamBold,
        TextSize = 13
    },TabBar)

    Round(b,9)

    Connect(b.Activated,function()
        SelectPage(name)
    end)
end

CreateTab("PET",0)
CreateTab("TAP",100)
CreateTab("AFK",200)
CreateTab("INFO",300)

local PetPage = CreatePage("PET")
local TapPage = CreatePage("TAP")
local AFKPage = CreatePage("AFK")
local InfoPage = CreatePage("INFO")

-- CARD
local function Card(parent,height)
    local f = New("Frame",{
        Size = UDim2.new(1,-5,0,height),
        BackgroundColor3 = Colors.Panel,
        BorderSizePixel = 0
    },parent)

    Round(f,12)
    return f
end

local function Label(parent,text,y,size,color)
    return New("TextLabel",{
        Size = UDim2.new(1,-25,0,26),
        Position = UDim2.fromOffset(12,y),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Colors.White,
        Font = Enum.Font.GothamBold,
        TextSize = size or 14,
        TextXAlignment = Enum.TextXAlignment.Left
    },parent)
end

-- PET SPEED
local SpeedCard = Card(PetPage,170)

Label(SpeedCard,"PET SPEED CONTROLLER",10,16)
Label(SpeedCard,"Display / Configuration",40,11,Colors.Gray)

local SpeedValue = Label(
    SpeedCard,
    "Speed: "..State.PetSpeed.."%",
    68,17,Colors.Green
)

local SpeedBox = New("TextBox",{
    Size = UDim2.fromOffset(100,35),
    Position = UDim2.fromOffset(12,108),
    BackgroundColor3 = Colors.Background,
    Text = tostring(State.PetSpeed),
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    ClearTextOnFocus = false
},SpeedCard)

Round(SpeedBox,8)

local ApplySpeed = New("TextButton",{
    Size = UDim2.fromOffset(105,35),
    Position = UDim2.fromOffset(125,108),
    BackgroundColor3 = Colors.Purple,
    Text = "APPLY",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBold,
    TextSize = 13
},SpeedCard)

Round(ApplySpeed,8)

Connect(ApplySpeed.Activated,function()
    local value = tonumber(SpeedBox.Text)

    if value and value >= 1 and value <= 100000 then
        State.PetSpeed = math.floor(value)
        SpeedValue.Text = "Speed: "..State.PetSpeed.."%"
    else
        SpeedValue.Text = "Invalid speed value"
    end
end)

-- MULTIPLE TAP
local TapCard = Card(TapPage,160)

Label(TapCard,"MULTIPLE TAP CONFIGURATION",10,15)
Label(TapCard,"Choose tap count",42,12,Colors.Gray)

local TapValue = Label(TapCard,"Current: 1x",75,17,Colors.Green)

local TapButton = New("TextButton",{
    Size = UDim2.fromOffset(130,40),
    Position = UDim2.fromOffset(12,105),
    BackgroundColor3 = Colors.Purple,
    Text = "CHANGE TAP",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBold,
    TextSize = 13
},TapCard)

Round(TapButton,9)

Connect(TapButton.Activated,function()
    local options = {1,2,5,10}
    local current = 1

    for i,v in ipairs(options) do
        if v == State.TapCount then
            current = i
        end
    end

    current = current % #options + 1
    State.TapCount = options[current]
    TapValue.Text = "Current: "..State.TapCount.."x"
end)

-- AFK MONITOR
local AFKCard = Card(AFKPage,145)

Label(AFKCard,"AFK ACTIVITY MONITOR",10,15)

local AFKStatus = Label(AFKCard,"Status: ACTIVE",48,16,Colors.Green)
local AFKTime = Label(AFKCard,"Inactive: 0 seconds",80,13,Colors.Gray)

local AFKButton = New("TextButton",{
    Size = UDim2.fromOffset(140,35),
    Position = UDim2.fromOffset(12,103),
    BackgroundColor3 = Colors.Purple,
    Text = "ENABLE WARNING",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBold,
    TextSize = 12
},AFKCard)

Round(AFKButton,8)

Connect(AFKButton.Activated,function()
    State.AFKWarning = not State.AFKWarning
    AFKButton.Text = State.AFKWarning and "WARNING ON" or "WARNING OFF"
end)

Connect(UIS.InputBegan,function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseMovement then
        State.LastInput = os.clock()
    end
end)

-- INFO
local InfoCard = Card(InfoPage,120)

Label(InfoCard,"SCRIPT INFORMATION",10,16)
Label(InfoCard,"Player: "..player.Name,43,12)
Label(InfoCard,"Game: Pet Simulator 99",70,12)
Label(InfoCard,"Version: v6",95,12,Colors.Green)

local StopButton = New("TextButton",{
    Size = UDim2.new(1,-5,0,48),
    BackgroundColor3 = Colors.Red,
    Text = "STOP SCRIPT",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 16
},InfoPage)

Round(StopButton,10)

Connect(StopButton.Activated,Cleanup)

-- LIVE STATUS
local Footer = New("TextLabel",{
    Size = UDim2.new(1,-20,0,25),
    Position = UDim2.new(0,10,1,-29),
    BackgroundTransparency = 1,
    Text = "HN HUB V6 | READY",
    TextColor3 = Colors.Green,
    Font = Enum.Font.GothamBold,
    TextSize = 11
},Main)

Connect(RunService.Heartbeat,function()
    if not State.Running then return end

    local inactive = math.floor(os.clock()-State.LastInput)

    if State.AFKWarning then
        AFKTime.Text = "Inactive: "..inactive.." seconds"

        if inactive >= 60 then
            AFKStatus.Text = "Status: INACTIVE"
            AFKStatus.TextColor3 = Color3.fromRGB(255,170,50)
        else
            AFKStatus.Text = "Status: ACTIVE"
            AFKStatus.TextColor3 = Colors.Green
        end
    end
end)

