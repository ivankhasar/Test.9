-- === Delta Mobile | Исправленный Aimbot + Только контур круга + Меню ===

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Settings = {
    Aimbot = {Enabled = false, FOV = 130, Smooth = 6, TeamCheck = true},
    ESP = {Enabled = true, Boxes = true, Names = true, Health = true, Tracers = true, Color = Color3.fromRGB(0, 255, 100)},
    FOVCircle = {Enabled = true, Color = Color3.fromRGB(255, 70, 70)}
}

local ESPObjects = {}
local FOVCircle = Drawing.new("Circle")

-- FOV Circle (только контур)
RunService.RenderStepped:Connect(function()
    FOVCircle.Visible = Settings.FOVCircle.Enabled and Settings.Aimbot.Enabled
    if FOVCircle.Visible then
        FOVCircle.Position = Camera.ViewportSize / 2
        FOVCircle.Radius = Settings.Aimbot.FOV
        FOVCircle.Color = Settings.FOVCircle.Color
        FOVCircle.Thickness = 2
        FOVCircle.Transparency = 0.85
        FOVCircle.Filled = false   -- Только контур
        FOVCircle.NumSides = 64
    end
end)

-- ESP (оставлен как был)
RunService.RenderStepped:Connect(function()
    if not Settings.ESP.Enabled then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not plr.Character then continue end
        local char = plr.Character
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
        local head = char:FindFirstChild("Head")
        local hum = char:FindFirstChild("Humanoid")
        if not root or not head then continue end

        if not ESPObjects[plr] then
            local box = Drawing.new("Square") box.Thickness=2.5 box.Filled=false box.Color=Settings.ESP.Color
            local name = Drawing.new("Text") name.Size=13 name.Center=true name.Outline=true name.Color=Color3.new(1,1,1)
            local health = Drawing.new("Text") health.Size=12 health.Center=true health.Outline=true health.Color=Color3.new(0,1,0)
            local tracer = Drawing.new("Line") tracer.Thickness=1.8 tracer.Color=Settings.ESP.Color
            ESPObjects[plr] = {Box=box, Name=name, Health=health, Tracer=tracer}
        end

        local esp = ESPObjects[plr]
        local rp = Camera:WorldToViewportPoint(root.Position)
        local hp = Camera:WorldToViewportPoint(head.Position)

        if rp.Z > 0 then
            local r = Vector2.new(rp.X, rp.Y)
            local h = Vector2.new(hp.X, hp.Y)
            local height = (r.Y - h.Y) * 1.9
            local width = height * 0.5

            esp.Box.Size = Vector2.new(width, height)
            esp.Box.Position = Vector2.new(r.X - width/2, h.Y)
            esp.Box.Visible = Settings.ESP.Boxes

            esp.Name.Text = plr.Name
            esp.Name.Position = Vector2.new(r.X, h.Y - 18)
            esp.Name.Visible = Settings.ESP.Names

            if hum then
                esp.Health.Text = math.floor(hum.Health) .. "%"
                esp.Health.Position = Vector2.new(r.X + width/2 + 8, r.Y)
                esp.Health.Visible = Settings.ESP.Health
            end

            esp.Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y - 50)
            esp.Tracer.To = r
            esp.Tracer.Visible = Settings.ESP.Tracers
        else
            for _, o in pairs(esp) do o.Visible = false end
        end
    end
end)

-- Aimbot (улучшен для мобильного)
local function GetClosest()
    local mouse = UserInputService:GetMouseLocation()
    local closest, dist = nil, Settings.Aimbot.FOV

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not plr.Character then continue end
        if Settings.Aimbot.TeamCheck and plr.Team == LocalPlayer.Team then continue end

        local head = plr.Character:FindFirstChild("Head")
        if head then
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
            if onScreen then
                local d = (mouse - Vector2.new(pos.X, pos.Y)).Magnitude
                if d < dist then
                    dist = d
                    closest = plr
                end
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if not Settings.Aimbot.Enabled then return end
    local target = GetClosest()
    if target and target.Character and target.Character:FindFirstChild("Head") then
        local headPos = Camera:WorldToViewportPoint(target.Character.Head.Position)
        local mousePos = UserInputService:GetMouseLocation()
        local delta = (Vector2.new(headPos.X, headPos.Y) - mousePos) / Settings.Aimbot.Smooth
        mousemoverel(delta.X, delta.Y)
    end
end)

-- Меню (исправлено — теперь всегда открывается по Insert)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0.88, 0, 0.78, 0)
MainFrame.Position = UDim2.new(0.06, 0, 0.1, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18,18,22)
MainFrame.Draggable = true
MainFrame.Active = true
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1,0,0,45)
TopBar.BackgroundColor3 = Color3.fromRGB(10,10,15)
TopBar.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,1,0)
Title.BackgroundTransparency = 1
Title.Text = "   Delta Mobile Cheat"
Title.TextColor3 = Color3.fromRGB(120,255,140)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0,38,0,38)
CloseBtn.Position = UDim2.new(1,-42,0,4)
CloseBtn.Text = "✕"
CloseBtn.BackgroundColor3 = Color3.fromRGB(190,40,40)
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar

local Scrolling = Instance.new("ScrollingFrame")
Scrolling.Size = UDim2.new(1,-20,1,-55)
Scrolling.Position = UDim2.new(0,10,0,50)
Scrolling.BackgroundTransparency = 1
Scrolling.ScrollBarThickness = 6
Scrolling.Parent = MainFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0,10)
Layout.Parent = Scrolling

local function AddToggle(text, tbl, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,-20,0,48)
    btn.Position = UDim2.new(0,10,0,0)
    btn.BackgroundColor3 = Color3.fromRGB(32,32,38)
    btn.Text = "   " .. text .. ": " .. (tbl[key] and "ON" or "OFF")
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 15
    btn.Parent = Scrolling
    btn.MouseButton1Click:Connect(function()
        tbl[key] = not tbl[key]
        btn.Text = "   " .. text .. ": " .. (tbl[key] and "ON" or "OFF")
    end)
end

AddToggle("Aimbot (только голова)", Settings.Aimbot, "Enabled")
AddToggle("FOV Круг (контур)", Settings.FOVCircle, "Enabled")
AddToggle("ESP", Settings.ESP, "Enabled")
AddToggle("Коробки", Settings.ESP, "Boxes")
AddToggle("Имена", Settings.ESP, "Names")
AddToggle("Здоровье", Settings.ESP, "Health")
AddToggle("Трейсеры", Settings.ESP, "Tracers")

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

print("✅ Исправленная версия для Delta Mobile загружена!")
print("Нажми INSERT чтобы открыть/закрыть меню")
