-- [[ SCRIPT CHẠM LÀ ĐÁ BAY (TOUCH FLING) - TỐI ƯU CHO DELTA ]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

local flingActive = false -- Trạng thái bật/tắt
local loopConnection = nil

-- Hàm xử lý logic Fling (Gia tăng vận tốc góc của nhân vật)
local function startFlingLogic(character)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not root or not humanoid then return end

    -- Vòng lặp liên tục đẩy vận tốc vật lý lên mức cực đại
    loopConnection = RunService.Heartbeat:Connect(function()
        if not flingActive or not root or not root.Parent then return end
        
        -- Tạo vận tốc xoay siêu lớn (Khi chạm vào ai, lực này sẽ đá bay họ)
        root.AngularVelocity = Vector3.new(0, 99999, 0)
        
        -- Di chuyển nhỏ liên tục để ép máy chủ đồng bộ vật lý liên tục
        root.Velocity = Vector3.new(99, 0, 99)
        
        -- Giữ cho nhân vật không bị ngã khi đang quay
        humanoid.PlatformStand = true
    end)
end

-- Hàm dừng Fling, trả nhân vật về trạng thái bình thường
local function stopFlingLogic(character)
    if loopConnection then 
        loopConnection:Disconnect() 
        loopConnection = nil
    end
    if character then
        local root = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if root then
            root.AngularVelocity = Vector3.new(0, 0, 0)
            root.Velocity = Vector3.new(0, 0, 0)
        end
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

-- ====================================================
-- GIAO DIỆN ĐIỀU KHIỂN (UI) TRÊN ĐIỆN THOẠI
-- ====================================================
local function setupUI(character)
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    if not PlayerGui then return end

    local oldGui = PlayerGui:FindFirstChild("FlingControlGui")
    if oldGui then oldGui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FlingControlGui"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    -- Nút Bật/Tắt chế độ Đá Bay
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Name = "ToggleFlingButton"
    toggleBtn.Size = UDim2.new(0, 160, 0, 50)
    toggleBtn.Position = UDim2.new(0, 20, 0.5, 0) -- Nằm ở cạnh trái màn hình
    toggleBtn.Text = "FLING: TẮT"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50) -- Màu đỏ khi tắt
    toggleBtn.TextSize = 16
    toggleBtn.Font = Enum.Font.SourceSansBold
    toggleBtn.Parent = screenGui

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 8)
    uiCorner.Parent = toggleBtn

    -- Xử lý sự kiện bấm nút
    toggleBtn.Activated:Connect(function()
        flingActive = not flingActive
        if flingActive then
            toggleBtn.Text = "FLING: BẬT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100) -- Màu xanh khi bật
            startFlingLogic(LocalPlayer.Character)
        else
            toggleBtn.Text = "FLING: TẮT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
            stopFlingLogic(LocalPlayer.Character)
        end
    end)

    -- Tắt fling và xóa UI nếu nhân vật chết
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Died:Connect(function()
            flingActive = false
            stopFlingLogic(LocalPlayer.Character)
            screenGui:Destroy()
        end)
    end
end

-- Kích hoạt hệ thống
if LocalPlayer.Character then
    task.spawn(setupUI, LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(newCharacter)
    flingActive = false
    setupUI(newCharacter)
end)
