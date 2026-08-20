-- BloxStrike Xeno Ultra Script (No GUI)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local CONFIG = {
    SilentAim = true,
    Triggerbot = true,
    TriggerDelay = 0.05,
    ESP = true,
    NoRecoil = true,
    AntiStun = true,
    InstantRespawn = true,
    Wallbang = true,
    AimFOV = 120,
    AimPart = "Head"
}

local function GetClosestEnemy()
    local closest, dist = nil, math.huge
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            local root = v.Character:FindFirstChild(CONFIG.AimPart) or v.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local screenPos, onScreen = Camera:WorldToScreenPoint(root.Position)
                if onScreen then
                    local d = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                    if d < CONFIG.AimFOV * 3 then
                        if d < dist then
                            closest, dist = v, d
                        end
                    end
                end
            end
        end
    end
    return closest
end

if CONFIG.SilentAim then
    RunService.RenderStepped:Connect(function()
        local target = GetClosestEnemy()
        if target and target.Character then
            local part = target.Character:FindFirstChild(CONFIG.AimPart) or target.Character:FindFirstChild("HumanoidRootPart")
            if part then
                local oldHit = Mouse.Target
                local oldPos = Mouse.Hit.Position
                Mouse.Target = part
                Mouse.Hit = CFrame.new(part.Position)
                task.wait(0)
                Mouse.Target = oldHit
                Mouse.Hit = CFrame.new(oldPos)
            end
        end
    end)
end

if CONFIG.Triggerbot then
    RunService.RenderStepped:Connect(function()
        local target = GetClosestEnemy()
        if target and target.Character then
            local part = target.Character:FindFirstChild(CONFIG.AimPart) or target.Character:FindFirstChild("HumanoidRootPart")
            if part then
                local screenPos, onScreen = Camera:WorldToScreenPoint(part.Position)
                if onScreen then
                    local d = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                    if d < 50 then
                        Mouse1click()
                        task.wait(CONFIG.TriggerDelay)
                    end
                end
            end
        end
    end)
end

if CONFIG.ESP then
    local espGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
    espGui.Name = "ESP_2099"
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer then
            v.CharacterAdded:Connect(function(char)
                task.wait(0.5)
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then
                    local box = Instance.new("Frame", espGui)
                    box.Size = UDim2.new(0, 100, 0, 200)
                    box.BackgroundTransparency = 0.5
                    box.BackgroundColor3 = Color3.new(1, 0, 0)
                    box.BorderSizePixel = 2
                    box.BorderColor3 = Color3.new(0, 1, 0)
                    local nameTag = Instance.new("TextLabel", box)
                    nameTag.Size = UDim2.new(1, 0, 0, 20)
                    nameTag.BackgroundTransparency = 1
                    nameTag.Text = v.Name
                    nameTag.TextColor3 = Color3.new(1, 1, 1)
                    nameTag.TextScaled = true
                    RunService.RenderStepped:Connect(function()
                        if char and char:FindFirstChild("HumanoidRootPart") and char.Humanoid.Health > 0 then
                            local pos, on = Camera:WorldToScreenPoint(char.HumanoidRootPart.Position)
                            if on then
                                box.Visible = true
                                box.Position = UDim2.new(0, pos.X - 50, 0, pos.Y - 200)
                                local health = char.Humanoid.Health / char.Humanoid.MaxHealth
                                box.BackgroundColor3 = Color3.new(1 - health, health, 0)
                                local dist = (Camera.CFrame.Position - char.HumanoidRootPart.Position).Magnitude
                                nameTag.Text = v.Name .. " | " .. math.floor(dist) .. "m"
                            else
                                box.Visible = false
                            end
                        else
                            box.Visible = false
                        end
                    end)
                end
            end)
        end
    end
end

if CONFIG.NoRecoil then
    LocalPlayer.CharacterAdded:Connect(function(char)
        char:WaitForChild("Humanoid")
        local gun = char:FindFirstChildOfClass("Tool")
        if gun then
            gun:GetPropertyChangedSignal("Recoil"):Connect(function()
                gun.Recoil = Vector3.new(0, 0, 0)
            end)
            gun:GetPropertyChangedSignal("Spread"):Connect(function()
                gun.Spread = 0
            end)
        end
    end)
end

if CONFIG.AntiStun then
    LocalPlayer.CharacterAdded:Connect(function(char)
        char:WaitForChild("Humanoid").StateChanged:Connect(function(old, new)
            if new == Enum.HumanoidStateType.GettingUp or new == Enum.HumanoidStateType.Stunned then
                char.Humanoid:ChangeState(Enum.HumanoidStateType.Running)
            end
        end)
    end)
end

if CONFIG.InstantRespawn then
    LocalPlayer.CharacterAdded:Connect(function(char)
        char:WaitForChild("Humanoid").Died:Connect(function()
            task.wait(0.1)
            LocalPlayer:LoadCharacter()
        end)
    end)
end

if CONFIG.Wallbang then
    local oldRay = Ray.new
    Ray.new = function(origin, direction)
        local ray = oldRay(origin, direction)
        local hit, pos, normal = workspace:FindPartOnRay(ray, LocalPlayer.Character)
        if hit and hit.Material == Enum.Material.Plastic and (hit.Size.Magnitude < 10) then
            return hit, pos, normal
        end
        return hit, pos, normal
    end
end

print("[XENO-2099] BloxStrike script loaded successfully.")
