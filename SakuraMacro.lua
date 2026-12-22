-- 🌸Macro🌸
-- Sakura Pink Edition | Mobile LocalScript
-- C1-C5 | Weapon Recording | FOV 45-120
-- Rainbow Color | Color Wheel | UI Customization
-- Visual settings do not change macro behavior

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local COMBOS = {{}, {}, {}, {}, {}}
local ComboButtons = {}
local ComboRows = {}

local RECORDING_SLOT = nil
local COMBO_RUNNING = false
local BUTTONS_LOCKED = false

local CURRENT_FOV = 70
local SWITCH_SPEED = 0.05
local BUTTON_SIZE = 135
local MENU_SCALE = 1

local SelectedTarget = "Menu"
local SelectedHue = 0.85
local SelectedShade = 0.75

local RainbowEnabled = {
    Menu = false,
    Macro = false,
    Gear = false,
    Decoration = false
}

local TargetColors = {
    Menu = Color3.fromRGB(35, 37, 43),
    Macro = Color3.fromRGB(25, 27, 31),
    Gear = Color3.fromRGB(25, 27, 31),
    Decoration = Color3.fromRGB(255, 190, 215)
}

local DecorationsEnabled = true

local old = PlayerGui:FindFirstChild("SakuraMacro")
if old then old:Destroy() end

local function Create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Round(obj, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, obj)
end

local function Outline(obj, color, thickness)
    return Create("UIStroke", {
        Color = color or Color3.fromRGB(80, 80, 90),
        Thickness = thickness or 1
    }, obj)
end

local function MakeDraggable(handle, target, canDrag)
    local dragging = false
    local moved = false
    local startPos
    local startInput
    local dragInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            startInput = input.Position
            startPos = target.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and canDrag() and
        (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - startInput
            if delta.Magnitude > 6 then
                moved = true
            end
            target.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    return function()
        return moved
    end
end

local function SetStatus(text)
    if Status then
        Status.Text = "สถานะ: " .. text
    end
end

local function FindTool(name)
    local character = Player.Character
    local backpack = Player:FindFirstChildOfClass("Backpack")

    if character then
        local tool = character:FindFirstChild(name)
        if tool and tool:IsA("Tool") then
            return tool
        end
    end

    if backpack then
        local tool = backpack:FindFirstChild(name)
        if tool and tool:IsA("Tool") then
            return tool
        end
    end

    return nil
end

local function EquipTool(tool)
    local character = Player.Character
    if not character then return false end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end

    pcall(function()
        humanoid:EquipTool(tool)
    end)

    local start = os.clock()
    while os.clock() - start < 3 do
        if tool.Parent == character then
            return true
        end
        task.wait(0.03)
    end

    return false
end

local function PlayCombo(slot)
    if COMBO_RUNNING then return end
    if not COMBOS[slot] or #COMBOS[slot] == 0 then
        SetStatus("Combo " .. slot .. " ยังไม่มีอาวุธ")
        return
    end

    COMBO_RUNNING = true

    task.spawn(function()
        for _, toolName in ipairs(COMBOS[slot]) do
            local tool = FindTool(toolName)

            if tool then
                EquipTool(tool)
                task.wait(0.03)

                pcall(function()
                    tool:Activate()
                end)

                task.wait(SWITCH_SPEED)
            end
        end

        COMBO_RUNNING = false
        SetStatus("พร้อมใช้งาน 🌸")
    end)
end

local ScreenGui = Create("ScreenGui", {
    Name = "SakuraMacro",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = Create("Frame", {
    Size = UDim2.fromOffset(560, 410),
    Position = UDim2.new(0.5, -280, 0.5, -205),
    BackgroundColor3 = TargetColors.Menu,
    BorderSizePixel = 0
}, ScreenGui)
Round(Main, 15)
local MainStroke = Outline(Main, Color3.fromRGB(100, 100, 110), 2)

local MainScale = Create("UIScale", {
    Scale = MENU_SCALE
}, Main)

local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(25, 27, 31),
    BorderSizePixel = 0
}, Main)
Round(Header, 15)

local Title = Create("TextLabel", {
    Size = UDim2.new(1, -120, 1, 0),
    Position = UDim2.fromOffset(15, 0),
    BackgroundTransparency = 1,
    Text = "🌸Macro🌸",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 21,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local HeaderDecoration = Create("TextLabel", {
    Size = UDim2.fromOffset(35, 35),
    Position = UDim2.new(1, -115, 0, 6),
    BackgroundTransparency = 1,
    Text = "✿",
    TextColor3 = TargetColors.Decoration,
    Font = Enum.Font.GothamBold,
    TextSize = 25
}, Header)

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(38, 36),
    Position = UDim2.new(1, -45, 0, 6),
    BackgroundColor3 = Color3.fromRGB(170, 65, 90),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 24
}, Header)
Round(Close, 9)

local Gear = Create("TextButton", {
    Size = UDim2.fromOffset(40, 40),
    Position = UDim2.new(1, -48, 0, 50),
    BackgroundColor3 = TargetColors.Gear,
    Text = "⚙",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 23
}, Main)
Round(Gear, 12)
local GearStroke = Outline(Gear)

local Status = Create("TextLabel", {
    Size = UDim2.new(1, -25, 0, 25),
    Position = UDim2.fromOffset(13, 52),
    BackgroundTransparency = 1,
    Text = "สถานะ: พร้อมใช้งาน 🌸",
    TextColor3 = Color3.fromRGB(220, 220, 225),
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left
}, Main)

local TabBar = Create("Frame", {
    Size = UDim2.new(1, -25, 0, 38),
    Position = UDim2.fromOffset(12, 85),
    BackgroundTransparency = 1
}, Main)

local WeaponTab = Create("TextButton", {
    Size = UDim2.new(0.5, -4, 1, 0),
    BackgroundColor3 = Color3.fromRGB(65, 67, 75),
    Text = "เลือกอาวุธ",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14
}, TabBar)
Round(WeaponTab, 8)

local FunctionTab = Create("TextButton", {
    Size = UDim2.new(0.5, -4, 1, 0),
    Position = UDim2.new(0.5, 4, 0, 0),
    BackgroundColor3 = Color3.fromRGB(40, 42, 48),
    Text = "ปรับฟังก์ชัน",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14
}, TabBar)
Round(FunctionTab, 8)

local WeaponPage = Create("Frame", {
    Size = UDim2.new(1, -24, 1, -140),
    Position = UDim2.fromOffset(12, 128),
    BackgroundTransparency = 1
}, Main)

local FunctionPage = Create("Frame", {
    Size = WeaponPage.Size,
    Position = WeaponPage.Position,
    BackgroundTransparency = 1,
    Visible = false
}, Main)

local SettingsPage = Create("Frame", {
    Size = WeaponPage.Size,
    Position = WeaponPage.Position,
    BackgroundColor3 = Color3.fromRGB(29, 31, 36),
    Visible = false
}, Main)
Round(SettingsPage, 10)

local function SwitchPage(page)
    WeaponPage.Visible = page == "weapon"
    FunctionPage.Visible = page == "function"
    SettingsPage.Visible = page == "settings"

    WeaponTab.BackgroundColor3 = page == "weapon"
        and Color3.fromRGB(65, 67, 75)
        or Color3.fromRGB(40, 42, 48)

    FunctionTab.BackgroundColor3 = page == "function"
        and Color3.fromRGB(65, 67, 75)
        or Color3.fromRGB(40, 42, 48)
end

WeaponTab.Activated:Connect(function()
    SwitchPage("weapon")
end)

FunctionTab.Activated:Connect(function()
    SwitchPage("function")
end)

local WeaponTitle = Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundTransparency = 1,
    Text = "บันทึกอาวุธลงช่อง Combo",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 15
}, WeaponPage)

local WeaponScroll = Create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -35),
    Position = UDim2.fromOffset(0, 34),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.fromOffset(0, 0)
}, WeaponPage)

local WeaponLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, WeaponScroll)

WeaponLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    WeaponScroll.CanvasSize = UDim2.fromOffset(
        0,
        WeaponLayout.AbsoluteContentSize.Y + 10
    )
end)

local function UpdateComboButton(slot)
    local button = ComboButtons[slot]

    if not button then
        button = Create("TextButton", {
            Name = "Combo" .. slot,
            Size = UDim2.fromOffset(BUTTON_SIZE, 46),
            Position = UDim2.new(1, -BUTTON_SIZE - 15, 0.2, (slot - 1) * 54),
            BackgroundColor3 = TargetColors.Macro,
            Text = "C" .. slot,
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 16,
            BorderSizePixel = 0
        }, ScreenGui)

        Round(button, 14)
        Outline(button, Color3.fromRGB(130, 130, 140), 1)

        local dragged = MakeDraggable(button, button, function()
            return not BUTTONS_LOCKED
        end)

        button.Activated:Connect(function()
            if dragged() then return end
            PlayCombo(slot)
        end)

        ComboButtons[slot] = button
    end

    button.Size = UDim2.fromOffset(BUTTON_SIZE, 46)
    button.Text = "C" .. slot .. "  (" .. #COMBOS[slot] .. ")"
end

for slot = 1, 5 do
    local row = Create("Frame", {
        Size = UDim2.new(1, -5, 0, 48),
        BackgroundColor3 = Color3.fromRGB(45, 47, 54),
        BorderSizePixel = 0,
        LayoutOrder = slot
    }, WeaponScroll)
    Round(row, 8)

    local label = Create("TextLabel", {
        Size = UDim2.new(0.42, 0, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = "Combo " .. slot .. "  (0 ชิ้น)",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local set = Create("TextButton", {
        Size = UDim2.fromOffset(100, 34),
        Position = UDim2.new(1, -110, 0.5, -17),
        BackgroundColor3 = Color3.fromRGB(190, 105, 140),
        Text = "SET",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 14
    }, row)
    Round(set, 8)

    ComboRows[slot] = {
        Label = label,
        Set = set
    }

    set.Activated:Connect(function()
        if RECORDING_SLOT == slot then
            RECORDING_SLOT = nil
            set.Text = "SET"
            SetStatus("หยุดบันทึก Combo " .. slot)
            return
        end

        if RECORDING_SLOT then
            ComboRows[RECORDING_SLOT].Set.Text = "SET"
        end

        RECORDING_SLOT = slot
        COMBOS[slot] = {}
        label.Text = "Combo " .. slot .. "  (0 ชิ้น)"
        set.Text = "กำลังบันทึก"
        UpdateComboButton(slot)
        SetStatus("กำลังบันทึก Combo " .. slot)
    end)
end

local function AddRecordedTool(tool)
    if not RECORDING_SLOT or not tool:IsA("Tool") then return end

    local slot = RECORDING_SLOT
    for _, name in ipairs(COMBOS[slot]) do
        if name == tool.Name then return end
    end

    table.insert(COMBOS[slot], tool.Name)
    ComboRows[slot].Label.Text =
        "Combo " .. slot .. "  (" .. #COMBOS[slot] .. " ชิ้น)"

    UpdateComboButton(slot)
end

local function WatchContainer(container)
    if not container then return end

    container.ChildAdded:Connect(function(child)
        if child:IsA("Tool") and RECORDING_SLOT then
            AddRecordedTool(child)
        end
    end)
end

local function ScanTools()
    WatchContainer(Player:FindFirstChildOfClass("Backpack"))
    WatchContainer(Player.Character)
end

Player.CharacterAdded:Connect(function(character)
    task.wait(0.5)
    WatchContainer(character)

    if workspace.CurrentCamera then
        workspace.CurrentCamera.FieldOfView = CURRENT_FOV
    end
end)

ScanTools()

local function CreateSlider(parent, title, minValue, maxValue, defaultValue, callback, decimals)
    local holder = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 58),
        BackgroundTransparency = 1
    }, parent)

    local label = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = title .. ": " .. tostring(defaultValue),
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    }, holder)

    local bar = Create("TextButton", {
        Size = UDim2.new(1, -8, 0, 12),
        Position = UDim2.fromOffset(4, 34),
        BackgroundColor3 = Color3.fromRGB(65, 67, 75),
        Text = "",
        AutoButtonColor = false
    }, holder)
    Round(bar, 8)

    local fill = Create("Frame", {
        Size = UDim2.new((defaultValue - minValue) / (maxValue - minValue), 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(220, 145, 175),
        BorderSizePixel = 0
    }, bar)
    Round(fill, 8)

    local dragging = false
    local function SetFromX(x)
        local percent = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0,
            1
        )

        local value = minValue + (maxValue - minValue) * percent
        if decimals == 0 then
            value = math.floor(value + 0.5)
        else
            local factor = 10 ^ (decimals or 2)
            value = math.floor(value * factor + 0.5) / factor
        end

        fill.Size = UDim2.new(percent, 0, 1, 0)
        label.Text = title .. ": " .. tostring(value)
        callback(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            SetFromX(input.Position.X)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and
        (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            SetFromX(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return holder
end

CreateSlider(FunctionPage, "FOV", 45, 120, CURRENT_FOV, function(value)
    CURRENT_FOV = value
    if workspace.CurrentCamera then
        workspace.CurrentCamera.FieldOfView = value
    end
end, 0)

CreateSlider(FunctionPage, "ความเร็วสลับอาวุธ", 0.01, 1, SWITCH_SPEED, function(value)
    SWITCH_SPEED = value
end, 2)

CreateSlider(FunctionPage, "ความกว้างปุ่ม C1-C5", 90, 180, BUTTON_SIZE, function(value)
    BUTTON_SIZE = value
    for slot = 1, 5 do
        UpdateComboButton(slot)
    end
end, 0)

CreateSlider(FunctionPage, "ขนาดเมนู", 0.75, 1.25, MENU_SCALE, function(value)
    MENU_SCALE = value
    MainScale.Scale = value
end, 2)

local LockButton = Create("TextButton", {
    Size = UDim2.fromOffset(42, 42),
    Position = UDim2.new(1, -60, 0.78, 0),
    BackgroundColor3 = Color3.fromRGB(40, 42, 48),
    Text = "🔓",
    TextSize = 20,
    Font = Enum.Font.GothamBold
}, ScreenGui)
Round(LockButton, 12)

MakeDraggable(LockButton, LockButton, function()
    return true
end)

LockButton.Activated:Connect(function()
    BUTTONS_LOCKED = not BUTTONS_LOCKED
    LockButton.Text = BUTTONS_LOCKED and "🔒" or "🔓"
    SetStatus(BUTTONS_LOCKED and "ล็อกปุ่ม C1-C5 แล้ว" or "ปลดล็อกปุ่มแล้ว")
end)

local DecorationLabel = Create("TextLabel", {
    Size = UDim2.fromOffset(80, 30),
    Position = UDim2.new(1, -90, 1, -35),
    BackgroundTransparency = 1,
    Text = "✿ Sakura",
    TextColor3 = TargetColors.Decoration,
    Font = Enum.Font.GothamBold,
    TextSize = 14
}, Main)

local function ApplyTargetColor(target, color)
    TargetColors[target] = color

    if target == "Menu" then
        Main.BackgroundColor3 = color
        Header.BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.2)
        TabBar.BackgroundColor3 = color
        MainStroke.Color = color:Lerp(Color3.new(1, 1, 1), 0.3)

        for _, row in pairs(ComboRows) do
            row.Label.TextColor3 = Color3.new(1, 1, 1)
        end

    elseif target == "Macro" then
        for _, button in pairs(ComboButtons) do
            button.BackgroundColor3 = color
        end

    elseif target == "Gear" then
        Gear.BackgroundColor3 = color
        GearStroke.Color = color:Lerp(Color3.new(1, 1, 1), 0.3)

    elseif target == "Decoration" then
        HeaderDecoration.TextColor3 = color
        DecorationLabel.TextColor3 = color
    end
end

local SettingsTitle = Create("TextLabel", {
    Size = UDim2.new(1, -15, 0, 30),
    Position = UDim2.fromOffset(10, 5),
    BackgroundTransparency = 1,
    Text = "⚙ ตั้งค่าหน้าตาเมนู",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left
}, SettingsPage)

local TargetButtons = {}
local targetNames = {
    {"Menu", "เมนูหลัก"},
    {"Macro", "ปุ่ม C1-C5"},
    {"Gear", "ปุ่มเฟือง"},
    {"Decoration", "ของตกแต่ง"}
}

for i, data in ipairs(targetNames) do
    local button = Create("TextButton", {
        Size = UDim2.new(0.48, -5, 0, 34),
        Position = UDim2.new((i - 1) % 2 * 0.5, 5, 0, 42 + math.floor((i - 1) / 2) * 40),
        BackgroundColor3 = Color3.fromRGB(55, 57, 65),
        Text = data[2],
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Gotham,
        TextSize = 12
    }, SettingsPage)
    Round(button, 8)

    TargetButtons[data[1]] = button

    button.Activated:Connect(function()
        SelectedTarget = data[1]
        SetStatus("เลือกปรับสี: " .. data[2])
    end)
end

local RainbowButton = Create("TextButton", {
    Size = UDim2.new(0.48, -5, 0, 36),
    Position = UDim2.fromOffset(5, 130),
    BackgroundColor3 = Color3.fromRGB(80, 65, 95),
    Text = "🌈 สีรุ้ง: ปิด",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 13
}, SettingsPage)
Round(RainbowButton, 8)

RainbowButton.Activated:Connect(function()
    RainbowEnabled[SelectedTarget] = not RainbowEnabled[SelectedTarget]
    RainbowButton.Text = RainbowEnabled[SelectedTarget]
        and "🌈 สีรุ้ง: เปิด"
        
        or "🌈 สีรุ้ง: ปิด"
end)

local DecorationToggle = Create("TextButton", {
    Size = UDim2.new(0.48, -5, 0, 36),
    Position = UDim2.new(0.5, 3, 0, 130),
    BackgroundColor3 = Color3.fromRGB(80, 65, 95),
    Text = "✿ ของตกแต่ง: เปิด",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 12
}, SettingsPage)
Round(DecorationToggle, 8)

DecorationToggle.Activated:Connect(function()
    DecorationsEnabled = not DecorationsEnabled
    HeaderDecoration.Visible = DecorationsEnabled
    DecorationLabel.Visible = DecorationsEnabled
    DecorationToggle.Text = DecorationsEnabled
        and "✿ ของตกแต่ง: เปิด"
        or "✿ ของตกแต่ง: ปิด"
end)

local function MakeColorSlider(title, y, defaultValue, callback)
    local label = Create("TextLabel", {
        Size = UDim2.new(1, -15, 0, 20),
        Position = UDim2.fromOffset(8, y),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, SettingsPage)

    local bar = Create("TextButton", {
        Size = UDim2.new(1, -25, 0, 12),
        Position = UDim2.fromOffset(10, y + 24),
        BackgroundColor3 = Color3.fromRGB(65, 67, 75),
        Text = "",
        AutoButtonColor = false
    }, SettingsPage)
    Round(bar, 6)

    Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255))
        })
    }, bar)

    local fill = Create("Frame", {
        Size = UDim2.new(defaultValue, 0, 1, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0
    }, bar)
    Round(fill, 6)

    local dragging = false

    local function Update(x)
        local percent = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )
        fill.Size = UDim2.new(percent, 0, 1, 0)
        callback(percent)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            Update(input.Position.X)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            Update(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local function UpdateSelectedColor()
    ApplyTargetColor(
        SelectedTarget,
        Color3.fromHSV(SelectedHue, 0.65, SelectedShade)
    )
end

MakeColorSlider("วงล้อสี", 178, SelectedHue, function(value)
    SelectedHue = value
    UpdateSelectedColor()
end)

MakeColorSlider("ความสว่าง / เฉดสี", 230, SelectedShade, function(value)
    SelectedShade = value
    UpdateSelectedColor()
end)

local Reopen = Create("TextButton", {
    Size = UDim2.fromOffset(105, 42),
    Position = UDim2.new(0, 15, 0.5, 0),
    BackgroundColor3 = TargetColors.Menu,
    Text = "🌸 Macro",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    Visible = false
}, ScreenGui)
Round(Reopen, 12)

MakeDraggable(Header, Main, function()
    return true
end)

Close.Activated:Connect(function()
    Main.Visible = false
    Reopen.Visible = true
end)

Reopen.Activated:Connect(function()
    Main.Visible = true
    Reopen.Visible = false
end)

Gear.Activated:Connect(function()
    SwitchPage("settings")
end)

RunService.Heartbeat:Connect(function()
    for target, enabled in pairs(RainbowEnabled) do
        if enabled then
            local color = Color3.fromHSV(
                (os.clock() * 0.15) % 1,
                0.75,
                1
            )
            ApplyTargetColor(target, color)
        end
    end
end)

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if workspace.CurrentCamera then
        workspace.CurrentCamera.FieldOfView = CURRENT_FOV
    end
end)

for slot = 1, 5 do
    UpdateComboButton(slot)
end

SetStatus("พร้อมใช้งาน 🌸")
