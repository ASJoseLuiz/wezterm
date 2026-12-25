local Actions = {}

local wezterm = require("wezterm")

function Actions.split_pane(direction, size)
	return wezterm.action_callback(function(_, pane)
		local cwd = pane:get_current_working_dir()

		pane:split({
			direction = direction,
			size = size,
			domain = {
				DomainName = pane:get_domain_name(),
			},
			cwd = cwd and cwd.file_path or nil,
		})
	end)
end

return Actions
