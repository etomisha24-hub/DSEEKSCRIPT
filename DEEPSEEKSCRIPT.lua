-- // Локальный скрипт | Поместите в StarterGui или StarterPlayerScripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Создаём главный ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HimselfMenu"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true   -- чтобы не перекрывалось системной панелью на телефоне
screenGui.Parent = playerGui

-- ================== ГЛАВНАЯ ПЛАВАЮЩАЯ КНОПКА ==================
local mainButton = Instance.new("TextButton")
mainButton.Name = "MenuButton"
mainButton.Size = UDim2.new(0, 80, 0, 40)
mainButton.Position = UDim2.new(0, 20, 0, 20)
mainButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
mainButton.TextColor3 = Color3.fromRGB(255, 255, 255)
mainButton.Text = "Меню"
mainButton.TextScaled = true
mainButton.Font = Enum.Font.GothamBold
mainButton.BorderSizePixel = 0
mainButton.AutoButtonColor = false   -- управляем кликом вручную через drag
mainButton.Parent = screenGui

-- ================== МЕНЮ (ИЗНАЧАЛЬНО СКРЫТО) ==================
local menuFrame = Instance.new("Frame")
menuFrame.Name = "MenuFrame"
menuFrame.Size = UDim2.new(0, 220, 0, 200)
menuFrame.Position = UDim2.new(0, 20, 0, 70)
menuFrame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)   -- начальный зелёный
menuFrame.BorderSizePixel = 0
menuFrame.Visible = false
menuFrame.ClipsDescendants = true
menuFrame.Parent = screenGui

-- Заголовок меню (перетаскивается за него)
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 36)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Text = "Himself developer"
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.BorderSizePixel = 0
titleLabel.Parent = menuFrame

-- Кнопки внутри меню
local function createMenuButton(name, text, yPos)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, -20, 0, 36)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = text
	btn.TextScaled = true
	btn.Font = Enum.Font.GothamSemibold
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = true
	btn.Parent = menuFrame
	return btn
end

local flyBtn = createMenuButton("FlyButton", "Fly", 46)
local flingBtn = createMenuButton("FlingButton", "Touch Fling", 86)
local espBtn = createMenuButton("EspButton", "ESP", 126)

-- ================== ПЕРЕЛИВАНИЕ ЦВЕТА МЕНЮ ==================
local colorGreen = Color3.fromRGB(0, 255, 0)
local colorPurple = Color3.fromRGB(138, 43, 226)   -- фиолетовый

-- Бесконечный цикл перехода между цветами
task.spawn(function()
	while true do
		local tweenToPurple = TweenService:Create(
			menuFrame,
			TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
			{BackgroundColor3 = colorPurple}
		)
		tweenToPurple:Play()
		tweenToPurple.Completed:Wait()

		local tweenToGreen = TweenService:Create(
			menuFrame,
			TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
			{BackgroundColor3 = colorGreen}
		)
		tweenToGreen:Play()
		tweenToGreen.Completed:Wait()
	end
end)

-- ================== ФУНКЦИЯ DRAG & CLICK С ПОРОГОМ ==================
local function makeDraggable(guiObject, dragPart, onClick)
	dragPart = dragPart or guiObject
	local dragging = false
	local dragStartPos = nil
	local startGuiPos = nil
	local totalMoved = 0

	dragPart.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStartPos = input.Position
			startGuiPos = guiObject.Position
			totalMoved = 0
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					-- Если почти не двигали — считаем за клик
					if onClick and totalMoved < 5 then
						onClick()
					end
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStartPos
			totalMoved = math.abs(delta.X) + math.abs(delta.Y)
			guiObject.Position = UDim2.new(
				startGuiPos.X.Scale, startGuiPos.X.Offset + delta.X,
				startGuiPos.Y.Scale, startGuiPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- Делаем главную кнопку перетаскиваемой, при отпускании без сдвига — переключаем меню
makeDraggable(mainButton, mainButton, function()
	menuFrame.Visible = not menuFrame.Visible
end)

-- Делаем меню перетаскиваемым за заголовок
makeDraggable(menuFrame, titleLabel, nil)

-- ================== ЗАГОТОВКИ ДЛЯ КНОПОК МЕНЮ ==================
flyBtn.MouseButton1Click:Connect(function()
	print("Fly активирован – вставьте свой код полёта")
	-- Ваш код Fly
end)

flingBtn.MouseButton1Click:Connect(function()
	print("Touch Fling активирован – вставьте свой код флинга")
	-- Ваш код Touch Fling
end)

espBtn.MouseButton1Click:Connect(function()
	print("ESP активирован – вставьте свой код ESP")
	-- Ваш код ESP
end)
