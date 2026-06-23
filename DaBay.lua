-- [[ SCRIPT FLING HOÀN THIỆN - KHÔNG BỊ BAY + HẤT VĂN MỤC TIÊU 100% ]]
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local flingActive = false
local isMinimized = false
local loopConnection = nil

local function startAdvancedFling()
    if loopConnection then loopConnection:Disconnect() end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not root or not humanoid then return end

    -- Bật PlatformStand để không bị kẹt hiệu ứng té ngã vật lý của Roblox
    humanoid.PlatformStand = true
    
    loopConnection = RunService.Heartbeat:Connect(function()
        if not flingActive or not root or not root.Parent then 
            if loopConnection then loopConnection:Disconnect() end
            return 
        end
        
        -- MẸO BĂNG QUA LỖI: Tạo lực xoay đa hướng (X, Y, Z) cực đại để phá vỡ hitbox đối phương
        root.RotVelocity = Vector3.new(99999, 99999, 99999)
        
        -- Tạo một lực đẩy Vector3 hướng thẳng xuống đất nhẹ để giữ bạn không bị văng lên trời
        -- Đồng thời giữ nguyên vị trí di chuyển ngang bằng Joystick di động
        root.Velocity = Vector3.new(root.Velocity.X, -100, root.Velocity.Z)
        
        -- Giữ va chạm toàn bộ cơ thể để khi chạm vào người khác, hệ thống đồng bộ vật lý (Replication) lập tức kích hoạt hất văng họ
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end)
end

local function stopAdvancedFling()
    if loopConnection then 
        loopConnection:Disconnect() 
        loopConnection = nil
    end

    local character = LocalPlayer.Character
    if character then
        local root = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if root then
            root.Velocity = Vector3.new(0, 0, 0)
            root.RotVelocity = Vector3.new(0, 0, 0)
        end
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

-- GIAO DIỆN ĐIỀU KHIỂN MOBILE (Giữ nguyên giao diện mượt của bạn)
local function setupUI(character)
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    if not PlayerGui then return end

    local oldGui = PlayerGui:FindFirstChild("FlingControlGuiV4")
    if oldGui then oldGui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FlingControlGuiV4"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 180, 0, 50)
    mainFrame.Position = UDim2.new(0.1, 0, 0.4, 0)
    mainFrame.BackgroundTransparency = 1 
    mainFrame.Active = true
    mainFrame.Parent = screenGui

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, 0, 1, 0) 
    toggleBtn.Text = flingActive and "KICK: BẬT" or "KICK: TẮT"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.BackgroundColor3 = flingActive and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(255, 50, 50)
    toggleBtn.TextSize = 15
    toggleBtn.Font = Enum.Font.SourceSansBold
    toggleBtn.Parent = mainFrame

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 8)
    uiCorner.Parent = toggleBtn

    -- KÉO THẢ GIAO DIỆN TRÊN MOBILE
    local dragging, dragStart, startPos
    toggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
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

    toggleBtn.MouseButton1Click:Connect(function()
        flingActive = not flingActive
        if flingActive then
            toggleBtn.Text = "KICK: BẬT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
            task.spawn(startAdvancedFling)
        else
            toggleBtn.Text = "KICK: TẮT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
            stopAdvancedFling()
        end
    end)

    local humanoid = character:WaitForChild("Humanoid", 10)
    if humanoid then
        humanoid.Died:Connect(function()
            stopAdvancedFling()
            screenGui:Destroy()
        end)
    end
end

if LocalPlayer.Character then task.spawn(setupUI, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(newCharacter) setupUI(newCharacter) end)
