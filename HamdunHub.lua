-- HAMDUN HUB
-- LocalScript for a Roblox experience you own or are authorized to modify.
-- Install at: StarterPlayer > StarterPlayerScripts
--
-- Replace YOUR_IMAGE_ID with the Roblox asset ID after uploading your portrait
-- through Creator Dashboard. Example: rbxassetid://1234567890
--
-- This is a Roblox Studio LocalScript, not an executor/loadstring script.
-- Speed and Jump are client-side character settings. For a production game,
-- validate movement settings on the server as well.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local IMAGE_ID = "rbxassetid://YOUR_IMAGE_ID"

local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50
local MAX_SPEED = 100
local MAX_JUMP = 200
local FLY_SPEED = 48

local speedEnabled = false
local jumpEnabled = false
local flying = false
local speedValue = DEFAULT_SPEED
local jumpValue = DEFAULT_JUMP

local character, humanoid, rootPart
local flyAttachment, flyVelocity, flyOrientation
local flyConnection

local gui = Instance.new("ScreenGui")
gui.Name = "HamdunHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(300, 390)
main.Position = UDim2.new(0.5, -150, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(11, 16, 29)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = main

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(0, 145, 255)
outline.Thickness = 1.6
outline.Transparency = 0.12
outline.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 96)
header.BackgroundColor3 = Color3.fromRGB(17, 29, 50)
header.BorderSizePixel = 0
header.Parent = main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 16)
headerCorner.Parent = header

local avatar = Instance.new("ImageLabel")
avatar.Name = "Portrait"
avatar.Size = UDim2.fromOffset(66, 66)
avatar.Position = UDim2.fromOffset(15, 15)
avatar.BackgroundColor3 = Color3.fromRGB(28, 45, 70)
avatar.BorderSizePixel = 0
avatar.Image = IMAGE_ID
avatar.ScaleType = Enum.ScaleType.Crop
avatar.Parent = header

local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(1, 0)
avatarCorner.Parent = avatar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -100, 0, 32)
title.Position = UDim2.fromOffset(94, 20)
title.BackgroundTransparency = 1
title.Text = "HAMDUN HUB"
title.TextColor3 = Color3.fromRGB(65, 185, 255)
title.TextSize = 22
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -100, 0, 22)
subtitle.Position = UDim2.fromOffset(95, 51)
subtitle.BackgroundTransparency = 1
subtitle.Text = "MOVEMENT CONTROL"
subtitle.TextColor3 = Color3.fromRGB(165, 183, 207)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

local function makeLabel(text, y)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -30, 0, 18)
    label.Position = UDim2.fromOffset(15, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(174, 194, 220)
    label.TextSize = 11
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = main
    return label
end

local function makeInput(y, initial)
    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -30, 0, 34)
    input.Position = UDim2.fromOffset(15, y)
    input.BackgroundColor3 = Color3.fromRGB(23, 34, 54)
    input.BorderSizePixel = 0
    input.Text = tostring(initial)
    input.PlaceholderText = "Enter value"
    input.TextColor3 = Color3.fromRGB(245, 249, 255)
    input.PlaceholderColor3 = Color3.fromRGB(120, 140, 165)
    input.TextSize = 14
    input.Font = Enum.Font.GothamMedium
    input.ClearTextOnFocus = false
    input.Parent = main

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = input
    return input
end

local function makeButton(text, y, height)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -30, 0, height or 38)
    button.Position = UDim2.fromOffset(15, y)
    button.BackgroundColor3 = Color3.fromRGB(25, 48, 75)
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.fromRGB(240, 247, 255)
    button.TextSize = 13
    button.Font = Enum.Font.GothamBold
    button.AutoButtonColor = true
    button.Parent = main

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = button
    return button
end

makeLabel("WALK SPEED", 108)
local speedInput = makeInput(128, DEFAULT_SPEED)
local speedButton = makeButton("SPEED : OFF", 168, 36)

makeLabel("JUMP POWER", 213)
local jumpInput = makeInput(233, DEFAULT_JUMP)
local jumpButton = makeButton("JUMP : OFF", 273, 36)

local flyButton = makeButton("FLY : OFF", 319, 36)
local resetButton = makeButton("RESET ALL", 361, 22)
resetButton.TextSize = 10
resetButton.BackgroundColor3 = Color3.fromRGB(35, 42, 58)

local function refreshCharacter()
    character = player.Character
    humanoid = character and character:FindFirstChildOfClass("Humanoid")
    rootPart = character and character:FindFirstChild("HumanoidRootPart")
end

local function applyMovement()
    refreshCharacter()
    if not humanoid then return end

    humanoid.WalkSpeed = speedEnabled and speedValue or DEFAULT_SPEED
    humanoid.UseJumpPower = true
    humanoid.JumpPower = jumpEnabled and jumpValue or DEFAULT_JUMP
end

local function stopFly()
    flying = false
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end
    if flyOrientation then
        flyOrientation:Destroy()
        flyOrientation = nil
    end
    if flyAttachment then
        flyAttachment:Destroy()
        flyAttachment = nil
    end
    flyButton.Text = "FLY : OFF"
    flyButton.BackgroundColor3 = Color3.fromRGB(25, 48, 75)
end

local function startFly()
    refreshCharacter()
    if not rootPart or not humanoid then return end

    flying = true
    flyButton.Text = "FLY : ON"
    flyButton.BackgroundColor3 = Color3.fromRGB(0, 105, 165)

    flyAttachment = Instance.new("Attachment")
    flyAttachment.Name = "HamdunFlyAttachment"
    flyAttachment.Parent = rootPart

    flyVelocity = Instance.new("LinearVelocity")
    flyVelocity.Name = "HamdunFlyVelocity"
    flyVelocity.Attachment0 = flyAttachment
    flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVelocity.MaxForce = 100000
    flyVelocity.VectorVelocity = Vector3.zero
    flyVelocity.Parent = rootPart

    flyOrientation = Instance.new("AlignOrientation")
    flyOrientation.Name = "HamdunFlyOrientation"
    flyOrientation.Attachment0 = flyAttachment
    flyOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    flyOrientation.Responsiveness = 20
    flyOrientation.MaxTorque = 100000
    flyOrientation.Parent = rootPart

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not rootPart or not rootPart.Parent then
            stopFly()
            return
        end

        local camera = workspace.CurrentCamera
        local move = Vector3.zero
        if humanoid then
            move = humanoid.MoveDirection * FLY_SPEED
        end

        local vertical = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vertical += FLY_SPEED
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or UserInputService:IsKeyDown(Enum.KeyCode.C) then
            vertical -= FLY_SPEED
        end

        flyVelocity.VectorVelocity = Vector3.new(move.X, vertical, move.Z)
        if camera then
            flyOrientation.CFrame = CFrame.lookAt(
                Vector3.zero,
                camera.CFrame.LookVector
            )
        end
    end)
end

speedButton.Activated:Connect(function()
    speedEnabled = not speedEnabled
    speedButton.Text = speedEnabled and "SPEED : ON" or "SPEED : OFF"
    speedButton.BackgroundColor3 = speedEnabled
        and Color3.fromRGB(0, 105, 165)
        or Color3.fromRGB(25, 48, 75)
    applyMovement()
end)

jumpButton.Activated:Connect(function()
    jumpEnabled = not jumpEnabled
    jumpButton.Text = jumpEnabled and "JUMP : ON" or "JUMP : OFF"
    jumpButton.BackgroundColor3 = jumpEnabled
        and Color3.fromRGB(0, 105, 165)
        or Color3.fromRGB(25, 48, 75)
    applyMovement()
end)

flyButton.Activated:Connect(function()
    if flying then
        stopFly()
    else
        startFly()
    end
end)

speedInput.FocusLost:Connect(function()
    local value = tonumber(speedInput.Text)
    if not value then value = DEFAULT_SPEED end
    speedValue = math.clamp(value, 0, MAX_SPEED)
    speedInput.Text = tostring(speedValue)
    applyMovement()
end)

jumpInput.FocusLost:Connect(function()
    local value = tonumber(jumpInput.Text)
    if not value then value = DEFAULT_JUMP end
    jumpValue = math.clamp(value, 0, MAX_JUMP)
    jumpInput.Text = tostring(jumpValue)
    applyMovement()
end)

resetButton.Activated:Connect(function()
    speedEnabled = false
    jumpEnabled = false
    speedValue = DEFAULT_SPEED
    jumpValue = DEFAULT_JUMP
    speedInput.Text = tostring(DEFAULT_SPEED)
    jumpInput.Text = tostring(DEFAULT_JUMP)
    speedButton.Text = "SPEED : OFF"
    jumpButton.Text = "JUMP : OFF"
    speedButton.BackgroundColor3 = Color3.fromRGB(25, 48, 75)
    jumpButton.BackgroundColor3 = Color3.fromRGB(25, 48, 75)
    stopFly()
    applyMovement()
end)

-- Minimize / restore
local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(28, 28)
minimize.Position = UDim2.new(1, -40, 0, 16)
minimize.BackgroundColor3 = Color3.fromRGB(27, 57, 88)
minimize.BorderSizePixel = 0
minimize.Text = "–"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 20
minimize.Font = Enum.Font.GothamBold
minimize.Parent = header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 7)
minCorner.Parent = minimize

local minimized = false
minimize.Activated:Connect(function()
    minimized = not minimized
    for _, child in ipairs(main:GetChildren()) do
        if child ~= header and child ~= outline and child ~= corner then
            child.Visible = not minimized
        end
    end
    main.Size = minimized and UDim2.fromOffset(300, 96)
        or UDim2.fromOffset(300, 390)
    minimize.Text = minimized and "+" or "–"
end)

-- Drag using the header (mouse and touch)
local dragging = false
local dragInput
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

player.CharacterAdded:Connect(function(newCharacter)
    stopFly()
    character = newCharacter
    humanoid = newCharacter:WaitForChild("Humanoid", 10)
    rootPart = newCharacter:WaitForChild("HumanoidRootPart", 10)
    task.wait(0.2)
    applyMovement()
end)

refreshCharacter()
applyMovement()
print("[HAMDUN HUB] Loaded for your Roblox experience.")
