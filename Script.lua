-- === MODERN ANTICHEAT TEST MENU v12 ===
-- Prawy CTRL = otwórz/zamknij
-- Czarny motyw z białymi akcentami
-- Healthbar na rysowanym boxie

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local Camera = workspace.CurrentCamera

local MenuOpen = false
local InfiniteJumpEnabled = false
local NoclipEnabled = false
local ESPEnabled = false
local SpeedValue = 16
local ESPObjects = {}
local ActiveCategory = "Movement"

local ESPSettings = {
    Mode = "Model",
    Color = Color3.fromRGB(255, 255, 255),
    ShowHealth = true
}

local ConfigFolder = "ModernTestMenu"

local function EnsureFolder()
    pcall(function() if not isfolder(ConfigFolder) then makefolder(ConfigFolder) end end)
end

local function GetCurrentSettings()
    return {
        SpeedValue = SpeedValue, InfiniteJumpEnabled = InfiniteJumpEnabled,
        NoclipEnabled = NoclipEnabled, ESPEnabled = ESPEnabled,
        ESPMode = ESPSettings.Mode,
        ESPColorR = math.floor(ESPSettings.Color.R * 255),
        ESPColorG = math.floor(ESPSettings.Color.G * 255),
        ESPColorB = math.floor(ESPSettings.Color.B * 255),
        ShowHealth = ESPSettings.ShowHealth
    }
end

local function LoadSettingsData(data)
    if data.SpeedValue then SpeedValue = data.SpeedValue end
    if data.InfiniteJumpEnabled ~= nil then InfiniteJumpEnabled = data.InfiniteJumpEnabled end
    if data.NoclipEnabled ~= nil then NoclipEnabled = data.NoclipEnabled end
    if data.ESPEnabled ~= nil then ESPEnabled = data.ESPEnabled end
    if data.ESPMode then ESPSettings.Mode = data.ESPMode end
    if data.ESPColorR then ESPSettings.Color = Color3.fromRGB(data.ESPColorR, data.ESPColorG, data.ESPColorB) end
    if data.ShowHealth ~= nil then ESPSettings.ShowHealth = data.ShowHealth end
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.WalkSpeed = SpeedValue
    end
end

local function SaveConfig(name)
    EnsureFolder()
    writefile(ConfigFolder .. "/" .. name .. ".json", HttpService:JSONEncode(GetCurrentSettings()))
end

local function GetConfigList()
    EnsureFolder()
    local list = {}
    local ok, files = pcall(function() return listfiles(ConfigFolder) end)
    if ok and files then
        for _, file in pairs(files) do
            local name = file:match("([^/\\]+)%.json$")
            if name then table.insert(list, name) end
        end
    end
    return list
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModernTestMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Theme = {
    BG = Color3.fromRGB(8, 8, 12),
    TopBar = Color3.fromRGB(5, 5, 8),
    Sidebar = Color3.fromRGB(6, 6, 10),
    Card = Color3.fromRGB(14, 14, 20),
    CardHover = Color3.fromRGB(22, 22, 30),
    Accent = Color3.fromRGB(255, 255, 255),
    AccentDim = Color3.fromRGB(180, 180, 190),
    Text = Color3.fromRGB(240, 240, 245),
    TextDim = Color3.fromRGB(120, 120, 135),
    Stroke = Color3.fromRGB(40, 40, 50),
    StrokeAccent = Color3.fromRGB(255, 255, 255),
    ToggleOn = Color3.fromRGB(255, 255, 255),
    ToggleOff = Color3.fromRGB(35, 35, 45),
    SliderFill = Color3.fromRGB(255, 255, 255),
    SliderBG = Color3.fromRGB(30, 30, 40),
    BtnGreen = Color3.fromRGB(30, 130, 75),
    BtnYellow = Color3.fromRGB(150, 110, 20),
    BtnRed = Color3.fromRGB(160, 35, 35),
    BtnBlue = Color3.fromRGB(35, 85, 200),
    NotifBG = Color3.fromRGB(10, 10, 15),
    NotifStroke = Color3.fromRGB(255, 255, 255),
    NotifAccent = Color3.fromRGB(255, 255, 255),
}

-- ==================== DRAWING ESP ====================
local DrawingESP = {}

local function CreateDrawingESP(plr)
    if plr == player then return end
    local esp = {}

    -- Box lines
    esp.TopLine = Drawing.new("Line")
    esp.BottomLine = Drawing.new("Line")
    esp.LeftLine = Drawing.new("Line")
    esp.RightLine = Drawing.new("Line")

    -- Outline
    esp.TopLineOut = Drawing.new("Line")
    esp.BottomLineOut = Drawing.new("Line")
    esp.LeftLineOut = Drawing.new("Line")
    esp.RightLineOut = Drawing.new("Line")

    -- Health bar bg
    esp.HealthBG = Drawing.new("Line")
    -- Health bar fill
    esp.HealthFill = Drawing.new("Line")
    -- Health text
    esp.HealthText = Drawing.new("Text")

    -- Name
    esp.NameText = Drawing.new("Text")
    -- Distance
    esp.DistText = Drawing.new("Text")

    -- Setup defaults
    for _, key in pairs({"TopLine","BottomLine","LeftLine","RightLine"}) do
        esp[key].Visible = false
        esp[key].Color = ESPSettings.Color
        esp[key].Thickness = 1.5
        esp[key].Transparency = 1
    end
    for _, key in pairs({"TopLineOut","BottomLineOut","LeftLineOut","RightLineOut"}) do
        esp[key].Visible = false
        esp[key].Color = Color3.fromRGB(0, 0, 0)
        esp[key].Thickness = 3
        esp[key].Transparency = 1
    end

    esp.HealthBG.Visible = false
    esp.HealthBG.Color = Color3.fromRGB(0, 0, 0)
    esp.HealthBG.Thickness = 4
    esp.HealthBG.Transparency = 1

    esp.HealthFill.Visible = false
    esp.HealthFill.Color = Color3.fromRGB(0, 255, 0)
    esp.HealthFill.Thickness = 2
    esp.HealthFill.Transparency = 1

    esp.HealthText.Visible = false
    esp.HealthText.Color = Color3.fromRGB(255, 255, 255)
    esp.HealthText.Size = 13
    esp.HealthText.Center = false
    esp.HealthText.Outline = true
    esp.HealthText.OutlineColor = Color3.fromRGB(0, 0, 0)
    esp.HealthText.Font = 2
    esp.HealthText.Transparency = 1

    esp.NameText.Visible = false
    esp.NameText.Color = ESPSettings.Color
    esp.NameText.Size = 14
    esp.NameText.Center = true
    esp.NameText.Outline = true
    esp.NameText.OutlineColor = Color3.fromRGB(0, 0, 0)
    esp.NameText.Font = 2
    esp.NameText.Transparency = 1

    esp.DistText.Visible = false
    esp.DistText.Color = Color3.fromRGB(200, 200, 210)
    esp.DistText.Size = 12
    esp.DistText.Center = true
    esp.DistText.Outline = true
    esp.DistText.OutlineColor = Color3.fromRGB(0, 0, 0)
    esp.DistText.Font = 2
    esp.DistText.Transparency = 1

    DrawingESP[plr] = esp
end

local function RemoveDrawingESP(plr)
    if DrawingESP[plr] then
        for _, obj in pairs(DrawingESP[plr]) do
            pcall(function() obj:Remove() end)
        end
        DrawingESP[plr] = nil
    end
end

local function ClearAllDrawingESP()
    for plr, _ in pairs(DrawingESP) do
        RemoveDrawingESP(plr)
    end
    DrawingESP = {}
end

local function UpdateDrawingESP()
    for plr, esp in pairs(DrawingESP) do
        local show = false
        pcall(function()
            if plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and
               plr.Character:FindFirstChild("Humanoid") and
               player.Character and player.Character:FindFirstChild("HumanoidRootPart") then

                local hrp = plr.Character.HumanoidRootPart
                local hum = plr.Character.Humanoid
                local pos = hrp.Position
                local screenPos, onScreen = Camera:WorldToViewportPoint(pos)

                if onScreen then
                    show = true
                    local dist = (player.Character.HumanoidRootPart.Position - pos).Magnitude
                    local scaleFactor = 1 / (screenPos.Z * math.tan(math.rad(Camera.FieldOfView / 2)) * 2) * 1000

                    local boxWidth = 4 * scaleFactor
                    local boxHeight = 5.5 * scaleFactor

                    local topLeft = Vector2.new(screenPos.X - boxWidth / 2, screenPos.Y - boxHeight / 2)
                    local topRight = Vector2.new(screenPos.X + boxWidth / 2, screenPos.Y - boxHeight / 2)
                    local bottomLeft = Vector2.new(screenPos.X - boxWidth / 2, screenPos.Y + boxHeight / 2)
                    local bottomRight = Vector2.new(screenPos.X + boxWidth / 2, screenPos.Y + boxHeight / 2)

                    -- Update colors
                    local col = ESPSettings.Color
                    for _, key in pairs({"TopLine","BottomLine","LeftLine","RightLine"}) do
                        esp[key].Color = col
                    end
                    esp.NameText.Color = col

                    -- Outline
                    esp.TopLineOut.From = topLeft; esp.TopLineOut.To = topRight; esp.TopLineOut.Visible = true
                    esp.BottomLineOut.From = bottomLeft; esp.BottomLineOut.To = bottomRight; esp.BottomLineOut.Visible = true
                    esp.LeftLineOut.From = topLeft; esp.LeftLineOut.To = bottomLeft; esp.LeftLineOut.Visible = true
                    esp.RightLineOut.From = topRight; esp.RightLineOut.To = bottomRight; esp.RightLineOut.Visible = true

                    -- Box
                    esp.TopLine.From = topLeft; esp.TopLine.To = topRight; esp.TopLine.Visible = true
                    esp.BottomLine.From = bottomLeft; esp.BottomLine.To = bottomRight; esp.BottomLine.Visible = true
                    esp.LeftLine.From = topLeft; esp.LeftLine.To = bottomLeft; esp.LeftLine.Visible = true
                    esp.RightLine.From = topRight; esp.RightLine.To = bottomRight; esp.RightLine.Visible = true

                    -- Name above box
                    esp.NameText.Position = Vector2.new(screenPos.X, topLeft.Y - 18)
                    esp.NameText.Text = plr.DisplayName
                    esp.NameText.Visible = true

                    -- Distance below box
                    esp.DistText.Position = Vector2.new(screenPos.X, bottomLeft.Y + 3)
                    esp.DistText.Text = math.floor(dist) .. "m"
                    esp.DistText.Visible = true

                    -- Health bar (same height as box, left side)
                    if ESPSettings.ShowHealth then
                        local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                        local hpPct = math.floor(hp * 100)

                        local barX = topLeft.X - 6
                        local barTop = topLeft.Y
                        local barBottom = bottomLeft.Y
                        local barHeight = barBottom - barTop
                        local fillHeight = barHeight * hp

                        -- BG (full height)
                        esp.HealthBG.From = Vector2.new(barX, barTop)
                        esp.HealthBG.To = Vector2.new(barX, barBottom)
                        esp.HealthBG.Visible = true

                        -- Fill (from bottom up)
                        esp.HealthFill.From = Vector2.new(barX, barBottom)
                        esp.HealthFill.To = Vector2.new(barX, barBottom - fillHeight)
                        esp.HealthFill.Color = Color3.fromRGB(255 * (1 - hp), 255 * hp, 0)
                        esp.HealthFill.Visible = true

                        -- HP text next to bar
                        esp.HealthText.Position = Vector2.new(barX - 30, barBottom - fillHeight - 7)
                        esp.HealthText.Text = hpPct .. "%"
                        esp.HealthText.Color = Color3.fromRGB(255 * (1 - hp), 255 * hp, 0)
                        esp.HealthText.Visible = true
                    else
                        esp.HealthBG.Visible = false
                        esp.HealthFill.Visible = false
                        esp.HealthText.Visible = false
                    end
                end
            end
        end)

        if not show then
            for _, obj in pairs(esp) do
                pcall(function() obj.Visible = false end)
            end
        end
    end
end

-- ==================== MODEL ESP (Highlight) ====================
local HighlightESP = {}

local function CreateHighlightESP(plr)
    if plr == player or not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = ESPSettings.Color
    hl.OutlineColor = Theme.Accent
    hl.FillTransparency = 0.65
    hl.OutlineTransparency = 0.1
    hl.Adornee = plr.Character
    hl.Parent = plr.Character

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 200, 0, 50)
    bb.StudsOffset = Vector3.new(0, 3.5, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = plr.Character:FindFirstChild("Head")
    bb.Parent = plr.Character

    local nL = Instance.new("TextLabel", bb)
    nL.Size = UDim2.new(1, 0, 0.5, 0); nL.BackgroundTransparency = 1
    nL.Text = plr.DisplayName; nL.TextColor3 = ESPSettings.Color
    nL.TextStrokeTransparency = 0.4; nL.Font = Enum.Font.GothamBold; nL.TextSize = 14

    local dL = Instance.new("TextLabel", bb)
    dL.Size = UDim2.new(1, 0, 0.5, 0); dL.Position = UDim2.new(0, 0, 0.5, 0)
    dL.BackgroundTransparency = 1; dL.Text = "0m"
    dL.TextColor3 = Color3.fromRGB(200, 200, 210); dL.TextStrokeTransparency = 0.5
    dL.Font = Enum.Font.Gotham; dL.TextSize = 12

    HighlightESP[plr] = {Highlight = hl, Billboard = bb, DistLabel = dL}
end

local function ClearHighlightESP()
    for _, d in pairs(HighlightESP) do
        pcall(function() d.Highlight:Destroy() end)
        pcall(function() d.Billboard:Destroy() end)
    end
    HighlightESP = {}
end

local function UpdateHighlightESP()
    for plr, d in pairs(HighlightESP) do
        pcall(function()
            if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and
               player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                d.DistLabel.Text = math.floor((player.Character.HumanoidRootPart.Position - plr.Character.HumanoidRootPart.Position).Magnitude) .. "m"
            end
        end)
    end
end

-- ==================== ESP MANAGEMENT ====================
local function ClearAllESP()
    ClearHighlightESP()
    ClearAllDrawingESP()
end

local function EnableAllESP()
    ClearAllESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            if ESPSettings.Mode == "Model" then
                CreateHighlightESP(plr)
            else
                CreateDrawingESP(plr)
            end
        end
    end
end

function RefreshESP()
    if ESPEnabled then
        EnableAllESP()
    else
        ClearAllESP()
    end
end

-- ESP render loop
RunService.RenderStepped:Connect(function()
    if ESPEnabled then
        if ESPSettings.Mode == "Box" then
            UpdateDrawingESP()
        else
            UpdateHighlightESP()
        end
    end
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(1)
        if ESPEnabled then
            if ESPSettings.Mode == "Model" then CreateHighlightESP(p)
            else CreateDrawingESP(p) end
        end
    end)
end)

Players.PlayerRemoving:Connect(function(p)
    if HighlightESP[p] then
        pcall(function() HighlightESP[p].Highlight:Destroy() end)
        pcall(function() HighlightESP[p].Billboard:Destroy() end)
        HighlightESP[p] = nil
    end
    RemoveDrawingESP(p)
end)

-- ==================== POWIADOMIENIA ====================
local NotifHolder = Instance.new("Frame")
NotifHolder.Size = UDim2.new(0, 300, 1, 0)
NotifHolder.Position = UDim2.new(1, -310, 0, 0)
NotifHolder.BackgroundTransparency = 1
NotifHolder.ZIndex = 200
NotifHolder.Parent = ScreenGui
local NLayout = Instance.new("UIListLayout", NotifHolder)
NLayout.SortOrder = Enum.SortOrder.LayoutOrder
NLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NLayout.Padding = UDim.new(0, 8)
Instance.new("UIPadding", NotifHolder).PaddingBottom = UDim.new(0, 15)

local function Notify(title, text, duration)
    duration = duration or 3.5
    local NF = Instance.new("Frame")
    NF.Size = UDim2.new(1, 0, 0, 0)
    NF.BackgroundColor3 = Theme.NotifBG
    NF.BackgroundTransparency = 0.05
    NF.BorderSizePixel = 0
    NF.ClipsDescendants = true
    NF.ZIndex = 201
    NF.Parent = NotifHolder
    Instance.new("UICorner", NF).CornerRadius = UDim.new(0, 10)
    local NS = Instance.new("UIStroke", NF)
    NS.Color = Theme.NotifStroke; NS.Thickness = 1; NS.Transparency = 0.7

    local Acc = Instance.new("Frame", NF)
    Acc.Size = UDim2.new(0, 3, 1, -14); Acc.Position = UDim2.new(0, 6, 0, 7)
    Acc.BackgroundColor3 = Theme.NotifAccent; Acc.BorderSizePixel = 0; Acc.ZIndex = 202
    Instance.new("UICorner", Acc).CornerRadius = UDim.new(0, 3)

    local NT = Instance.new("TextLabel", NF)
    NT.Size = UDim2.new(1, -25, 0, 22); NT.Position = UDim2.new(0, 18, 0, 8)
    NT.BackgroundTransparency = 1; NT.Text = title; NT.TextColor3 = Theme.Text
    NT.TextXAlignment = Enum.TextXAlignment.Left; NT.Font = Enum.Font.GothamBold; NT.TextSize = 14; NT.ZIndex = 202

    local NTx = Instance.new("TextLabel", NF)
    NTx.Size = UDim2.new(1, -25, 0, 22); NTx.Position = UDim2.new(0, 18, 0, 32)
    NTx.BackgroundTransparency = 1; NTx.Text = text; NTx.TextColor3 = Theme.TextDim
    NTx.TextXAlignment = Enum.TextXAlignment.Left; NTx.Font = Enum.Font.Gotham; NTx.TextSize = 13; NTx.ZIndex = 202

    TweenService:Create(NF, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(1, 0, 0, 65)}):Play()
    task.delay(duration, function()
        TweenService:Create(NF, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {Size = UDim2.new(1, 0, 0, 0)}):Play()
        task.wait(0.45); NF:Destroy()
    end)
end

-- ==================== ESP SETTINGS POPUP ====================
local ESPSettingsBG = Instance.new("Frame")
ESPSettingsBG.Size = UDim2.new(1, 0, 1, 0)
ESPSettingsBG.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ESPSettingsBG.BackgroundTransparency = 1
ESPSettingsBG.Visible = false; ESPSettingsBG.ZIndex = 160; ESPSettingsBG.Parent = ScreenGui

local ESPSettingsClick = Instance.new("TextButton", ESPSettingsBG)
ESPSettingsClick.Size = UDim2.new(1, 0, 1, 0); ESPSettingsClick.BackgroundTransparency = 1
ESPSettingsClick.Text = ""; ESPSettingsClick.ZIndex = 160

local ESPSettingsFrame = Instance.new("Frame")
ESPSettingsFrame.Size = UDim2.new(0, 280, 0, 0)
ESPSettingsFrame.Position = UDim2.new(0.5, -140, 0.5, -190)
ESPSettingsFrame.BackgroundColor3 = Theme.BG
ESPSettingsFrame.ClipsDescendants = true; ESPSettingsFrame.Visible = false
ESPSettingsFrame.ZIndex = 161; ESPSettingsFrame.Parent = ScreenGui
Instance.new("UICorner", ESPSettingsFrame).CornerRadius = UDim.new(0, 14)
local ESPS = Instance.new("UIStroke", ESPSettingsFrame)
ESPS.Color = Theme.StrokeAccent; ESPS.Thickness = 1; ESPS.Transparency = 0.6

local ESTop = Instance.new("Frame", ESPSettingsFrame)
ESTop.Size = UDim2.new(1, 0, 0, 40); ESTop.BackgroundColor3 = Theme.TopBar
ESTop.BorderSizePixel = 0; ESTop.ZIndex = 162
Instance.new("UICorner", ESTop).CornerRadius = UDim.new(0, 14)
Instance.new("Frame", ESTop).Size = UDim2.new(1, 0, 0, 14)
ESTop:GetChildren()[#ESTop:GetChildren()].Position = UDim2.new(0, 0, 1, -14)
ESTop:GetChildren()[#ESTop:GetChildren()].BackgroundColor3 = Theme.TopBar
ESTop:GetChildren()[#ESTop:GetChildren()].BorderSizePixel = 0
ESTop:GetChildren()[#ESTop:GetChildren()].ZIndex = 162

local ESTitleL = Instance.new("TextLabel", ESTop)
ESTitleL.Size = UDim2.new(1, -50, 1, 0); ESTitleL.Position = UDim2.new(0, 14, 0, 0)
ESTitleL.BackgroundTransparency = 1; ESTitleL.Text = "ESP Settings"
ESTitleL.TextColor3 = Theme.Accent; ESTitleL.TextXAlignment = Enum.TextXAlignment.Left
ESTitleL.Font = Enum.Font.GothamBold; ESTitleL.TextSize = 14; ESTitleL.ZIndex = 163

local ESCloseBtn = Instance.new("TextButton", ESTop)
ESCloseBtn.Size = UDim2.new(0, 28, 0, 28); ESCloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
ESCloseBtn.BackgroundColor3 = Theme.BtnRed; ESCloseBtn.Text = "✕"
ESCloseBtn.TextColor3 = Theme.Text; ESCloseBtn.Font = Enum.Font.GothamBold
ESCloseBtn.TextSize = 13; ESCloseBtn.AutoButtonColor = false; ESCloseBtn.ZIndex = 164
Instance.new("UICorner", ESCloseBtn).CornerRadius = UDim.new(0, 7)

local ESContent = Instance.new("ScrollingFrame", ESPSettingsFrame)
ESContent.Size = UDim2.new(1, -14, 1, -50); ESContent.Position = UDim2.new(0, 7, 0, 46)
ESContent.BackgroundTransparency = 1; ESContent.ScrollBarThickness = 2
ESContent.BorderSizePixel = 0; ESContent.AutomaticCanvasSize = Enum.AutomaticSize.Y; ESContent.ZIndex = 162
Instance.new("UIListLayout", ESContent).Padding = UDim.new(0, 5)
ESContent:FindFirstChildOfClass("UIListLayout").SortOrder = Enum.SortOrder.LayoutOrder
Instance.new("UIPadding", ESContent).PaddingTop = UDim.new(0, 2)

local function CloseESPSettings()
    TweenService:Create(ESPSettingsBG, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
    TweenService:Create(ESPSettingsFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 280, 0, 0)}):Play()
    task.delay(0.3, function() ESPSettingsBG.Visible = false; ESPSettingsFrame.Visible = false end)
end

local function RebuildESPSettings()
    for _, c in pairs(ESContent:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end

    local function Sec(t)
        local H = Instance.new("TextLabel", ESContent)
        H.Size = UDim2.new(1, 0, 0, 20); H.BackgroundTransparency = 1
        H.Text = "  " .. string.upper(t); H.TextColor3 = Theme.AccentDim
        H.TextXAlignment = Enum.TextXAlignment.Left; H.Font = Enum.Font.GothamBold; H.TextSize = 10; H.ZIndex = 163
    end

    local function Opt(t, sel, cb)
        local F = Instance.new("TextButton", ESContent)
        F.Size = UDim2.new(1, 0, 0, 34); F.BackgroundColor3 = sel and Theme.CardHover or Theme.Card
        F.Text = ""; F.AutoButtonColor = false; F.ZIndex = 163
        Instance.new("UICorner", F).CornerRadius = UDim.new(0, 8)
        local D = Instance.new("Frame", F)
        D.Size = UDim2.new(0, 10, 0, 10); D.Position = UDim2.new(0, 10, 0.5, -5)
        D.BackgroundColor3 = sel and Theme.Accent or Theme.ToggleOff; D.BorderSizePixel = 0; D.ZIndex = 164
        Instance.new("UICorner", D).CornerRadius = UDim.new(1, 0)
        local L = Instance.new("TextLabel", F)
        L.Size = UDim2.new(1, -30, 1, 0); L.Position = UDim2.new(0, 28, 0, 0)
        L.BackgroundTransparency = 1; L.Text = t; L.TextColor3 = sel and Theme.Text or Theme.TextDim
        L.TextXAlignment = Enum.TextXAlignment.Left; L.Font = Enum.Font.GothamSemibold; L.TextSize = 12; L.ZIndex = 164
        F.MouseButton1Click:Connect(cb)
    end

    local function Tog(t, def, cb)
        local F = Instance.new("Frame", ESContent)
        F.Size = UDim2.new(1, 0, 0, 34); F.BackgroundColor3 = Theme.Card; F.BorderSizePixel = 0; F.ZIndex = 163
        Instance.new("UICorner", F).CornerRadius = UDim.new(0, 8)
        local L = Instance.new("TextLabel", F)
        L.Size = UDim2.new(1, -50, 1, 0); L.Position = UDim2.new(0, 10, 0, 0)
        L.BackgroundTransparency = 1; L.Text = t; L.TextColor3 = Theme.Text
        L.TextXAlignment = Enum.TextXAlignment.Left; L.Font = Enum.Font.GothamSemibold; L.TextSize = 12; L.ZIndex = 164
        local BG = Instance.new("Frame", F)
        BG.Size = UDim2.new(0, 36, 0, 18); BG.Position = UDim2.new(1, -44, 0.5, -9)
        BG.BackgroundColor3 = def and Theme.ToggleOn or Theme.ToggleOff; BG.BorderSizePixel = 0; BG.ZIndex = 164
        Instance.new("UICorner", BG).CornerRadius = UDim.new(1, 0)
        local Ci = Instance.new("Frame", BG)
        Ci.Size = UDim2.new(0, 14, 0, 14)
        Ci.Position = def and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        Ci.BackgroundColor3 = def and Theme.BG or Theme.Text; Ci.BorderSizePixel = 0; Ci.ZIndex = 165
        Instance.new("UICorner", Ci).CornerRadius = UDim.new(1, 0)
        local en = def
        local Cl = Instance.new("TextButton", F)
        Cl.Size = UDim2.new(1, 0, 1, 0); Cl.BackgroundTransparency = 1; Cl.Text = ""; Cl.ZIndex = 166
        Cl.MouseButton1Click:Connect(function()
            en = not en
            TweenService:Create(BG, TweenInfo.new(0.25), {BackgroundColor3 = en and Theme.ToggleOn or Theme.ToggleOff}):Play()
            TweenService:Create(Ci, TweenInfo.new(0.25), {Position = en and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = en and Theme.BG or Theme.Text}):Play()
            cb(en)
        end)
    end

    local function Col(t, col, cb)
        local F = Instance.new("TextButton", ESContent)
        F.Size = UDim2.new(1, 0, 0, 34); F.BackgroundColor3 = Theme.Card
        F.Text = ""; F.AutoButtonColor = false; F.ZIndex = 163
        Instance.new("UICorner", F).CornerRadius = UDim.new(0, 8)
        local P = Instance.new("Frame", F)
        P.Size = UDim2.new(0, 16, 0, 16); P.Position = UDim2.new(0, 10, 0.5, -8)
        P.BackgroundColor3 = col; P.BorderSizePixel = 0; P.ZIndex = 164
        Instance.new("UICorner", P).CornerRadius = UDim.new(0, 4)
        Instance.new("UIStroke", P).Color = Theme.Stroke
        local L = Instance.new("TextLabel", F)
        L.Size = UDim2.new(1, -40, 1, 0); L.Position = UDim2.new(0, 34, 0, 0)
        L.BackgroundTransparency = 1; L.Text = t; L.TextColor3 = Theme.Text
        L.TextXAlignment = Enum.TextXAlignment.Left; L.Font = Enum.Font.GothamSemibold; L.TextSize = 12; L.ZIndex = 164
        F.MouseEnter:Connect(function() TweenService:Create(F, TweenInfo.new(0.15), {BackgroundColor3 = Theme.CardHover}):Play() end)
        F.MouseLeave:Connect(function() TweenService:Create(F, TweenInfo.new(0.15), {BackgroundColor3 = Theme.Card}):Play() end)
        F.MouseButton1Click:Connect(cb)
    end

    Sec("TRYB ESP")
    Opt("Model (Highlight)", ESPSettings.Mode == "Model", function()
        ESPSettings.Mode = "Model"; RebuildESPSettings(); RefreshESP(); Notify("ESP", "Tryb: Model", 2)
    end)
    Opt("Box (Drawing)", ESPSettings.Mode == "Box", function()
        ESPSettings.Mode = "Box"; RebuildESPSettings(); RefreshESP(); Notify("ESP", "Tryb: Box", 2)
    end)

    Sec("KOLOR")
    for _, c in ipairs({
        {"Biały", Color3.fromRGB(255, 255, 255)}, {"Niebieski", Color3.fromRGB(0, 170, 255)},
        {"Czerwony", Color3.fromRGB(255, 50, 50)}, {"Zielony", Color3.fromRGB(50, 255, 80)},
        {"Żółty", Color3.fromRGB(255, 255, 50)}, {"Fioletowy", Color3.fromRGB(170, 50, 255)},
        {"Różowy", Color3.fromRGB(255, 80, 180)}, {"Pomarańczowy", Color3.fromRGB(255, 150, 30)},
    }) do
        Col(c[1], c[2], function()
            ESPSettings.Color = c[2]; RefreshESP(); Notify("ESP", "Kolor: " .. c[1], 2)
        end)
    end

    Sec("HEALTHBAR")
    Tog("Pokaż Healthbar", ESPSettings.ShowHealth, function(en)
        ESPSettings.ShowHealth = en; RefreshESP(); Notify("Healthbar", en and "Włączono" or "Wyłączono", 2)
    end)
end

local function OpenESPSettings()
    RebuildESPSettings()
    ESPSettingsBG.Visible = true; ESPSettingsFrame.Visible = true
    ESPSettingsFrame.Size = UDim2.new(0, 280, 0, 0); ESPSettingsBG.BackgroundTransparency = 1
    TweenService:Create(ESPSettingsBG, TweenInfo.new(0.3), {BackgroundTransparency = 0.5}):Play()
    TweenService:Create(ESPSettingsFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 280, 0, 400)}):Play()
end

ESCloseBtn.MouseButton1Click:Connect(CloseESPSettings)
ESPSettingsClick.MouseButton1Click:Connect(CloseESPSettings)

-- ==================== CONFIG POPUP ====================
local PopupBG = Instance.new("Frame")
PopupBG.Size = UDim2.new(1, 0, 1, 0); PopupBG.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
PopupBG.BackgroundTransparency = 1; PopupBG.Visible = false; PopupBG.ZIndex = 150; PopupBG.Parent = ScreenGui
local PopupBGBtn = Instance.new("TextButton", PopupBG)
PopupBGBtn.Size = UDim2.new(1, 0, 1, 0); PopupBGBtn.BackgroundTransparency = 1; PopupBGBtn.Text = ""; PopupBGBtn.ZIndex = 150

local PopupFrame = Instance.new("Frame")
PopupFrame.Size = UDim2.new(0, 320, 0, 0); PopupFrame.Position = UDim2.new(0.5, -160, 0.5, -150)
PopupFrame.BackgroundColor3 = Theme.BG; PopupFrame.ClipsDescendants = true
PopupFrame.Visible = false; PopupFrame.ZIndex = 151; PopupFrame.Parent = ScreenGui
Instance.new("UICorner", PopupFrame).CornerRadius = UDim.new(0, 14)
Instance.new("UIStroke", PopupFrame).Color = Theme.StrokeAccent

local PTop = Instance.new("Frame", PopupFrame)
PTop.Size = UDim2.new(1, 0, 0, 42); PTop.BackgroundColor3 = Theme.TopBar; PTop.ZIndex = 152
Instance.new("UICorner", PTop).CornerRadius = UDim.new(0, 14)
Instance.new("Frame", PTop).Size = UDim2.new(1, 0, 0, 14)
PTop:GetChildren()[#PTop:GetChildren()].Position = UDim2.new(0, 0, 1, -14)
PTop:GetChildren()[#PTop:GetChildren()].BackgroundColor3 = Theme.TopBar; PTop:GetChildren()[#PTop:GetChildren()].ZIndex = 152

local PopupTitle = Instance.new("TextLabel", PTop)
PopupTitle.Size = UDim2.new(1, -50, 1, 0); PopupTitle.Position = UDim2.new(0, 14, 0, 0)
PopupTitle.BackgroundTransparency = 1; PopupTitle.TextColor3 = Theme.Accent
PopupTitle.TextXAlignment = Enum.TextXAlignment.Left; PopupTitle.Font = Enum.Font.GothamBold; PopupTitle.TextSize = 15; PopupTitle.ZIndex = 153

local PopupCloseBtn = Instance.new("TextButton", PTop)
PopupCloseBtn.Size = UDim2.new(0, 28, 0, 28); PopupCloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
PopupCloseBtn.BackgroundColor3 = Theme.BtnRed; PopupCloseBtn.Text = "✕"; PopupCloseBtn.TextColor3 = Theme.Text
PopupCloseBtn.Font = Enum.Font.GothamBold; PopupCloseBtn.TextSize = 13; PopupCloseBtn.AutoButtonColor = false; PopupCloseBtn.ZIndex = 154
Instance.new("UICorner", PopupCloseBtn).CornerRadius = UDim.new(0, 7)

local PopupScroll = Instance.new("ScrollingFrame", PopupFrame)
PopupScroll.Size = UDim2.new(1, -20, 1, -56); PopupScroll.Position = UDim2.new(0, 10, 0, 48)
PopupScroll.BackgroundTransparency = 1; PopupScroll.ScrollBarThickness = 3
PopupScroll.ScrollBarImageColor3 = Theme.Accent; PopupScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; PopupScroll.ZIndex = 152
Instance.new("UIListLayout", PopupScroll).Padding = UDim.new(0, 6)
PopupScroll:FindFirstChildOfClass("UIListLayout").SortOrder = Enum.SortOrder.LayoutOrder
Instance.new("UIPadding", PopupScroll).PaddingTop = UDim.new(0, 4)

local PopupCallback = nil

local function ClosePopup()
    TweenService:Create(PopupBG, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
    TweenService:Create(PopupFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 320, 0, 0)}):Play()
    task.delay(0.3, function() PopupBG.Visible = false; PopupFrame.Visible = false end)
end

local function OpenPopup(title, cb)
    PopupCallback = cb; PopupTitle.Text = title
    for _, c in pairs(PopupScroll:GetChildren()) do if c:IsA("TextButton") or c:IsA("Frame") then c:Destroy() end end
    local configs = GetConfigList()
    if #configs == 0 then
        local E = Instance.new("Frame", PopupScroll)
        E.Size = UDim2.new(1, 0, 0, 44); E.BackgroundColor3 = Theme.Card; E.ZIndex = 153
        Instance.new("UICorner", E).CornerRadius = UDim.new(0, 8)
        Instance.new("TextLabel", E).Size = UDim2.new(1, -20, 1, 0)
        E:GetChildren()[#E:GetChildren()].Position = UDim2.new(0, 10, 0, 0)
        E:GetChildren()[#E:GetChildren()].BackgroundTransparency = 1; E:GetChildren()[#E:GetChildren()].Text = "Brak configów"
        E:GetChildren()[#E:GetChildren()].TextColor3 = Theme.TextDim; E:GetChildren()[#E:GetChildren()].Font = Enum.Font.Gotham
        E:GetChildren()[#E:GetChildren()].TextSize = 13; E:GetChildren()[#E:GetChildren()].ZIndex = 154
    else
        for i, n in ipairs(configs) do
            local It = Instance.new("TextButton", PopupScroll)
            It.Size = UDim2.new(1, 0, 0, 44); It.BackgroundColor3 = Theme.Card
            It.Text = ""; It.AutoButtonColor = false; It.ZIndex = 153; It.LayoutOrder = i
            Instance.new("UICorner", It).CornerRadius = UDim.new(0, 8)
            local Nm = Instance.new("TextLabel", It)
            Nm.Size = UDim2.new(1, -20, 1, 0); Nm.Position = UDim2.new(0, 14, 0, 0)
            Nm.BackgroundTransparency = 1; Nm.Text = "📄  " .. n; Nm.TextColor3 = Theme.Text
            Nm.TextXAlignment = Enum.TextXAlignment.Left; Nm.Font = Enum.Font.GothamSemibold; Nm.TextSize = 13; Nm.ZIndex = 154
            It.MouseEnter:Connect(function() TweenService:Create(It, TweenInfo.new(0.15), {BackgroundColor3 = Theme.CardHover}):Play() end)
            It.MouseLeave:Connect(function() TweenService:Create(It, TweenInfo.new(0.15), {BackgroundColor3 = Theme.Card}):Play() end)
            It.MouseButton1Click:Connect(function() ClosePopup(); task.wait(0.15); if PopupCallback then PopupCallback(n) end end)
        end
    end
    PopupBG.Visible = true; PopupFrame.Visible = true
    PopupFrame.Size = UDim2.new(0, 320, 0, 0); PopupBG.BackgroundTransparency = 1
    TweenService:Create(PopupBG, TweenInfo.new(0.3), {BackgroundTransparency = 0.5}):Play()
    TweenService:Create(PopupFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 320, 0, 300)}):Play()
end

PopupCloseBtn.MouseButton1Click:Connect(ClosePopup)
PopupBGBtn.MouseButton1Click:Connect(ClosePopup)

-- ==================== MAIN FRAME ====================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 540, 0, 400)
MainFrame.Position = UDim2.new(0.5, -270, 0.5, -200)
MainFrame.BackgroundColor3 = Theme.BG
MainFrame.Visible = false; MainFrame.ClipsDescendants = true; MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)
local MStk = Instance.new("UIStroke", MainFrame); MStk.Color = Theme.StrokeAccent; MStk.Thickness = 1; MStk.Transparency = 0.6

local TopBar = Instance.new("Frame", MainFrame)
TopBar.Size = UDim2.new(1, 0, 0, 38); TopBar.BackgroundColor3 = Theme.TopBar; TopBar.ZIndex = 10
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 14)
local TBF = Instance.new("Frame", TopBar)
TBF.Size = UDim2.new(1, 0, 0, 16); TBF.Position = UDim2.new(0, 0, 1, -16); TBF.BackgroundColor3 = Theme.TopBar; TBF.ZIndex = 10

Instance.new("TextLabel", TopBar).Size = UDim2.new(1, -80, 1, 0)
local TL = TopBar:GetChildren()[#TopBar:GetChildren()]
TL.Position = UDim2.new(0, 14, 0, 0); TL.BackgroundTransparency = 1; TL.Text = "◆ Modern Test Menu"
TL.TextColor3 = Theme.Accent; TL.TextXAlignment = Enum.TextXAlignment.Left
TL.Font = Enum.Font.GothamBold; TL.TextSize = 15; TL.ZIndex = 11

Instance.new("TextLabel", TopBar).Size = UDim2.new(0, 55, 1, 0)
local VL = TopBar:GetChildren()[#TopBar:GetChildren()]
VL.Position = UDim2.new(1, -62, 0, 0); VL.BackgroundTransparency = 1; VL.Text = "v12"
VL.TextColor3 = Theme.TextDim; VL.Font = Enum.Font.Gotham; VL.TextSize = 11; VL.ZIndex = 11

local dragging = false; local dragStart, startPos
TopBar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; dragStart = i.Position; startPos = MainFrame.Position end end)
TopBar.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dragStart
        TweenService:Create(MainFrame, TweenInfo.new(0.08, Enum.EasingStyle.Quint), {Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)}):Play()
    end
end)

local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 130, 1, -38); Sidebar.Position = UDim2.new(0, 0, 0, 38)
Sidebar.BackgroundColor3 = Theme.Sidebar; Sidebar.ZIndex = 10; Sidebar.ClipsDescendants = true
Instance.new("Frame", Sidebar).Size = UDim2.new(0, 1, 1, 0)
Sidebar:GetChildren()[#Sidebar:GetChildren()].Position = UDim2.new(1, 0, 0, 0)
Sidebar:GetChildren()[#Sidebar:GetChildren()].BackgroundColor3 = Theme.Stroke; Sidebar:GetChildren()[#Sidebar:GetChildren()].ZIndex = 11

local SH = Instance.new("Frame", Sidebar); SH.Size = UDim2.new(1, 0, 1, 0); SH.BackgroundTransparency = 1; SH.ZIndex = 11
Instance.new("UIListLayout", SH).SortOrder = Enum.SortOrder.LayoutOrder
SH:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 5)
SH:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = Enum.HorizontalAlignment.Center
Instance.new("UIPadding", SH).PaddingTop = UDim.new(0, 10)

local ContentArea = Instance.new("Frame", MainFrame)
ContentArea.Size = UDim2.new(1, -140, 1, -48); ContentArea.Position = UDim2.new(0, 135, 0, 43)
ContentArea.BackgroundTransparency = 1; ContentArea.ZIndex = 10; ContentArea.ClipsDescendants = true

local Pages = {}; local CatBtns = {}; local CatLbls = {}; local CatIcons = {}

local function CreatePage(n)
    local p = Instance.new("ScrollingFrame", ContentArea)
    p.Size = UDim2.new(1, 0, 1, 0); p.BackgroundTransparency = 1; p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Theme.Accent; p.Visible = false; p.AutomaticCanvasSize = Enum.AutomaticSize.Y; p.ZIndex = 11
    local L = Instance.new("UIListLayout", p); L.Padding = UDim.new(0, 8); L.SortOrder = Enum.SortOrder.LayoutOrder
    local Pd = Instance.new("UIPadding", p); Pd.PaddingTop = UDim.new(0, 5); Pd.PaddingLeft = UDim.new(0, 8)
    Pd.PaddingRight = UDim.new(0, 8); Pd.PaddingBottom = UDim.new(0, 10)
    Pages[n] = p; return p
end

local function SwitchCat(n)
    ActiveCategory = n
    for k, p in pairs(Pages) do p.Visible = (k == n) end
    for k, b in pairs(CatBtns) do
        local a = (k == n)
        TweenService:Create(b, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundColor3 = a and Theme.CardHover or Theme.Card}):Play()
        if CatLbls[k] then TweenService:Create(CatLbls[k], TweenInfo.new(0.3), {TextColor3 = a and Theme.Text or Theme.TextDim}):Play() end
        if CatIcons[k] then TweenService:Create(CatIcons[k], TweenInfo.new(0.3), {TextColor3 = a and Theme.Accent or Theme.TextDim}):Play() end
    end
end

local function CreateCatBtn(n, ic, ord)
    local B = Instance.new("TextButton", SH)
    B.Size = UDim2.new(1, -12, 0, 36); B.BackgroundColor3 = Theme.Card; B.Text = ""; B.LayoutOrder = ord; B.AutoButtonColor = false; B.ZIndex = 12
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    local I = Instance.new("TextLabel", B); I.Size = UDim2.new(0, 26, 1, 0); I.Position = UDim2.new(0, 8, 0, 0)
    I.BackgroundTransparency = 1; I.Text = ic; I.TextColor3 = Theme.TextDim; I.Font = Enum.Font.GothamBold; I.TextSize = 15; I.ZIndex = 13
    local L = Instance.new("TextLabel", B); L.Size = UDim2.new(1, -40, 1, 0); L.Position = UDim2.new(0, 34, 0, 0)
    L.BackgroundTransparency = 1; L.Text = n; L.TextColor3 = Theme.TextDim
    L.TextXAlignment = Enum.TextXAlignment.Left; L.Font = Enum.Font.GothamSemibold; L.TextSize = 12; L.ZIndex = 13
    CatBtns[n] = B; CatLbls[n] = L; CatIcons[n] = I
    B.MouseButton1Click:Connect(function() SwitchCat(n) end)
end

local function SecHead(p, t)
    local H = Instance.new("TextLabel", p); H.Size = UDim2.new(1, 0, 0, 24); H.BackgroundTransparency = 1
    H.Text = "  " .. string.upper(t); H.TextColor3 = Theme.AccentDim
    H.TextXAlignment = Enum.TextXAlignment.Left; H.Font = Enum.Font.GothamBold; H.TextSize = 11; H.ZIndex = 12
end

local function MkToggle(p, t, def, cb)
    local F = Instance.new("Frame", p); F.Size = UDim2.new(1, 0, 0, 40); F.BackgroundColor3 = Theme.Card; F.ZIndex = 12
    Instance.new("UICorner", F).CornerRadius = UDim.new(0, 8)
    local L = Instance.new("TextLabel", F); L.Size = UDim2.new(1, -65, 1, 0); L.Position = UDim2.new(0, 12, 0, 0)
    L.BackgroundTransparency = 1; L.Text = t; L.TextColor3 = Theme.Text
    L.TextXAlignment = Enum.TextXAlignment.Left; L.Font = Enum.Font.GothamSemibold; L.TextSize = 13; L.ZIndex = 13
    local BG = Instance.new("Frame", F); BG.Size = UDim2.new(0, 42, 0, 22); BG.Position = UDim2.new(1, -52, 0.5, -11)
    BG.BackgroundColor3 = def and Theme.ToggleOn or Theme.ToggleOff; BG.ZIndex = 13
    Instance.new("UICorner", BG).CornerRadius = UDim.new(1, 0)
    local C = Instance.new("Frame", BG); C.Size = UDim2.new(0, 16, 0, 16)
    C.Position = def and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    C.BackgroundColor3 = def and Theme.BG or Theme.Text; C.ZIndex = 14
    Instance.new("UICorner", C).CornerRadius = UDim.new(1, 0)
    local en = def
    local Cl = Instance.new("TextButton", F); Cl.Size = UDim2.new(1, 0, 1, 0); Cl.BackgroundTransparency = 1; Cl.Text = ""; Cl.ZIndex = 15
    Cl.MouseButton1Click:Connect(function()
        en = not en
        TweenService:Create(BG, TweenInfo.new(0.3), {BackgroundColor3 = en and Theme.ToggleOn or Theme.ToggleOff}):Play()
        TweenService:Create(C, TweenInfo.new(0.3), {Position = en and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8), BackgroundColor3 = en and Theme.BG or Theme.Text}):Play()
        cb(en)
    end)
    return F
end

local function MkSlider(p, t, mn, mx, def, cb)
    local F = Instance.new("Frame", p); F.Size = UDim2.new(1, 0, 0, 55); F.BackgroundColor3 = Theme.Card; F.ZIndex = 12
    Instance.new("UICorner", F).CornerRadius = UDim.new(0, 8)
    local L = Instance.new("TextLabel", F); L.Size = UDim2.new(1, -60, 0, 22); L.Position = UDim2.new(0, 12, 0, 5)
    L.BackgroundTransparency = 1; L.Text = t; L.TextColor3 = Theme.Text
    L.TextXAlignment = Enum.TextXAlignment.Left; L.Font = Enum.Font.GothamSemibold; L.TextSize = 13; L.ZIndex = 13
    local VLb = Instance.new("TextLabel", F); VLb.Size = UDim2.new(0, 50, 0, 22); VLb.Position = UDim2.new(1, -58, 0, 5)
    VLb.BackgroundTransparency = 1; VLb.Text = tostring(def); VLb.TextColor3 = Theme.Accent
    VLb.Font = Enum.Font.GothamBold; VLb.TextSize = 13; VLb.ZIndex = 13
    local SBG = Instance.new("Frame", F); SBG.Size = UDim2.new(1, -24, 0, 6); SBG.Position = UDim2.new(0, 12, 0, 37)
    SBG.BackgroundColor3 = Theme.SliderBG; SBG.ZIndex = 13; Instance.new("UICorner", SBG).CornerRadius = UDim.new(1, 0)
    local Fl = Instance.new("Frame", SBG); Fl.Size = UDim2.new((def-mn)/(mx-mn), 0, 1, 0); Fl.BackgroundColor3 = Theme.SliderFill; Fl.ZIndex = 14
    Instance.new("UICorner", Fl).CornerRadius = UDim.new(1, 0)
    local Kn = Instance.new("Frame", SBG); Kn.Size = UDim2.new(0, 14, 0, 14); Kn.Position = UDim2.new((def-mn)/(mx-mn), -7, 0.5, -7)
    Kn.BackgroundColor3 = Theme.Accent; Kn.ZIndex = 15; Instance.new("UICorner", Kn).CornerRadius = UDim.new(1, 0)
    local sl = false
    local SB = Instance.new("TextButton", F); SB.Size = UDim2.new(1, 10, 0, 26); SB.Position = UDim2.new(0, -5, 0, 26)
    SB.BackgroundTransparency = 1; SB.Text = ""; SB.ZIndex = 16
    SB.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then sl = true end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then sl = false end end)
    UserInputService.InputChanged:Connect(function(i)
        if sl and i.UserInputType == Enum.UserInputType.MouseMovement then
            local r = math.clamp((i.Position.X - SBG.AbsolutePosition.X) / SBG.AbsoluteSize.X, 0, 1)
            local v = math.floor(mn + (mx-mn) * r)
            Fl.Size = UDim2.new(r, 0, 1, 0); Kn.Position = UDim2.new(r, -7, 0.5, -7); VLb.Text = tostring(v); cb(v)
        end
    end)
end

local function MkBtn(p, t, ic, col, cb)
    local B = Instance.new("TextButton", p); B.Size = UDim2.new(1, 0, 0, 42); B.BackgroundColor3 = col
    B.Text = ""; B.AutoButtonColor = false; B.ZIndex = 12; Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    local I = Instance.new("TextLabel", B); I.Size = UDim2.new(0, 30, 1, 0); I.Position = UDim2.new(0, 12, 0, 0)
    I.BackgroundTransparency = 1; I.Text = ic; I.Font = Enum.Font.GothamBold; I.TextSize = 16; I.ZIndex = 13
    local Lb = Instance.new("TextLabel", B); Lb.Size = UDim2.new(1, -50, 1, 0); Lb.Position = UDim2.new(0, 42, 0, 0)
    Lb.BackgroundTransparency = 1; Lb.Text = t; Lb.TextColor3 = Theme.Text
    Lb.TextXAlignment = Enum.TextXAlignment.Left; Lb.Font = Enum.Font.GothamBold; Lb.TextSize = 13; Lb.ZIndex = 13
    B.MouseEnter:Connect(function() TweenService:Create(B, TweenInfo.new(0.2), {BackgroundColor3 = Color3.new(math.min(col.R+0.1,1), math.min(col.G+0.1,1), math.min(col.B+0.1,1))}):Play() end)
    B.MouseLeave:Connect(function() TweenService:Create(B, TweenInfo.new(0.2), {BackgroundColor3 = col}):Play() end)
    B.MouseButton1Click:Connect(cb)
end

local function MkInput(p, ph)
    local F = Instance.new("Frame", p); F.Size = UDim2.new(1, 0, 0, 42); F.BackgroundColor3 = Theme.Card; F.ZIndex = 12
    Instance.new("UICorner", F).CornerRadius = UDim.new(0, 8)
    local St = Instance.new("UIStroke", F); St.Color = Theme.Stroke; St.Thickness = 1
    local TB = Instance.new("TextBox", F); TB.Size = UDim2.new(1, -24, 1, 0); TB.Position = UDim2.new(0, 12, 0, 0)
    TB.BackgroundTransparency = 1; TB.Text = ""; TB.PlaceholderText = ph; TB.PlaceholderColor3 = Theme.TextDim
    TB.TextColor3 = Theme.Text; TB.Font = Enum.Font.GothamSemibold; TB.TextSize = 13
    TB.TextXAlignment = Enum.TextXAlignment.Left; TB.ClearTextOnFocus = false; TB.ZIndex = 13
    TB.Focused:Connect(function() TweenService:Create(St, TweenInfo.new(0.2), {Color = Theme.Accent}):Play() end)
    TB.FocusLost:Connect(function() TweenService:Create(St, TweenInfo.new(0.2), {Color = Theme.Stroke}):Play() end)
    return TB
end

-- ==================== BUILD ====================
CreateCatBtn("Movement", "🏃", 1)
CreateCatBtn("ESP", "👁", 2)
CreateCatBtn("Config", "💾", 3)

local MP = CreatePage("Movement")
local EP = CreatePage("ESP")
local CP = CreatePage("Config")

MP.Visible = true
CatBtns["Movement"].BackgroundColor3 = Theme.CardHover
CatLbls["Movement"].TextColor3 = Theme.Text
CatIcons["Movement"].TextColor3 = Theme.Accent

-- Movement
SecHead(MP, "SPEED")
MkSlider(MP, "Walk Speed", 16, 1000, 16, function(v)
    SpeedValue = v
    if player.Character and player.Character:FindFirstChild("Humanoid") then player.Character.Humanoid.WalkSpeed = v end
end)
SecHead(MP, "MOVEMENT")
MkToggle(MP, "Infinite Jump", false, function(e) InfiniteJumpEnabled = e; Notify("Infinite Jump", e and "ON ✅" or "OFF ❌", 2.5) end)
MkToggle(MP, "Noclip", false, function(e) NoclipEnabled = e; Notify("Noclip", e and "ON ✅" or "OFF ❌", 2.5) end)

-- ESP
SecHead(EP, "PLAYERS")
MkToggle(EP, "Player ESP", false, function(e)
    ESPEnabled = e; RefreshESP()
    Notify("ESP", e and "ON ✅" or "OFF ❌", 2.5)
end)
MkBtn(EP, "ESP Settings", "⚙️", Theme.Card, OpenESPSettings)
local HL = Instance.new("TextLabel", EP); HL.Size = UDim2.new(1, 0, 0, 20); HL.BackgroundTransparency = 1
HL.Text = "  💡 Kliknij ESP Settings - tryb, kolor, healthbar"; HL.TextColor3 = Theme.TextDim
HL.TextXAlignment = Enum.TextXAlignment.Left; HL.Font = Enum.Font.Gotham; HL.TextSize = 11; HL.ZIndex = 12

-- Config
SecHead(CP, "ZAPISZ")
local CI = MkInput(CP, "Nazwa configa...")
MkBtn(CP, "Zapisz Config", "💾", Theme.BtnBlue, function()
    local n = CI.Text; if n == "" then Notify("❌", "Wpisz nazwę!", 3); return end
    local ok, err = pcall(function() SaveConfig(n) end)
    if ok then Notify("💾", "Zapisano: " .. n, 3); CI.Text = "" else Notify("❌", tostring(err), 4) end
end)
SecHead(CP, "ZARZĄDZAJ")
MkBtn(CP, "Załaduj Config", "📂", Theme.BtnGreen, function()
    OpenPopup("📂 Załaduj", function(n)
        local ok, err = pcall(function() LoadSettingsData(HttpService:JSONDecode(readfile(ConfigFolder .. "/" .. n .. ".json"))) end)
        if ok then Notify("📂", "Załadowano: " .. n, 3) else Notify("❌", tostring(err), 3) end
    end)
end)
MkBtn(CP, "Zaktualizuj Config", "🔄", Theme.BtnYellow, function()
    OpenPopup("🔄 Zaktualizuj", function(n)
        local ok, err = pcall(function() SaveConfig(n) end)
        if ok then Notify("🔄", "Zaktualizowano: " .. n, 3) else Notify("❌", tostring(err), 3) end
    end)
end)
MkBtn(CP, "Usuń Config", "🗑️", Theme.BtnRed, function()
    OpenPopup("🗑️ Usuń", function(n)
        local ok, err = pcall(function() delfile(ConfigFolder .. "/" .. n .. ".json") end)
        if ok then Notify("🗑️", "Usunięto: " .. n, 3) else Notify("❌", tostring(err), 3) end
    end)
end)

-- ==================== LOGIKA ====================
RunService.Stepped:Connect(function()
    if NoclipEnabled and player.Character then
        for _, p in pairs(player.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if InfiniteJumpEnabled and player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

task.spawn(function()
    while true do task.wait(0.1)
        if SpeedValue > 16 and player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = SpeedValue
        end
    end
end)

player.CharacterAdded:Connect(function(c)
    character = c; task.wait(0.5)
    if SpeedValue > 16 and c:FindFirstChild("Humanoid") then c.Humanoid.WalkSpeed = SpeedValue end
    if ESPEnabled then task.wait(1) RefreshESP() end
end)

-- Menu toggle
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        MenuOpen = not MenuOpen
        if MenuOpen then
            MainFrame.Visible = true; MainFrame.Size = UDim2.new(0, 540, 0, 0); MainFrame.BackgroundTransparency = 1
            TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 540, 0, 400), BackgroundTransparency = 0}):Play()
        else
            TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 540, 0, 0), BackgroundTransparency = 1}):Play()
            task.delay(0.4, function() if not MenuOpen then MainFrame.Visible = false end end)
        end
        Notify("Menu", MenuOpen and "Otwarto ✅" or "Zamknięto ❌", 2)
    end
end)

-- Cleanup on destroy
ScreenGui.Destroying:Connect(function()
    ClearAllESP()
end)

Notify("◆ Modern Test Menu v12", "Prawy CTRL = menu", 5)
print("[v12] Drawing Box ESP + Healthbar")
