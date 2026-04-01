local OrionLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qanuir/orion-ui/refs/heads/main/source.lua"))()
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera
local UserInputService = game:GetService("UserInputService")

-- Глобальные настройки
_G.Settings = {
    -- Visuals
    Box = false, Tracers = false, Health = false, Skeleton = false, Rainbow = false,
    BoxColor = Color3.fromRGB(255, 255, 255),
    TracerColor = Color3.fromRGB(255, 255, 255),
    SkeletonColor = Color3.fromRGB(255, 255, 255),
    -- Misc
    Speed = 16, Jump = 50, Noclip = false, InfJump = false, Fly = false, FlySpeed = 50, ClickTP = false,
    -- Map/Protection/Combat
    Invisible = false, AntiBackstab = false, TeleportToPlayer = false -- Новая настройка
}

local Window = OrionLib:MakeWindow({Name = "Silent Assassin Ultimate Hub", HidePremium = false, IntroEnabled = false, SaveConfig = true, ConfigFolder = "SA_Final_Full"})

-- ================= Вкладка Visuals =================
local VisualsTab = Window:MakeTab({Name = "Visuals", Icon = "rbxassetid://4483345998"})

VisualsTab:AddToggle({Name = "Enable Boxes", Default = false, Callback = function(v) _G.Settings.Box = v end})
VisualsTab:AddColorpicker({Name = "Box Color", Default = _G.Settings.BoxColor, Callback = function(v) _G.Settings.BoxColor = v end})

VisualsTab:AddToggle({Name = "Enable Tracers", Default = false, Callback = function(v) _G.Settings.Tracers = v end})
VisualsTab:AddColorpicker({Name = "Tracer Color", Default = _G.Settings.TracerColor, Callback = function(v) _G.Settings.TracerColor = v end})

VisualsTab:AddToggle({Name = "Enable Skeleton", Default = false, Callback = function(v) _G.Settings.Skeleton = v end})
VisualsTab:AddColorpicker({Name = "Skeleton Color", Default = _G.Settings.SkeletonColor, Callback = function(v) _G.Settings.SkeletonColor = v end})

VisualsTab:AddToggle({Name = "Enable Health Bar", Default = false, Callback = function(v) _G.Settings.Health = v end})
VisualsTab:AddToggle({Name = "Rainbow Mode", Default = false, Callback = function(v) _G.Settings.Rainbow = v end})

-- ================= Вкладка Misc =================
local MiscTab = Window:MakeTab({Name = "Misc", Icon = "rbxassetid://4483345998"})

local MoveSection = MiscTab:AddSection({Name = "Movement & Protection"})
MoveSection:AddSlider({Name = "Speed", Min = 16, Max = 300, Default = 16, Increment = 1, Callback = function(v) _G.Settings.Speed = v end})
MoveSection:AddSlider({Name = "Jump Power", Min = 50, Max = 300, Default = 50, Increment = 1, Callback = function(v) _G.Settings.Jump = v end})
MoveSection:AddToggle({Name = "Noclip", Default = false, Callback = function(v) _G.Settings.Noclip = v end})
MoveSection:AddToggle({Name = "Fly", Default = false, Callback = function(v) _G.Settings.Fly = v end})
MoveSection:AddToggle({Name = "Infinite Jump", Default = false, Callback = function(v) _G.Settings.InfJump = v end})
MoveSection:AddToggle({Name = "Anti-Backstab", Default = false, Callback = function(v) _G.Settings.AntiBackstab = v end})
MoveSection:AddToggle({Name = "Invisible (Local)", Default = false, Callback = function(v) _G.Settings.Invisible = v end})

local TeleSection = MiscTab:AddSection({Name = "Teleportation"})
TeleSection:AddToggle({Name = "Teleport Behind (Q + Click)", Default = false, Callback = function(v) _G.Settings.TeleportToPlayer = v end})
TeleSection:AddToggle({Name = "Click TP (Ctrl + Click)", Default = false, Callback = function(v) _G.Settings.ClickTP = v end})

local MapSection = MiscTab:AddSection({Name = "Map Tweaks"})
MapSection:AddButton({
    Name = "Clear Map (Doors, Glass, Grass)",
    Callback = function()
        local count = 0
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") or obj:IsA("MeshPart") then
                local name = obj.Name:lower()
                if name:find("door") or name:find("gate") or name:find("glass") or name:find("grass") or name:find("leaf") or name:find("bush") then
                    obj:Destroy()
                    count = count + 1
                end
            end
        end
        sethiddenproperty(workspace.Terrain, "Decoration", false)
        OrionLib:MakeNotification({Name = "Map Cleaned", Content = "Удалено " .. count .. " объектов", Time = 3})
    end
})

-- ================= ЛОГИКА VISUALS (Drawing API) =================
local function createLine()
    local l = Drawing.new("Line"); l.Thickness = 1; l.Transparency = 1; l.Visible = false; return l
end

local function CreateESP(Player)
    local Box = Drawing.new("Square")
    local Tracer = Drawing.new("Line")
    local HealthBar = Drawing.new("Line")
    local HealthBarBg = Drawing.new("Line")
    local skelLines = {}
    for i = 1, 15 do skelLines[i] = createLine() end -- Увеличил кол-во линий для скелета

    RunService.RenderStepped:Connect(function()
        if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and Player ~= LocalPlayer then
            local Char = Player.Character
            local Hum = Char.Humanoid
            local HRP = Char.HumanoidRootPart
            local Vector, OnScreen = Camera:WorldToViewportPoint(HRP.Position)

            if OnScreen and Hum.Health > 0 then
                local Color = _G.Settings.Rainbow and Color3.fromHSV(tick() % 5 / 5, 1, 1) or nil
                local SizeX = 2500 / Vector.Z
                local SizeY = 4000 / Vector.Z
                local PosX = Vector.X - SizeX / 2
                local PosY = Vector.Y - SizeY / 2

                Box.Visible = _G.Settings.Box
                Box.Size = Vector2.new(SizeX, SizeY); Box.Position = Vector2.new(PosX, PosY)
                Box.Color = Color or _G.Settings.BoxColor

                Tracer.Visible = _G.Settings.Tracers
                Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                Tracer.To = Vector2.new(Vector.X, Vector.Y + (SizeY / 2))
                Tracer.Color = Color or _G.Settings.TracerColor

                HealthBar.Visible = _G.Settings.Health; HealthBarBg.Visible = _G.Settings.Health
                HealthBarBg.From = Vector2.new(PosX - 5, PosY + SizeY); HealthBarBg.To = Vector2.new(PosX - 5, PosY)
                HealthBarBg.Color = Color3.fromRGB(50, 0, 0); HealthBarBg.Thickness = 3
                HealthBar.From = Vector2.new(PosX - 5, PosY + SizeY); HealthBar.To = Vector2.new(PosX - 5, PosY + SizeY - (SizeY * (Hum.Health / Hum.MaxHealth)))
                HealthBar.Color = Color3.fromRGB(255 - (255 * (Hum.Health/100)), 255 * (Hum.Health/100), 0); HealthBar.Thickness = 3

                if _G.Settings.Skeleton then
                    local idx = 1
                    local function drawBone(p1, p2)
                        if Char:FindFirstChild(p1) and Char:FindFirstChild(p2) then
                            local pos1 = Camera:WorldToViewportPoint(Char[p1].Position)
                            local pos2 = Camera:WorldToViewportPoint(Char[p2].Position)
                            skelLines[idx].From = Vector2.new(pos1.X, pos1.Y); skelLines[idx].To = Vector2.new(pos2.X, pos2.Y)
                            skelLines[idx].Color = Color or _G.Settings.SkeletonColor; skelLines[idx].Visible = true
                            idx = idx + 1
                        end
                    end
                    for _, l in pairs(skelLines) do l.Visible = false end
                    if Hum.RigType == Enum.HumanoidRigType.R15 then
                        drawBone("Head", "UpperTorso"); drawBone("UpperTorso", "LowerTorso")
                        drawBone("UpperTorso", "LeftUpperArm"); drawBone("UpperTorso", "RightUpperArm")
                        drawBone("LowerTorso", "LeftUpperLeg"); drawBone("LowerTorso", "RightUpperLeg")
                    else
                        drawBone("Head", "Torso"); drawBone("Torso", "Left Arm"); drawBone("Torso", "Right Arm")
                        drawBone("Torso", "Left Leg"); drawBone("Torso", "Right Leg")
                    end
                else
                    for _, l in pairs(skelLines) do l.Visible = false end
                end
            else
                Box.Visible = false; Tracer.Visible = false; HealthBar.Visible = false; HealthBarBg.Visible = false
                for _, l in pairs(skelLines) do l.Visible = false end
            end
        else
            Box.Visible = false; Tracer.Visible = false; HealthBar.Visible = false; HealthBarBg.Visible = false
            for _, l in pairs(skelLines) do l.Visible = false end
        end
    end)
end

-- ================= ЛОГИКА ТЕЛЕПОРТАЦИИ =================

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    
    -- Q + Click (Телепорт ЗА СПИНУ)
    if _G.Settings.TeleportToPlayer and input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.Q) then
        local target = Mouse.Target
        if target and target.Parent then
            local char = target.Parent:FindFirstChild("HumanoidRootPart") or target.Parent.Parent:FindFirstChild("HumanoidRootPart")
            if char and char.Parent ~= LocalPlayer.Character then
                LocalPlayer.Character.HumanoidRootPart.CFrame = char.CFrame * CFrame.new(0, 0, 3)
            end
        end
    end

    -- Ctrl + Click (Обычный Телепорт в точку)
    if _G.Settings.ClickTP and input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        if Mouse.Target then 
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(Mouse.Hit.p + Vector3.new(0,3,0)) 
        end
    end
end)

-- ================= ЛОГИКА MISC & PROTECTION =================

RunService.Stepped:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = _G.Settings.Speed
        LocalPlayer.Character.Humanoid.JumpPower = _G.Settings.Jump
        if _G.Settings.Noclip then
            for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if _G.Settings.AntiBackstab and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local EnemyHRP = player.Character.HumanoidRootPart
                local MyHRP = LocalPlayer.Character.HumanoidRootPart
                if (MyHRP.Position - EnemyHRP.Position).Magnitude < 8 then
                    MyHRP.CFrame = CFrame.lookAt(MyHRP.Position, Vector3.new(EnemyHRP.Position.X, MyHRP.Position.Y, EnemyHRP.Position.Z))
                end
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if _G.Settings.InfJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid:ChangeState("Jumping")
    end
end)

RunService.RenderStepped:Connect(function()
    if LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then
                part.Transparency = _G.Settings.Invisible and 1 or 0
            end
        end
    end
end)

local BV, BG = Instance.new("BodyVelocity"), Instance.new("BodyGyro")
BV.MaxForce, BG.MaxTorque = Vector3.new(1e8, 1e8, 1e8), Vector3.new(1e8, 1e8, 1e8)

RunService.RenderStepped:Connect(function()
    if _G.Settings.Fly and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        BV.Parent, BG.Parent = LocalPlayer.Character.HumanoidRootPart, LocalPlayer.Character.HumanoidRootPart
        BG.CFrame = Camera.CFrame
        local dir = Vector3.new(0,0,0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + Camera.CFrame.RightVector end
        BV.Velocity = dir * _G.Settings.FlySpeed
    else
        BV.Parent, BG.Parent = nil, nil
    end
end)

for _, v in pairs(Players:GetPlayers()) do CreateESP(v) end
Players.PlayerAdded:Connect(CreateESP)

OrionLib:Init()
