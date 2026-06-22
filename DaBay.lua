-- [[ SCRIPT FLING AN TOÀN ĐÃ SỬA LỖI TỰ BAY - MOBILE OPTIMIZED ]]
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local flingActive = false
local isMinimized = false
local loopConnection = nil
local fakePart = nil

-- HÀM FLING AN TOÀN: Tạo khối giả để quét mục tiêu, giữ bạn an toàn
local function startAdvancedFling()
    if loopConnection then loopConnection:Disconnect() end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local root = character:WaitForChild("HumanoidRootPart", 10)
    if not root then return end

    -- Tạo một khối giả vô hình làm nhiệm vụ hất văng người khác
    fakePart = Instance.new("Part")
    fakePart.Size = Vector3.new(5, 5, 5) -- Kích thước lớn để dễ trúng mục tiêu
    fakePart.Transparency = 0.5 -- Cho mờ để bạn nhìn thấy vùng quét (hoặc chỉnh thành 1 để tàng hình)
    fakePart.Color = Color3.fromRGB(255, 0, 0)
    fakePart.CanCollide = false
    fakePart.Parent = character
    
    loopConnection = RunService.Heartbeat:Connect(function()
        if not flingActive or not root or not root.Parent or not fakePart then 
            if loopConnection then loopConnection:Disconnect() end
            return 
        end
        
        -- Khối giả sẽ liên tục bám theo vị trí phía trước bạn 2 Block
        fakePart.CFrame = root.CFrame * CFrame.new(0, 0, -2)
        
        -- Truyền lực cực đại vào KHỐI GIẢ, không truyền vào BẠN
        fakePart.Velocity = Vector3.new(0, 99999, 0)
        fakePart.RotVelocity = Vector3.new(99999, 99999, 99999)
        
        -- Giữ cho nhân vật thật của bạn đứng vững, không bị lực đẩy tác động
        root.Velocity = Vector3.new(0, 0, 0)
        root.RotVelocity = Vector3.new(0, 0, 0)
    end)
end

local function stopAdvancedFling()
    if loopConnection then loopConnection:Disconnect() end
    if fakePart then 
        fakePart:Destroy() 
        fakePart = nil
    end
    
    local character = LocalPlayer.Character
    if character then
        local root = character:FindFirstChild("HumanoidRootPart")
        if root then
            root.Velocity = Vector3.new(0, 0, 0)
            root.RotVelocity = Vector3.new(0, 0, 0)
        end
    end
end

-- GIAO DIỆN ĐIỀU KHIỂN (Giữ nguyên từ bản cũ của bạn)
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
    mainFrame.Size = UDim2.new(0, 200, 0, 60)
    mainFrame.Position = UDim2.new(0.1, 0, 0.4, 0)
    mainFrame.BackgroundTransparency = 1 
    mainFrame.Active = true
    mainFrame.Parent = screenGui

    local toggleBtn = Instance.new("TextButton")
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

    -- LOGIC BẤM NÚT SỬA ĐỔI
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
