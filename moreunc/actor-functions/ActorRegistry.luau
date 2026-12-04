--!strict

local CurrentActors: { Actor } = {}
local DeletedActors: { Actor } = {}

local function removeActor(actor: Actor)
	local index = table.find(CurrentActors, actor)

	if index then
		table.remove(CurrentActors, index)
	end
end

local function recordDeletedActor(actor: Actor)
	removeActor(actor)

	if not table.find(DeletedActors, actor) then
		table.insert(DeletedActors, actor)
	end
end

local function addActor(instance: Instance)
	if not instance:IsA("Actor") then
		return
	end

	if instance.Parent == nil then
		return
	end

	if table.find(DeletedActors, instance) then
		return
	end

	if not table.find(CurrentActors, instance) then
		table.insert(CurrentActors, instance)
	end
end

local function trackActor(actor: Actor)
	addActor(actor)

	actor.Destroying:Connect(function()
		recordDeletedActor(actor)
	end)
end

for _, descendant in game:GetDescendants() do
	if descendant:IsA("Actor") then
		trackActor(descendant)
	end
end

game.DescendantAdded:Connect(function(instance: Instance)
	if instance:IsA("Actor") then
		trackActor(instance)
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

local function getdeletedactors(): { Actor }
	return table.clone(DeletedActors)
end

return {
	getactors = getactors,
	get_actors = getactors,
	getdeletedactors = getdeletedactors,
	get_deleted_actors = getdeletedactors,
}
