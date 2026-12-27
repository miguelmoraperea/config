local wezterm = require("wezterm")

local open_link_if_unselected = wezterm.action_callback(function(window, pane)
	if window:get_selection_text_for_pane(pane) == "" then
		window:perform_action(wezterm.action.OpenLinkAtMouseCursor, pane)
	end
end)

local launch_menu = {
	{
		args = { "btop" },
	},
	{
		label = "Scratchpad",
		args = { "nvim", "/home/mrnugget/tmp/scratchpad.md" },
		set_environment_variables = { KITTY_COLORS = "dark" },
	},
}

-- Colors migrated from Alacritty config
local colors = {
	foreground = "#cdcecf",
	background = "#192330",

	cursor_bg = "#cdcecf",
	cursor_fg = "#192330",
	cursor_border = "#cdcecf",

	selection_fg = "#cdcecf",
	selection_bg = "#393b44",

	scrollbar_thumb = "#393b44",

	-- The color of the split lines between panes
	split = "#575860",

	ansi = {
		"#393b44", -- black
		"#c94f6d", -- red
		"#81b29a", -- green
		"#dbc074", -- yellow
		"#719cd6", -- blue
		"#9d79d6", -- magenta
		"#63cdcf", -- cyan
		"#dfdfe0", -- white
	},
	brights = {
		"#575860", -- bright black
		"#d16983", -- bright red
		"#8ebaa4", -- bright green
		"#e0c989", -- bright yellow
		"#86abdc", -- bright blue
		"#baa1e2", -- bright magenta
		"#7ad5d6", -- bright cyan
		"#e4e4e5", -- bright white
	},
	indexed = {
		[16] = "#f4a261",
		[17] = "#d67ad2",
	},
}

local is_macos = wezterm.target_triple:match("darwin") ~= nil

return {
	enable_tab_bar = false,
	enable_kitty_keyboard = true,

	-- Font configuration from Alacritty
	font = wezterm.font({
		family = "JetBrainsMono Nerd Font Mono",
		weight = "ExtraLight",
	}),
	font_size = 16.0,

	-- Font rules for bold, italic, and bold italic
	font_rules = {
		{
			intensity = "Bold",
			italic = false,
			font = wezterm.font({
				family = "JetBrainsMono Nerd Font Mono",
				weight = "ExtraLight",
			}),
		},
		{
			intensity = "Normal",
			italic = true,
			font = wezterm.font({
				family = "JetBrainsMono Nerd Font Mono",
				style = "Italic",
			}),
		},
		{
			intensity = "Bold",
			italic = true,
			font = wezterm.font({
				family = "JetBrainsMono Nerd Font Mono",
				weight = "Light",
				style = "Italic",
			}),
		},
	},

	-- Cell width adjustment (similar to Alacritty's font offset x=-2)
	cell_width = 0.9,

	-- Line height adjustment (similar to Alacritty's font offset y=4)
	line_height = 1.1,

	-- Window padding
	window_padding = {
		left = "1cell",
		right = "1cell",
		top = "0.5cell",
		bottom = "0.5cell",
	},

	colors = colors,

	launch_menu = launch_menu,

	keys = {
		{
			key = "c",
			mods = "SUPER",
			action = wezterm.action_callback(function(window, pane)
				if window:get_selection_text_for_pane(pane) ~= "" then
					window:perform_action(wezterm.action.CopyTo("Clipboard"), pane)
				end
			end),
		},
		{
			key = "f",
			mods = "SHIFT|SUPER",
			action = wezterm.action.ToggleFullScreen,
		},
		-- Cmd+V pastes text only. With no text on the clipboard (an image), send Ctrl+V so pi can paste it.
		{
			key = "v",
			mods = "SUPER",
			action = wezterm.action_callback(function(window, pane)
				local ok, text = wezterm.run_child_process({ "/usr/bin/pbpaste" })
				if ok and text ~= "" then
					window:perform_action(wezterm.action.PasteFrom("Clipboard"), pane)
				else
					window:perform_action(wezterm.action.SendKey({ key = "v", mods = "CTRL" }), pane)
				end
			end),
		},
		-- Disabled: conflicts with pi's Shift+Enter newline (Kitty keyboard protocol).
		-- Re-enable if another tool needs Shift+Enter to send ESC+CR.
		-- {
		-- 	key = "Enter",
		-- 	mods = "SHIFT",
		-- 	action = wezterm.action({ SendString = "\x1b\r" }),
		-- },
	},

	-- Selecting with the mouse must not overwrite the system clipboard; copy with Cmd+C.
	mouse_bindings = {
		{
			event = { Up = { streak = 1, button = "Left" } },
			mods = "NONE",
			action = open_link_if_unselected,
		},
		{
			event = { Up = { streak = 1, button = "Left" } },
			mods = "SHIFT",
			action = open_link_if_unselected,
		},
		{
			event = { Up = { streak = 1, button = "Left" } },
			mods = "ALT",
			action = wezterm.action.Nop,
		},
		{
			event = { Up = { streak = 1, button = "Left" } },
			mods = "SHIFT|ALT",
			action = open_link_if_unselected,
		},
		{
			event = { Up = { streak = 2, button = "Left" } },
			mods = "NONE",
			action = wezterm.action.Nop,
		},
		{
			event = { Up = { streak = 3, button = "Left" } },
			mods = "NONE",
			action = wezterm.action.Nop,
		},
	},
}
