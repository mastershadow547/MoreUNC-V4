--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "__ActorCommChannels"

local channelFolder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)

if not channelFolder then
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = ReplicatedStorage

	channelFolder = folder
end

assert(channelFolder:IsA("Folder"), "Communication channel registry is invalid")

local folder = channelFolder :: Folder

local function create_comm_channel(): (number, BindableEvent)
	local currentId = folder:GetAttribute("NextId")

	if typeof(currentId) ~= "number" then
		currentId = 0
	end

	local id = currentId + 1

	folder:SetAttribute("NextId", id)

	local channel = Instance.new("BindableEvent")
	channel.Name = tostring(id)
	channel.Parent = folder

	return id, channel
end

local function get_comm_channel(id: number): BindableEvent
	assert(type(id) == "number", "bad argument #1 to 'get_comm_channel' (number expected)")

	local channel = folder:FindFirstChild(tostring(id))

	assert(channel and channel:IsA("BindableEvent"), "communication channel does not exist")

	return channel
end

return {
	create_comm_channel = create_comm_channel,
	get_comm_channel = get_comm_channel,
}
