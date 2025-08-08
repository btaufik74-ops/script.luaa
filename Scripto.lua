local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local function getCharacter()
    return player.Character or player.CharacterAdded:Wait()
end

local character = getCharacter()
local humanoid = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    hrp = char:WaitForChild("HumanoidRootPart")
end)


local playerGui = player:WaitForChild("PlayerGui")
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CombinedGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 160, 0, 220)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
title.BorderSizePixel = 0
title.Text = "Панель управления"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 18
title.Parent = frame

local UserInputService = game:GetService("UserInputService")
local dragging, dragInput, dragStart, startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                   startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)


local superJumpEnabled = false
local seat
local loopRunning = false

local sjButton = Instance.new("TextButton")
sjButton.Size = UDim2.new(1, -20, 0, 40)
sjButton.Position = UDim2.new(0, 10, 0, 40)
sjButton.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
sjButton.TextColor3 = Color3.new(1,1,1)
sjButton.Font = Enum.Font.SourceSansBold
sjButton.TextSize = 18
sjButton.Text = "Супер прыжок: Выключить"
sjButton.Parent = frame

local function createAndSitSeat()
    if not character or not humanoid or not hrp then return end

    if seat and seat.Parent then
        seat:Destroy()
    end

    seat = Instance.new("Seat")
    seat.Size = Vector3.new(2, 1, 2)
    seat.Anchored = false
    seat.CanCollide = true
    seat.Transparency = 1
    seat.CastShadow = false
    seat.CFrame = hrp.CFrame * CFrame.new(0, 5, 0)
    seat.Name = "FloatingSeat"
    seat.Parent = workspace

    wait(0.05)

    hrp.CFrame = seat.CFrame + Vector3.new(0, 2.5, 0)

    seat:Sit(humanoid)
end

local function startSJLoop()
    if loopRunning then return end
    loopRunning = true
    task.spawn(function()
        while superJumpEnabled do
            createAndSitSeat()
            wait(0.5)
        end
        loopRunning = false
    end)
end

local function stopSJLoop()
    if seat and seat.Parent then
        seat:Destroy()
    end
end

sjButton.MouseButton1Click:Connect(function()
    superJumpEnabled = not superJumpEnabled
    if superJumpEnabled then
        sjButton.Text = "Супер прыжок: Включить"
        startSJLoop()
    else
        sjButton.Text = "Супер прыжок: Выключить"
        stopSJLoop()
    end
end)

superJumpEnabled = false
sjButton.Text = "Супер прыжок: Выключить"


local cellSize = Vector3.new(6, 6, 6)
local moveSpeed = 22
local verticalOffset = 0
local cellIsActive = false

local upButton
local downButton
local toggleButton

local cellModel
local basePosition
local movementConnection

local function createInvisibleWall(size, position, parent)
    local part = Instance.new("Part")
    part.Anchored = true
    part.Size = size
    part.Position = position
    part.Transparency = 1
    part.CanCollide = true
    part.CastShadow = false
    part.Parent = parent
    return part
end

local function buildCell(position)
    if not cellModel then return end
    cellModel:ClearAllChildren()
    local thickness = 2
    local size = cellSize
    local p = position

    createInvisibleWall(Vector3.new(size.X, size.Y, thickness), p + Vector3.new(0, 0, -size.Z/2), cellModel)
    createInvisibleWall(Vector3.new(size.X, size.Y, thickness), p + Vector3.new(0, 0, size.Z/2), cellModel)
    createInvisibleWall(Vector3.new(thickness, size.Y, size.Z), p + Vector3.new(-size.X/2, 0, 0), cellModel)
    createInvisibleWall(Vector3.new(thickness, size.Y, size.Z), p + Vector3.new(size.X/2, 0, 0), cellModel)
    createInvisibleWall(Vector3.new(size.X, thickness, size.Z), p + Vector3.new(0, size.Y/2, 0), cellModel)
    createInvisibleWall(Vector3.new(size.X, thickness, size.Z), p + Vector3.new(0, -size.Y/2, 0), cellModel)
end

local function showCellControls()
    if upButton or downButton then return end

    upButton = Instance.new("TextButton")
    upButton.Size = UDim2.new(1, -20, 0, 30)
    upButton.Position = UDim2.new(0, 10, 0, 90)
    upButton.BackgroundColor3 = Color3.fromRGB(50, 50, 200)
    upButton.TextColor3 = Color3.new(1, 1, 1)
    upButton.Font = Enum.Font.SourceSansBold
    upButton.TextScaled = true
    upButton.Text = "🔼 Вверх"
    upButton.Parent = frame
    upButton.MouseButton1Click:Connect(function()
        verticalOffset += 1
    end)

    downButton = Instance.new("TextButton")
    downButton.Size = UDim2.new(1, -20, 0, 30)
    downButton.Position = UDim2.new(0, 10, 0, 130)
    downButton.BackgroundColor3 = Color3.fromRGB(50, 50, 200)
    downButton.TextColor3 = Color3.new(1, 1, 1)
    downButton.Font = Enum.Font.SourceSansBold
    downButton.TextScaled = true
    downButton.Text = "🔽 Вниз"
    downButton.Parent = frame
    downButton.MouseButton1Click:Connect(function()
        verticalOffset -= 1
    end)
end

local function hideCellControls()
    if upButton then upButton:Destroy() upButton = nil end
    if downButton then downButton:Destroy() downButton = nil end
    if cellModel then cellModel:Destroy() cellModel = nil end
    if movementConnection then
        movementConnection:Disconnect()
        movementConnection = nil
    end
end

local function activateCell()
    local char = getCharacter()
    local rootPart = char:WaitForChild("HumanoidRootPart")
    basePosition = rootPart.Position

    cellModel = Instance.new("Model", workspace)
    cellModel.Name = "MovingCell"

    buildCell(basePosition + Vector3.new(0, verticalOffset, 0))
    showCellControls()

    movementConnection = RunService.RenderStepped:Connect(function(dt)
        local camLook = workspace.CurrentCamera.CFrame.LookVector
        local moveDir = Vector3.new(camLook.X, 0, camLook.Z)
        if moveDir.Magnitude > 0 then
            moveDir = moveDir.Unit
            basePosition += moveDir * moveSpeed * dt
        end

        local newPosition = basePosition + Vector3.new(0, verticalOffset, 0)
        buildCell(newPosition)
    end)
end

local function toggleCell()
    cellIsActive = not cellIsActive
    if cellIsActive then
        toggleButton.Text = "Уход от богов: Выключить"
        activateCell()
    else
        toggleButton.Text = "Уход от богов: Включить"
        hideCellControls()
    end
end

toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(1, -20, 0, 40)
toggleButton.Position = UDim2.new(0, 10, 0, 170)
toggleButton.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
toggleButton.TextColor3 = Color3.new(1,1,1)
toggleButton.Font = Enum.Font.SourceSansBold
toggleButton.TextSize = 18
toggleButton.Text = "Уход от богов: Включить"
toggleButton.Parent = frame
toggleButton.MouseButton1Click:Connect(toggleCell)
