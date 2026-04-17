local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Functions = ReplicatedStorage:WaitForChild("Functions")
local SetHolder = Functions:WaitForChild("SetHolder")

local DragSystemSettings = require(ReplicatedStorage:WaitForChild("DragSystemSettings"))

local distance = DragSystemSettings.MaxDistance

SetHolder.OnServerInvoke = function(player, Target, Value: boolean)
	if not player or not player.Character then
		return false
	end
	if not Target or not Target:IsA("BasePart") then
		return false
	end

	if not CollectionService:HasTag(Target, "Draggable") then
		return false
	end

	local root = player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end

	if (Target.Position - root.Position).Magnitude > distance then
		return false
	end

	local currentHolder = Target:GetAttribute("Holder")

	if Value then
		if not currentHolder or currentHolder == player.Name then
			Target:SetAttribute("Holder", player.Name)

			Target.Anchored = false
			Target:SetNetworkOwner(player)

			return true
		else
			return false
		end
	end

	if currentHolder == player.Name then
		Target:SetAttribute("Holder", nil)
		Target:SetNetworkOwner(nil)

		return true
	end

	return false
end
