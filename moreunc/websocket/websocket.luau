--!strict

--[[
    IDK if this will work but I was doing some researh and foudn this service will have to check tho for sure.
]]

local WebSocketService = game:GetService("WebSocketService")

local WebSocket = {}
WebSocket.__index = WebSocket

function WebSocket.connect(uri: string, handlers): WebSocket
	local client = WebSocketService:CreateClient(uri) -- CreateClient(uri: string): WebSocketClient

	local self = setmetatable({
		_client = client,
		OnOpen = handlers and handlers.OnOpen,
		OnMessage = handlers and handlers.OnMessage,
		OnClose = handlers and handlers.OnClose,
	}, WebSocket)

	client.Opened:Connect(function()
		if self.OnOpen then
			self.OnOpen()
		end
	end)
	client.MessageReceived:Connect(function(data: string)
		if self.OnMessage then
			self.OnMessage(data)
		end
	end)
	client.Closed:Connect(function()
		if self.OnClose then
			self.OnClose()
		end
	end)

	return self
end

function WebSocket:IsOpen(): boolean
	return self._client.ConnectionState == Enum.WebSocketState.Open
end

function WebSocket:Send(data: string)
	if not self:IsOpen() then
		return
	end
	self._client:Send(data)
end

function WebSocket:Close()
	self._client:Close()
end

return WebSocket

