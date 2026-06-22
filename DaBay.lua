-- [[ SCRIPT KICK BYPASS MOBILE OPTIMIZED + TOUCH DRAGGABLE + MINIMIZE UI ]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local flingActive = false
local isMinimized = false
local connections = {}

-- Hàm xử lý logic Fling (Chạm là bay - Tối ưu cho Mobile)
local function startAdvancedFling(character)
    if not character then return end
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not root or not humanoid then return end

    humanoid.PlatformStand = true
    
    local loop = RunService.Heartbeat:Connect(function()
        if not flingActive or not root or not root.Parent or not humanoid then return end
        
        -- Ép nhận quyền vật lý liên tục trên Mobile
        settings().Physics.AllowSleep = false
        
        -- Tạo lực xoay cực đại để đẩy bay người khác khi chạm
        root.Velocity = Vector3.new(9999, 9999, 9999)
        root.RotVelocity = Vector3.new(0, 99999, 0)
        
        -- Giữ va chạm duy nhất cho RootPart để làm hitbox va đập
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                if part.Name == "HumanoidRootPart" then
                    part.CanCollide = true
                else
                    part.CanCollide = false
                end
            end
        end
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
            root.Velocity = Vector3.new(0, 0, 0)
            root.RotVelocity = Vector3.new(0, 0, 0)
        end
        if humanoid then
            humanoid.PlatformStand = false
            for _, part in ipairs(character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end

-- ====================================================
-- GIAO DIỆN ĐIỀU KHIỂN MOBILE (MAIN UI)
-- ====================================================
local function setupUI(character)
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    if not PlayerGui then return end

    local oldGui = PlayerGui:FindFirstChild("FlingControlGuiV4")
    if oldGui then oldGui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FlingControlGuiV4"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    -- Khung chứa chính (Thiết kế to hơn cho ngón tay dễ tương tác)
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 200, 0, 60)
    mainFrame.Position = UDim2.new(0.1, 0, 0.4, 0)
    mainFrame.BackgroundTransparency = 1 
    mainFrame.Active = true
    mainFrame.Parent = screenGui

    -- Nút Bật/Tắt KICK (Text size lớn 16 dễ nhìn trên màn hình nhỏ)
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Name = "ToggleFlingButton"
    toggleBtn.Size = UDim2.new(1, 0, 1, 0) 
    toggleBtn.Text = flingActive and "KICK: BẬT" or "KICK: TẮT"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.BackgroundColor3 = flingActive and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(255, 50, 50)
    toggleBtn.TextSize = 16
    toggleBtn.Font = Enum.Font.SourceSansBold
    toggleBtn.Parent = mainFrame

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 10)
    uiCorner.Parent = toggleBtn

    -- Nút Thu Nhỏ (Được làm to ra 32x32 để ngón tay dễ ấn trúng)
    local minBtn = Instance.new("TextButton")
    minBtn.Name = "MinimizeButton"
    minBtn.Size = UDim2.new(0, 32, 0, 32)
    minBtn.Position = isMinimized and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -16, 0, -16)
    minBtn.Text = isMinimized and "+" or "-"
    minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    minBtn.TextSize = 20
    minBtn.Font = Enum.Font.SourceSansBold
    minBtn.ZIndex = 5 
    minBtn.Parent = mainFrame

    local minCorner = Instance.new("UICorner")
    minCorner.CornerRadius = UDim.new(1, 0) 
    minCorner.Parent = minBtn

    if isMinimized then
        toggleBtn.Visible = false
        mainFrame.Size = UDim2.new(0, 32, 0, 32)
    end

    -- ----------------------------------------------------
    -- LOGIC KÉO THẢ TỐI ƯU RIÊNG CHO CẢM ỨNG (TOUCH)
    -- ----------------------------------------------------
    local dragging, dragStart, startPos

    local function startDrag(input)
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end

    toggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            startDrag(input)
        end
    end)

    minBtn.InputBegan:Connect(function(input)
        if isMinimized and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
            startDrag(input)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    -- ----------------------------------------------------

    -- Xử lý nút KICK
    toggleBtn.Activated:Connect(function()
        if dragging then return end 
        
        flingActive = not flingActive
        if flingActive then
            toggleBtn.Text = "KICK: BẬT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
            startAdvancedFling(LocalPlayer.Character)
        else
            toggleBtn.Text = "KICK: TẮT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
            stopAdvancedFling(LocalPlayer.Character)
        end
    end)

    -- Xử lý Thu nhỏ / Mở rộng
    minBtn.Activated:Connect(function()
        isMinimized = not isMinimized
        if isMinimized then
            toggleBtn.Visible = false
            minBtn.Text = "+"
            minBtn.Position = UDim2.new(0, 0, 0, 0) 
            mainFrame.Size = UDim2.new(0, 32, 0, 32) 
        else
            mainFrame.Size = UDim2.new(0, 200, 0, 60)
            minBtn.Position = UDim2.new(1, -16, 0, -16)
            minBtn.Text = "-"
            toggleBtn.Visible = true
        end
    end)

    if flingActive then
        task.spawn(startAdvancedFling, character)
    end

    local humanoid = character:WaitForChild("Humanoid", 10)
    if humanoid then
        humanoid.Died:Connect(function()
            stopAdvancedFling(LocalPlayer.Character)
            screenGui:Destroy()
        end)
    end
end

if LocalPlayer.Character then
    task.spawn(setupUI, LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(newCharacter)
    setupUI(newCharacter)
end)
