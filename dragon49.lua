--==================================================
-- DRAGON HUB  |  UI อย่างเดียว (ยังไม่มีฟังก์ชัน)
--  - รันแล้ว UI จะยังไม่ขึ้น
--  - มือถือ: แตะ 3 นิ้วพร้อมกัน 2 ครั้ง เพื่อเปิด/ปิด
--  - คอม: กด RightControl เพื่อเปิด/ปิด
--  - ลากหน้าต่างได้ที่แถบด้านบน หรือไอคอนลูกศร 4 ทาง
--==================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local GUI_NAME = "DragonHubUI"

--------------------------------------------------
-- ลบของเก่าที่อาจรันค้างอยู่
--------------------------------------------------
local parentGui = (gethui and gethui()) or CoreGui
pcall(function()
    local old = parentGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)
if getgenv and getgenv().DragonHubCleanup then
    pcall(getgenv().DragonHubCleanup)
end

local connections = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(connections, c)
    return c
end

--------------------------------------------------
-- สี / ขนาด
--------------------------------------------------
local C = {
    Bg        = Color3.fromRGB(22, 22, 22),
    Sidebar   = Color3.fromRGB(18, 18, 18),
    Line      = Color3.fromRGB(40, 40, 40),
    TabActive = Color3.fromRGB(34, 34, 34),
    Text      = Color3.fromRGB(235, 235, 235),
    SubText   = Color3.fromRGB(150, 150, 150),
    Red       = Color3.fromRGB(255, 95, 87),
    Yellow    = Color3.fromRGB(254, 188, 46),
    Gray      = Color3.fromRGB(70, 70, 70),
}
local W, H       = 760, 560
local SIDEBAR_W  = 250
local HEADER_H   = 60

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, ch in ipairs(children or {}) do ch.Parent = o end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(col, t) return new("UIStroke", { Color = col, Thickness = t or 1 }) end

--------------------------------------------------
-- ScreenGui + หน้าต่างหลัก
--------------------------------------------------
local ScreenGui = new("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, ScreenGui) end
ScreenGui.Parent = parentGui

local Main = new("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(W, H),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.Bg,
    BorderSizePixel = 0,
    Visible = false,                 -- รันแล้วยังไม่ขึ้น
    ClipsDescendants = true,
    Parent = ScreenGui,
}, { corner(14), stroke(C.Line, 1) })

-- ย่อ/ขยายให้พอดีจอ (มือถือ)
local Scale = new("UIScale", { Parent = Main })
local function updateScale()
    local vp = workspace.CurrentCamera.ViewportSize
    Scale.Scale = math.clamp(math.min((vp.X - 40) / W, (vp.Y - 40) / H), 0.45, 1.2)
end
updateScale()
connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale)

--------------------------------------------------
-- แถบซ้าย (Sidebar)
--------------------------------------------------
local Sidebar = new("Frame", {
    Size = UDim2.new(0, SIDEBAR_W, 1, 0),
    BackgroundColor3 = C.Sidebar,
    BorderSizePixel = 0,
    Parent = Main,
})
new("Frame", { -- เส้นแบ่งขวา
    Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ปุ่มไฟ 3 ดวง
local lights = new("Frame", {
    Size = UDim2.fromOffset(70, 14), Position = UDim2.fromOffset(16, 14),
    BackgroundTransparency = 1, Parent = Sidebar,
}, { new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }) })
local function light(col)
    return new("TextButton", {
        Size = UDim2.fromOffset(13, 13), BackgroundColor3 = col, Text = "",
        AutoButtonColor = false, BorderSizePixel = 0, Parent = lights,
    }, { corner(7) })
end
local CloseBtn = light(C.Red)
local MinBtn   = light(C.Yellow)
light(C.Gray)

new("Frame", { -- เส้นใต้ปุ่มไฟ
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 40),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ชื่อสคริปต์
local TitleArea = new("Frame", {
    Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromOffset(0, 41),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("TextLabel", {
    Text = "DRAGON HUB 1.0.0", Font = Enum.Font.GothamBold, TextSize = 18,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Size = UDim2.new(1, -60, 0, 22),
    Position = UDim2.fromOffset(20, 14), Parent = TitleArea,
})
new("TextLabel", {
    Text = "เวอร์ชันทดสอบ | สากล", Font = Enum.Font.Gotham, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Size = UDim2.new(1, -60, 0, 18),
    Position = UDim2.fromOffset(20, 38), Parent = TitleArea,
})
new("TextLabel", {
    Text = "🌐", TextSize = 20, BackgroundTransparency = 1,
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -44, 0, 20),
    TextColor3 = C.SubText, Parent = TitleArea,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 111),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- รายการแท็บ
local TabList = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -112 - 80), Position = UDim2.fromOffset(0, 120),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    Parent = Sidebar,
}, {
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
    new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
})

-- โปรไฟล์ผู้เล่น
local Profile = new("Frame", {
    Size = UDim2.new(1, 0, 0, 80), Position = UDim2.new(0, 0, 1, -80),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("Frame", {
    Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Profile,
})
local Avatar = new("ImageLabel", {
    Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(20, 18),
    BackgroundColor3 = C.TabActive, BorderSizePixel = 0, Image = "", Parent = Profile,
}, { corner(22) })
task.spawn(function()
    local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
        Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    if ok then Avatar.Image = img end
end)
new("TextLabel", {
    Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamBold, TextSize = 15,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 18), Position = UDim2.fromOffset(74, 20), Parent = Profile,
})
new("TextLabel", {
    Text = "@" .. LocalPlayer.Name, Font = Enum.Font.Gotham, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 16), Position = UDim2.fromOffset(74, 40), Parent = Profile,
})

--------------------------------------------------
-- ฝั่งขวา: หัวข้อ + พื้นที่เนื้อหา (ว่างไว้ก่อน)
--------------------------------------------------
local Right = new("Frame", {
    Size = UDim2.new(1, -SIDEBAR_W, 1, 0), Position = UDim2.fromOffset(SIDEBAR_W, 0),
    BackgroundTransparency = 1, Parent = Main,
})
local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundTransparency = 1, Parent = Right,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Header,
})
local PageTitle = new("TextLabel", {
    Text = "", Font = Enum.Font.GothamMedium, TextSize = 17, TextColor3 = C.SubText,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(24, 0), Parent = Header,
})

-- ไอคอนลาก (ลูกศร 4 ทาง วาดจากเส้น)
local MoveIcon = new("Frame", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -46, 0.5, -14),
    BackgroundTransparency = 1, Parent = Header,
})
new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0.5, -1),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })
new("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(0.5, -1, 0, 0),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })

local Content = new("Frame", {
    Size = UDim2.new(1, 0, 1, -HEADER_H), Position = UDim2.fromOffset(0, HEADER_H),
    BackgroundTransparency = 1, Parent = Right,
})

--------------------------------------------------
-- ระบบแท็บ
--------------------------------------------------
local Tabs, current = {}, nil
local order = 0

local function separator()
    order += 1
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1,
        LayoutOrder = order, Parent = TabList,
    }, {
        new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 6),
            BackgroundColor3 = C.Line, BorderSizePixel = 0 }),
    })
end

local function selectTab(tab)
    for _, t in ipairs(Tabs) do
        local on = (t == tab)
        t.Page.Visible = on
        TweenService:Create(t.Button, TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0 or 1,
        }):Play()
        t.Label.TextColor3 = on and C.Text or C.SubText
        t.Icon.TextColor3  = on and C.Text or C.SubText
    end
    current = tab
    PageTitle.Text = tab.Name
end

local function addTab(name, icon)
    order += 1
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.TabActive,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, LayoutOrder = order, Parent = TabList,
    }, { corner(12) })
    local ic = new("TextLabel", {
        Text = icon, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.SubText,
        BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 52),
        Position = UDim2.fromOffset(14, 0), Parent = btn,
    })
    local lb = new("TextLabel", {
        Text = name, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(52, 0), Parent = btn,
    })

    -- หน้าว่างของแท็บนี้ มีคอลัมน์ซ้าย/ขวาเตรียมไว้ใส่ฟังก์ชันทีหลัง
    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.Line,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        Visible = false, Parent = Content,
    }, { new("UIPadding", {
        PaddingTop = UDim.new(0, 16), PaddingLeft = UDim.new(0, 16),
        PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
    }) })
    local function column(x)
        return new("Frame", {
            Size = UDim2.new(0.5, -8, 0, 0), Position = UDim2.new(x, x == 0 and 0 or 8, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page,
        }, { new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }) })
    end

    local tab = { Name = name, Button = btn, Label = lb, Icon = ic, Page = page,
                  Left = column(0), Right = column(0.5) }
    table.insert(Tabs, tab)
    connect(btn.MouseButton1Click, function() selectTab(tab) end)
    return tab
end

-- หัวข้อทั้งหมด
-- ถ้าจะเพิ่มทีหลัง ใช้แบบนี้:
--   T.ชื่อ = addTab("ชื่อหัวข้อ", "ไอคอน")
--   separator()          -- เส้นคั่น
local T = {}
T.Home = addTab("หน้าหลัก", "🏠")
selectTab(T.Home)

--------------------------------------------------
-- เปิด/ปิด UI
--------------------------------------------------
local function setVisible(v) Main.Visible = v end
local function toggleUI() setVisible(not Main.Visible) end

connect(CloseBtn.MouseButton1Click, function() setVisible(false) end)
connect(MinBtn.MouseButton1Click,   function() setVisible(false) end)

connect(UserInputService.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightControl then toggleUI() end
end)

--------------------------------------------------
-- ลากหน้าต่าง (ระบบเดียว ไม่เด้ง)
--------------------------------------------------
do
    local dragging, dragInput, startPos, startMouse

    local function clampPos(x, y)
        local vp = ScreenGui.AbsoluteSize
        local sz = Main.AbsoluteSize
        x = math.clamp(x, sz.X / 2, math.max(sz.X / 2, vp.X - sz.X / 2))
        y = math.clamp(y, sz.Y / 2, math.max(sz.Y / 2, vp.Y - sz.Y / 2))
        return x, y
    end

    local function beginDrag(i)
        if dragging then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging, dragInput = true, i
        local abs = Main.AbsolutePosition - ScreenGui.AbsolutePosition + Main.AbsoluteSize / 2
        startPos = abs
        startMouse = Vector2.new(i.Position.X, i.Position.Y)
    end

    connect(Header.InputBegan, beginDrag)
    connect(TitleArea.InputBegan, beginDrag)

    connect(UserInputService.InputChanged, function(i)
        if not dragging then return end
        if dragInput.UserInputType == Enum.UserInputType.Touch then
            if i ~= dragInput then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local d = Vector2.new(i.Position.X, i.Position.Y) - startMouse
        local x, y = clampPos(startPos.X + d.X, startPos.Y + d.Y)
        Main.Position = UDim2.fromOffset(x, y)
    end)

    connect(UserInputService.InputEnded, function(i)
        if dragging and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
        end
    end)
end

--------------------------------------------------
-- แตะ 3 นิ้ว "พร้อมกัน" 2 ครั้ง เพื่อเปิด/ปิด (มือถือ)
--------------------------------------------------
do
    local REQUIRED_FINGERS = 3
    local REQUIRED_TAPS    = 2
    local SIMUL_WINDOW     = 0.2
    local MAX_HOLD         = 0.5
    local TAP_GAP          = 1.0

    local touches, session = {}, nil
    local tapCount, lastTap = 0, 0

    local function count()
        local n = 0
        for input in pairs(touches) do
            if input.UserInputState == Enum.UserInputState.End
                or input.UserInputState == Enum.UserInputState.Cancel then
                touches[input] = nil
            else
                n += 1
            end
        end
        return n
    end

    connect(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        local now = os.clock()
        if count() == 0 or not session then
            session = { start = now, maxFingers = 0, valid = true }
        end
        touches[input] = true
        if now - session.start > SIMUL_WINDOW then session.valid = false end
        session.maxFingers = math.max(session.maxFingers, count())
    end)

    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        touches[input] = nil
        if count() > 0 or not session then return end

        local s, now = session, os.clock()
        session = nil
        if not (s.valid and s.maxFingers == REQUIRED_FINGERS and now - s.start <= MAX_HOLD) then
            tapCount = 0
            return
        end
        if now - lastTap > TAP_GAP then tapCount = 0 end
        lastTap = now
        tapCount += 1
        if tapCount >= REQUIRED_TAPS then
            tapCount = 0
            toggleUI()
        end
    end)
end

--------------------------------------------------
-- เก็บกวาดเมื่อรันซ้ำ
--------------------------------------------------
local function cleanup()
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    pcall(function() ScreenGui:Destroy() end)
end
if getgenv then getgenv().DragonHubCleanup = cleanup end

-- ไว้ใช้ตอนเพิ่มฟังก์ชันทีหลัง: T.<ชื่อ>.Left / T.<ชื่อ>.Right คือคอลัมน์ซ้าย/ขวาของแต่ละแท็บ
return T
