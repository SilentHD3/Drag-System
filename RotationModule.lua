local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Rotation = {}
local DragAttachment = Workspace:WaitForChild("Terrain"):WaitForChild("DragAttachment")

local DragSystemSettings = require(ReplicatedStorage:WaitForChild("DragSystemSettings"))

local CurrentRotation = Vector3.new(0, 0, 0)
local AxisIndex = 1

local function ApplyRotation()
	DragAttachment.Orientation = CurrentRotation
end

function Rotation:RotateByDegree(Degree: number)
	if AxisIndex == 1 then
		CurrentRotation = Vector3.new(CurrentRotation.X + Degree, 0, 0)
	elseif AxisIndex == 2 then
		CurrentRotation = Vector3.new(0, CurrentRotation.Y + Degree, 0)
	elseif AxisIndex == 3 then
		CurrentRotation = Vector3.new(0, 0, CurrentRotation.Z + Degree)
	end

	ApplyRotation()
end

function Rotation:ChangeAxis()
	local value = 0

	if AxisIndex == 1 then
		value = CurrentRotation.X
	elseif AxisIndex == 2 then
		value = CurrentRotation.Y
	elseif AxisIndex == 3 then
		value = CurrentRotation.Z
	end

	AxisIndex += 1
	if AxisIndex > 3 then
		AxisIndex = 1
	end

	CurrentRotation = Vector3.new(0, 0, 0)

	if AxisIndex == 1 then
		CurrentRotation = Vector3.new(value, 0, 0)
	elseif AxisIndex == 2 then
		CurrentRotation = Vector3.new(0, value, 0)
	elseif AxisIndex == 3 then
		CurrentRotation = Vector3.new(0, 0, value)
	end

	ApplyRotation()
end

return Rotation
