-- [[ SCRIPT TOUCH FLING BYPASS + KÉO THẢ UI - DÀNH CHO DELTA ]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local flingActive = false
local connections = {}

-- Hàm xử lý logic Fling (Bypass)
local function startAdvancedFling(character)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not root or not humanoid then return end

    local thrust = Instance.new("BodyThrust")
    thrust.Name = "FlingThrust"
    thrust.Force = Vector3.new(999999, 0, 999999)
    thrust.Location = Vector3.new(0, 0, 0)
    thrust.Parent = root

    local loop = RunService.Heartbeat:Connect(function()
        if not flingActive or not root or not root.Parent then return end
        
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
        
        root.Velocity = Vector3.new(500, 0, 500)
        root.RotVelocity = Vector3.new(0, 500, 0)
        humanoid.PlatformStand = true
    end)
    table.insert(connections, loop)
end

local function stopAdvancedFling(character)
    for _, conn in ipairs(connections) do
        if conn then conn:Disconnect() end
    end
    connections = {}

    if character then
        local root = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if root then
            local thrust = root:FindFirstChild("FlingThrust")
            if thrust then thrust:Destroy() end
            root.Velocity = Vector3.new(0, 0, 0)
            root.RotVelocity = Vector3.new(0, 0, 0)
        end
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

-- ====================================================
-- GIAO DIỆN ĐIỀU KHIỂN (UI) CÓ TÍNH NĂNG KÉO THẢ TRÊN ĐIỆN THOẠI
-- ====================================================
local function setupUI(character)
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    if not PlayerGui then return end

    local oldGui = PlayerGui:FindFirstChild("FlingControlGuiDraggable")
    if oldGui then oldGui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FlingControlGuiDraggable"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    -- Nút bấm chính
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Name = "ToggleFlingButton"
    toggleBtn.Size = UDim2.new(0, 160, 0, 50)
    toggleBtn.Position = UDim2.new(0, 20, 0.5, 0) -- Vị trí mặc định bên trái
    toggleBtn.Text = "TOUCH FLING: TẮT"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    toggleBtn.TextSize = 15
    toggleBtn.Font = Enum.Font.SourceSansBold
    toggleBtn.Active = true
    toggleBtn.Parent = screenGui

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 8)
    uiCorner.Parent = toggleBtn

    -- ----------------------------------------------------
    -- LOGIC KÉO THẢ MƯỢT MÀ CHO ĐIỆN THOẠI (TOUCH)
    -- ----------------------------------------------------
    local dragging, dragInput, dragStart, startPos

    local function update(input)
        local delta = input.Position - dragStart
        toggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end

    toggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = toggleBtn.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    toggleBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
    -- ----------------------------------------------------

    -- Xử lý bật tắt Fling khi chạm nhẹ (Activated)
    toggleBtn.Activated:Connect(function()
        -- Chỉ kích hoạt nếu không phải đang kéo di chuyển nút
        if dragging then return end
        
        flingActive = not flingActive
        if flingActive then
            toggleBtn.Text = "TOUCH FLING: BẬT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
            startAdvancedFling(LocalPlayer.Character)
        else
            toggleBtn.Text = "TOUCH FLING: TẮT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
            stopAdvancedFling(LocalPlayer.Character)
        end
    end)

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Died:Connect(function()
            flingActive = false
            stopAdvancedFling(LocalPlayer.Character)
            screenGui:Destroy()
        end)
    end
end

if LocalPlayer.Character then
    task.spawn(setupUI, LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(newCharacter)
    flingActive = false
    setupUI(newCharacter)
end)
