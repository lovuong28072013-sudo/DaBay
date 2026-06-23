-- [[ SCRIPT FLING HOÀN THIỆN - CHỐNG BAY MÀU BẢN THÂN 100% ]]
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local flingActive = false
local loopConnection = nil
local originalCFrame = nil

local function startAdvancedFling()
    if loopConnection then loopConnection:Disconnect() end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not root or not humanoid then return end

    -- Lưu lại vị trí an toàn ban đầu của bạn
    originalCFrame = root.CFrame
    humanoid.PlatformStand = true
    
    loopConnection = RunService.Heartbeat:Connect(function()
        if not flingActive or not root or not root.Parent then 
            if loopConnection then loopConnection:Disconnect() end
            return 
        end
        
        -- MẸO CHỐNG CHẾT: Ép toàn bộ các bộ phận cơ thể KHÔNG va chạm với nhau và thế giới
        -- Điều này ngăn phản lực từ đối thủ tác động ngược lại làm bạn bị văng
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
        
        -- Tạo lực xoay hỗn loạn cực đại để xé toạc hitbox của đối phương khi sượt qua
        root.RotVelocity = Vector3.new(0, 999999, 0)
        
        -- Giữ trọng lực kéo xuống nhẹ để bám đất, không bị bắn vọt lên trời
        root.Velocity = Vector3.new(root.Velocity.X, -50, root.Velocity.Z)
        
        -- Ép Server liên tục nhận diện quyền vật lý từ phía bạn (Bắt buộc phải có)
        if sethiddenproperty then
            sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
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
            -- Đưa bạn trở lại vị trí an toàn nếu bị lag văng đi xa
            if originalCFrame then
                root.CFrame = originalCFrame
            end
        end
        if humanoid then
            humanoid.PlatformStand = false
        end
        -- Trả lại va chạm bình thường khi tắt tool
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- GIAO DIỆN ĐIỀU KHIỂN MOBILE
local function setupUI(character)
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    if not PlayerGui then return end

    local oldGui = PlayerGui:FindFirstChild("FlingControlGuiV6")
    if oldGui then oldGui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FlingControlGuiV6"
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
    toggleBtn.Text = flingActive and "FLING: BẬT" or "FLING: TẮT"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.BackgroundColor3 = flingActive and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(255, 50, 50)
    toggleBtn.TextSize = 15
    toggleBtn.Font = Enum.Font.SourceSansBold
    toggleBtn.Parent = mainFrame

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 8)
    uiCorner.Parent = toggleBtn

    -- KÉO THẢ TRÊN MOBILE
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
            toggleBtn.Text = "FLING: BẬT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
            task.spawn(startAdvancedFling)
        else
            toggleBtn.Text = "FLING: TẮT"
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
