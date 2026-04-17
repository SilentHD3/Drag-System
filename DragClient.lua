local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RotationUI = script.Parent:WaitForChild("RotationUI")

local Functions = ReplicatedStorage:WaitForChild("Functions")
local UserInput = UserInputService.PreferredInput

local SetHolder = Functions:WaitForChild("SetHolder")

local DragAttachment = Workspace:WaitForChild("Terrain"):WaitForChild("DragAttachment")

local LocalPlayer = Players.LocalPlayer
local PlayerMouse = LocalPlayer:GetMouse()

local DragedPart = nil
local CurrentObject = nil

local AlignPos = DragAttachment.AlignPosition
local AlignOre = DragAttachment.AlignOrientation

local DragSystemSettings = require(ReplicatedStorage:WaitForChild("DragSystemSettings"))

RotationUI.PC.RotationKey.Key.Text = DragSystemSettings.PCSettings.RotationKeyLabel
RotationUI.PC.RotationAxisKey.Key.Text = DragSystemSettings.PCSettings.ChangeRotationAxisLabel

local distance = DragSystemSettings.MaxDistance

local Rotation = require("@self/Controllers/Rotation")

RunService.Heartbeat:Connect(function()
	local character = LocalPlayer.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")

	if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		if not DragedPart then
			return
		end

		if not root then
			return
		end

		local camera = Workspace.CurrentCamera
		local mouseLocation = UserInputService:GetMouseLocation()

		local ray = camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = { LocalPlayer.Character, DragedPart }

		local result = Workspace:Raycast(ray.Origin, ray.Direction * distance, rayParams)

		local targetPos

		if result then
			targetPos = result.Position
		else
			targetPos = ray.Origin + ray.Direction * distance
		end

		DragAttachment.WorldPosition = targetPos
	else
		local RootAttachment: Attachment = root:FindFirstChild("RootAttachment")
		DragAttachment.WorldPosition = RootAttachment.WorldPosition + Vector3.new(0, 0, 5)
	end
end)

PlayerMouse.Button1Down:Connect(function()
	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		return
	end

	local Target = PlayerMouse.Target

	local character = LocalPlayer.Character
	if not character then
		return
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	local dist = (Target.Position - root.Position).Magnitude

	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		return
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		return
	end

	if dist > distance then
		return
	end

	if Target and Target:IsA("BasePart") and CollectionService:HasTag(Target, "Draggable") then
		local TargetAttachment = Target:FindFirstChild("DragAttachment")
		Target.CanQuery = false
		if not TargetAttachment then
			TargetAttachment = Instance.new("Attachment")
			TargetAttachment.Name = "DragAttachment"
			TargetAttachment.Parent = Target
		end

		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			RotationUI.PC.Visible = true
		else
			RotationUI.PC.Visible = false
		end

		SetHolder:InvokeServer(Target, true)

		DragedPart = Target
		AlignOre.Attachment0 = TargetAttachment
		AlignPos.Attachment0 = TargetAttachment

		if DragSystemSettings.Highlight then
			if Target then
				script.Highlight.Adornee = Target
			end
		end
	end
end)

PlayerMouse.Button1Up:Connect(function()
	if DragedPart then
		DragedPart.CanQuery = true

		SetHolder:InvokeServer(DragedPart, false)

		AlignOre.Attachment0 = nil
		AlignPos.Attachment0 = nil
		script.Highlight.Adornee = nil
		DragedPart = nil

		RotationUI.PC.Visible = false
	end
end)

local function Rotate45()
	Rotation:RotateByDegree(45)
end

local function ChangeAxis()
	Rotation:ChangeAxis()
end

local function HandleTouch(X, Y)
	local character = LocalPlayer.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	local camera = Workspace.CurrentCamera
	local ray = camera:ScreenPointToRay(X, Y)

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { LocalPlayer.Character, DragedPart }

	local result = Workspace:Raycast(ray.Origin, ray.Direction * distance, rayParams)
	if not result then
		return
	end

	local Target = result.Instance
	if not Target or not Target:IsA("BasePart") or not CollectionService:HasTag(Target, "Draggable") then
		if not CurrentObject then
			RotationUI.Buttons.Grab.Visible = false
			script.Highlight.Adornee = nil
		end

		return
	end

	if DragSystemSettings.Highlight then
		RotationUI.Buttons.Grab.Visible = true
		script.Highlight.Adornee = Target
		CurrentObject = Target
	end
end

local IsDragging = false
RotationUI.Buttons.Grab.MouseButton1Click:Connect(function()
	if IsDragging then
		AlignOre.Attachment0 = nil
		AlignPos.Attachment0 = nil
		SetHolder:InvokeServer(CurrentObject, false)
		IsDragging = false
		RotationUI.Buttons.Grab.Visible = false
		RotationUI.Buttons.Rotate.Visible = false
		RotationUI.Buttons.ChangeRotationAxis.Visible = false
		script.Highlight.Adornee = nil

		RotationUI.Buttons.Grab.Info.Text = "Grab"
	else
		if CurrentObject then
			local TargetAttachment = CurrentObject:FindFirstChild("DragAttachment")

			if not TargetAttachment then
				TargetAttachment = Instance.new("Attachment")
				TargetAttachment.Name = "DragAttachment"
				TargetAttachment.Parent = CurrentObject
			end

			AlignOre.Attachment0 = TargetAttachment
			AlignPos.Attachment0 = TargetAttachment

			IsDragging = true

			RotationUI.Buttons.Grab.Info.Text = "UnGrab"
			RotationUI.Buttons.Rotate.Visible = true
			RotationUI.Buttons.ChangeRotationAxis.Visible = true

			SetHolder:InvokeServer(CurrentObject, true)
		end
	end
end)

RotationUI.Buttons.ChangeRotationAxis.MouseButton1Click:Connect(function()
	if IsDragging and CurrentObject then
		ChangeAxis()
	end
end)

RotationUI.Buttons.Rotate.MouseButton1Click:Connect(function()
	if IsDragging and CurrentObject then
		Rotate45()
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end

	if input.UserInputType == Enum.UserInputType.Keyboard then
		if input.KeyCode == DragSystemSettings.PCSettings.RotationKey then
			Rotate45()
		elseif input.KeyCode == DragSystemSettings.PCSettings.ChangeRotationAxis then
			ChangeAxis()
		end
	end

	if input.UserInputType == Enum.UserInputType.Gamepad1 then
		if input.KeyCode == DragSystemSettings.GamePad.RotationKey then
			Rotate45()
		end

		if input.KeyCode == DragSystemSettings.GamePad.ChangeRotationAxis then
			ChangeAxis()
		end
	end

	if input.UserInputType == Enum.UserInputType.Touch then
		local pos = input.Position
		HandleTouch(pos.X, pos.Y)
	end
end)

UserInputService.InputBegan:Connect(function(input, proccsed)
	if input.UserInputType == Enum.UserInputType.Gamepad1 then
		if input.KeyCode == DragSystemSettings.GamePad.Grab then
			print("gamepadHOLD")
			if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
				return
			end

			local Target = PlayerMouse.Target

			local character = LocalPlayer.Character
			if not character then
				return
			end

			local root = character:FindFirstChild("HumanoidRootPart")
			if not root then
				return
			end

			local dist = (Target.Position - root.Position).Magnitude

			if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
				return
			end
			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				return
			end

			if dist > distance then
				return
			end

			if Target and Target:IsA("BasePart") and CollectionService:HasTag(Target, "Draggable") then
				local TargetAttachment = Target:FindFirstChild("DragAttachment")
				Target.CanQuery = false
				if not TargetAttachment then
					TargetAttachment = Instance.new("Attachment")
					TargetAttachment.Name = "DragAttachment"
					TargetAttachment.Parent = Target
				end

				if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
					RotationUI.PC.Visible = true
				else
					RotationUI.PC.Visible = false
				end

				SetHolder:InvokeServer(Target, true)

				DragedPart = Target
				AlignOre.Attachment0 = TargetAttachment
				AlignPos.Attachment0 = TargetAttachment

				if DragSystemSettings.Highlight then
					if Target then
						script.Highlight.Adornee = Target
					end
				end
			end
		end

		if input.KeyCode == DragSystemSettings.GamePad.RotationKey then
			Rotate45()
		end

		if input.KeyCode == DragSystemSettings.GamePad.ChangeRotationAxis then
			ChangeAxis()
		end
	end
end)

UserInputService.InputEnded:Connect(function(input, proccsed)
	if input.UserInputType == Enum.UserInputType.Gamepad1 then
		if input.KeyCode == DragSystemSettings.GamePad.Grab then
			print("gamepadUnHOLD")
			if DragedPart then
				DragedPart.CanQuery = true

				SetHolder:InvokeServer(DragedPart, false)

				AlignOre.Attachment0 = nil
				AlignPos.Attachment0 = nil
				script.Highlight.Adornee = nil
				DragedPart = nil

				RotationUI.PC.Visible = false
			end
		end
	end
end)
