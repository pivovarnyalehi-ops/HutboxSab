-- FIXED: HITBOX UNDER MAP, YOU STAY ON TOP
-- Ты наверху, ходишь, хитбоксы глубоко внизу
-- Работает на Delta Mobile/PC

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Char = LP.Character or LP.CharacterAdded:Wait()
local RootPart = Char:WaitForChild("HumanoidRootPart")
local Humanoid = Char:WaitForChild("Humanoid")
local PlayerGui = LP:WaitForChild("PlayerGui")

-- Состояния
local isUnderMap = false
local cooldown = false
local originalPos = RootPart.Position
local depth = 50 -- Хитбоксы на 50 студий вниз (глубоко под картой)
local heartbeatConnection = nil

-- UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HitboxUnderUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 130)
MainFrame.Position = UDim2.new(0.5, -110, 0.5, -65)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
MainFrame.BackgroundTransparency = 0.1
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 20)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 0, 30)
Title.Position = UDim2.new(0, 10, 0, 5)
Title.BackgroundTransparency = 1
Title.Text = "👻 HITBOX UNDER"
Title.TextColor3 = Color3.fromRGB(0, 255, 200)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -20, 0, 25)
Status.Position = UDim2.new(0, 10, 0, 35)
Status.BackgroundTransparency = 1
Status.Text = "✅ ХИТБОКСЫ: НАВЕРХУ"
Status.TextColor3 = Color3.fromRGB(0, 255, 0)
Status.TextScaled = true
Status.Font = Enum.Font.Gotham
Status.Parent = MainFrame

local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.new(1, -20, 0, 40)
HideBtn.Position = UDim2.new(0, 10, 0, 65)
HideBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
HideBtn.Text = "⬇️ УБРАТЬ ХИТБОКСЫ"
HideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HideBtn.TextScaled = true
HideBtn.Font = Enum.Font.GothamBold
HideBtn.Parent = MainFrame
Instance.new("UICorner", HideBtn).CornerRadius = UDim.new(0, 10)

local ReturnBtn = Instance.new("TextButton")
ReturnBtn.Size = UDim2.new(1, -20, 0, 40)
ReturnBtn.Position = UDim2.new(0, 10, 0, 110)
ReturnBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
ReturnBtn.Text = "⬆️ ВЕРНУТЬ ХИТБОКСЫ"
ReturnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ReturnBtn.TextScaled = true
ReturnBtn.Font = Enum.Font.GothamBold
ReturnBtn.Parent = MainFrame
Instance.new("UICorner", ReturnBtn).CornerRadius = UDim.new(0, 10)

-- ОСНОВНАЯ ФУНКЦИЯ: УБРАТЬ ХИТБОКСЫ
local function hideHitboxes()
    if cooldown then return end
    if isUnderMap then
        print("⚠️ Хитбоксы уже убраны!")
        return
    end
    
    cooldown = true
    isUnderMap = true
    
    -- Сохраняем позицию, где ты стоишь
    originalPos = RootPart.Position
    
    -- ОТКЛЮЧАЕМ ХИТБОКСЫ (уходим вниз)
    -- Реальное тело уходит под карту
    local newPos = originalPos - Vector3.new(0, depth, 0)
    RootPart.CFrame = CFrame.new(newPos)
    Humanoid:MoveTo(newPos)
    
    -- Отключаем физику у реального тела
    Humanoid.PlatformStand = true
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    
    for _, v in pairs(Char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
            v.CanTouch = false
            v.CanQuery = false
            v.Transparency = 1 -- Полностью прозрачный
            v.Massless = true
        end
    end
    
    -- СОЗДАЁМ ПРИЗРАЧНУЮ КОПИЮ НАВЕРХУ (для тебя)
    local ghost = Instance.new("Model")
    ghost.Name = "GhostClone"
    
    -- Копируем все части
    for _, part in pairs(Char:GetChildren()) do
        if part:IsA("BasePart") then
            local clone = part:Clone()
            clone.Parent = ghost
            clone.Transparency = 0.2
            clone.Material = Enum.Material.Neon
            clone.CanCollide = false
            clone.CanTouch = false
            clone.Anchored = false
            clone.BrickColor = BrickColor.new("Bright blue")
        end
    end
    
    -- Копируем Humanoid
    local ghostHumanoid = Humanoid:Clone()
    ghostHumanoid.Parent = ghost
    ghostHumanoid.PlatformStand = true
    ghostHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    
    ghost.Parent = workspace
    ghost:SetPrimaryPartCFrame(CFrame.new(originalPos))
    
    -- СИНХРОНИЗАЦИЯ: призрак двигается за тобой наверху
    if heartbeatConnection then heartbeatConnection:Disconnect() end
    heartbeatConnection = RunService.Heartbeat:Connect(function()
        if not isUnderMap then
            if ghost then ghost:Destroy() end
            return
        end
        
        -- Двигаем призрака синхронно с твоим нажатием WASD
        local moveVector = Vector3.new(
            UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0 - (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0),
            0,
            UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0 - (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
        )
        
        if moveVector.Magnitude > 0 then
            local speed = 16 -- Скорость ходьбы
            local dt = RunService.Heartbeat:Wait()
            local newPos = ghost.PrimaryPart.Position + moveVector.Unit * speed * dt
            ghost:SetPrimaryPartCFrame(CFrame.new(newPos))
            ghostHumanoid:MoveTo(newPos)
        end
        
        -- Обновляем статус
        Status.Text = "⬇️ ХИТБОКСЫ: ПОД КАРТОЙ"
        Status.TextColor3 = Color3.fromRGB(255, 0, 0)
    end)
    
    Status.Text = "⬇️ ХИТБОКСЫ: ПОД КАРТОЙ"
    Status.TextColor3 = Color3.fromRGB(255, 0, 0)
    HideBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    HideBtn.Text = "⏳ ХИТБОКСЫ УБРАНЫ"
    print("⬇️ Хитбоксы ушли на " .. depth .. " студий вниз!")
    print("👻 Ты наверху, ходишь, тебя нельзя ударить!")
    
    wait(2)
    cooldown = false
end

-- ФУНКЦИЯ ВЕРНУТЬ ХИТБОКСЫ
local function returnHitboxes()
    if cooldown then return end
    if not isUnderMap then
        print("⚠️ Хитбоксы уже на месте!")
        return
    end
    
    cooldown = true
    isUnderMap = false
    
    -- Удаляем призрака
    local ghost = workspace:FindFirstChild("GhostClone")
    if ghost then ghost:Destroy() end
    
    if heartbeatConnection then
        heartbeatConnection:Disconnect()
        heartbeatConnection = nil
    end
    
    -- Возвращаем реальное тело на поверхность
    RootPart.CFrame = CFrame.new(originalPos)
    Humanoid:MoveTo(originalPos)
    
    -- Восстанавливаем физику
    Humanoid.PlatformStand = false
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
    
    for _, v in pairs(Char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = true
            v.CanTouch = true
            v.CanQuery = true
            v.Transparency = 0
            v.Massless = false
        end
    end
    
    Status.Text = "✅ ХИТБОКСЫ: НАВЕРХУ"
    Status.TextColor3 = Color3.fromRGB(0, 255, 0)
    HideBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    HideBtn.Text = "⬇️ УБРАТЬ ХИТБОКСЫ"
    print("⬆️ Хитбоксы вернулись на место!")
    
    wait(2)
    cooldown = false
end

-- НАЖАТИЕ НА КНОПКИ
HideBtn.MouseButton1Click:Connect(function()
    if isUnderMap then
        print("⚠️ Хитбоксы уже убраны!")
        return
    end
    hideHitboxes()
end)

ReturnBtn.MouseButton1Click:Connect(function()
    if not isUnderMap then
        print("⚠️ Хитбоксы уже на месте!")
        return
    end
    returnHitboxes()
end)

-- ГОРЯЧАЯ КЛАВИША H (переключает)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.H then
        if isUnderMap then
            returnHitboxes()
        else
            hideHitboxes()
        end
    end
end)

print("✅ HITBOX UNDER MAP FIXED ЗАГРУЖЕН!")
print("⬇️ Нажми 'Убрать хитбоксы' или H")
print("⬆️ Нажми 'Вернуть хитбоксы' для возврата")
