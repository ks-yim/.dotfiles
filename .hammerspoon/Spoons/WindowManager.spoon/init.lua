local M = {}
M.__index = M

M.logger = hs.logger.new("WindowManager")

M.config = {
	animationDuration = 0,
	modifier = {
		arrange = { "ctrl", "alt" },
		screen = { "ctrl", "alt", "shift" },
		focus = { "ctrl", "cmd" },
	},
}

M.prevFrameState = {}

local DIRECTION = {
	NORTH = 1,
	EAST = 2,
	SOUTH = 3,
	WEST = 4,
}

local function currentWindow()
	local window = hs.window.focusedWindow()

	if not window:isStandard() then
		M.logger.i("No window found")
		return nil
	end
	return window
end

local function isFullScreen(window)
	local frame = window:frame()
	local screenFrame = window:screen():frame()

	local wDiff = screenFrame.w - frame.w
	local hDiff = screenFrame.h - frame.h

	-- consider the window is full screen
	-- if both hight & width margins are less than 50 pixels.
	return wDiff <= 50 and hDiff <= 50
end

local function frameEquals(this, o)
	if not this or not o then
		return false
	end

	return (math.floor(this.x) == math.floor(o.x))
		and (math.floor(this.y) == math.floor(o.y))
		and (math.floor(this.h) == math.floor(o.h))
		and (math.floor(this.w) == math.floor(o.w))
end

local function fallbackFrame(window)
	local screenFrame = window:screen():frame()

	local frame = {}
	frame.h = (screenFrame.h / 3) * 2
	frame.w = (screenFrame.w / 3) * 2
	frame.y = screenFrame.y + (screenFrame.h / 6)
	frame.x = screenFrame.x + (screenFrame.w / 6)

	return frame
end

function M:start()
	M.logger.i("WindowManager init")
	self:bindKeys()
end

function M:bindKeys()
	-- Window arrange shortcuts
	hs.hotkey.bind(self.config.modifier.arrange, "return", function()
		self:toggleFullScreen()
	end)
	hs.hotkey.bind(self.config.modifier.arrange, "up", function()
		self:togglePosition(DIRECTION.NORTH)
	end)
	hs.hotkey.bind(self.config.modifier.arrange, "right", function()
		self:togglePosition(DIRECTION.EAST)
	end)
	hs.hotkey.bind(self.config.modifier.arrange, "down", function()
		self:togglePosition(DIRECTION.SOUTH)
	end)
	hs.hotkey.bind(self.config.modifier.arrange, "left", function()
		self:togglePosition(DIRECTION.WEST)
	end)

	-- Window move over screens shortcuts
	hs.hotkey.bind(self.config.modifier.screen, "up", function()
		self:moveWindow(DIRECTION.NORTH)
	end)
	hs.hotkey.bind(self.config.modifier.screen, "right", function()
		self:moveWindow(DIRECTION.EAST)
	end)
	hs.hotkey.bind(self.config.modifier.screen, "down", function()
		self:moveWindow(DIRECTION.SOUTH)
	end)
	hs.hotkey.bind(self.config.modifier.screen, "left", function()
		self:moveWindow(DIRECTION.WEST)
	end)

	-- Focus move over windows shorcuts
	hs.hotkey.bind(self.config.modifier.focus, "h", function()
		self:moveFocus(DIRECTION.WEST)
	end)
	hs.hotkey.bind(self.config.modifier.focus, "j", function()
		self:moveFocus(DIRECTION.SOUTH)
	end)
	hs.hotkey.bind(self.config.modifier.focus, "k", function()
		self:moveFocus(DIRECTION.NORTH)
	end)
	hs.hotkey.bind(self.config.modifier.focus, "l", function()
		self:moveFocus(DIRECTION.EAST)
	end)
end

function M:toggleFullScreen()
	local window = currentWindow()
	if not window then
		return
	end

	local windowId = window:id()

	if not isFullScreen(window) then
		self.prevFrameState[windowId] = window:frame()
		window:maximize(self.config.animationDuration)
		return
	end

	-- if isFullScreen
	local prevFrame = self.prevFrameState[windowId]
	if not prevFrame then
		window:setFrame(fallbackFrame(window), self.config.animationDuration)
	end

	window:setFrame(prevFrame, self.config.animationDuration)
end

function M:togglePosition(direction)
	local window = currentWindow()
	if not window then
		return
	end

	local screenFrame = window:screen():frame()
	local windowId = window:id()

	-- Window frames use global coordinates, including the screen's origin.
	local newFrame = { x = screenFrame.x, y = screenFrame.y }
	if direction == DIRECTION.NORTH then
		newFrame.w = screenFrame.w
		newFrame.h = screenFrame.h / 2
	elseif direction == DIRECTION.EAST then
		newFrame.w = screenFrame.w / 2
		newFrame.h = screenFrame.h
		newFrame.x = screenFrame.x + newFrame.w
	elseif direction == DIRECTION.SOUTH then
		newFrame.w = screenFrame.w
		newFrame.h = screenFrame.h / 2
		newFrame.y = screenFrame.y + newFrame.h
	elseif direction == DIRECTION.WEST then
		newFrame.w = screenFrame.w / 2
		newFrame.h = screenFrame.h
	else
		-- Should not happen
		M.logger.e("Undefined DIRECTION")
		return
	end

	local frame = window:frame()

	if not frameEquals(frame, newFrame) then
		self.prevFrameState[windowId] = frame
		window:setFrame(newFrame, self.config.animationDuration)
		return
	end

	-- if frameEquals
	local prevFrame = self.prevFrameState[windowId]
	if not prevFrame then
		window:setFrame(fallbackFrame(window), self.config.animationDuration)
		return
	end

	window:setFrame(prevFrame, self.config.animationDuration)
end

function M:moveWindow(direction)
	local window = currentWindow()
	if not window then
		return
	end

	if direction == DIRECTION.NORTH then
		window:moveOneScreenNorth(nil, nil, self.config.animationDuration)
	elseif direction == DIRECTION.EAST then
		window:moveOneScreenEast(nil, nil, self.config.animationDuration)
	elseif direction == DIRECTION.SOUTH then
		window:moveOneScreenSouth(nil, nil, self.config.animationDuration)
	elseif direction == DIRECTION.WEST then
		window:moveOneScreenWest(nil, nil, self.config.animationDuration)
	else
		-- Should not happen
		M.logger.e("Undefined DIRECTION")
		return
	end
end

function M:moveFocus(direction)
	local window = currentWindow()
	if not window then
		return
	end

	if direction == DIRECTION.WEST then
		window:focusWindowWest()
	elseif direction == DIRECTION.SOUTH then
		window:focusWindowSouth()
	elseif direction == DIRECTION.NORTH then
		window:focusWindowNorth()
	elseif direction == DIRECTION.EAST then
		window:focusWindowEast()
	else
		-- Should not happen
		M.logger.e("Undefined DIRECTION")
		return
	end
end

return M
