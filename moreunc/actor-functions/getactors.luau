--!strict

local CurrentActors: { Actor } = {}
local DeletedActors: { unknown } = {}

local function addActor(instance: Instance)
	if instance:IsA("Actor") and instance.Parent ~= nil then
		if not table.find(CurrentActors, instance) then
			table.insert(CurrentActors, instance)
		end
	end
end

local function recordDeletedActor(actor: Actor)
	local index = table.find(CurrentActors, actor)
	if index then
		table.remove(CurrentActors, index)
	end

	local deletedRef: unknown = actor
	if not table.find(DeletedActors, deletedRef) then
		table.insert(DeletedActors, deletedRef)
	end
end

for _, descendant in game:GetDescendants() do
	if descendant:IsA("Actor") then
		addActor(descendant)
		descendant.Destroying:Connect(function()
			recordDeletedActor(descendant)
		end)
	end
end

game.DescendantAdded:Connect(function(instance: Instance)
	if instance:IsA("Actor") then
		addActor(instance)
		instance.Destroying:Connect(function()
			recordDeletedActor(instance)
		end)
	end
end)

game.DescendantRemoving:Connect(function(instance: Instance)
	if instance:IsA("Actor") and instance.Parent == nil then
		recordDeletedActor(instance)
	end
end)

local function getactors(): { Actor }
	local result: { Actor } = {}
	for _, actor in CurrentActors do
		if actor.Parent ~= nil then
			table.insert(result, actor)
		end
	end
	return result
end

local function getdeletedactors(): { unknown }
	return table.clone(DeletedActors)
end
