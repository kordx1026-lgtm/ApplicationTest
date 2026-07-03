local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local DEFAULT_BUTTON_TAG = "Button"
local DEFAULT_TI = TweenInfo.new(0.5, Enum.EasingStyle.Exponential)
local Buttons = {}
local Connections = {}

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local AssetFinder = require(ReplicatedStorage.Assets.AssetFinder)

local Values = {}

local module = {}

local function Rotation(GuiObject, Boolean)
	local Goal = Boolean and -170 or 0
	TweenService:Create(GuiObject, DEFAULT_TI, { Rotation = Goal }):Play()
end

local function ScaleGlow(GuiObject, Boolean)
	local Goal = Boolean and 1.15 or 1
	local Scale = GuiObject:FindFirstChildOfClass("UIScale")
	if not Scale then
		Scale = Instance.new("UIScale")
		Scale.Parent = GuiObject
	end

	TweenService:Create(Scale, DEFAULT_TI, { Scale = Goal }):Play()
end

local function HoverIn(Button: GuiButton)
	local UIScale = Button:FindFirstChild("UIScale")
	if not UIScale then
		UIScale = Instance.new("UIScale")
		UIScale.Parent = Button
	end

	task.spawn(function()
		for _, v in Button:GetDescendants() do
			if v:IsA("GuiObject") then
				if v:HasTag("Rotation") then
					Rotation(v, true)
				elseif v:HasTag("GlowScale") then
					ScaleGlow(v, true)
				end
			end
		end
	end)

	local Sound = AssetFinder({ "Hover", "Sounds" })
	if Sound then
		print("Yeah")
		Sound = Sound:Clone()
		Sound.Parent = Button
		Sound:Play()

		game.Debris:AddItem(Sound, Sound.TimeLength)
	end

	TweenService:Create(UIScale, DEFAULT_TI, { Scale = 1.05 }):Play()
	--TweenService:Create(Button, DEFAULT_TI, { Rotation = math.random(-3, 3) }):Play()
end
local function HoverOut(Button: GuiButton)
	local UIScale = Button:FindFirstChild("UIScale")
	if not UIScale then
		UIScale = Instance.new("UIScale")
		UIScale.Parent = Button
	end

	task.spawn(function()
		for _, v in Button:GetDescendants() do
			if v:IsA("GuiObject") then
				if v:HasTag("Rotation") then
					Rotation(v, false)
				elseif v:HasTag("GlowScale") then
					ScaleGlow(v, false)
				end
			end
		end
	end)

	TweenService:Create(UIScale, DEFAULT_TI, { Scale = 1 }):Play()
	--TweenService:Create(Button, DEFAULT_TI, { Rotation = 0 }):Play()
end
local function ButtonDown(Button: GuiButton)
	local UIScale = Button:FindFirstChild("UIScale")
	if not UIScale then
		UIScale = Instance.new("UIScale")
		UIScale.Parent = Button
	end

	TweenService:Create(UIScale, DEFAULT_TI, { Scale = 0.75 }):Play()
end
local function ButtonUp(Button: GuiButton)
	local UIScale = Button:FindFirstChild("UIScale")
	if not UIScale then
		UIScale = Instance.new("UIScale")
		UIScale.Parent = Button
	end

	if Button:HasTag("FrameToggle") then
		local Frame = PlayerGui:FindFirstChild(Button.Name)
		if Frame then
			Frame = Frame.Frame
			Values[Button.Name] = not Values[Button.Name] or not Frame.Visible
			if Values[Button.Name] then
				module.TweenIn(Frame)
			else
				module.TweenOut(Frame)
			end
		end
	end

	local Sound = AssetFinder({ "Click", "Sounds" })
	if Sound then
		Sound = Sound:Clone()
		Sound.Parent = Button
		Sound:Play()

		game.Debris:AddItem(Sound, Sound.TimeLength)
	end

	TweenService:Create(UIScale, DEFAULT_TI, { Scale = 1 }):Play()
end

local function InitButton()
	for _, Button in pairs(Buttons) do
		if not Button or not Button:IsA("GuiButton") then
			continue
		end

		Connections[Button.Name .. "HoverIn"] = Button.MouseEnter:Connect(function()
			HoverIn(Button)
		end)
		Connections[Button.Name .. "HoverOut"] = Button.MouseLeave:Connect(function()
			HoverOut(Button)
		end)
		Connections[Button.Name .. "ClickDown"] = Button.MouseButton1Down:Connect(function()
			ButtonDown(Button)
		end)
		Connections[Button.Name .. "ClickUp"] = Button.MouseButton1Up:Connect(function()
			ButtonUp(Button)
		end)
	end
end

local function ResignButtons(Tag)
	if Tag ~= DEFAULT_BUTTON_TAG then
		return
	end
	table.clear(Buttons)
	for _, Connection in pairs(Connections) do
		Connection:Disconnect()
		Connection = nil
	end
	for _, Button in CollectionService:GetTagged(DEFAULT_BUTTON_TAG) do
		if not Button:IsA("GuiButton") then
			continue
		end
		if Buttons[Button] then
			continue
		end

		Buttons[Button] = Button
	end

	InitButton()
end

function module.Init()
	ResignButtons(DEFAULT_BUTTON_TAG)
	CollectionService.TagAdded:Connect(ResignButtons)
	CollectionService.TagRemoved:Connect(ResignButtons)
end

function module.TweenIn(Frame: GuiObject)
	Frame.Position = UDim2.fromScale(0.5, 2)
	Frame.Visible = true

	TweenService:Create(Frame, DEFAULT_TI, { Position = UDim2.fromScale(0.5, 0.5) }):Play()
end

function module.TweenOut(Frame: GuiObject)
	Frame.Visible = true

	local Tween = TweenService:Create(Frame, DEFAULT_TI, { Position = UDim2.fromScale(0.5, 2) })
	Tween:Play()
end

function module.ButtonAnimate(Button, Scale)
	local UIScale = Button:FindFirstChildOfClass("UIScale")
	if not UIScale then
		UIScale = Instance.new("UIScale")
		UIScale.Parent = Button
	end

	UIScale.Scale = Scale or 1.5
	local Tween = TweenService:Create(UIScale, DEFAULT_TI, { Scale = 1 })
	Tween:Play()
end

function module.ButtonAnimate2(Button, Scale)
	local UIScale = Button:FindFirstChildOfClass("UIScale")
	if not UIScale then
		UIScale = Instance.new("UIScale")
		UIScale.Parent = Button
	end

	local Tween = TweenService:Create(UIScale, DEFAULT_TI, { Scale = Scale or 1 })
	Tween:Play()
end

function module.Argument(Text: string): Boolean
	local Argument = PlayerGui:WaitForChild("Argument")

	Argument.Frame.Label.Text = Text

	module.TweenIn(Argument.Frame)

	local ResultEvent = Instance.new("BindableEvent")

	Argument.Frame.Yes.MouseButton1Up:Once(function()
		module.TweenOut(Argument.Frame)
		if not ResultEvent then
			return
		end
		ResultEvent:Fire(true)
		ResultEvent:Destroy()
	end)

	Argument.Frame.No.MouseButton1Up:Once(function()
		module.TweenOut(Argument.Frame)
		if not ResultEvent then
			return
		end
		ResultEvent:Fire()
		ResultEvent:Destroy()
	end)

	Argument.Frame.X.MouseButton1Up:Once(function()
		module.TweenOut(Argument.Frame)
		if not ResultEvent then
			return
		end
		ResultEvent:Fire()
		ResultEvent:Destroy()
	end)

	return ResultEvent.Event
end

function module.FullItemPop(Items: { Item: { ItemName: string, ItemImage: string } })
	local ItemPop = PlayerGui.ItemPop:WaitForChild("BlackScreen")

	ItemPop.BackgroundTransparency = 1
	ItemPop.Visible = true
	TweenService:Create(ItemPop, DEFAULT_TI, { BackgroundTransparency = 0.2 }):Play()

	for _, Item in pairs(Items) do
		local Template = AssetFinder({ "ItemPop_Template", "Decorations" })
		if not Template then
			continue
		end
		Template = Template:Clone()

		Template.ItemName.Text = Item.ItemName
		Template.Image = Item.ItemImage
		Template.UIScale.Scale = 0
		Template.Parent = ItemPop

		TweenService:Create(Template.UIScale, DEFAULT_TI, { Scale = 1 }):Play()

		task.delay(2, function()
			TweenService:Create(Template.UIScale, DEFAULT_TI, { Scale = 0 }):Play()
			task.wait(DEFAULT_TI.Time)
			Template:Destroy()
		end)
	end

	task.wait(2)

	TweenService:Create(ItemPop, DEFAULT_TI, { BackgroundTransparency = 1 }):Play()
end

return module
