-- ================================================
-- ONYX HUB v3.1 – PREMIUM ANIMATED GUI
-- KEY SYSTEM | COLOR CUSTOMIZATION | FULL FLY FIX
-- ALL ISLANDS | ALL WEAPONS | ALL STYLES
-- ================================================

-- === SERVICES ===
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local PathfindingService = game:GetService("PathfindingService")
local Camera = workspace.CurrentCamera
local VirtualUser = game:GetService("VirtualUser")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

-- === DESTROY OLD GUI ===
if game.CoreGui:FindFirstChild("OnyxHubV3") then
    game.CoreGui.OnyxHubV3:Destroy()
end
if game.CoreGui:FindFirstChild("OnyxKeySystem") then
    game.CoreGui.OnyxKeySystem:Destroy()
end
if Lighting:FindFirstChild("OnyxBlur") then
    Lighting.OnyxBlur:Destroy()
end

-- ================================================================
-- === KEY SYSTEM ===
-- ================================================================
local ValidKeys = {
    Owner = {
        "sm*A3(N7P<3n7h^MzAko%Q:S!c2*3*W=Q!YS:tFDx_)3#n%/2f",
        "Bt>(={v3u4q$/.]Q/s(j97+]DDv_E^yz3!;pRMn?;5rC@Ts,$\\"
    },
    Player = {
        "WNL5-yg6A-Xxwc-Jn23"
    }
}

local DiscordLink = "https://discord.gg/2vfu98RMqg"
local UserRole = nil
local KeyVerified = false

local function VerifyKey(inputKey)
    for _, key in ipairs(ValidKeys.Owner) do
        if inputKey == key then return "Owner" end
    end
    for _, key in ipairs(ValidKeys.Player) do
        if inputKey == key then return "Player" end
    end
    return nil
end

local SavedKeyFile = "OnyxHub/SavedKey.txt"
local function LoadSavedKey()
    if not readfile or not isfile then return nil end
    if isfile and isfile(SavedKeyFile) then
        local s, key = pcall(function() return readfile(SavedKeyFile) end)
        if s and key then
            local role = VerifyKey(key)
            if role then return key, role end
        end
    end
    return nil, nil
end

local function SaveKey(key)
    if not writefile then return end
    if not isfolder then return end
    if not isfolder("OnyxHub") then makefolder("OnyxHub") end
    pcall(function() writefile(SavedKeyFile, key) end)
end

-- ================================================================
-- === UTILITY FUNCTIONS ===
-- ================================================================
local function Tween(obj, props, duration, style, direction)
    if not obj or not obj.Parent then return end
    local tween = TweenService:Create(obj, TweenInfo.new(
        duration or 0.3,
        style or Enum.EasingStyle.Quint,
        direction or Enum.EasingDirection.Out
    ), props)
    tween:Play()
    return tween
end

local function CreateCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function CreateStroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(38, 38, 62)
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.5
    s.Parent = parent
    return s
end

local function CreatePadding(parent, top, bottom, left, right)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, top or 8)
    p.PaddingBottom = UDim.new(0, bottom or 8)
    p.PaddingLeft = UDim.new(0, left or 8)
    p.PaddingRight = UDim.new(0, right or 8)
    p.Parent = parent
    return p
end

local function CreateGradient(parent, c1, c2, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rotation or 90
    g.Parent = parent
    return g
end

local function CreateShadow(parent, size, transparency)
    local s = Instance.new("ImageLabel")
    s.Name = "Shadow"
    s.BackgroundTransparency = 1
    s.Image = "rbxassetid://7912134082"
    s.ImageColor3 = Color3.fromRGB(0, 0, 0)
    s.ImageTransparency = transparency or 0.6
    s.ScaleType = Enum.ScaleType.Slice
    s.SliceCenter = Rect.new(49, 49, 450, 450)
    s.Size = UDim2.new(1, size or 30, 1, size or 30)
    s.Position = UDim2.new(0, -(size or 30)/2, 0, -(size or 30)/2)
    s.ZIndex = parent.ZIndex - 1
    s.Parent = parent
    return s
end

local function RippleEffect(button, x, y)
    local ripple = Instance.new("Frame")
    ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ripple.BackgroundTransparency = 0.8
    ripple.BorderSizePixel = 0
    ripple.ZIndex = button.ZIndex + 5
    ripple.AnchorPoint = Vector2.new(0.5, 0.5)
    local absPos = button.AbsolutePosition
    ripple.Position = UDim2.new(0, x - absPos.X, 0, y - absPos.Y)
    ripple.Size = UDim2.new(0, 0, 0, 0)
    ripple.Parent = button
    CreateCorner(ripple, 100)
    local maxSize = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.5
    Tween(ripple, {Size = UDim2.new(0, maxSize, 0, maxSize), BackgroundTransparency = 1}, 0.6)
    task.delay(0.6, function() if ripple then ripple:Destroy() end end)
end

-- ================================================================
-- === CONFIG SYSTEM ===
-- ================================================================
local ConfigFolder = "OnyxHub"
local ConfigFile = "OnyxConfig.json"

local DefaultConfig = {
    ForceSmoothFly = true,
    SelectedWeapon = "Katana",
    SelectedFruit = "Flame-Flame",
    SelectedStyle = "Black Leg",
    WalkSpeed = 16,
    JumpPower = 50,
    FPSBoost = false,
    FullBright = false,
    NoClip = false,
    UsePathfinding = true,
    FlySpeed = 320,
    ThemePrimary = {88, 101, 242},
    ThemeSecondary = {114, 127, 255},
}

local CurrentConfig = {}

local function DeepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do copy[k] = DeepCopy(v) end
    return copy
end

local function EnsureFolder()
    if not isfolder then return false end
    if not isfolder(ConfigFolder) then makefolder(ConfigFolder) end
    return true
end

local function SaveConfig(name)
    if not writefile then return false end
    EnsureFolder()
    local path = ConfigFolder .. "/" .. (name or ConfigFile)
    local s = pcall(function() writefile(path, HttpService:JSONEncode(CurrentConfig)) end)
    return s
end

local function LoadConfig(name)
    if not readfile or not isfile then
        CurrentConfig = DeepCopy(DefaultConfig)
        return false
    end
    EnsureFolder()
    local path = ConfigFolder .. "/" .. (name or ConfigFile)
    if isfile(path) then
        local s, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if s and data then
            CurrentConfig = data
            for k, v in pairs(DefaultConfig) do
                if CurrentConfig[k] == nil then CurrentConfig[k] = DeepCopy(v) end
            end
            return true
        end
    end
    CurrentConfig = DeepCopy(DefaultConfig)
    return false
end

local function GetConfigList()
    if not listfiles or not isfolder then return {} end
    EnsureFolder()
    local files = {}
    local s, result = pcall(function() return listfiles(ConfigFolder) end)
    if s and result then
        for _, file in pairs(result) do
            local name = file:match("([^/\\]+)$")
            if name and name:sub(-5) == ".json" then
                table.insert(files, name:sub(1, -6))
            end
        end
    end
    return files
end

local function DeleteConfig(name)
    if not delfile then return false end
    local path = ConfigFolder .. "/" .. name .. ".json"
    if isfile and isfile(path) then pcall(function() delfile(path) end); return true end
    return false
end

LoadConfig()

-- ================================================================
-- === COLOR PALETTE (Dynamic) ===
-- ================================================================
local Colors = {}

local function UpdateColors()
    local pr = CurrentConfig.ThemePrimary or {88, 101, 242}
    local sr = CurrentConfig.ThemeSecondary or {
        math.min(pr[1] + 26, 255), math.min(pr[2] + 26, 255), math.min(pr[3] + 13, 255)
    }
    Colors.Background = Color3.fromRGB(12, 12, 20)
    Colors.Surface = Color3.fromRGB(18, 18, 32)
    Colors.Card = Color3.fromRGB(24, 24, 42)
    Colors.CardHover = Color3.fromRGB(32, 32, 55)
    Colors.Primary = Color3.fromRGB(pr[1], pr[2], pr[3])
    Colors.PrimaryGlow = Color3.fromRGB(sr[1], sr[2], sr[3])
    Colors.PrimaryDark = Color3.fromRGB(math.max(pr[1]-28,0), math.max(pr[2]-31,0), math.max(pr[3]-62,0))
    Colors.Secondary = Color3.fromRGB(87, 242, 135)
    Colors.Accent = Color3.fromRGB(254, 231, 92)
    Colors.Danger = Color3.fromRGB(237, 66, 69)
    Colors.Text = Color3.fromRGB(245, 245, 255)
    Colors.TextDim = Color3.fromRGB(148, 155, 170)
    Colors.TextMuted = Color3.fromRGB(88, 94, 108)
    Colors.Border = Color3.fromRGB(38, 38, 62)
    Colors.ToggleOff = Color3.fromRGB(48, 48, 68)
    Colors.ToggleOn = Color3.fromRGB(pr[1], pr[2], pr[3])
    Colors.Shadow = Color3.fromRGB(0, 0, 0)
    Colors.LoadingBg = Color3.fromRGB(6, 6, 14)
end

UpdateColors()

local ColorPresets = {
    ["Fioletowy (Default)"] = {88, 101, 242},
    ["Niebieski"] = {59, 130, 246},
    ["Błękitny"] = {6, 182, 212},
    ["Zielony"] = {34, 197, 94},
    ["Szmaragdowy"] = {16, 185, 129},
    ["Czerwony"] = {239, 68, 68},
    ["Różowy"] = {236, 72, 153},
    ["Pomarańczowy"] = {249, 115, 22},
    ["Złoty"] = {234, 179, 8},
    ["Magenta"] = {168, 85, 247},
    ["Indygo"] = {99, 102, 241},
    ["Teal"] = {20, 184, 166},
    ["Lime"] = {132, 204, 22},
    ["Cyan"] = {34, 211, 238},
    ["Rose"] = {244, 63, 94},
    ["Amber"] = {245, 158, 11},
    ["Slate"] = {100, 116, 139},
    ["Biały"] = {220, 220, 230},
}

-- ================================================================
-- === ALL WEAPONS, FRUITS, STYLES (COMPLETE) ===
-- ================================================================
local allWeapons = {
    -- Swords
    "Katana", "Cutlass", "Dual Katana", "Iron Mace", "Triple Katana",
    "Pipe", "Shark Saw", "Dual-Headed Blade",
    "Bisento", "Trident", "Saber", "Warden's Sword", "True Triple Katana",
    "Shisui", "Saddi", "Yama", "Tushita",
    "Rengoku", "Pole (1st Form)", "Pole (2nd Form)",
    "Dark Blade", "Buddy Sword", "Spikey Trident",
    "Hallow Scythe", "Soul Cane", "Midnight Blade",
    "Canvander", "Twin Hooks", "Cursed Dual Katana",
    "Dragon Trident", "Gravity Cane", "Sword of God",
    "Fox Lamp", "Koko", "Wando",
    -- Guns
    "Flintlock", "Musket", "Slingshot", "Cannon",
    "Refined Flintlock", "Refined Musket", "Refined Slingshot",
    "Kabucha", "Bizarre Rifle", "Serpent Bow",
    "Soul Guitar", "Acidum Rifle", "Bazooka",
    "Electric Claw Rifle",
}

local allFruits = {
    -- Common
    "Rocket-Rocket", "Spin-Spin", "Chop-Chop", "Spring-Spring", "Bomb-Bomb",
    "Smoke-Smoke", "Spike-Spike", "Flame-Flame", "Falcon-Falcon", "Ice-Ice",
    -- Uncommon
    "Sand-Sand", "Dark-Dark", "Revive-Revive", "Diamond-Diamond",
    -- Rare
    "Light-Light", "Rubber-Rubber", "Barrier-Barrier", "Magma-Magma",
    "Quake-Quake", "Human-Human: Buddha",
    -- Legendary
    "Phoenix-Phoenix", "Rumble-Rumble", "Pain-Pain", "Gravity-Gravity",
    "Shadow-Shadow", "Venom-Venom", "Control-Control", "Spirit-Spirit",
    -- Mythical
    "Dragon-Dragon", "Dough-Dough", "Leopard-Leopard", "Kitsune-Kitsune",
    "T-Rex-T-Rex", "Mammoth-Mammoth",
    -- Special
    "Blizzard-Blizzard", "Portal-Portal", "Sound-Sound",
    "Gas-Gas",
}

local allStyles = {
    "Combat", "Black Leg", "Electro", "Fishman Karate",
    "Dragon Claw", "Superhuman", "Death Step", "Sharkman Karate",
    "Electric Claw", "Dragon Talon", "Godhuman", "Sanguine Art",
}

-- ================================================================
-- === ALL ISLANDS (COMPLETE) ===
-- ================================================================
local islandPositions = {
    -- === FIRST SEA ===
    ["[1st] Starter Island"] = CFrame.new(1039, 50, 1568),
    ["[1st] Jungle"] = CFrame.new(-1600, 36, 150),
    ["[1st] Pirate Village"] = CFrame.new(-1136, 50, 3830),
    ["[1st] Desert"] = CFrame.new(930, 50, 4443),
    ["[1st] Frozen Village"] = CFrame.new(1186, 50, -1338),
    ["[1st] Marine Fortress"] = CFrame.new(-4914, 50, 4280),
    ["[1st] Middle Island"] = CFrame.new(-365, 50, -659),
    ["[1st] Skylands"] = CFrame.new(-4863, 717, -2621),
    ["[1st] Prison"] = CFrame.new(4851, 50, 740),
    ["[1st] Colosseum"] = CFrame.new(-1428, 50, -2914),
    ["[1st] Magma Village"] = CFrame.new(-5316, 50, 8502),
    ["[1st] Under Water City"] = CFrame.new(3833, 50, -1945),
    ["[1st] Fountain City"] = CFrame.new(5255, 50, 4412),
    ["[1st] Mob Island"] = CFrame.new(-2849, 50, 6853),
    ["[1st] Shanks Island"] = CFrame.new(-1449, 50, 7574),

    -- === SECOND SEA ===
    ["[2nd] Kingdom of Rose"] = CFrame.new(-2093, 50, -3138),
    ["[2nd] Usoap Island"] = CFrame.new(4793, 50, -1915),
    ["[2nd] Green Zone"] = CFrame.new(-2376, 50, 11513),
    ["[2nd] Graveyard"] = CFrame.new(-5478, 150, -795),
    ["[2nd] Snow Mountain"] = CFrame.new(610, 400, -5765),
    ["[2nd] Hot and Cold"] = CFrame.new(-6049, 15, -1455),
    ["[2nd] Cursed Ship"] = CFrame.new(916, 50, 33025),
    ["[2nd] Ice Castle"] = CFrame.new(5587, 50, -6214),
    ["[2nd] Forgotten Island"] = CFrame.new(-3050, 312, -10011),
    ["[2nd] Dark Arena"] = CFrame.new(-2548, 50, 1566),
    ["[2nd] Cafe"] = CFrame.new(-379, 50, 6100),
    ["[2nd] Factory"] = CFrame.new(327, 87, -10648),

    -- === THIRD SEA ===
    ["[3rd] Port Town"] = CFrame.new(-286, 50, 5451),
    ["[3rd] Hydra Island"] = CFrame.new(5229, 50, 334),
    ["[3rd] Great Tree"] = CFrame.new(2075, 1050, -7170),
    ["[3rd] Floating Turtle"] = CFrame.new(-12086, 50, -7662),
    ["[3rd] Castle on the Sea"] = CFrame.new(-5054, 312, -4863),
    ["[3rd] Haunted Castle"] = CFrame.new(-9514, 222, 5765),
    ["[3rd] Sea of Treats"] = CFrame.new(-10920, 50, -9475),
    ["[3rd] Tiki Outpost"] = CFrame.new(-12086, 50, -4863),
    ["[3rd] Mansion"] = CFrame.new(-12538, 404, -7558),
    ["[3rd] Mirage Island"] = CFrame.new(-5353, 1000, -3153),
    ["[3rd] Kitsune Shrine"] = CFrame.new(-9800, 200, 2400),
    ["[3rd] Leapfrog Island"] = CFrame.new(-14667, 400, -7445),
    ["[3rd] Beautiful Pirate"] = CFrame.new(-2276, 50, 7820),

    -- === SPECIAL LOCATIONS ===
    ["Fruit Dealer"] = CFrame.new(-1314, 52, 53),
    ["Marine HQ"] = CFrame.new(-4906, 50, 4275),
    ["Blox Fruit Dealer Cousin"] = CFrame.new(1088, 50, 7182),
    ["Cafe (1st Sea)"] = CFrame.new(-379, 50, 6100),
}

local islandNames = {}
for name in pairs(islandPositions) do table.insert(islandNames, name) end
table.sort(islandNames)

-- ================================================================
-- === GLOBAL STATES ===
-- ================================================================
getgenv().AutoLevelFarm = false
getgenv().AutoMasteryFarm = false
getgenv().AutoFruitSniper = false
getgenv().FastAttack = false
getgenv().KillAura = false
getgenv().NoClip = false
getgenv().FlyEnabled = false
getgenv().FlyNoClip = false

-- ================================================================
-- === SCREEN GUI ===
-- ================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OnyxHubV3"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = game.CoreGui

local Blur = Instance.new("BlurEffect")
Blur.Name = "OnyxBlur"
Blur.Size = 0
Blur.Parent = Lighting

-- ================================================================
-- === IMPROVED FLY SYSTEM WITH NOCLIP ===
-- ================================================================
local flyConnection = nil
local noClipFlyConnection = nil

local function StartFly(speed)
    local char = Player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChild("Humanoid")
    if not root or not humanoid then return end

    -- Remove old fly
    for _, v in pairs(root:GetChildren()) do
        if v.Name == "OnyxFlyBV" or v.Name == "OnyxFlyBG" then v:Destroy() end
    end
    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    if noClipFlyConnection then noClipFlyConnection:Disconnect(); noClipFlyConnection = nil end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "OnyxFlyBV"
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.Parent = root

    local bg = Instance.new("BodyGyro")
    bg.Name = "OnyxFlyBG"
    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bg.D = 200
    bg.P = 10000
    bg.Parent = root

    humanoid.PlatformStand = true

    getgenv().FlyEnabled = true

    -- NoClip during fly
    noClipFlyConnection = RunService.Stepped:Connect(function()
        if getgenv().FlyEnabled and char and char.Parent then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)

    flyConnection = RunService.RenderStepped:Connect(function()
        if not getgenv().FlyEnabled then return end
        if not root or not root.Parent then return end

        local flySpeed = CurrentConfig.FlySpeed or 320
        local camCF = Camera.CFrame
        local moveDir = Vector3.new(0, 0, 0)

        -- WASD + Space/Shift
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDir = moveDir + camCF.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDir = moveDir - camCF.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDir = moveDir - camCF.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDir = moveDir + camCF.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDir = moveDir + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            moveDir = moveDir - Vector3.new(0, 1, 0)
        end

        if moveDir.Magnitude > 0 then
            bv.Velocity = moveDir.Unit * flySpeed
        else
            bv.Velocity = Vector3.new(0, 0, 0)
        end

        bg.CFrame = camCF
    end)
end

local function StopFly()
    getgenv().FlyEnabled = false

    local char = Player.Character
    if char then
        local root = char:FindFirstChild("HumanoidRootPart")
        local humanoid = char:FindFirstChild("Humanoid")
        if root then
            for _, v in pairs(root:GetChildren()) do
                if v.Name == "OnyxFlyBV" or v.Name == "OnyxFlyBG" then v:Destroy() end
            end
        end
        if humanoid then humanoid.PlatformStand = false end
    end

    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    if noClipFlyConnection then noClipFlyConnection:Disconnect(); noClipFlyConnection = nil end
end

-- ================================================================
-- === IMPROVED SMART FLY TO (with noclip, no stuttering) ===
-- ================================================================
local navConnection = nil
local navNoClipConnection = nil
local navigating = false

local function StopNavigation()
    navigating = false
    local char = Player.Character
    if char then
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            for _, v in pairs(root:GetChildren()) do
                if v.Name == "OnyxFlyNav" or v.Name == "OnyxNavGyro" then v:Destroy() end
            end
        end
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.PlatformStand = false end
    end
    if navConnection then navConnection:Disconnect(); navConnection = nil end
    if navNoClipConnection then navNoClipConnection:Disconnect(); navNoClipConnection = nil end
end

local function SmartFlyTo(targetCFrame, speed)
    local char = Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local root = char.HumanoidRootPart
    local humanoid = char:FindFirstChild("Humanoid")

    -- Stop any previous navigation
    StopNavigation()
    navigating = true

    -- Clean up
    for _, v in pairs(root:GetChildren()) do
        if v.Name == "OnyxFlyNav" or v.Name == "OnyxNavGyro" then v:Destroy() end
    end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "OnyxFlyNav"
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.Parent = root

    local bg = Instance.new("BodyGyro")
    bg.Name = "OnyxNavGyro"
    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bg.D = 200
    bg.P = 10000
    bg.Parent = root

    if humanoid then humanoid.PlatformStand = true end

    -- NoClip during navigation
    navNoClipConnection = RunService.Stepped:Connect(function()
        if navigating and char and char.Parent then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)

    local flySpeed = speed or CurrentConfig.FlySpeed or 320

    navConnection = RunService.RenderStepped:Connect(function()
        if not navigating then return end
        if not root or not root.Parent then
            StopNavigation()
            return
        end

        local targetPos = targetCFrame.Position
        local distance = (root.Position - targetPos).Magnitude

        if distance <= 12 then
            -- Arrived
            bv.Velocity = Vector3.new(0, 0, 0)
            root.CFrame = targetCFrame
            StopNavigation()
            return
        end

        local direction = (targetPos - root.Position).Unit
        bv.Velocity = direction * flySpeed
        bg.CFrame = CFrame.lookAt(root.Position, root.Position + direction)
    end)
end

-- ================================================================
-- === GAME UTILITY FUNCTIONS ===
-- ================================================================
local function EquipTool(name)
    local char = Player.Character
    if not char then return false end
    for _, tool in pairs(Player.Backpack:GetChildren()) do
        if tool.Name == name and tool:IsA("Tool") then
            tool.Parent = char; return true
        end
    end
    return false
end

local function GetNearestFruit()
    local char = Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local root = char.HumanoidRootPart
    local nearest, dist = nil, math.huge
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:IsA("Model") and obj:FindFirstChild("Handle") and (obj.Name:find("Fruit") or obj:FindFirstChild("Fruit")) then
            local d = (obj.Handle.Position - root.Position).Magnitude
            if d < dist and d < 800 then dist = d; nearest = obj end
        end
    end
    return nearest
end

-- ================================================================
-- === KEY SYSTEM GUI ===
-- ================================================================
local function ShowKeySystem(callback)
    local savedKey, savedRole = LoadSavedKey()
    if savedKey and savedRole then
        UserRole = savedRole; KeyVerified = true; callback(); return
    end

    local KeyGui = Instance.new("ScreenGui")
    KeyGui.Name = "OnyxKeySystem"
    KeyGui.ResetOnSpawn = false
    KeyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    KeyGui.DisplayOrder = 1000
    KeyGui.IgnoreGuiInset = true
    KeyGui.Parent = game.CoreGui

    local keyBg = Instance.new("Frame")
    keyBg.Size = UDim2.new(1, 0, 1, 0)
    keyBg.BackgroundColor3 = Color3.fromRGB(6, 6, 14)
    keyBg.ZIndex = 200
    keyBg.Parent = KeyGui
    CreateGradient(keyBg, Color3.fromRGB(6, 6, 20), Color3.fromRGB(15, 10, 35), 135)

    -- Particles
    local particleHolder = Instance.new("Frame")
    particleHolder.Size = UDim2.new(1, 0, 1, 0)
    particleHolder.BackgroundTransparency = 1
    particleHolder.ZIndex = 201
    particleHolder.ClipsDescendants = true
    particleHolder.Parent = keyBg

    for i = 1, 25 do
        local p = Instance.new("Frame")
        local s = math.random(2, 5)
        p.Size = UDim2.new(0, s, 0, s)
        p.Position = UDim2.new(math.random() * 1.2 - 0.1, 0, math.random() * 1.2 - 0.1, 0)
        p.BackgroundColor3 = i % 2 == 0 and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(114, 127, 255)
        p.BackgroundTransparency = math.random(50, 85) / 100
        p.ZIndex = 201; p.BorderSizePixel = 0; p.Parent = particleHolder
        CreateCorner(p, 100)
        spawn(function()
            while p and p.Parent do
                Tween(p, {Position = UDim2.new(math.random()*1.2-0.1,0,math.random()*1.2-0.1,0), BackgroundTransparency = math.random(40,90)/100}, math.random(40,80)/10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                wait(math.random(40,80)/10)
            end
        end)
    end

    -- Key Card
    local keyCard = Instance.new("Frame")
    keyCard.Size = UDim2.new(0, 0, 0, 0)
    keyCard.Position = UDim2.new(0.5, 0, 0.5, 0)
    keyCard.AnchorPoint = Vector2.new(0.5, 0.5)
    keyCard.BackgroundColor3 = Color3.fromRGB(18, 18, 32)
    keyCard.ZIndex = 210; keyCard.ClipsDescendants = true
    keyCard.Parent = keyBg
    CreateCorner(keyCard, 16)
    CreateStroke(keyCard, Color3.fromRGB(88, 101, 242), 2, 0.3)
    CreateShadow(keyCard, 60, 0.35)

    Tween(keyCard, {Size = UDim2.new(0, 420, 0, 530)}, 0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    wait(0.4)

    -- Top glow
    local topLine = Instance.new("Frame")
    topLine.Size = UDim2.new(1, 0, 0, 3)
    topLine.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    topLine.ZIndex = 215; topLine.Parent = keyCard
    CreateCorner(topLine, 16)
    CreateGradient(topLine, Color3.fromRGB(88, 101, 242), Color3.fromRGB(114, 127, 255), 0)

    -- Lock diamond
    local lockContainer = Instance.new("Frame")
    lockContainer.Size = UDim2.new(0, 60, 0, 60)
    lockContainer.Position = UDim2.new(0.5, -30, 0, 25)
    lockContainer.BackgroundTransparency = 1
    lockContainer.ZIndex = 215; lockContainer.Rotation = 45
    lockContainer.Parent = keyCard

    local lockDiamond = Instance.new("Frame")
    lockDiamond.Size = UDim2.new(0, 0, 0, 0)
    lockDiamond.Position = UDim2.new(0.5, 0, 0.5, 0)
    lockDiamond.AnchorPoint = Vector2.new(0.5, 0.5)
    lockDiamond.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    lockDiamond.BackgroundTransparency = 0.1
    lockDiamond.ZIndex = 216; lockDiamond.Parent = lockContainer
    CreateCorner(lockDiamond, 10)
    CreateStroke(lockDiamond, Color3.fromRGB(114, 127, 255), 2, 0.2)

    Tween(lockDiamond, {Size = UDim2.new(1, 0, 1, 0)}, 0.5, Enum.EasingStyle.Back)

    local lockIcon = Instance.new("TextLabel")
    lockIcon.Size = UDim2.new(1, 0, 1, 0)
    lockIcon.BackgroundTransparency = 1; lockIcon.Text = "🔒"
    lockIcon.TextSize = 24; lockIcon.Rotation = -45
    lockIcon.ZIndex = 217; lockIcon.Parent = lockDiamond

    spawn(function()
        while lockContainer and lockContainer.Parent do
            Tween(lockContainer, {Rotation = lockContainer.Rotation + 360}, 8, Enum.EasingStyle.Linear)
            wait(8)
        end
    end)

    -- Title
    local keyTitle = Instance.new("TextLabel")
    keyTitle.Size = UDim2.new(1, 0, 0, 40)
    keyTitle.Position = UDim2.new(0, 0, 0, 95)
    keyTitle.BackgroundTransparency = 1; keyTitle.Text = "ONYX HUB"
    keyTitle.TextColor3 = Color3.fromRGB(245, 245, 255)
    keyTitle.TextSize = 32; keyTitle.Font = Enum.Font.GothamBlack
    keyTitle.ZIndex = 215; keyTitle.TextTransparency = 1
    keyTitle.Parent = keyCard

    local keyTitleGrad = Instance.new("UIGradient")
    keyTitleGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(114, 127, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(245, 245, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(88, 101, 242)),
    })
    keyTitleGrad.Parent = keyTitle

    Tween(keyTitle, {TextTransparency = 0}, 0.5)

    local keySubtitle = Instance.new("TextLabel")
    keySubtitle.Size = UDim2.new(1, 0, 0, 20)
    keySubtitle.Position = UDim2.new(0, 0, 0, 133)
    keySubtitle.BackgroundTransparency = 1
    keySubtitle.Text = "🔐 KEY VERIFICATION SYSTEM"
    keySubtitle.TextColor3 = Color3.fromRGB(88, 101, 242)
    keySubtitle.TextSize = 12; keySubtitle.Font = Enum.Font.GothamBold
    keySubtitle.ZIndex = 215; keySubtitle.TextTransparency = 1
    keySubtitle.Parent = keyCard
    Tween(keySubtitle, {TextTransparency = 0}, 0.5)

    local keyDesc = Instance.new("TextLabel")
    keyDesc.Size = UDim2.new(0.85, 0, 0, 30)
    keyDesc.Position = UDim2.new(0.075, 0, 0, 158)
    keyDesc.BackgroundTransparency = 1
    keyDesc.Text = "Wpisz klucz dostępu lub pobierz go z naszego Discorda."
    keyDesc.TextColor3 = Color3.fromRGB(148, 155, 170)
    keyDesc.TextSize = 10; keyDesc.Font = Enum.Font.Gotham
    keyDesc.TextWrapped = true; keyDesc.ZIndex = 215; keyDesc.TextTransparency = 1
    keyDesc.Parent = keyCard
    Tween(keyDesc, {TextTransparency = 0}, 0.5)

    -- Input field
    local inputContainer = Instance.new("Frame")
    inputContainer.Size = UDim2.new(0.85, 0, 0, 44)
    inputContainer.Position = UDim2.new(0.075, 0, 0, 198)
    inputContainer.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
    inputContainer.ZIndex = 215; inputContainer.Parent = keyCard
    CreateCorner(inputContainer, 10)
    CreateStroke(inputContainer, Color3.fromRGB(52, 52, 78), 1, 0.3)

    local inputIcon = Instance.new("TextLabel")
    inputIcon.Size = UDim2.new(0, 35, 1, 0)
    inputIcon.Position = UDim2.new(0, 5, 0, 0)
    inputIcon.BackgroundTransparency = 1; inputIcon.Text = "🔑"
    inputIcon.TextSize = 16; inputIcon.ZIndex = 216
    inputIcon.Parent = inputContainer

    local keyInput = Instance.new("TextBox")
    keyInput.Size = UDim2.new(1, -50, 1, 0)
    keyInput.Position = UDim2.new(0, 40, 0, 0)
    keyInput.BackgroundTransparency = 1; keyInput.Text = ""
    keyInput.PlaceholderText = "Wpisz klucz dostępu..."
    keyInput.TextColor3 = Color3.fromRGB(245, 245, 255)
    keyInput.PlaceholderColor3 = Color3.fromRGB(88, 94, 108)
    keyInput.TextSize = 11; keyInput.Font = Enum.Font.GothamBold
    keyInput.ClearTextOnFocus = false; keyInput.ZIndex = 216
    keyInput.Parent = inputContainer
    CreatePadding(keyInput, 0, 0, 4, 8)

    keyInput.Focused:Connect(function()
        Tween(inputContainer, {BackgroundColor3 = Color3.fromRGB(18, 18, 35)}, 0.2)
        local stroke = inputContainer:FindFirstChildOfClass("UIStroke")
        if stroke then Tween(stroke, {Color = Color3.fromRGB(88, 101, 242), Transparency = 0}, 0.2) end
    end)
    keyInput.FocusLost:Connect(function()
        Tween(inputContainer, {BackgroundColor3 = Color3.fromRGB(12, 12, 20)}, 0.2)
        local stroke = inputContainer:FindFirstChildOfClass("UIStroke")
        if stroke then Tween(stroke, {Color = Color3.fromRGB(52, 52, 78), Transparency = 0.3}, 0.2) end
    end)

    -- Status label
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0.85, 0, 0, 20)
    statusLabel.Position = UDim2.new(0.075, 0, 0, 248)
    statusLabel.BackgroundTransparency = 1; statusLabel.Text = ""
    statusLabel.TextColor3 = Color3.fromRGB(237, 66, 69)
    statusLabel.TextSize = 10; statusLabel.Font = Enum.Font.GothamBold
    statusLabel.ZIndex = 215; statusLabel.Parent = keyCard

    -- === VERIFY BUTTON ===
    local verifyBtn = Instance.new("TextButton")
    verifyBtn.Size = UDim2.new(0.85, 0, 0, 42)
    verifyBtn.Position = UDim2.new(0.075, 0, 0, 273)
    verifyBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    verifyBtn.Text = ""; verifyBtn.ZIndex = 215
    verifyBtn.ClipsDescendants = true; verifyBtn.Parent = keyCard
    CreateCorner(verifyBtn, 10)
    CreateGradient(verifyBtn, Color3.fromRGB(88, 101, 242), Color3.fromRGB(114, 127, 255), 0)

    local verifyText = Instance.new("TextLabel")
    verifyText.Size = UDim2.new(1, 0, 1, 0)
    verifyText.BackgroundTransparency = 1
    verifyText.Text = "🔓 WERYFIKUJ KLUCZ"
    verifyText.TextColor3 = Color3.fromRGB(245, 245, 255)
    verifyText.TextSize = 14; verifyText.Font = Enum.Font.GothamBold
    verifyText.ZIndex = 216; verifyText.Parent = verifyBtn

    local btnGlow = Instance.new("Frame")
    btnGlow.Size = UDim2.new(1, 6, 1, 6)
    btnGlow.Position = UDim2.new(0, -3, 0, -3)
    btnGlow.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    btnGlow.BackgroundTransparency = 0.8; btnGlow.ZIndex = 214
    btnGlow.Parent = verifyBtn
    CreateCorner(btnGlow, 12)

    spawn(function()
        while btnGlow and btnGlow.Parent do
            Tween(btnGlow, {BackgroundTransparency = 0.6}, 1.5, Enum.EasingStyle.Sine)
            wait(1.5)
            Tween(btnGlow, {BackgroundTransparency = 0.85}, 1.5, Enum.EasingStyle.Sine)
            wait(1.5)
        end
    end)

    verifyBtn.MouseEnter:Connect(function()
        Tween(verifyBtn, {Size = UDim2.new(0.87, 0, 0, 44), Position = UDim2.new(0.065, 0, 0, 272)}, 0.15, Enum.EasingStyle.Back)
    end)
    verifyBtn.MouseLeave:Connect(function()
        Tween(verifyBtn, {Size = UDim2.new(0.85, 0, 0, 42), Position = UDim2.new(0.075, 0, 0, 273)}, 0.15)
    end)

    -- === GET KEY BUTTON (copies Discord link) ===
    local getKeyBtn = Instance.new("TextButton")
    getKeyBtn.Size = UDim2.new(0.85, 0, 0, 38)
    getKeyBtn.Position = UDim2.new(0.075, 0, 0, 322)
    getKeyBtn.BackgroundColor3 = Color3.fromRGB(87, 242, 135)
    getKeyBtn.Text = ""; getKeyBtn.ZIndex = 215
    getKeyBtn.ClipsDescendants = true; getKeyBtn.Parent = keyCard
    CreateCorner(getKeyBtn, 10)
    CreateGradient(getKeyBtn, Color3.fromRGB(87, 242, 135), Color3.fromRGB(50, 200, 100), 0)

    local getKeyText = Instance.new("TextLabel")
    getKeyText.Size = UDim2.new(1, 0, 1, 0)
    getKeyText.BackgroundTransparency = 1
    getKeyText.Text = "🔗 GET KEY (Kopiuj link Discord)"
    getKeyText.TextColor3 = Color3.fromRGB(0, 40, 20)
    getKeyText.TextSize = 13; getKeyText.Font = Enum.Font.GothamBold
    getKeyText.ZIndex = 216; getKeyText.Parent = getKeyBtn

    getKeyBtn.MouseEnter:Connect(function()
        Tween(getKeyBtn, {Size = UDim2.new(0.87, 0, 0, 40), Position = UDim2.new(0.065, 0, 0, 321)}, 0.15, Enum.EasingStyle.Back)
    end)
    getKeyBtn.MouseLeave:Connect(function()
        Tween(getKeyBtn, {Size = UDim2.new(0.85, 0, 0, 38), Position = UDim2.new(0.075, 0, 0, 322)}, 0.15)
    end)

    getKeyBtn.MouseButton1Click:Connect(function()
        RippleEffect(getKeyBtn, Mouse.X, Mouse.Y)
        -- Copy Discord link to clipboard
        if setclipboard then
            setclipboard(DiscordLink)
            getKeyText.Text = "✅ Skopiowano link do schowka!"
            statusLabel.Text = "📋 Link skopiowany: " .. DiscordLink
            statusLabel.TextColor3 = Color3.fromRGB(87, 242, 135)
            wait(2)
            getKeyText.Text = "🔗 GET KEY (Kopiuj link Discord)"
        elseif pcall(function() toclipboard(DiscordLink) end) then
            getKeyText.Text = "✅ Skopiowano link do schowka!"
            statusLabel.Text = "📋 Link skopiowany: " .. DiscordLink
            statusLabel.TextColor3 = Color3.fromRGB(87, 242, 135)
            wait(2)
            getKeyText.Text = "🔗 GET KEY (Kopiuj link Discord)"
        else
            statusLabel.Text = "📋 Discord: " .. DiscordLink
            statusLabel.TextColor3 = Color3.fromRGB(254, 231, 92)
        end
    end)

    -- Remember key checkbox
    local rememberFrame = Instance.new("Frame")
    rememberFrame.Size = UDim2.new(0.85, 0, 0, 28)
    rememberFrame.Position = UDim2.new(0.075, 0, 0, 368)
    rememberFrame.BackgroundTransparency = 1; rememberFrame.ZIndex = 215
    rememberFrame.Parent = keyCard

    local rememberCheck = Instance.new("Frame")
    rememberCheck.Size = UDim2.new(0, 18, 0, 18)
    rememberCheck.Position = UDim2.new(0, 0, 0.5, -9)
    rememberCheck.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    rememberCheck.ZIndex = 216; rememberCheck.Parent = rememberFrame
    CreateCorner(rememberCheck, 4)
    CreateStroke(rememberCheck, Color3.fromRGB(88, 101, 242), 1, 0.5)

    local checkMark = Instance.new("TextLabel")
    checkMark.Size = UDim2.new(1, 0, 1, 0)
    checkMark.BackgroundTransparency = 1; checkMark.Text = "✓"
    checkMark.TextColor3 = Color3.fromRGB(245, 245, 255)
    checkMark.TextSize = 12; checkMark.Font = Enum.Font.GothamBold
    checkMark.ZIndex = 217; checkMark.Parent = rememberCheck

    local rememberLabel = Instance.new("TextLabel")
    rememberLabel.Size = UDim2.new(1, -28, 1, 0)
    rememberLabel.Position = UDim2.new(0, 25, 0, 0)
    rememberLabel.BackgroundTransparency = 1; rememberLabel.Text = "Zapamiętaj klucz"
    rememberLabel.TextColor3 = Color3.fromRGB(148, 155, 170)
    rememberLabel.TextSize = 10; rememberLabel.Font = Enum.Font.Gotham
    rememberLabel.TextXAlignment = Enum.TextXAlignment.Left
    rememberLabel.ZIndex = 216; rememberLabel.Parent = rememberFrame

    local rememberState = true

    local rememberBtn = Instance.new("TextButton")
    rememberBtn.Size = UDim2.new(1, 0, 1, 0)
    rememberBtn.BackgroundTransparency = 1; rememberBtn.Text = ""
    rememberBtn.ZIndex = 218; rememberBtn.Parent = rememberFrame
    rememberBtn.MouseButton1Click:Connect(function()
        rememberState = not rememberState
        checkMark.Text = rememberState and "✓" or ""
        Tween(rememberCheck, {BackgroundColor3 = rememberState and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(48, 48, 68)}, 0.2)
    end)

    -- Attempts
    local attempts = 0
    local maxAttempts = 5
    local cooldown = false

    local attemptsLabel = Instance.new("TextLabel")
    attemptsLabel.Size = UDim2.new(0.85, 0, 0, 15)
    attemptsLabel.Position = UDim2.new(0.075, 0, 0, 400)
    attemptsLabel.BackgroundTransparency = 1
    attemptsLabel.Text = "Próby: 0/" .. maxAttempts
    attemptsLabel.TextColor3 = Color3.fromRGB(88, 94, 108)
    attemptsLabel.TextSize = 9; attemptsLabel.Font = Enum.Font.Gotham
    attemptsLabel.ZIndex = 215; attemptsLabel.Parent = keyCard

    -- Info
    local infoFrame = Instance.new("Frame")
    infoFrame.Size = UDim2.new(0.85, 0, 0, 50)
    infoFrame.Position = UDim2.new(0.075, 0, 0, 420)
    infoFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 42)
    infoFrame.BackgroundTransparency = 0.3; infoFrame.ZIndex = 215
    infoFrame.Parent = keyCard
    CreateCorner(infoFrame, 8)

    local infoText = Instance.new("TextLabel")
    infoText.Size = UDim2.new(1, -16, 1, 0)
    infoText.Position = UDim2.new(0, 8, 0, 0)
    infoText.BackgroundTransparency = 1
    infoText.Text = "🔐 Klucze Owner: pełne uprawnienia + RGB\n🔑 Klucz Player: standardowy dostęp\n🔗 Dołącz na Discord po klucz!"
    infoText.TextColor3 = Color3.fromRGB(88, 94, 108)
    infoText.TextSize = 9; infoText.Font = Enum.Font.Gotham
    infoText.TextWrapped = true; infoText.TextXAlignment = Enum.TextXAlignment.Left
    infoText.ZIndex = 216; infoText.Parent = infoFrame

    -- Discord link at bottom
    local dcLabel = Instance.new("TextLabel")
    dcLabel.Size = UDim2.new(1, 0, 0, 18)
    dcLabel.Position = UDim2.new(0, 0, 1, -40)
    dcLabel.BackgroundTransparency = 1
    dcLabel.Text = "🔗 Discord: " .. DiscordLink
    dcLabel.TextColor3 = Color3.fromRGB(88, 101, 242)
    dcLabel.TextSize = 10; dcLabel.Font = Enum.Font.GothamBold
    dcLabel.ZIndex = 215; dcLabel.Parent = keyCard

    local credits = Instance.new("TextLabel")
    credits.Size = UDim2.new(1, 0, 0, 15)
    credits.Position = UDim2.new(0, 0, 1, -20)
    credits.BackgroundTransparency = 1
    credits.Text = "OnyxHub © 2025 • Ventreeexx & KitsuneeO"
    credits.TextColor3 = Color3.fromRGB(48, 48, 68)
    credits.TextSize = 8; credits.Font = Enum.Font.Gotham
    credits.ZIndex = 215; credits.Parent = keyCard

    -- === VERIFY LOGIC ===
    local function DoVerify()
        if cooldown then
            statusLabel.Text = "⏳ Poczekaj przed kolejną próbą..."
            statusLabel.TextColor3 = Color3.fromRGB(254, 231, 92)
            return
        end

        local inputKey = keyInput.Text
        if inputKey == "" then
            statusLabel.Text = "❌ Wpisz klucz!"
            Tween(statusLabel, {TextColor3 = Color3.fromRGB(237, 66, 69)}, 0.2)
            -- Shake
            for _, offset in ipairs({8, -8, 4, -4, 0}) do
                Tween(inputContainer, {Position = UDim2.new(0.075, offset, 0, 198)}, 0.04)
                wait(0.04)
            end
            return
        end

        local role = VerifyKey(inputKey)
        if role then
            UserRole = role; KeyVerified = true
            if rememberState then SaveKey(inputKey) end

            statusLabel.Text = "✅ Klucz prawidłowy! Rola: " .. role:upper()
            statusLabel.TextColor3 = Color3.fromRGB(87, 242, 135)
            Tween(inputContainer, {BackgroundColor3 = Color3.fromRGB(20, 60, 30)}, 0.3)
            lockIcon.Text = "🔓"
            Tween(lockDiamond, {BackgroundColor3 = Color3.fromRGB(87, 242, 135)}, 0.3)
            verifyText.Text = "✅ ZWERYFIKOWANO • " .. role:upper()
            Tween(verifyBtn, {BackgroundColor3 = Color3.fromRGB(87, 242, 135)}, 0.3)

            wait(1.2)

            local flash = Instance.new("Frame")
            flash.Size = UDim2.new(1, 0, 1, 0)
            flash.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
            flash.BackgroundTransparency = 1; flash.ZIndex = 250
            flash.Parent = keyBg
            Tween(flash, {BackgroundTransparency = 0.5}, 0.2)
            wait(0.2)
            Tween(flash, {BackgroundTransparency = 1}, 0.3)
            Tween(keyCard, {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1}, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            Tween(keyBg, {BackgroundTransparency = 1}, 0.6)

            for _, child in pairs(particleHolder:GetChildren()) do
                if child:IsA("Frame") then Tween(child, {BackgroundTransparency = 1}, 0.4) end
            end

            wait(0.7)
            KeyGui:Destroy()
            callback()
        else
            attempts = attempts + 1
            attemptsLabel.Text = "Próby: " .. attempts .. "/" .. maxAttempts

            if attempts >= maxAttempts then
                statusLabel.Text = "🚫 Zbyt wiele prób! Zablokowano na 30s"
                statusLabel.TextColor3 = Color3.fromRGB(237, 66, 69)
                cooldown = true; verifyBtn.Active = false
                verifyText.Text = "🔒 ZABLOKOWANE"
                Tween(verifyBtn, {BackgroundColor3 = Color3.fromRGB(60, 20, 20)}, 0.3)

                spawn(function()
                    for i = 30, 0, -1 do
                        if not keyCard or not keyCard.Parent then return end
                        statusLabel.Text = "🚫 Zablokowano! Odczekaj: " .. i .. "s"
                        wait(1)
                    end
                    cooldown = false; attempts = 0
                    attemptsLabel.Text = "Próby: 0/" .. maxAttempts
                    statusLabel.Text = "Spróbuj ponownie"
                    statusLabel.TextColor3 = Color3.fromRGB(148, 155, 170)
                    verifyBtn.Active = true
                    verifyText.Text = "🔓 WERYFIKUJ KLUCZ"
                    Tween(verifyBtn, {BackgroundColor3 = Color3.fromRGB(88, 101, 242)}, 0.3)
                end)
            else
                statusLabel.Text = "❌ Nieprawidłowy klucz! (" .. (maxAttempts - attempts) .. " prób)"
                statusLabel.TextColor3 = Color3.fromRGB(237, 66, 69)
                -- Shake
                for _, offset in ipairs({10, -10, 6, -6, 3, -3, 0}) do
                    Tween(inputContainer, {Position = UDim2.new(0.075, offset, 0, 198)}, 0.04)
                    wait(0.04)
                end
                local iStroke = inputContainer:FindFirstChildOfClass("UIStroke")
                if iStroke then
                    Tween(iStroke, {Color = Color3.fromRGB(237, 66, 69), Transparency = 0}, 0.1)
                    wait(0.5)
                    Tween(iStroke, {Color = Color3.fromRGB(52, 52, 78), Transparency = 0.3}, 0.3)
                end
                cooldown = true; wait(1.5); cooldown = false
            end
        end
    end

    verifyBtn.MouseButton1Click:Connect(function()
        RippleEffect(verifyBtn, Mouse.X, Mouse.Y)
        DoVerify()
    end)

    keyInput.FocusLost:Connect(function(enterPressed)
        if enterPressed then DoVerify() end
    end)
end

-- ================================================================
-- === LOADING SCREEN ===
-- ================================================================
local function ShowLoadingScreen()
    local loadFrame = Instance.new("Frame")
    loadFrame.Name = "LoadingScreen"
    loadFrame.Size = UDim2.new(1, 0, 1, 0)
    loadFrame.BackgroundColor3 = Colors.LoadingBg
    loadFrame.BorderSizePixel = 0; loadFrame.ZIndex = 100
    loadFrame.Parent = ScreenGui
    CreateGradient(loadFrame, Color3.fromRGB(6, 6, 20), Color3.fromRGB(15, 10, 35), 135)

    -- Particles
    local pc = Instance.new("Frame")
    pc.Size = UDim2.new(1,0,1,0); pc.BackgroundTransparency = 1
    pc.ZIndex = 102; pc.ClipsDescendants = true; pc.Parent = loadFrame
    for i = 1, 30 do
        local p = Instance.new("Frame")
        local s = math.random(2,6)
        p.Size = UDim2.new(0,s,0,s)
        p.Position = UDim2.new(math.random()*1.2-0.1,0,math.random()*1.2-0.1,0)
        p.BackgroundColor3 = i%3==0 and Colors.Primary or Colors.PrimaryGlow
        p.BackgroundTransparency = math.random(50,85)/100
        p.ZIndex = 102; p.BorderSizePixel = 0; p.Parent = pc
        CreateCorner(p, 100)
        spawn(function()
            while p and p.Parent do
                Tween(p, {Position=UDim2.new(math.random()*1.2-0.1,0,math.random()*1.2-0.1,0),BackgroundTransparency=math.random(40,90)/100}, math.random(40,80)/10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                wait(math.random(40,80)/10)
            end
        end)
    end

    -- Diamond
    local dc = Instance.new("Frame")
    dc.Size = UDim2.new(0,80,0,80); dc.Position = UDim2.new(0.5,-40,0.34,-40)
    dc.BackgroundTransparency = 1; dc.ZIndex = 105; dc.Rotation = 45; dc.Parent = loadFrame

    local d = Instance.new("Frame")
    d.Size = UDim2.new(0,0,0,0); d.Position = UDim2.new(0.5,0,0.5,0)
    d.AnchorPoint = Vector2.new(0.5,0.5); d.BackgroundColor3 = Colors.Primary
    d.ZIndex = 106; d.Parent = dc
    CreateCorner(d, 12); CreateStroke(d, Colors.PrimaryGlow, 2, 0.2)

    Tween(d, {Size = UDim2.new(1,0,1,0)}, 0.8, Enum.EasingStyle.Back)
    wait(0.3)

    spawn(function()
        while dc and dc.Parent do
            Tween(dc, {Rotation = dc.Rotation + 360}, 6, Enum.EasingStyle.Linear)
            wait(6)
        end
    end)

    local roleText = UserRole == "Owner" and "OWNER ACCESS 👑" or "PLAYER ACCESS 🔑"

    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.new(0,400,0,70); logo.Position = UDim2.new(0.5,-200,0.48,0)
    logo.BackgroundTransparency = 1; logo.Text = "ONYX HUB"
    logo.TextColor3 = Colors.Text; logo.TextSize = 52
    logo.Font = Enum.Font.GothamBlack; logo.TextTransparency = 1
    logo.ZIndex = 108; logo.Parent = loadFrame

    local lg = Instance.new("UIGradient")
    lg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Colors.PrimaryGlow),
        ColorSequenceKeypoint.new(0.5, Colors.Text),
        ColorSequenceKeypoint.new(1, Colors.Primary),
    })
    lg.Parent = logo

    local ver = Instance.new("TextLabel")
    ver.Size = UDim2.new(0,300,0,25); ver.Position = UDim2.new(0.5,-150,0.48,60)
    ver.BackgroundTransparency = 1; ver.Text = "v3.1 PREMIUM • " .. roleText
    ver.TextColor3 = UserRole == "Owner" and Colors.Accent or Colors.Secondary
    ver.TextSize = 14; ver.Font = Enum.Font.GothamBold
    ver.TextTransparency = 1; ver.ZIndex = 108; ver.Parent = loadFrame

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(0,400,0,20); sub.Position = UDim2.new(0.5,-200,0.48,85)
    sub.BackgroundTransparency = 1; sub.Text = "by Ventreeexx & KitsuneeO"
    sub.TextColor3 = Colors.TextMuted; sub.TextSize = 12; sub.Font = Enum.Font.Gotham
    sub.TextTransparency = 1; sub.ZIndex = 108; sub.Parent = loadFrame

    -- Loading bar
    local lbc = Instance.new("Frame")
    lbc.Size = UDim2.new(0,400,0,6); lbc.Position = UDim2.new(0.5,-200,0.62,0)
    lbc.BackgroundColor3 = Colors.Surface; lbc.BackgroundTransparency = 0.3
    lbc.ZIndex = 108; lbc.Parent = loadFrame
    CreateCorner(lbc, 3)

    local lbf = Instance.new("Frame")
    lbf.Size = UDim2.new(0,0,1,0); lbf.BackgroundColor3 = Colors.Primary
    lbf.ZIndex = 109; lbf.Parent = lbc
    CreateCorner(lbf, 3)
    CreateGradient(lbf, Colors.Primary, Colors.PrimaryGlow, 0)

    local pct = Instance.new("TextLabel")
    pct.Size = UDim2.new(0,100,0,20); pct.Position = UDim2.new(0.5,160,0.62,-22)
    pct.BackgroundTransparency = 1; pct.Text = "0%"; pct.TextColor3 = Colors.Primary
    pct.TextSize = 13; pct.Font = Enum.Font.GothamBold; pct.TextTransparency = 1
    pct.TextXAlignment = Enum.TextXAlignment.Right; pct.ZIndex = 108; pct.Parent = loadFrame

    local stt = Instance.new("TextLabel")
    stt.Size = UDim2.new(0,400,0,20); stt.Position = UDim2.new(0.5,-200,0.62,14)
    stt.BackgroundTransparency = 1; stt.Text = "Przygotowywanie..."
    stt.TextColor3 = Colors.TextDim; stt.TextSize = 11; stt.Font = Enum.Font.Gotham
    stt.TextTransparency = 1; stt.ZIndex = 108; stt.Parent = loadFrame

    local cred = Instance.new("TextLabel")
    cred.Size = UDim2.new(1,0,0,30); cred.Position = UDim2.new(0,0,1,-40)
    cred.BackgroundTransparency = 1
    cred.Text = "OnyxHub © 2025 • Ventreeexx & KitsuneeO • discord.gg/2vfu98RMqg"
    cred.TextColor3 = Colors.TextMuted; cred.TextSize = 10; cred.Font = Enum.Font.Gotham
    cred.TextTransparency = 1; cred.ZIndex = 108; cred.Parent = loadFrame

    Tween(Blur, {Size = 30}, 1)
    wait(0.2)

    Tween(logo, {TextTransparency = 0}, 0.8)
    wait(0.15)
    Tween(ver, {TextTransparency = 0}, 0.6)
    wait(0.1)
    Tween(sub, {TextTransparency = 0}, 0.6)
    Tween(pct, {TextTransparency = 0}, 0.5)
    Tween(stt, {TextTransparency = 0}, 0.5)
    Tween(cred, {TextTransparency = 0}, 0.8)
    wait(0.2)

    local steps = {
        {0.08,"Weryfikacja exploita..."},{0.15,"Ładowanie modułów..."},{0.22,"Inicjalizacja Anti-Ban..."},
        {0.30,"Konfiguracja Fly System..."},{0.38,"Ładowanie ESP..."},{0.45,"Skanowanie wysp..."},
        {0.52,"Przygotowywanie Auto Farm..."},{0.60,"Konfiguracja Combat..."},{0.68,"Ładowanie Config..."},
        {0.75,"Budowanie GUI..."},{0.82,"Inicjalizacja Fruit Sniper..."},{0.88,"Ładowanie kolorów..."},
        {0.93,"Optymalizacja..."},{0.97,"Finalizacja..."},{1.00,"✓ Gotowe!"},
    }

    for _, step in ipairs(steps) do
        Tween(lbf, {Size = UDim2.new(step[1], 0, 1, 0)}, 0.35)
        pct.Text = math.floor(step[1]*100).."%"; stt.Text = step[2]
        wait(math.random(15,30)/100)
    end

    wait(0.3)
    stt.Text = "Witaj, " .. Player.Name .. "!"
    Tween(stt, {TextColor3 = Colors.Secondary}, 0.3)
    wait(0.8)

    -- Fade out
    for _, child in pairs(loadFrame:GetDescendants()) do
        if child:IsA("TextLabel") then Tween(child, {TextTransparency = 1}, 0.4)
        elseif child:IsA("Frame") then Tween(child, {BackgroundTransparency = 1}, 0.4)
        elseif child:IsA("ImageLabel") then Tween(child, {ImageTransparency = 1}, 0.4) end
    end
    Tween(loadFrame, {BackgroundTransparency = 1}, 0.6)
    wait(0.7); loadFrame:Destroy()
end

-- ================================================================
-- === BUILD MAIN GUI ===
-- ================================================================
local function BuildMainGUI()
    ShowLoadingScreen()

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0,0,0,0)
    MainFrame.Position = UDim2.new(0.5,0,0.5,0)
    MainFrame.AnchorPoint = Vector2.new(0.5,0.5)
    MainFrame.BackgroundColor3 = Colors.Background
    MainFrame.ClipsDescendants = true; MainFrame.ZIndex = 10
    MainFrame.Parent = ScreenGui
    CreateCorner(MainFrame, 14)
    CreateStroke(MainFrame, Colors.Border, 1, 0.2)
    CreateShadow(MainFrame, 60, 0.35)

    local topGlow = Instance.new("Frame")
    topGlow.Size = UDim2.new(1,0,0,3); topGlow.BackgroundColor3 = Colors.Primary
    topGlow.ZIndex = 20; topGlow.Parent = MainFrame
    CreateCorner(topGlow, 14)
    CreateGradient(topGlow, Colors.Primary, Colors.PrimaryGlow, 0)

    Tween(MainFrame, {Size = UDim2.new(0,720,0,500)}, 0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    wait(0.35)

    -- Sidebar
    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0,60,1,0); Sidebar.BackgroundColor3 = Colors.Surface
    Sidebar.ZIndex = 12; Sidebar.Parent = MainFrame
    CreateCorner(Sidebar, 14)

    local SidebarSep = Instance.new("Frame")
    SidebarSep.Size = UDim2.new(0,1,0.88,0); SidebarSep.Position = UDim2.new(1,0,0.06,0)
    SidebarSep.BackgroundColor3 = Colors.Border; SidebarSep.BackgroundTransparency = 0.4
    SidebarSep.ZIndex = 13; SidebarSep.BorderSizePixel = 0; SidebarSep.Parent = Sidebar

    local LogoFrame = Instance.new("Frame")
    LogoFrame.Size = UDim2.new(0,36,0,36); LogoFrame.Position = UDim2.new(0.5,-18,0,10)
    LogoFrame.BackgroundColor3 = Colors.Primary; LogoFrame.ZIndex = 14
    LogoFrame.Rotation = 45; LogoFrame.Parent = Sidebar
    CreateCorner(LogoFrame, 8)

    local LogoInner = Instance.new("TextLabel")
    LogoInner.Size = UDim2.new(1,0,1,0); LogoInner.BackgroundTransparency = 1
    LogoInner.Text = "O"; LogoInner.TextColor3 = Colors.Text; LogoInner.TextSize = 18
    LogoInner.Font = Enum.Font.GothamBlack; LogoInner.Rotation = -45
    LogoInner.ZIndex = 15; LogoInner.Parent = LogoFrame

    local tabs = {
        {Icon = "🏠", Name = "Main"},
        {Icon = "🌾", Name = "Farm"},
        {Icon = "⚔️", Name = "Combat"},
        {Icon = "📍", Name = "Teleport"},
        {Icon = "👁️", Name = "ESP"},
        {Icon = "🔧", Name = "Misc"},
        {Icon = "🎨", Name = "Colors"},
        {Icon = "💾", Name = "Config"},
        {Icon = "👑", Name = "Owners"},
    }

    local TabButtons = {}
    local TabPages = {}
    local ActiveTab = nil

    local TabButtonContainer = Instance.new("Frame")
    TabButtonContainer.Size = UDim2.new(1,0,1,-65)
    TabButtonContainer.Position = UDim2.new(0,0,0,55)
    TabButtonContainer.BackgroundTransparency = 1; TabButtonContainer.ZIndex = 14
    TabButtonContainer.Parent = Sidebar

    local TabLayout = Instance.new("UIListLayout")
    TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    TabLayout.Padding = UDim.new(0,2); TabLayout.Parent = TabButtonContainer

    local TabIndicator = Instance.new("Frame")
    TabIndicator.Size = UDim2.new(0,3,0,30)
    TabIndicator.Position = UDim2.new(0,0,0,60)
    TabIndicator.BackgroundColor3 = Colors.Primary; TabIndicator.ZIndex = 16
    TabIndicator.Parent = Sidebar
    CreateCorner(TabIndicator, 2)

    -- Content Area
    local ContentArea = Instance.new("Frame")
    ContentArea.Size = UDim2.new(1,-65,1,-8)
    ContentArea.Position = UDim2.new(0,65,0,4)
    ContentArea.BackgroundTransparency = 1; ContentArea.ZIndex = 12
    ContentArea.ClipsDescendants = true; ContentArea.Parent = MainFrame

    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1,0,0,44)
    Header.BackgroundTransparency = 1; Header.ZIndex = 13
    Header.Parent = ContentArea

    local HeaderTitle = Instance.new("TextLabel")
    HeaderTitle.Size = UDim2.new(0.5,0,1,0)
    HeaderTitle.Position = UDim2.new(0,10,0,0)
    HeaderTitle.BackgroundTransparency = 1; HeaderTitle.Text = "🏠 Main"
    HeaderTitle.TextColor3 = Colors.Text; HeaderTitle.TextSize = 18
    HeaderTitle.Font = Enum.Font.GothamBold
    HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
    HeaderTitle.ZIndex = 14; HeaderTitle.Parent = Header

    local roleBadge = Instance.new("TextLabel")
    roleBadge.Size = UDim2.new(0,70,0,20)
    roleBadge.Position = UDim2.new(0,10,1,-24)
    roleBadge.BackgroundColor3 = UserRole == "Owner" and Colors.Accent or Colors.Secondary
    roleBadge.BackgroundTransparency = 0.15
    roleBadge.Text = UserRole == "Owner" and "👑 OWNER" or "🔑 PLAYER"
    roleBadge.TextColor3 = UserRole == "Owner" and Color3.fromRGB(40,30,0) or Color3.fromRGB(0,40,20)
    roleBadge.TextSize = 8; roleBadge.Font = Enum.Font.GothamBlack
    roleBadge.ZIndex = 14; roleBadge.Parent = Header
    CreateCorner(roleBadge, 4)

    local function CreateWindowBtn(pos, text, hoverColor)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0,30,0,30); btn.Position = pos
        btn.BackgroundColor3 = Colors.Card; btn.BackgroundTransparency = 0.3
        btn.Text = text; btn.TextColor3 = Colors.TextDim
        btn.TextSize = 13; btn.Font = Enum.Font.GothamBold; btn.ZIndex = 15
        btn.Parent = Header; CreateCorner(btn, 7)
        btn.MouseEnter:Connect(function()
            Tween(btn, {BackgroundColor3 = hoverColor, TextColor3 = Colors.Text, BackgroundTransparency = 0}, 0.2)
        end)
        btn.MouseLeave:Connect(function()
            Tween(btn, {BackgroundColor3 = Colors.Card, TextColor3 = Colors.TextDim, BackgroundTransparency = 0.3}, 0.2)
        end)
        return btn
    end

    local CloseBtn = CreateWindowBtn(UDim2.new(1,-38,0,7), "✕", Colors.Danger)
    local MinBtn = CreateWindowBtn(UDim2.new(1,-72,0,7), "─", Colors.Accent)

    local HeaderSep = Instance.new("Frame")
    HeaderSep.Size = UDim2.new(0.96,0,0,1); HeaderSep.Position = UDim2.new(0.02,0,1,0)
    HeaderSep.BackgroundColor3 = Colors.Border; HeaderSep.BackgroundTransparency = 0.4
    HeaderSep.ZIndex = 13; HeaderSep.BorderSizePixel = 0; HeaderSep.Parent = Header

    -- === ELEMENT BUILDERS ===
    local function CreateTabPage(name)
        local page = Instance.new("ScrollingFrame")
        page.Name = name; page.Size = UDim2.new(1,0,1,-48)
        page.Position = UDim2.new(0,0,0,48)
        page.BackgroundTransparency = 1; page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = Colors.Primary; page.ScrollBarImageTransparency = 0.3
        page.BorderSizePixel = 0; page.CanvasSize = UDim2.new(0,0,0,0)
        page.ZIndex = 13; page.Visible = false; page.Parent = ContentArea
        local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0,5); layout.Parent = page
        CreatePadding(page, 6, 10, 8, 8)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            page.CanvasSize = UDim2.new(0,0,0, layout.AbsoluteContentSize.Y + 24)
        end)
        TabPages[name] = page; return page
    end

    local function CreateSection(page, title)
        local sec = Instance.new("Frame"); sec.Size = UDim2.new(1,0,0,24)
        sec.BackgroundTransparency = 1; sec.ZIndex = 14; sec.Parent = page
        local line = Instance.new("Frame"); line.Size = UDim2.new(0,3,0,14)
        line.Position = UDim2.new(0,2,0.5,-7); line.BackgroundColor3 = Colors.Primary
        line.ZIndex = 15; line.Parent = sec; CreateCorner(line, 2)
        local label = Instance.new("TextLabel"); label.Size = UDim2.new(1,-14,1,0)
        label.Position = UDim2.new(0,12,0,0); label.BackgroundTransparency = 1
        label.Text = title:upper(); label.TextColor3 = Colors.TextMuted
        label.TextSize = 10; label.Font = Enum.Font.GothamBold
        label.TextXAlignment = Enum.TextXAlignment.Left; label.ZIndex = 15; label.Parent = sec
    end

    local function CreateToggle(page, title, default, callback)
        local tf = Instance.new("Frame"); tf.Size = UDim2.new(1,0,0,40)
        tf.BackgroundColor3 = Colors.Card; tf.BackgroundTransparency = 0.1
        tf.ZIndex = 14; tf.Parent = page; CreateCorner(tf, 8); CreateStroke(tf, Colors.Border, 1, 0.6)

        local tl = Instance.new("TextLabel"); tl.Size = UDim2.new(1,-65,1,0)
        tl.Position = UDim2.new(0,14,0,0); tl.BackgroundTransparency = 1; tl.Text = title
        tl.TextColor3 = Colors.Text; tl.TextSize = 12; tl.Font = Enum.Font.Gotham
        tl.TextXAlignment = Enum.TextXAlignment.Left; tl.TextTruncate = Enum.TextTruncate.AtEnd
        tl.ZIndex = 15; tl.Parent = tf

        local tbg = Instance.new("Frame"); tbg.Size = UDim2.new(0,42,0,22)
        tbg.Position = UDim2.new(1,-54,0.5,-11)
        tbg.BackgroundColor3 = default and Colors.ToggleOn or Colors.ToggleOff
        tbg.ZIndex = 16; tbg.Parent = tf; CreateCorner(tbg, 11)

        local tc = Instance.new("Frame"); tc.Size = UDim2.new(0,16,0,16)
        tc.Position = default and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
        tc.BackgroundColor3 = Colors.Text; tc.ZIndex = 17; tc.Parent = tbg; CreateCorner(tc, 8)

        local gl = Instance.new("Frame"); gl.Size = UDim2.new(1,4,1,4)
        gl.Position = UDim2.new(0,-2,0,-2); gl.BackgroundColor3 = Colors.PrimaryGlow
        gl.BackgroundTransparency = default and 0.7 or 1; gl.ZIndex = 15; gl.Parent = tbg; CreateCorner(gl, 13)

        local state = default or false
        local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1,0,1,0)
        btn.BackgroundTransparency = 1; btn.Text = ""; btn.ZIndex = 18; btn.Parent = tf

        btn.MouseButton1Click:Connect(function()
            state = not state
            Tween(tbg, {BackgroundColor3 = state and Colors.ToggleOn or Colors.ToggleOff}, 0.25)
            Tween(tc, {Position = state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)}, 0.25, Enum.EasingStyle.Back)
            Tween(gl, {BackgroundTransparency = state and 0.7 or 1}, 0.25)
            if callback then callback(state) end
        end)

        btn.MouseEnter:Connect(function() Tween(tf, {BackgroundColor3 = Colors.CardHover}, 0.15) end)
        btn.MouseLeave:Connect(function() Tween(tf, {BackgroundColor3 = Colors.Card}, 0.15) end)

        return {
            SetState = function(ns) state = ns
                Tween(tbg, {BackgroundColor3 = state and Colors.ToggleOn or Colors.ToggleOff}, 0.15)
                tc.Position = state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
                gl.BackgroundTransparency = state and 0.7 or 1
                if callback then callback(state) end
            end,
            GetState = function() return state end
        }
    end

    local function CreateButton(page, title, callback)
        local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1,0,0,36)
        btn.BackgroundColor3 = Colors.Card; btn.BackgroundTransparency = 0.1
        btn.Text = ""; btn.ZIndex = 14; btn.ClipsDescendants = true; btn.Parent = page
        CreateCorner(btn, 8); CreateStroke(btn, Colors.Border, 1, 0.6)

        local label = Instance.new("TextLabel"); label.Size = UDim2.new(1,-36,1,0)
        label.Position = UDim2.new(0,14,0,0); label.BackgroundTransparency = 1; label.Text = title
        label.TextColor3 = Colors.Text; label.TextSize = 12; label.Font = Enum.Font.Gotham
        label.TextXAlignment = Enum.TextXAlignment.Left; label.TextTruncate = Enum.TextTruncate.AtEnd
        label.ZIndex = 15; label.Parent = btn

        local arrow = Instance.new("TextLabel"); arrow.Size = UDim2.new(0,20,1,0)
        arrow.Position = UDim2.new(1,-28,0,0); arrow.BackgroundTransparency = 1; arrow.Text = "›"
        arrow.TextColor3 = Colors.TextMuted; arrow.TextSize = 18; arrow.Font = Enum.Font.GothamBold
        arrow.ZIndex = 15; arrow.Parent = btn

        btn.MouseButton1Click:Connect(function() RippleEffect(btn, Mouse.X, Mouse.Y); if callback then callback() end end)
        btn.MouseEnter:Connect(function() Tween(btn, {BackgroundColor3 = Colors.CardHover}, 0.15); Tween(arrow, {TextColor3 = Colors.Primary}, 0.15) end)
        btn.MouseLeave:Connect(function() Tween(btn, {BackgroundColor3 = Colors.Card}, 0.15); Tween(arrow, {TextColor3 = Colors.TextMuted}, 0.15) end)
        return btn
    end

    local function CreateSlider(page, title, min, max, default, callback)
        local sf = Instance.new("Frame"); sf.Size = UDim2.new(1,0,0,52)
        sf.BackgroundColor3 = Colors.Card; sf.BackgroundTransparency = 0.1
        sf.ZIndex = 14; sf.Parent = page; CreateCorner(sf, 8); CreateStroke(sf, Colors.Border, 1, 0.6)

        local tl = Instance.new("TextLabel"); tl.Size = UDim2.new(0.7,0,0,20)
        tl.Position = UDim2.new(0,14,0,4); tl.BackgroundTransparency = 1; tl.Text = title
        tl.TextColor3 = Colors.Text; tl.TextSize = 11; tl.Font = Enum.Font.Gotham
        tl.TextXAlignment = Enum.TextXAlignment.Left; tl.ZIndex = 15; tl.Parent = sf

        local vl = Instance.new("TextLabel"); vl.Size = UDim2.new(0.3,-14,0,20)
        vl.Position = UDim2.new(0.7,0,0,4); vl.BackgroundTransparency = 1; vl.Text = tostring(default)
        vl.TextColor3 = Colors.Primary; vl.TextSize = 12; vl.Font = Enum.Font.GothamBold
        vl.TextXAlignment = Enum.TextXAlignment.Right; vl.ZIndex = 15; vl.Parent = sf

        local sbg = Instance.new("Frame"); sbg.Size = UDim2.new(1,-28,0,6)
        sbg.Position = UDim2.new(0,14,0,34); sbg.BackgroundColor3 = Colors.Surface
        sbg.ZIndex = 15; sbg.Parent = sf; CreateCorner(sbg, 3)

        local sfl = Instance.new("Frame"); sfl.Size = UDim2.new((default-min)/(max-min),0,1,0)
        sfl.BackgroundColor3 = Colors.Primary; sfl.ZIndex = 16; sfl.Parent = sbg; CreateCorner(sfl, 3)

        local sk = Instance.new("Frame"); sk.Size = UDim2.new(0,14,0,14)
        sk.Position = UDim2.new((default-min)/(max-min),-7,0.5,-7)
        sk.BackgroundColor3 = Colors.Text; sk.ZIndex = 17; sk.Parent = sbg
        CreateCorner(sk, 7); CreateStroke(sk, Colors.Primary, 2, 0)

        local dragging = false
        local si = Instance.new("TextButton"); si.Size = UDim2.new(1,0,0,22)
        si.Position = UDim2.new(0,0,0,26); si.BackgroundTransparency = 1; si.Text = ""
        si.ZIndex = 18; si.Parent = sf

        si.MouseButton1Down:Connect(function() dragging = true end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end)
        RunService.RenderStepped:Connect(function()
            if dragging then
                local rel = math.clamp((Mouse.X - sbg.AbsolutePosition.X) / sbg.AbsoluteSize.X, 0, 1)
                local value = math.floor(min + (max-min) * rel)
                sfl.Size = UDim2.new(rel,0,1,0); sk.Position = UDim2.new(rel,-7,0.5,-7)
                vl.Text = tostring(value); if callback then callback(value) end
            end
        end)

        return {SetValue = function(v)
            local rel = (v-min)/(max-min)
            sfl.Size = UDim2.new(rel,0,1,0); sk.Position = UDim2.new(rel,-7,0.5,-7)
            vl.Text = tostring(v); if callback then callback(v) end
        end}
    end

    local function CreateDropdown(page, title, options, default, callback)
        local df = Instance.new("Frame"); df.Size = UDim2.new(1,0,0,40)
        df.BackgroundColor3 = Colors.Card; df.BackgroundTransparency = 0.1
        df.ZIndex = 14; df.ClipsDescendants = true; df.Parent = page
        CreateCorner(df, 8); CreateStroke(df, Colors.Border, 1, 0.6)

        local tl = Instance.new("TextLabel"); tl.Size = UDim2.new(0.45,0,0,40)
        tl.Position = UDim2.new(0,14,0,0); tl.BackgroundTransparency = 1; tl.Text = title
        tl.TextColor3 = Colors.Text; tl.TextSize = 11; tl.Font = Enum.Font.Gotham
        tl.TextXAlignment = Enum.TextXAlignment.Left; tl.ZIndex = 15; tl.Parent = df

        local sl = Instance.new("TextLabel"); sl.Size = UDim2.new(0.5,-14,0,40)
        sl.Position = UDim2.new(0.45,0,0,0); sl.BackgroundTransparency = 1
        sl.Text = default or (options[1] or ""); sl.TextColor3 = Colors.Primary
        sl.TextSize = 10; sl.Font = Enum.Font.GothamBold
        sl.TextXAlignment = Enum.TextXAlignment.Right; sl.TextTruncate = Enum.TextTruncate.AtEnd
        sl.ZIndex = 15; sl.Parent = df

        local ch = Instance.new("TextLabel"); ch.Size = UDim2.new(0,20,0,40)
        ch.Position = UDim2.new(1,-22,0,0); ch.BackgroundTransparency = 1; ch.Text = "▾"
        ch.TextColor3 = Colors.TextMuted; ch.TextSize = 14; ch.Font = Enum.Font.GothamBold
        ch.ZIndex = 15; ch.Parent = df

        local of = Instance.new("Frame"); of.Size = UDim2.new(1,-8,0,0)
        of.Position = UDim2.new(0,4,0,42); of.BackgroundTransparency = 1; of.ZIndex = 16; of.Parent = df
        local ol = Instance.new("UIListLayout"); ol.Padding = UDim.new(0,2); ol.Parent = of

        local expanded = false

        local function BuildOptions(opts)
            for _, c in pairs(of:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
            for _, opt in ipairs(opts) do
                local ob = Instance.new("TextButton"); ob.Size = UDim2.new(1,0,0,24)
                ob.BackgroundColor3 = Colors.Surface; ob.Text = opt; ob.TextColor3 = Colors.TextDim
                ob.TextSize = 10; ob.Font = Enum.Font.Gotham; ob.ZIndex = 17; ob.Parent = of
                CreateCorner(ob, 5)
                ob.MouseEnter:Connect(function() Tween(ob, {BackgroundColor3=Colors.Primary, TextColor3=Colors.Text}, 0.12) end)
                ob.MouseLeave:Connect(function() Tween(ob, {BackgroundColor3=Colors.Surface, TextColor3=Colors.TextDim}, 0.12) end)
                ob.MouseButton1Click:Connect(function()
                    sl.Text = opt; expanded = false
                    Tween(df, {Size = UDim2.new(1,0,0,40)}, 0.25, Enum.EasingStyle.Back)
                    Tween(ch, {Rotation = 0}, 0.2)
                    if callback then callback(opt) end
                end)
            end
        end
        BuildOptions(options)

        local eb = Instance.new("TextButton"); eb.Size = UDim2.new(1,0,0,40)
        eb.BackgroundTransparency = 1; eb.Text = ""; eb.ZIndex = 18; eb.Parent = df
        eb.MouseButton1Click:Connect(function()
            expanded = not expanded
            local h = expanded and (40 + #options * 26 + 6) or 40
            Tween(df, {Size = UDim2.new(1,0,0,math.min(h, 340))}, 0.25, Enum.EasingStyle.Back)
            Tween(ch, {Rotation = expanded and 180 or 0}, 0.2)
        end)

        return {
            GetSelected = function() return sl.Text end,
            SetSelected = function(v) sl.Text = v; if callback then callback(v) end end,
            Refresh = function(self, newOpts) options = newOpts; BuildOptions(newOpts) end
        }
    end

    -- === NOTIFICATION ===
    local NotifHolder = Instance.new("Frame")
    NotifHolder.Size = UDim2.new(0,300,1,0); NotifHolder.Position = UDim2.new(1,-310,0,0)
    NotifHolder.BackgroundTransparency = 1; NotifHolder.ZIndex = 50; NotifHolder.Parent = ScreenGui
    local NL = Instance.new("UIListLayout"); NL.VerticalAlignment = Enum.VerticalAlignment.Bottom
    NL.Padding = UDim.new(0,5); NL.Parent = NotifHolder; CreatePadding(NotifHolder, 0, 12, 0, 10)

    local function Notify(title, content, duration, color)
        local n = Instance.new("Frame"); n.Size = UDim2.new(1,0,0,0)
        n.BackgroundColor3 = Colors.Surface; n.BackgroundTransparency = 0.02
        n.ZIndex = 51; n.ClipsDescendants = true; n.Parent = NotifHolder
        CreateCorner(n, 10); CreateShadow(n, 20, 0.5); CreateStroke(n, Colors.Border, 1, 0.5)

        local ac = Instance.new("Frame"); ac.Size = UDim2.new(0,3,0.65,0)
        ac.Position = UDim2.new(0,8,0.175,0); ac.BackgroundColor3 = color or Colors.Primary
        ac.ZIndex = 53; ac.Parent = n; CreateCorner(ac, 2)

        local nt = Instance.new("TextLabel"); nt.Size = UDim2.new(1,-30,0,16)
        nt.Position = UDim2.new(0,20,0,10); nt.BackgroundTransparency = 1; nt.Text = title
        nt.TextColor3 = Colors.Text; nt.TextSize = 12; nt.Font = Enum.Font.GothamBold
        nt.TextXAlignment = Enum.TextXAlignment.Left; nt.ZIndex = 52; nt.Parent = n

        local nc = Instance.new("TextLabel"); nc.Size = UDim2.new(1,-30,0,28)
        nc.Position = UDim2.new(0,20,0,26); nc.BackgroundTransparency = 1; nc.Text = content
        nc.TextColor3 = Colors.TextDim; nc.TextSize = 10; nc.Font = Enum.Font.Gotham
        nc.TextXAlignment = Enum.TextXAlignment.Left; nc.TextWrapped = true
        nc.ZIndex = 52; nc.Parent = n

        Tween(n, {Size = UDim2.new(1,0,0,64)}, 0.35, Enum.EasingStyle.Back)
        task.delay(duration or 4, function()
            Tween(n, {Size = UDim2.new(1,0,0,0), BackgroundTransparency = 1}, 0.35)
            task.wait(0.35); pcall(function() n:Destroy() end)
        end)
    end

    -- ================================================================
    -- === TAB PAGES ===
    -- ================================================================

    -- MAIN
    local mainPage = CreateTabPage("Main")
    CreateSection(mainPage, "SYSTEM")
    CreateToggle(mainPage, "🛡️ Smooth Fly (Anti-Ban)", CurrentConfig.ForceSmoothFly, function(v)
        CurrentConfig.ForceSmoothFly = v
        Notify("Anti-Ban", v and "Aktywny" or "Wyłączony", 3, v and Colors.Secondary or Colors.Accent)
    end)
    CreateToggle(mainPage, "🗺️ Pathfinding Mode", CurrentConfig.UsePathfinding, function(v)
        CurrentConfig.UsePathfinding = v
        Notify("Pathfinding", v and "ON" or "OFF", 3)
    end)
    CreateButton(mainPage, "🔄 Reset BodyMovers", function()
        local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            for _, v in pairs(root:GetChildren()) do
                if v:IsA("BodyVelocity") or v:IsA("BodyGyro") then v:Destroy() end
            end
        end
        StopFly(); StopNavigation()
        Notify("Reset", "Wyczyszczono!", 2, Colors.Secondary)
    end)

    CreateSection(mainPage, "INFO")
    local infoFrame = Instance.new("Frame"); infoFrame.Size = UDim2.new(1,0,0,80)
    infoFrame.BackgroundColor3 = Colors.Card; infoFrame.BackgroundTransparency = 0.1
    infoFrame.ZIndex = 14; infoFrame.Parent = mainPage
    CreateCorner(infoFrame, 8); CreateStroke(infoFrame, Colors.Primary, 1, 0.4)
    local it = Instance.new("TextLabel"); it.Size = UDim2.new(1,-20,1,0)
    it.Position = UDim2.new(0,10,0,0); it.BackgroundTransparency = 1
    it.Text = "ONYX HUB v3.1 PREMIUM\nGracz: "..Player.Name.."\nRola: "..(UserRole or "Player").." "..(UserRole=="Owner" and "👑" or "🔑").."\nby Ventreeexx & KitsuneeO"
    it.TextColor3 = Colors.TextDim; it.TextSize = 10; it.Font = Enum.Font.Gotham
    it.TextXAlignment = Enum.TextXAlignment.Left; it.TextWrapped = true; it.ZIndex = 15; it.Parent = infoFrame

    -- FARM
    local farmPage = CreateTabPage("Farm")
    CreateSection(farmPage, "EKWIPUNEK")
    local weaponDD = CreateDropdown(farmPage, "⚔️ Broń", allWeapons, CurrentConfig.SelectedWeapon, function(v) CurrentConfig.SelectedWeapon = v end)
    local fruitDD = CreateDropdown(farmPage, "🍎 Owoc", allFruits, CurrentConfig.SelectedFruit, function(v) CurrentConfig.SelectedFruit = v end)
    local styleDD = CreateDropdown(farmPage, "🥋 Styl", allStyles, CurrentConfig.SelectedStyle, function(v) CurrentConfig.SelectedStyle = v end)

    CreateSection(farmPage, "AUTO FARM")
    CreateToggle(farmPage, "🌟 Auto Level Farm", false, function(v)
        getgenv().AutoLevelFarm = v
        Notify("Farm", v and "Auto Level ON!" or "OFF", 3, v and Colors.Secondary or Colors.Danger)
        if v then spawn(function()
            while getgenv().AutoLevelFarm do pcall(function()
                EquipTool(CurrentConfig.SelectedWeapon)
                local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                if root and workspace:FindFirstChild("Enemies") then
                    for _, enemy in pairs(workspace.Enemies:GetChildren()) do
                        if enemy:FindFirstChild("Humanoid") and enemy.Humanoid.Health > 0 and enemy:FindFirstChild("HumanoidRootPart") then
                            if (enemy.HumanoidRootPart.Position - root.Position).Magnitude < 150 then
                                SmartFlyTo(enemy.HumanoidRootPart.CFrame * CFrame.new(0,8,0), CurrentConfig.FlySpeed or 320)
                                VirtualUser:Button1Down(Vector2.new(0,0), Camera.CFrame)
                                wait(0.08); VirtualUser:Button1Up(Vector2.new(0,0), Camera.CFrame); break
                            end
                        end
                    end
                end
            end); wait(0.25) end
        end) end
    end)

    CreateToggle(farmPage, "🔥 Auto Mastery Farm", false, function(v)
        getgenv().AutoMasteryFarm = v
        Notify("Farm", v and "Mastery ON!" or "OFF", 3, v and Colors.Secondary or Colors.Danger)
        if v then spawn(function()
            while getgenv().AutoMasteryFarm do pcall(function()
                local e = EquipTool(CurrentConfig.SelectedWeapon)
                if not e then e = EquipTool(CurrentConfig.SelectedFruit) end
                if not e then EquipTool(CurrentConfig.SelectedStyle) end
                local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                if root and workspace:FindFirstChild("Enemies") then
                    for _, enemy in pairs(workspace.Enemies:GetChildren()) do
                        if enemy:FindFirstChild("Humanoid") and enemy.Humanoid.Health > 0 and enemy:FindFirstChild("HumanoidRootPart") then
                            if (enemy.HumanoidRootPart.Position - root.Position).Magnitude < 130 then
                                SmartFlyTo(enemy.HumanoidRootPart.CFrame * CFrame.new(0,7,0), CurrentConfig.FlySpeed or 320)
                                for i = 1, 6 do
                                    VirtualUser:Button1Down(Vector2.new(0,0), Camera.CFrame)
                                    wait(0.07); VirtualUser:Button1Up(Vector2.new(0,0), Camera.CFrame)
                                end; break
                            end
                        end
                    end
                end
            end); wait(0.35) end
        end) end
    end)

    CreateToggle(farmPage, "🍎 Fruit Sniper", false, function(v)
        getgenv().AutoFruitSniper = v
        Notify("Sniper", v and "ON!" or "OFF", 3, v and Colors.Accent or Colors.Danger)
        if v then spawn(function()
            while getgenv().AutoFruitSniper do pcall(function()
                local fruit = GetNearestFruit()
                if fruit and fruit:FindFirstChild("Handle") then
                    SmartFlyTo(fruit.Handle.CFrame * CFrame.new(0,10,0), 400)
                    Notify("🍎 Fruit!", fruit.Name, 2, Colors.Accent)
                end
            end); wait(0.8) end
        end) end
    end)

    CreateSection(farmPage, "FLY SPEED")
    CreateSlider(farmPage, "✈️ Fly Speed", 50, 800, CurrentConfig.FlySpeed or 320, function(v) CurrentConfig.FlySpeed = v end)

    -- COMBAT
    local combatPage = CreateTabPage("Combat")
    CreateSection(combatPage, "ATAKI")
    CreateToggle(combatPage, "⚡ Fast Attack", false, function(v)
        getgenv().FastAttack = v
        Notify("Combat", v and "Fast Attack ON" or "OFF", 2, v and Colors.Danger or Colors.TextDim)
        if v then spawn(function()
            while getgenv().FastAttack do pcall(function()
                VirtualUser:Button1Down(Vector2.new(0,0), Camera.CFrame); wait()
                VirtualUser:Button1Up(Vector2.new(0,0), Camera.CFrame)
            end); wait(0.05) end
        end) end
    end)

    CreateToggle(combatPage, "💀 Kill Aura", false, function(v)
        getgenv().KillAura = v
        Notify("Combat", v and "Kill Aura ON" or "OFF", 2, v and Colors.Danger or Colors.TextDim)
        if v then spawn(function()
            while getgenv().KillAura do pcall(function()
                local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                if root and workspace:FindFirstChild("Enemies") then
                    for _, enemy in pairs(workspace.Enemies:GetChildren()) do
                        if enemy:FindFirstChild("Humanoid") and enemy.Humanoid.Health > 0 and enemy:FindFirstChild("HumanoidRootPart") then
                            if (enemy.HumanoidRootPart.Position - root.Position).Magnitude < 30 then
                                VirtualUser:Button1Down(Vector2.new(0,0), Camera.CFrame)
                                wait(0.05); VirtualUser:Button1Up(Vector2.new(0,0), Camera.CFrame)
                            end
                        end
                    end
                end
            end); wait(0.2) end
        end) end
    end)

    -- TELEPORT
    local teleportPage = CreateTabPage("Teleport")
    CreateSection(teleportPage, "GRACZE")

    local pNames = {}
    for _, p in pairs(Players:GetPlayers()) do if p ~= Player then table.insert(pNames, p.Name) end end
    local playerDD = CreateDropdown(teleportPage, "👤 Gracz", #pNames > 0 and pNames or {"---"}, pNames[1] or "---", function() end)

    CreateButton(teleportPage, "🚀 Dolatuj do gracza (NoClip Fly)", function()
        local sel = playerDD.GetSelected()
        local target = Players:FindFirstChild(sel)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            SmartFlyTo(target.Character.HumanoidRootPart.CFrame * CFrame.new(0,8,0), CurrentConfig.FlySpeed or 320)
            Notify("Teleport", "Dolatujesz do: "..sel, 3, Colors.Primary)
        else Notify("Błąd", "Nie znaleziono!", 2, Colors.Danger) end
    end)

    CreateButton(teleportPage, "👀 Spectate", function()
        local sel = playerDD.GetSelected()
        local target = Players:FindFirstChild(sel)
        if target and target.Character and target.Character:FindFirstChild("Humanoid") then
            Camera.CameraSubject = target.Character.Humanoid
            Notify("Spectate", "Oglądasz: "..sel, 3)
        end
    end)

    CreateButton(teleportPage, "❌ Stop Spectate", function()
        if Player.Character and Player.Character:FindFirstChild("Humanoid") then
            Camera.CameraSubject = Player.Character.Humanoid
        end; Notify("Spectate", "Powrót", 2)
    end)

    CreateButton(teleportPage, "🔄 Odśwież graczy", function()
        local nl = {}
        for _, p in pairs(Players:GetPlayers()) do if p ~= Player then table.insert(nl, p.Name) end end
        playerDD:Refresh(#nl > 0 and nl or {"---"})
        Notify("Gracze", "Odświeżono!", 2, Colors.Secondary)
    end)

    CreateSection(teleportPage, "WYSPY (ALL SEA)")
    local islandDD = CreateDropdown(teleportPage, "🌍 Wyspa", islandNames, islandNames[1], function() end)

    CreateButton(teleportPage, "🌍 Teleport na wyspę (NoClip Fly)", function()
        local sel = islandDD.GetSelected()
        local cf = islandPositions[sel]
        if cf then
            SmartFlyTo(cf * CFrame.new(0,15,0), CurrentConfig.FlySpeed or 320)
            Notify("Teleport", "Dolatujesz: "..sel, 4, Colors.Primary)
        end
    end)

    CreateButton(teleportPage, "⚡ Instant TP na wyspę", function()
        local sel = islandDD.GetSelected()
        local cf = islandPositions[sel]
        if cf then
            local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
            if root then root.CFrame = cf * CFrame.new(0,15,0); Notify("TP", "Teleportowano: "..sel, 2, Colors.Secondary) end
        end
    end)

    CreateButton(teleportPage, "🛒 Teleport Fruit Shop", function()
        SmartFlyTo(CFrame.new(-1314, 52, 53), CurrentConfig.FlySpeed or 320)
        Notify("Shop", "Dolatujesz...", 4, Colors.Accent)
    end)

    CreateButton(teleportPage, "⏹️ Stop nawigację", function()
        StopNavigation()
        Notify("Nav", "Zatrzymano!", 2)
    end)

    -- ESP
    local espPage = CreateTabPage("ESP")
    CreateSection(espPage, "ESP SYSTEM")

    local function CreateESP(obj, color, text)
        if not obj or obj:FindFirstChild("OnyxESP") then return end
        local tp = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Handle") or obj
        if not tp then return end
        local b = Instance.new("BillboardGui")
        b.Name = "OnyxESP"; b.Adornee = tp; b.AlwaysOnTop = true
        b.Size = UDim2.new(0,200,0,50); b.StudsOffset = Vector3.new(0,3,0)
        local l = Instance.new("TextLabel"); l.BackgroundTransparency = 1; l.Size = UDim2.new(1,0,1,0)
        l.Text = text; l.TextColor3 = color; l.TextScaled = true; l.Font = Enum.Font.GothamBold
        l.Parent = b; b.Parent = obj
    end

    local function ClearESP()
        for _, o in pairs(workspace:GetDescendants()) do
            if o.Name == "OnyxESP" then pcall(function() o:Destroy() end) end
        end
    end

    CreateToggle(espPage, "👥 ESP Gracze", false, function(v)
        if v then for _, p in pairs(Players:GetPlayers()) do
            if p ~= Player and p.Character then CreateESP(p.Character, Color3.fromRGB(0,255,0), p.Name) end
        end else ClearESP() end
    end)
    CreateToggle(espPage, "⚔️ ESP Wrogowie", false, function(v)
        if v and workspace:FindFirstChild("Enemies") then
            for _, e in pairs(workspace.Enemies:GetChildren()) do
                if e:FindFirstChild("Humanoid") then CreateESP(e, Color3.fromRGB(255,0,0), e.Name) end
            end
        else ClearESP() end
    end)
    CreateToggle(espPage, "🍎 ESP Owoce", false, function(v)
        if v then for _, o in pairs(workspace:GetChildren()) do
            if o:IsA("Model") and o:FindFirstChild("Handle") and (o.Name:find("Fruit") or o:FindFirstChild("Fruit")) then
                CreateESP(o, Color3.fromRGB(255,165,0), "🍎 "..o.Name)
            end
        end else ClearESP() end
    end)
    CreateButton(espPage, "🔄 Odśwież ESP", function() ClearESP(); Notify("ESP", "Odświeżono!", 2, Colors.Secondary) end)

    -- MISC
    local miscPage = CreateTabPage("Misc")
    CreateSection(miscPage, "WYDAJNOŚĆ")
    CreateToggle(miscPage, "🚀 FPS Boost", CurrentConfig.FPSBoost, function(v)
        CurrentConfig.FPSBoost = v
        if v then settings().Rendering.QualityLevel = Enum.QualityLevel.Level01; pcall(function() setfpscap(999) end)
        else settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic; pcall(function() setfpscap(60) end) end
        Notify("FPS", v and "Boost ON" or "Boost OFF", 2, Colors.Secondary)
    end)
    CreateToggle(miscPage, "☀️ Full Bright", CurrentConfig.FullBright, function(v)
        CurrentConfig.FullBright = v
        if v then Lighting.Brightness=3; Lighting.ClockTime=14; Lighting.FogEnd=100000
            Lighting.GlobalShadows=false; Lighting.Ambient=Color3.fromRGB(255,255,255)
        else Lighting.Brightness=1; Lighting.ClockTime=14.5; Lighting.GlobalShadows=true
            Lighting.Ambient=Color3.fromRGB(0,0,0) end
    end)

    CreateSection(miscPage, "RUCH")
    CreateToggle(miscPage, "✈️ Fly (WASD + Space/Shift)", false, function(v)
        if v then StartFly(CurrentConfig.FlySpeed or 320); Notify("Fly", "Fly ON! WASD + Space/Shift", 3, Colors.Secondary)
        else StopFly(); Notify("Fly", "Fly OFF", 2) end
    end)
    CreateToggle(miscPage, "👻 NoClip", CurrentConfig.NoClip, function(v)
        CurrentConfig.NoClip = v; getgenv().NoClip = v
        if v then spawn(function() while getgenv().NoClip do pcall(function()
            for _, p in pairs(Player.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end end); wait(0.1) end end) end
    end)

    local walkSpeedSlider = CreateSlider(miscPage, "🏃 WalkSpeed", 16, 300, CurrentConfig.WalkSpeed, function(v)
        CurrentConfig.WalkSpeed = v
        local h = Player.Character and Player.Character:FindFirstChild("Humanoid")
        if h then h.WalkSpeed = v end
    end)
    local jumpPowerSlider = CreateSlider(miscPage, "🦘 JumpPower", 50, 300, CurrentConfig.JumpPower, function(v)
        CurrentConfig.JumpPower = v
        local h = Player.Character and Player.Character:FindFirstChild("Humanoid")
        if h then h.UseJumpPower = true; h.JumpPower = v end
    end)

    -- COLORS
    local colorsPage = CreateTabPage("Colors")

    if UserRole == "Owner" then
        CreateSection(colorsPage, "🎨 OWNER COLOR CUSTOMIZATION")
    else
        CreateSection(colorsPage, "🎨 PRESETY KOLORÓW")
        local lockedNotice = Instance.new("Frame"); lockedNotice.Size = UDim2.new(1,0,0,35)
        lockedNotice.BackgroundColor3 = Color3.fromRGB(40,30,10); lockedNotice.BackgroundTransparency = 0.2
        lockedNotice.ZIndex = 14; lockedNotice.Parent = colorsPage
        CreateCorner(lockedNotice, 8); CreateStroke(lockedNotice, Colors.Accent, 1, 0.4)
        local lt = Instance.new("TextLabel"); lt.Size = UDim2.new(1,-16,1,0)
        lt.Position = UDim2.new(0,8,0,0); lt.BackgroundTransparency = 1
        lt.Text = "⚠️ RGB slidery dostępne tylko dla OWNER."
        lt.TextColor3 = Colors.Accent; lt.TextSize = 9; lt.Font = Enum.Font.GothamBold
        lt.TextWrapped = true; lt.TextXAlignment = Enum.TextXAlignment.Left
        lt.ZIndex = 15; lt.Parent = lockedNotice
    end

    local presetNames = {}
    for name in pairs(ColorPresets) do table.insert(presetNames, name) end
    table.sort(presetNames)

    for _, presetName in ipairs(presetNames) do
        local rgb = ColorPresets[presetName]
        local pb = Instance.new("TextButton"); pb.Size = UDim2.new(1,0,0,32)
        pb.BackgroundColor3 = Colors.Card; pb.BackgroundTransparency = 0.1
        pb.Text = ""; pb.ZIndex = 14; pb.ClipsDescendants = true; pb.Parent = colorsPage
        CreateCorner(pb, 8); CreateStroke(pb, Colors.Border, 1, 0.6)

        local cd = Instance.new("Frame"); cd.Size = UDim2.new(0,16,0,16)
        cd.Position = UDim2.new(0,10,0.5,-8); cd.BackgroundColor3 = Color3.fromRGB(rgb[1],rgb[2],rgb[3])
        cd.ZIndex = 16; cd.Parent = pb; CreateCorner(cd, 8)

        local pl = Instance.new("TextLabel"); pl.Size = UDim2.new(1,-40,1,0)
        pl.Position = UDim2.new(0,34,0,0); pl.BackgroundTransparency = 1; pl.Text = presetName
        pl.TextColor3 = Colors.TextDim; pl.TextSize = 10; pl.Font = Enum.Font.Gotham
        pl.TextXAlignment = Enum.TextXAlignment.Left; pl.ZIndex = 15; pl.Parent = pb

        pb.MouseEnter:Connect(function() Tween(pb, {BackgroundColor3=Color3.fromRGB(rgb[1],rgb[2],rgb[3])}, 0.2); Tween(pl, {TextColor3=Colors.Text}, 0.2) end)
        pb.MouseLeave:Connect(function() Tween(pb, {BackgroundColor3=Colors.Card}, 0.2); Tween(pl, {TextColor3=Colors.TextDim}, 0.2) end)
        pb.MouseButton1Click:Connect(function()
            RippleEffect(pb, Mouse.X, Mouse.Y)
            CurrentConfig.ThemePrimary = {rgb[1],rgb[2],rgb[3]}
            CurrentConfig.ThemeSecondary = {math.min(rgb[1]+26,255),math.min(rgb[2]+26,255),math.min(rgb[3]+13,255)}
            UpdateColors(); SaveConfig()
            topGlow.BackgroundColor3 = Colors.Primary; LogoFrame.BackgroundColor3 = Colors.Primary; TabIndicator.BackgroundColor3 = Colors.Primary
            Notify("🎨 Kolor", "Zmieniono: "..presetName.."\n⚠️ Pełne po restarcie", 3, Color3.fromRGB(rgb[1],rgb[2],rgb[3]))
        end)
    end

    if UserRole == "Owner" then
        CreateSection(colorsPage, "WŁASNY RGB")
        local rS = CreateSlider(colorsPage, "🔴 Red", 0, 255, CurrentConfig.ThemePrimary[1], function(v) CurrentConfig.ThemePrimary[1] = v end)
        local gS = CreateSlider(colorsPage, "🟢 Green", 0, 255, CurrentConfig.ThemePrimary[2], function(v) CurrentConfig.ThemePrimary[2] = v end)
        local bS = CreateSlider(colorsPage, "🔵 Blue", 0, 255, CurrentConfig.ThemePrimary[3], function(v) CurrentConfig.ThemePrimary[3] = v end)
        CreateButton(colorsPage, "✅ Zastosuj RGB", function()
            CurrentConfig.ThemeSecondary = {math.min(CurrentConfig.ThemePrimary[1]+26,255),math.min(CurrentConfig.ThemePrimary[2]+26,255),math.min(CurrentConfig.ThemePrimary[3]+13,255)}
            UpdateColors(); SaveConfig()
            topGlow.BackgroundColor3 = Colors.Primary; LogoFrame.BackgroundColor3 = Colors.Primary; TabIndicator.BackgroundColor3 = Colors.Primary
            Notify("🎨 RGB", string.format("RGB(%d,%d,%d)", CurrentConfig.ThemePrimary[1], CurrentConfig.ThemePrimary[2], CurrentConfig.ThemePrimary[3]), 3, Colors.Primary)
        end)
    end

    -- CONFIG
    local configPage = CreateTabPage("Config")
    CreateSection(configPage, "KONFIGURACJA")

    local cnf = Instance.new("Frame"); cnf.Size = UDim2.new(1,0,0,40)
    cnf.BackgroundColor3 = Colors.Card; cnf.BackgroundTransparency = 0.1
    cnf.ZIndex = 14; cnf.Parent = configPage
    CreateCorner(cnf, 8); CreateStroke(cnf, Colors.Border, 1, 0.6)

    local cnl = Instance.new("TextLabel"); cnl.Size = UDim2.new(0,100,1,0)
    cnl.Position = UDim2.new(0,14,0,0); cnl.BackgroundTransparency = 1; cnl.Text = "💾 Nazwa:"
    cnl.TextColor3 = Colors.Text; cnl.TextSize = 11; cnl.Font = Enum.Font.Gotham
    cnl.TextXAlignment = Enum.TextXAlignment.Left; cnl.ZIndex = 15; cnl.Parent = cnf

    local cni = Instance.new("TextBox"); cni.Size = UDim2.new(1,-120,0,28)
    cni.Position = UDim2.new(0,110,0.5,-14)
    cni.BackgroundColor3 = Colors.Surface; cni.Text = "MyConfig"; cni.PlaceholderText = "Nazwa..."
    cni.TextColor3 = Colors.Text; cni.PlaceholderColor3 = Colors.TextMuted
    cni.TextSize = 11; cni.Font = Enum.Font.Gotham; cni.ClearTextOnFocus = false
    cni.ZIndex = 16; cni.Parent = cnf
    CreateCorner(cni, 6); CreatePadding(cni, 0, 0, 8, 8)

    CreateButton(configPage, "💾 Zapisz", function()
        local n = cni.Text; if n == "" then n = "MyConfig" end
        local s = SaveConfig(n..".json")
        Notify("Config", s and "Zapisano: "..n or "Błąd!", 3, s and Colors.Secondary or Colors.Danger)
    end)
    CreateButton(configPage, "📂 Wczytaj", function()
        local n = cni.Text; if n == "" then n = "MyConfig" end
        local s = LoadConfig(n..".json")
        if s then
            UpdateColors(); weaponDD.SetSelected(CurrentConfig.SelectedWeapon)
            fruitDD.SetSelected(CurrentConfig.SelectedFruit); styleDD.SetSelected(CurrentConfig.SelectedStyle)
            walkSpeedSlider.SetValue(CurrentConfig.WalkSpeed); jumpPowerSlider.SetValue(CurrentConfig.JumpPower)
            topGlow.BackgroundColor3 = Colors.Primary; LogoFrame.BackgroundColor3 = Colors.Primary
            TabIndicator.BackgroundColor3 = Colors.Primary
            Notify("Config", "Wczytano: "..n, 3, Colors.Secondary)
        else Notify("Config", "Nie znaleziono!", 3, Colors.Danger) end
    end)
    CreateButton(configPage, "🗑️ Usuń", function()
        local n = cni.Text; if n == "" then return end
        local s = DeleteConfig(n)
        Notify("Config", s and "Usunięto: "..n or "Nie znaleziono!", 3, s and Colors.Accent or Colors.Danger)
    end)
    CreateButton(configPage, "🔄 Reset domyślne", function()
        CurrentConfig = DeepCopy(DefaultConfig); UpdateColors()
        weaponDD.SetSelected(DefaultConfig.SelectedWeapon); fruitDD.SetSelected(DefaultConfig.SelectedFruit)
        styleDD.SetSelected(DefaultConfig.SelectedStyle); walkSpeedSlider.SetValue(DefaultConfig.WalkSpeed)
        jumpPowerSlider.SetValue(DefaultConfig.JumpPower)
        topGlow.BackgroundColor3 = Colors.Primary; LogoFrame.BackgroundColor3 = Colors.Primary
        TabIndicator.BackgroundColor3 = Colors.Primary
        Notify("Config", "Przywrócono!", 3, Colors.Accent)
    end)

    -- ================================================================
    -- === OWNERS TAB ===
    -- ================================================================
    local ownersPage = CreateTabPage("Owners")
    CreateSection(ownersPage, "👑 TWÓRCY ONYX HUB")

    -- Owner 1: Ventreeexx
    local owner1 = Instance.new("Frame"); owner1.Size = UDim2.new(1,0,0,80)
    owner1.BackgroundColor3 = Colors.Card; owner1.BackgroundTransparency = 0.05
    owner1.ZIndex = 14; owner1.Parent = ownersPage
    CreateCorner(owner1, 10); CreateStroke(owner1, Colors.Accent, 1, 0.3)

    local o1Avatar = Instance.new("Frame"); o1Avatar.Size = UDim2.new(0,50,0,50)
    o1Avatar.Position = UDim2.new(0,14,0.5,-25); o1Avatar.BackgroundColor3 = Colors.Accent
    o1Avatar.BackgroundTransparency = 0.2; o1Avatar.ZIndex = 16; o1Avatar.Parent = owner1
    CreateCorner(o1Avatar, 25)

    local o1AvatarText = Instance.new("TextLabel"); o1AvatarText.Size = UDim2.new(1,0,1,0)
    o1AvatarText.BackgroundTransparency = 1; o1AvatarText.Text = "👑"
    o1AvatarText.TextSize = 24; o1AvatarText.ZIndex = 17; o1AvatarText.Parent = o1Avatar

    local o1Name = Instance.new("TextLabel"); o1Name.Size = UDim2.new(1,-80,0,22)
    o1Name.Position = UDim2.new(0,74,0,12); o1Name.BackgroundTransparency = 1
    o1Name.Text = "Ventreeexx"; o1Name.TextColor3 = Colors.Accent
    o1Name.TextSize = 16; o1Name.Font = Enum.Font.GothamBlack
    o1Name.TextXAlignment = Enum.TextXAlignment.Left; o1Name.ZIndex = 15; o1Name.Parent = owner1

    local o1Role = Instance.new("TextLabel"); o1Role.Size = UDim2.new(1,-80,0,16)
    o1Role.Position = UDim2.new(0,74,0,34); o1Role.BackgroundTransparency = 1
    o1Role.Text = "🛡️ Co-Owner • Lead Developer"
    o1Role.TextColor3 = Colors.TextDim; o1Role.TextSize = 10; o1Role.Font = Enum.Font.Gotham
    o1Role.TextXAlignment = Enum.TextXAlignment.Left; o1Role.ZIndex = 15; o1Role.Parent = owner1

    local o1Status = Instance.new("TextLabel"); o1Status.Size = UDim2.new(1,-80,0,14)
    o1Status.Position = UDim2.new(0,74,0,52); o1Status.BackgroundTransparency = 1
    o1Status.Text = "🟢 Active • Scripting & GUI Design"
    o1Status.TextColor3 = Colors.Secondary; o1Status.TextSize = 9; o1Status.Font = Enum.Font.Gotham
    o1Status.TextXAlignment = Enum.TextXAlignment.Left; o1Status.ZIndex = 15; o1Status.Parent = owner1

    -- Owner 2: KitsuneeO
    local owner2 = Instance.new("Frame"); owner2.Size = UDim2.new(1,0,0,80)
    owner2.BackgroundColor3 = Colors.Card; owner2.BackgroundTransparency = 0.05
    owner2.ZIndex = 14; owner2.Parent = ownersPage
    CreateCorner(owner2, 10); CreateStroke(owner2, Color3.fromRGB(236, 72, 153), 1, 0.3)

    local o2Avatar = Instance.new("Frame"); o2Avatar.Size = UDim2.new(0,50,0,50)
    o2Avatar.Position = UDim2.new(0,14,0.5,-25); o2Avatar.BackgroundColor3 = Color3.fromRGB(236, 72, 153)
    o2Avatar.BackgroundTransparency = 0.2; o2Avatar.ZIndex = 16; o2Avatar.Parent = owner2
    CreateCorner(o2Avatar, 25)

    local o2AvatarText = Instance.new("TextLabel"); o2AvatarText.Size = UDim2.new(1,0,1,0)
    o2AvatarText.BackgroundTransparency = 1; o2AvatarText.Text = "🦊"
    o2AvatarText.TextSize = 24; o2AvatarText.ZIndex = 17; o2AvatarText.Parent = o2Avatar

    local o2Name = Instance.new("TextLabel"); o2Name.Size = UDim2.new(1,-80,0,22)
    o2Name.Position = UDim2.new(0,74,0,12); o2Name.BackgroundTransparency = 1
    o2Name.Text = "KitsuneeO"; o2Name.TextColor3 = Color3.fromRGB(236, 72, 153)
    o2Name.TextSize = 16; o2Name.Font = Enum.Font.GothamBlack
    o2Name.TextXAlignment = Enum.TextXAlignment.Left; o2Name.ZIndex = 15; o2Name.Parent = owner2

    local o2Role = Instance.new("TextLabel"); o2Role.Size = UDim2.new(1,-80,0,16)
    o2Role.Position = UDim2.new(0,74,0,34); o2Role.BackgroundTransparency = 1
    o2Role.Text = "🦊 Co-Owner • Community Manager"
    o2Role.TextColor3 = Colors.TextDim; o2Role.TextSize = 10; o2Role.Font = Enum.Font.Gotham
    o2Role.TextXAlignment = Enum.TextXAlignment.Left; o2Role.ZIndex = 15; o2Role.Parent = owner2

    local o2Status = Instance.new("TextLabel"); o2Status.Size = UDim2.new(1,-80,0,14)
    o2Status.Position = UDim2.new(0,74,0,52); o2Status.BackgroundTransparency = 1
    o2Status.Text = "🟢 Active • Testing & Ideas"
    o2Status.TextColor3 = Colors.Secondary; o2Status.TextSize = 9; o2Status.Font = Enum.Font.Gotham
    o2Status.TextXAlignment = Enum.TextXAlignment.Left; o2Status.ZIndex = 15; o2Status.Parent = owner2

    CreateSection(ownersPage, "SPOŁECZNOŚĆ")

    -- Discord card
    local dcCard = Instance.new("Frame"); dcCard.Size = UDim2.new(1,0,0,70)
    dcCard.BackgroundColor3 = Color3.fromRGB(88, 101, 242); dcCard.BackgroundTransparency = 0.1
    dcCard.ZIndex = 14; dcCard.Parent = ownersPage
    CreateCorner(dcCard, 10)

    local dcIcon = Instance.new("TextLabel"); dcIcon.Size = UDim2.new(0,40,0,40)
    dcIcon.Position = UDim2.new(0,14,0.5,-20); dcIcon.BackgroundTransparency = 1
    dcIcon.Text = "💬"; dcIcon.TextSize = 28; dcIcon.ZIndex = 15; dcIcon.Parent = dcCard

    local dcTitle = Instance.new("TextLabel"); dcTitle.Size = UDim2.new(1,-70,0,20)
    dcTitle.Position = UDim2.new(0,60,0,10); dcTitle.BackgroundTransparency = 1
    dcTitle.Text = "Discord Server"; dcTitle.TextColor3 = Colors.Text
    dcTitle.TextSize = 14; dcTitle.Font = Enum.Font.GothamBold
    dcTitle.TextXAlignment = Enum.TextXAlignment.Left; dcTitle.ZIndex = 15; dcTitle.Parent = dcCard

    local dcLink = Instance.new("TextLabel"); dcLink.Size = UDim2.new(1,-70,0,16)
    dcLink.Position = UDim2.new(0,60,0,30); dcLink.BackgroundTransparency = 1
    dcLink.Text = DiscordLink; dcLink.TextColor3 = Color3.fromRGB(200,210,255)
    dcLink.TextSize = 11; dcLink.Font = Enum.Font.Gotham
    dcLink.TextXAlignment = Enum.TextXAlignment.Left; dcLink.ZIndex = 15; dcLink.Parent = dcCard

    local dcDesc = Instance.new("TextLabel"); dcDesc.Size = UDim2.new(1,-70,0,14)
    dcDesc.Position = UDim2.new(0,60,0,46); dcDesc.BackgroundTransparency = 1
    dcDesc.Text = "Klucze, aktualizacje, support, community!"
    dcDesc.TextColor3 = Color3.fromRGB(170,180,220); dcDesc.TextSize = 9; dcDesc.Font = Enum.Font.Gotham
    dcDesc.TextXAlignment = Enum.TextXAlignment.Left; dcDesc.ZIndex = 15; dcDesc.Parent = dcCard

    local dcBtn = Instance.new("TextButton"); dcBtn.Size = UDim2.new(1,0,1,0)
    dcBtn.BackgroundTransparency = 1; dcBtn.Text = ""; dcBtn.ZIndex = 16; dcBtn.Parent = dcCard
    dcBtn.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(DiscordLink)
            Notify("📋 Discord", "Link skopiowany do schowka!\n"..DiscordLink, 4, Color3.fromRGB(88,101,242))
        elseif pcall(function() toclipboard(DiscordLink) end) then
            Notify("📋 Discord", "Link skopiowany!", 4, Color3.fromRGB(88,101,242))
        else
            Notify("Discord", DiscordLink, 5, Color3.fromRGB(88,101,242))
        end
    end)

    CreateSection(ownersPage, "CREDITS")

    local creditsCard = Instance.new("Frame"); creditsCard.Size = UDim2.new(1,0,0,60)
    creditsCard.BackgroundColor3 = Colors.Card; creditsCard.BackgroundTransparency = 0.1
    creditsCard.ZIndex = 14; creditsCard.Parent = ownersPage
    CreateCorner(creditsCard, 8); CreateStroke(creditsCard, Colors.Border, 1, 0.6)

    local creditsText = Instance.new("TextLabel"); creditsText.Size = UDim2.new(1,-20,1,0)
    creditsText.Position = UDim2.new(0,10,0,0); creditsText.BackgroundTransparency = 1
    creditsText.Text = "🏆 OnyxHub v3.1 Premium Edition\n👑 Created by Ventreeexx & KitsuneeO\n⚡ Powered by love for Blox Fruits community ❤️"
    creditsText.TextColor3 = Colors.TextDim; creditsText.TextSize = 10; creditsText.Font = Enum.Font.Gotham
    creditsText.TextWrapped = true; creditsText.TextXAlignment = Enum.TextXAlignment.Left
    creditsText.ZIndex = 15; creditsText.Parent = creditsCard

    -- ================================================================
    -- === TAB SWITCHING ===
    -- ================================================================
    local function SwitchTab(tabName, index)
        if ActiveTab == tabName then return end
        ActiveTab = tabName
        Tween(TabIndicator, {Position = UDim2.new(0,0,0,55+(index-1)*42)}, 0.3, Enum.EasingStyle.Back)
        local icons = {"🏠","🌾","⚔️","📍","👁️","🔧","🎨","💾","👑"}
        HeaderTitle.Text = (icons[index] or "").. " " ..tabName

        for name, page in pairs(TabPages) do
            if name == tabName then page.Visible = true; page.Position = UDim2.new(0.04,0,0,48)
                Tween(page, {Position = UDim2.new(0,0,0,48)}, 0.25)
            else page.Visible = false end
        end

        for i, btn in ipairs(TabButtons) do
            if i == index then Tween(btn, {BackgroundTransparency = 0.85}, 0.2)
                Tween(btn:FindFirstChild("Icon"), {TextColor3 = Colors.Primary}, 0.2)
            else Tween(btn, {BackgroundTransparency = 1}, 0.2)
                Tween(btn:FindFirstChild("Icon"), {TextColor3 = Colors.TextMuted}, 0.2) end
        end
    end

    for i, tab in ipairs(tabs) do
        local tb = Instance.new("TextButton"); tb.Size = UDim2.new(0,40,0,38)
        tb.BackgroundColor3 = Colors.Primary; tb.BackgroundTransparency = 1
        tb.Text = ""; tb.ZIndex = 15; tb.Parent = TabButtonContainer
        CreateCorner(tb, 8)

        local ic = Instance.new("TextLabel"); ic.Name = "Icon"; ic.Size = UDim2.new(1,0,1,0)
        ic.BackgroundTransparency = 1; ic.Text = tab.Icon; ic.TextSize = 16
        ic.TextColor3 = Colors.TextMuted; ic.ZIndex = 16; ic.Parent = tb

        tb.MouseEnter:Connect(function() if ActiveTab ~= tab.Name then Tween(tb, {BackgroundTransparency = 0.92}, 0.15) end end)
        tb.MouseLeave:Connect(function() if ActiveTab ~= tab.Name then Tween(tb, {BackgroundTransparency = 1}, 0.15) end end)
        tb.MouseButton1Click:Connect(function() SwitchTab(tab.Name, i) end)
        TabButtons[i] = tb
    end

    -- DRAGGABLE
    local dragging, dragInput, dragStart, startPos
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = MainFrame.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    Header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- WINDOW CONTROLS
    local isMinimized = false
    local isVisible = true

    CloseBtn.MouseButton1Click:Connect(function()
        SaveConfig(); StopFly(); StopNavigation()
        Tween(MainFrame, {Size = UDim2.new(0,0,0,0)}, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        Tween(Blur, {Size = 0}, 0.3); wait(0.4); isVisible = false
    end)

    MinBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        if isMinimized then Tween(MainFrame, {Size = UDim2.new(0,720,0,48)}, 0.25)
        else Tween(MainFrame, {Size = UDim2.new(0,720,0,500)}, 0.3, Enum.EasingStyle.Back) end
    end)

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.RightControl then
            if isVisible then
                Tween(MainFrame, {Size = UDim2.new(0,0,0,0)}, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)
                Tween(Blur, {Size = 0}, 0.2); isVisible = false
            else
                MainFrame.Size = UDim2.new(0,0,0,0)
                Tween(MainFrame, {Size = UDim2.new(0,720,0,500)}, 0.5, Enum.EasingStyle.Back)
                Tween(Blur, {Size = 12}, 0.3); isVisible = true; isMinimized = false
            end
        end
    end)

    -- INIT
    SwitchTab("Main", 1)
    Tween(Blur, {Size = 12}, 0.5)

    task.delay(0.5, function()
        local roleMsg = UserRole == "Owner" and "👑 OWNER" or "🔑 PLAYER"
        Notify("✅ OnyxHub v3.1", "Załadowano! "..roleMsg.."\nRCtrl = pokaż/ukryj\nby Ventreeexx & KitsuneeO", 6, Colors.Secondary)
    end)

    -- Anti-AFK
    Player.Idled:Connect(function()
        VirtualUser:Button2Down(Vector2.new(0,0), Camera.CFrame); wait(1)
        VirtualUser:Button2Up(Vector2.new(0,0), Camera.CFrame)
    end)

    -- Respawn handler for fly
    Player.CharacterAdded:Connect(function()
        getgenv().FlyEnabled = false
        if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
        if noClipFlyConnection then noClipFlyConnection:Disconnect(); noClipFlyConnection = nil end
        StopNavigation()
    end)
end

-- ================================================================
-- === START ===
-- ================================================================
ShowKeySystem(function()
    BuildMainGUI()
    print("✅ ONYX HUB v3.1 PREMIUM – Loaded! Role: " .. (UserRole or "Player"))
end)
