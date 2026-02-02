-- === HLX HUB ===
-- Fix spin / fix TP / nom corrigé

-- Anti double GUI
if game.Players.LocalPlayer.PlayerGui:FindFirstChild("HlxHub") then
    game.Players.LocalPlayer.PlayerGui.HlxHub:Destroy()
end

-- === UI ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HlxHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 240)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -120)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.Text = "HLX HUB"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundColor3 = Color3.fromRGB(20, 20, 60)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = MainFrame
Instance.new("UICorner", Title)

-- === SERVICES ===
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local connections = {}

-- === BRAINROT DETECTION (ROBUSTE) ===
local function GetBrainrotValue(plr)
    return
        (plr:FindFirstChild("leaderstats") and plr.leaderstats:FindFirstChild("Brainrot")) or
        (plr:FindFirstChild("Stats") and plr.Stats:FindFirstChild("Brainrot")) or
        plr:FindFirstChild("Brainrot")
end

local function GetBestBrainrot()
    local best, max = nil, -math.huge
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local br = GetBrainrotValue(plr)
            if br and br.Value > max and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                max = br.Value
                best = plr
            end
        end
    end
    return best
end

local function GetClosestFrontBrainrot()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local closest, minDist = nil, 10
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local tHRP = plr.Character.HumanoidRootPart
            local dist = (tHRP.Position - hrp.Position).Magnitude
            local dot = hrp.CFrame.LookVector:Dot((tHRP.Position - hrp.Position).Unit)
            if dist < minDist and dot > 0.7 then
                minDist = dist
                closest = plr
            end
        end
    end
    return closest
end

-- === TOGGLES ===

-- 🔄 SPIN FIX (NE TUE PLUS)
local function ToggleSpin(state)
    if connections.Spin then connections.Spin:Disconnect() end

    if state then
        connections.Spin = RunService.Heartbeat:Connect(function()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(25), 0)
            end
        end)
    end
end

-- 🧲 GRAPPLE TP FIX (BEST BRAINROT)
local function ToggleGrapple(state)
    if connections.Grapple then connections.Grapple:Disconnect() end

    if state then
        connections.Grapple = RunService.Heartbeat:Connect(function()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            local base = workspace:FindFirstChild(LocalPlayer.Name)
            if base and base:FindFirstChild("Locked") and base.Locked.Value and base:FindFirstChild("Vitre") then
                hrp.CFrame = CFrame.new(base.Vitre.Position + Vector3.new(0,3,0))
            else
                local target = GetBestBrainrot()
                if target and target.Character then
                    hrp.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,2)
                end
            end
        end)
    end
end

-- 🤏 AUTO GRAB DEVANT
local function ToggleAutoGrab(state)
    if connections.AutoGrab then connections.AutoGrab:Disconnect() end

    if state then
        local last = 0
        connections.AutoGrab = RunService.Heartbeat:Connect(function()
            if tick() - last < 0.3 then return end
            last = tick()

            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local target = GetClosestFrontBrainrot()
            if hrp and target and target.Character then
                hrp.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,2)
            end
        end)
    end
end

-- === UI BUTTONS ===
local function AddToggle(name, y, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85, 0, 0, 38)
    btn.Position = UDim2.new(0.075, 0, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 100)
    btn.Text = name .. " : OFF"
    btn.TextColor3 = Color3.fromRGB(200,200,200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.Parent = MainFrame
    Instance.new("UICorner", btn)

    local on = false
    btn.MouseButton1Click:Connect(function()
        on = not on
        btn.Text = name .. (on and " : ON" or " : OFF")
        btn.BackgroundColor3 = on and Color3.fromRGB(0,150,255) or Color3.fromRGB(40,40,100)
        btn.TextColor3 = on and Color3.new(1,1,1) or Color3.fromRGB(200,200,200)
        callback(on)
    end)
end

AddToggle("Spin Player", 60, ToggleSpin)
AddToggle("Auto Grab (Front)", 110, ToggleAutoGrab)
AddToggle("Grapple TP (Best)", 160, ToggleGrapple)

print("🔥 HLX HUB chargé avec succès")
