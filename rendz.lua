local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

if game.CoreGui:FindFirstChild("NpcLockAimbot") then
    game.CoreGui.NpcLockAimbot:Destroy()
end

-- 1. Giao diện khung di chuyển + Nút Bật/Tắt
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "NpcLockAimbot"
gui.ResetOnSpawn = false

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 220, 0, 82)
main.Position = UDim2.new(0.5, -110, 0.15, 0)
main.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(70, 70, 85)
stroke.Thickness = 1.5

local toggleBtn = Instance.new("TextButton", main)
toggleBtn.Size = UDim2.new(0.9, 0, 0, 36)
toggleBtn.Position = UDim2.new(0.05, 0, 0, 8)
toggleBtn.BackgroundColor3 = Color3.fromRGB(55, 40, 40)
toggleBtn.Text = "Aimbot NPC: TẮT"
toggleBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
toggleBtn.TextSize = 13
toggleBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 6)

local statusLbl = Instance.new("TextLabel", main)
statusLbl.Size = UDim2.new(0.9, 0, 0, 26)
statusLbl.Position = UDim2.new(0.05, 0, 0, 48)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Mục tiêu: Chưa khóa"
statusLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLbl.TextSize = 11
statusLbl.Font = Enum.Font.Gotham

local isEnabled = false
local lockedPart = nil
local lockedName = ""

-- Hàm lấy bộ phận chuẩn trên NPC (Ưu tiên đầu hoặc thân giữa)
local function getNpcPart(model)
    return model:FindFirstChild("Head")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")
        or model:FindFirstChild("HumanoidRootPart")
end

-- Hàm tìm 1 NPC/Quái gần nhất duy nhất tại thời điểm bấm nút BẬT
local function findNearestNpc()
    local myChar = LocalPlayer.Character
    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myHrp then return nil, "" end

    local bestPart = nil
    local bestName = ""
    local shortestDist = math.huge

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Humanoid") and obj.Health > 0 and obj.Parent and obj.Parent ~= myChar then
            -- Đảm bảo tuyệt đối không phải người chơi thật
            if not Players:GetPlayerFromCharacter(obj.Parent) then
                local targetPart = getNpcPart(obj.Parent)
                if targetPart then
                    local dist = (targetPart.Position - myHrp.Position).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        bestPart = targetPart
                        bestName = obj.Parent.Name
                    end
                end
            end
        end
    end

    return bestPart, bestName
end

-- 2. Sự kiện Bật/Tắt (Chỉ tìm mục tiêu 1 lần lúc bấm BẬT, không tự đổi sang con khác)
toggleBtn.MouseButton1Click:Connect(function()
    isEnabled = not isEnabled

    if isEnabled then
        local part, name = findNearestNpc()
        if part then
            lockedPart = part
            lockedName = name
            toggleBtn.Text = "Aimbot NPC: BẬT"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(38, 55, 42)
            toggleBtn.TextColor3 = Color3.fromRGB(100, 255, 130)
            statusLbl.Text = "Đang khóa: " .. lockedName
        else
            -- Không tìm thấy NPC nào gần đó
            isEnabled = false
            lockedPart = nil
            statusLbl.Text = "Không tìm thấy NPC nào!"
        end
    else
        lockedPart = nil
        lockedName = ""
        toggleBtn.Text = "Aimbot NPC: TẮT"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(55, 40, 40)
        toggleBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
        statusLbl.Text = "Mục tiêu: Đã hủy khóa"
    end
end)

-- 3. Vòng lặp khóa camera xuyên tường vào đúng 1 NPC đã chọn (kể cả khi NPC đã chết)
RunService.RenderStepped:Connect(function()
    if not isEnabled or not lockedPart then return end

    if lockedPart.Parent then
        local hum = lockedPart.Parent:FindFirstChildOfClass("Humanoid")
        local stateText = (hum and hum.Health <= 0) and " (Đã chết - Giữ khóa)" or ""
        statusLbl.Text = "Khóa: " .. lockedName .. stateText
        Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, lockedPart.Position)
    else
        -- Trường hợp xác NPC bị game xóa khỏi map sau khi chết, vẫn giữ nguyên trạng thái chờ bạn tự tắt
        statusLbl.Text = lockedName .. " đã biến mất (Bấm TẮT để đổi)"
    end
end)
