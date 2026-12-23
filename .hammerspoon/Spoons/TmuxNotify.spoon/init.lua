local M = {}
M.__index = M

M.logger = hs.logger.new("TmuxNotify")

M.config = {
	terminalApp = "Ghostty",
	tmuxBin = "/opt/homebrew/bin/tmux",
	maxHistory = 20,
}

M.history = {}
M.menubar = nil
M.nextId = 0

local function b64urldecode(s)
	if not s or s == "" then
		return ""
	end
	s = s:gsub("-", "+"):gsub("_", "/")
	local pad = #s % 4
	if pad > 0 then
		s = s .. string.rep("=", 4 - pad)
	end
	return hs.base64.decode(s) or ""
end

function M:bindEvent()
	hs.urlevent.bind("notify-tmux", function(_, params)
		local title = b64urldecode(params.title)
		local body = b64urldecode(params.body)
		local tmuxPane = b64urldecode(params.tmuxPane)

		if title == "" then
			title = "Tmux"
		end

		hs.notify
			.new(function()
				hs.application.launchOrFocus(self.config.terminalApp)
				if tmuxPane ~= "" then
					hs.task.new(self.config.tmuxBin, nil, { "switch-client", "-t", tmuxPane }):start()
				end
			end, {
				title = title,
				informativeText = body,
				soundName = "Glass",
				alwaysPresent = true,
				withdrawAfter = 0,
			})
			:send()
	end)
end

function M:start()
	M.logger.i("TmuxNotify init")
	self:bindEvent()
end

return M
