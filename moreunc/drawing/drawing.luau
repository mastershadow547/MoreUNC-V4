--!strict

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")

export type DrawingType = "Line" | "Text" | "Image" | "Circle" | "Square" | "Quad" | "Triangle"

type BaseDrawing = {
	Visible: boolean,
	ZIndex: number,
	Transparency: number,
	Color: Color3,
	__OBJECT_EXISTS: boolean,
	Destroy: (self: BaseDrawing) -> (),
}

export type LineDrawing = BaseDrawing & {
	From: Vector2,
	To: Vector2,
	Thickness: number,
}

export type TextDrawing = BaseDrawing & {
	Text: string,
	TextBounds: Vector2,
	Font: Enum.Font | number,
	Size: number,
	Position: Vector2,
	Center: boolean,
	Outline: boolean,
	OutlineColor: Color3,
}

export type ImageDrawing = BaseDrawing & {
	Data: string,
	Size: Vector2,
	Position: Vector2,
	Rounding: number,
}

export type CircleDrawing = BaseDrawing & {
	NumSides: number,
	Radius: number,
	Position: Vector2,
	Thickness: number,
	Filled: boolean,
}

export type SquareDrawing = BaseDrawing & {
	Size: Vector2,
	Position: Vector2,
	Thickness: number,
	Filled: boolean,
}

export type QuadDrawing = BaseDrawing & {
	PointA: Vector2,
	PointB: Vector2,
	PointC: Vector2,
	PointD: Vector2,
	Thickness: number,
	Filled: boolean,
}

export type TriangleDrawing = BaseDrawing & {
	PointA: Vector2,
	PointB: Vector2,
	PointC: Vector2,
	Thickness: number,
	Filled: boolean,
}

export type DrawingObject =
	LineDrawing
	| TextDrawing
	| ImageDrawing
	| CircleDrawing
	| SquareDrawing
	| QuadDrawing
	| TriangleDrawing

local VALID_TYPES: { [string]: boolean } = {
	Line = true,
	Text = true,
	Image = true,
	Circle = true,
	Square = true,
	Quad = true,
	Triangle = true,
}

local READ_ONLY_FIELDS: { [string]: boolean } = {
	TextBounds = true,
	__OBJECT_EXISTS = true,
}

local cachedRootGui: ScreenGui? = nil
local activeDrawings: { [any]: boolean } = {}

local function getUiRoot(): ScreenGui
	if cachedRootGui and cachedRootGui.Parent then
		return cachedRootGui
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "DrawingWrapperGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 100000

	local ok = pcall(function()
		gui.Parent = CoreGui
	end)

	if not ok or not gui.Parent then
		local player = Players.LocalPlayer
		local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			gui.Parent = playerGui
		end
	end

	cachedRootGui = gui
	return gui
end

local function clampTransparency(value: number): number
	return math.clamp(value, 0, 1)
end

local function resolveFont(fontValue: any): Enum.Font
	if typeof(fontValue) == "EnumItem" and fontValue.EnumType == Enum.Font then
		return fontValue :: Enum.Font
	end
	if typeof(fontValue) == "number" then
		local fonts = Enum.Font:GetEnumItems()
		local idx = math.clamp(math.floor(fontValue) + 1, 1, #fonts)
		return fonts[idx]
	end
	return Enum.Font.Gotham
end

local function createDrawingObject(drawingType: DrawingType): DrawingObject
	local root = getUiRoot()
	local holder = Instance.new("Folder")
	holder.Name = drawingType
	holder.Parent = root

	local state: { [string]: any } = {
		Visible = false,
		ZIndex = 1,
		Transparency = 0,
		Color = Color3.new(1, 1, 1),
		__OBJECT_EXISTS = true,
	}

	local cleanupCallbacks: { () -> () } = {}
	local refreshVisual: () -> () = function() end

	if drawingType == "Line" then
		state.From = Vector2.zero
		state.To = Vector2.zero
		state.Thickness = 1

		local frame = Instance.new("Frame")
		frame.BorderSizePixel = 0
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Parent = holder

		refreshVisual = function()
			local fromPos: Vector2 = state.From
			local toPos: Vector2 = state.To
			local delta = toPos - fromPos
			local length = delta.Magnitude
			local mid = (fromPos + toPos) * 0.5
			local angleDeg = math.deg(math.atan2(delta.Y, delta.X))

			frame.Position = UDim2.fromOffset(mid.X, mid.Y)
			frame.Size = UDim2.fromOffset(math.max(length, 1), math.max(state.Thickness, 1))
			frame.Rotation = angleDeg
			frame.BackgroundColor3 = state.Color
			frame.BackgroundTransparency = clampTransparency(state.Transparency)
			frame.ZIndex = state.ZIndex
			frame.Visible = state.Visible and state.__OBJECT_EXISTS
		end
	elseif drawingType == "Text" then
		state.Text = ""
		state.TextBounds = Vector2.zero
		state.Font = Enum.Font.Gotham
		state.Size = 16
		state.Position = Vector2.zero
		state.Center = false
		state.Outline = false
		state.OutlineColor = Color3.new(0, 0, 0)

		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.BorderSizePixel = 0
		label.Parent = holder

		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		stroke.Parent = label

		refreshVisual = function()
			local resolvedFont = resolveFont(state.Font)
			local textSize = math.max(state.Size, 1)
			local bounds = TextService:GetTextSize(state.Text, textSize, resolvedFont, Vector2.new(10000, 10000))
			state.TextBounds = bounds

			label.Text = state.Text
			label.Font = resolvedFont
			label.TextSize = textSize
			label.Size = UDim2.fromOffset(bounds.X, bounds.Y)
			label.TextColor3 = state.Color
			label.TextTransparency = clampTransparency(state.Transparency)
			label.ZIndex = state.ZIndex

			if state.Center then
				label.AnchorPoint = Vector2.new(0.5, 0)
				label.Position = UDim2.fromOffset(state.Position.X, state.Position.Y)
				label.TextXAlignment = Enum.TextXAlignment.Center
			else
				label.AnchorPoint = Vector2.zero
				label.Position = UDim2.fromOffset(state.Position.X, state.Position.Y)
				label.TextXAlignment = Enum.TextXAlignment.Left
			end

			stroke.Enabled = state.Outline
			stroke.Color = state.OutlineColor
			stroke.Transparency = clampTransparency(state.Transparency)
			label.Visible = state.Visible and state.__OBJECT_EXISTS
		end
	elseif drawingType == "Image" then
		state.Data = ""
		state.Size = Vector2.zero
		state.Position = Vector2.zero
		state.Rounding = 0

		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.BorderSizePixel = 0
		img.ScaleType = Enum.ScaleType.Stretch
		img.Parent = holder

		local corner = Instance.new("UICorner")
		corner.Parent = img

		refreshVisual = function()
			-- Note: Raw byte strings require custom/executor asset conversion if not already an rbxassetid/URI
			if typeof(state.Data) == "string" and state.Data ~= "" then
				img.Image = state.Data
			else
				img.Image = ""
			end

			img.Position = UDim2.fromOffset(state.Position.X, state.Position.Y)
			img.Size = UDim2.fromOffset(math.max(state.Size.X, 0), math.max(state.Size.Y, 0))
			img.ImageColor3 = state.Color
			img.ImageTransparency = clampTransparency(state.Transparency)
			img.ZIndex = state.ZIndex

			corner.CornerRadius = UDim.new(0, math.max(state.Rounding, 0))
			img.Visible = state.Visible and state.__OBJECT_EXISTS
		end
	elseif drawingType == "Circle" then
		state.NumSides = 64
		state.Radius = 16
		state.Position = Vector2.zero
		state.Thickness = 1
		state.Filled = false

		local circleFrame = Instance.new("Frame")
		circleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		circleFrame.BorderSizePixel = 0
		circleFrame.Parent = holder

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = circleFrame

		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = circleFrame

		refreshVisual = function()
			local diameter = math.max(state.Radius * 2, 0)
			local t = clampTransparency(state.Transparency)

			circleFrame.Position = UDim2.fromOffset(state.Position.X, state.Position.Y)
			circleFrame.Size = UDim2.fromOffset(diameter, diameter)
			circleFrame.BackgroundColor3 = state.Color
			circleFrame.ZIndex = state.ZIndex

			if state.Filled then
				circleFrame.BackgroundTransparency = t
				stroke.Enabled = false
			else
				circleFrame.BackgroundTransparency = 1
				stroke.Enabled = true
				stroke.Color = state.Color
				stroke.Thickness = math.max(state.Thickness, 1)
				stroke.Transparency = t
			end

			circleFrame.Visible = state.Visible and state.__OBJECT_EXISTS
		end
	elseif drawingType == "Square" then
		state.Size = Vector2.zero
		state.Position = Vector2.zero
		state.Thickness = 1
		state.Filled = false

		local squareFrame = Instance.new("Frame")
		squareFrame.BorderSizePixel = 0
		squareFrame.Parent = holder

		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = squareFrame

		refreshVisual = function()
			local t = clampTransparency(state.Transparency)
			squareFrame.Position = UDim2.fromOffset(state.Position.X, state.Position.Y)
			squareFrame.Size = UDim2.fromOffset(math.max(state.Size.X, 0), math.max(state.Size.Y, 0))
			squareFrame.BackgroundColor3 = state.Color
			squareFrame.ZIndex = state.ZIndex

			if state.Filled then
				squareFrame.BackgroundTransparency = t
				stroke.Enabled = false
			else
				squareFrame.BackgroundTransparency = 1
				stroke.Enabled = true
				stroke.Color = state.Color
				stroke.Thickness = math.max(state.Thickness, 1)
				stroke.Transparency = t
			end

			squareFrame.Visible = state.Visible and state.__OBJECT_EXISTS
		end
	elseif drawingType == "Quad" or drawingType == "Triangle" then
		state.PointA = Vector2.zero
		state.PointB = Vector2.zero
		state.PointC = Vector2.zero
		if drawingType == "Quad" then
			state.PointD = Vector2.zero
		end
		state.Thickness = 1
		state.Filled = false

		local edgeFrames: { Frame } = {}
		local numEdges = if drawingType == "Quad" then 4 else 3
		for _ = 1, numEdges do
			local seg = Instance.new("Frame")
			seg.BorderSizePixel = 0
			seg.AnchorPoint = Vector2.new(0.5, 0.5)
			seg.Parent = holder
			table.insert(edgeFrames, seg)
		end

		local function drawSegment(seg: Frame, p1: Vector2, p2: Vector2, t: number)
			local diff = p2 - p1
			local mid = (p1 + p2) * 0.5
			seg.Position = UDim2.fromOffset(mid.X, mid.Y)
			seg.Size = UDim2.fromOffset(math.max(diff.Magnitude, 1), math.max(state.Thickness, 1))
			seg.Rotation = math.deg(math.atan2(diff.Y, diff.X))
			seg.BackgroundColor3 = state.Color
			seg.BackgroundTransparency = t
			seg.ZIndex = state.ZIndex
		end

		refreshVisual = function()
			local visible = state.Visible and state.__OBJECT_EXISTS
			local t = clampTransparency(state.Transparency)
			local pts = if drawingType == "Quad"
				then { state.PointA, state.PointB, state.PointC, state.PointD }
				else { state.PointA, state.PointB, state.PointC }

			for idx, seg in ipairs(edgeFrames) do
				if not visible then
					seg.Visible = false
				else
					local pStart = pts[idx]
					local pEnd = pts[(idx % #pts) + 1]
					drawSegment(seg, pStart, pEnd, t)
					seg.Visible = true
				end
			end
		end
	end

	local proxy: any = {}

	local function destroyObject()
		if not state.__OBJECT_EXISTS then
			return
		end
		state.__OBJECT_EXISTS = false
		state.Visible = false
		activeDrawings[proxy] = nil

		for _, cb in ipairs(cleanupCallbacks) do
			pcall(cb)
		end

		if holder.Parent then
			holder:Destroy()
		end
	end

	state.Destroy = function(_self: any)
		destroyObject()
	end

	refreshVisual()

	local mt = {
		__index = function(_t: any, key: string): any
			if key == "Destroy" then
				return state.Destroy
			end
			return state[key]
		end,
		__newindex = function(_t: any, key: string, value: any)
			if READ_ONLY_FIELDS[key] then
				warn(`Drawing property '{key}' is read-only`)
				return
			end
			if state[key] == nil and key ~= "Data" then
				warn(`Unknown property '{key}' for Drawing type '{drawingType}'`)
				return
			end
			state[key] = value
			refreshVisual()
		end,
	}

	setmetatable(proxy, mt)
	activeDrawings[proxy] = true
	return proxy :: DrawingObject
end

local DrawingLib = {}

function DrawingLib.new(drawingType: DrawingType): DrawingObject
	if not VALID_TYPES[drawingType] then
		error(
			`Invalid Drawing type '{tostring(drawingType)}'. Expected Line, Text, Image, Circle, Square, Quad, or Triangle.`
		)
	end
	return createDrawingObject(drawingType)
end

local function cleardrawcache(): ()
	for obj in pairs(activeDrawings) do
		activeDrawings[obj] = nil
		if typeof(obj) == "table" and typeof(obj.Destroy) == "function" then
			pcall(function()
				obj:Destroy()
			end)
		end
	end
end

return {
	Drawing = DrawingLib,
	cleardrawcache = cleardrawcache,
}
