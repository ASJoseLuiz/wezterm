local wezterm = require("wezterm")

local config_dir = wezterm.config_file:match("^(.*[/\\])")
package.path = config_dir .. "?.lua;" .. package.path

local act = require("actions")
local config = wezterm.config_builder()

config.font = wezterm.font("PlemolJP Console NF", { weight = "Light" })

local kanagawa = wezterm.plugin.require("https://github.com/sravioli/kanagawa.wz")

local dragon = kanagawa.get("dragon")

local toggle_tab_bar = wezterm.action_callback(function(window)
	local overrides = window:get_config_overrides() or {}

	local current = overrides.enable_tab_bar

	if current == nil then
		current = true
	end

	overrides.enable_tab_bar = not current

	window:set_config_overrides(overrides)
end)

-- Compatibility with older WezTerm versions
dragon.input_selector_label_bg = nil
dragon.input_selector_label_fg = nil
dragon.launcher_label_bg = nil
dragon.launcher_label_fg = nil

config.color_schemes = {
	["Kanagawa Dragon"] = dragon,
}

config.color_scheme = "Kanagawa Dragon"

config.window_padding = {
	left = 4,
	right = 5,
	top = 4,
	bottom = 0,
}

config.skip_close_confirmation_for_processes_named = {
	"bash",
	"sh",
	"zsh",
	"fish",
	"tmux",
	"nu",
	"cmd.exe",
	"pwsh.exe",
	"powershell.exe",
}

config.colors = {
	tab_bar = {
		background = "#181616",
		inactive_tab_edge = "#181616",

		active_tab = {
			bg_color = "#8A9A7B",
			fg_color = "#181616",
			intensity = "Bold",
		},

		inactive_tab = {
			bg_color = "#181616",
			fg_color = "#625C54",
		},

		inactive_tab_hover = {
			bg_color = "#282727",
			fg_color = "#C8C093",
		},

		new_tab = {
			bg_color = "#181616",
			fg_color = "#8A9A7B",
		},

		new_tab_hover = {
			bg_color = "#282727",
			fg_color = "#C8C093",
		},
	},
}

config.window_decorations = "RESIZE"

config.initial_cols = 140
config.initial_rows = 35

-- Center window
wezterm.on("gui-startup", function(cmd)
	local _, _, window = wezterm.mux.spawn_window(cmd or {})

	local screen = wezterm.gui.screens().active
	local gui_window = window:gui_window()

	local dimensions = gui_window:get_dimensions()

	local x = screen.x + (screen.width - dimensions.pixel_width) / 2
	local y = screen.y + (screen.height - dimensions.pixel_height) / 2

	gui_window:set_position(x, y)
end)

-- Mouse
config.mouse_bindings = {
	{
		event = { Drag = { streak = 1, button = "Left" } },
		mods = "ALT",
		action = wezterm.action.StartWindowDrag,
	},
}

-- Tab bar
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = false
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.tab_max_width = 32
config.show_new_tab_button_in_tab_bar = false

-- WSL
config.default_domain = "WSL:Ubuntu"

config.keys = {
	{
		key = "t",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SpawnCommandInNewTab({
			domain = { DomainName = "WSL:Ubuntu" },
			cwd = "~",
		}),
	},
	{
		key = "b",
		mods = "CTRL|SHIFT",
		action = toggle_tab_bar,
	},
	{
		key = "w",
		mods = "CTRL|SHIFT",
		action = wezterm.action.CloseCurrentPane({ confirm = false }),
	},
	{
		key = "l",
		mods = "CTRL|SHIFT",
		action = act.split_pane("Right", 0.5),
	},
	{
		key = "a",
		mods = "CTRL|SHIFT",
		action = act.split_pane("Left", 0.5),
	},
	{
		key = "d",
		mods = "CTRL|SHIFT",
		action = act.split_pane("Bottom", 0.3),
	},
}

wezterm.on("format-tab-title", function(tab)
	local title = tab.active_pane.title

	if title == "" or title == "wslhost.exe" or title == "wsl.exe" then
		title = "zsh"
	end

	local marker = tab.is_active and "*" or ""

	return {
		{ Text = string.format(" %d:%s%s ", tab.tab_index, title, marker) },
	}
end)

-- Appearance
config.front_end = "WebGpu"
config.font_size = 12

config.window_background_opacity = 0.42
config.win32_system_backdrop = "Acrylic"
config.text_background_opacity = 1.0
config.adjust_window_size_when_changing_font_size = false

return config
