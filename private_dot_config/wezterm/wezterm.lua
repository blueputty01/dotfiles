local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Core settings
config.window_decorations = "RESIZE"
config.term = "wezterm"
config.send_composed_key_when_left_alt_is_pressed = false

config.font_rules = {
	{
		intensity = "Bold",
		italic = false,
		font = wezterm.font("JetBrains Mono", { weight = "Black", stretch = "Normal", style = "Normal" }),
	},
	{
		intensity = "Bold",
		italic = true,
		font = wezterm.font("JetBrains Mono", { weight = "Black", stretch = "Normal", style = "Italic" }),
	},
}

config.use_fancy_tab_bar = true -- default, verify it isn't set to false

-- Dynamic appearance helper
local function apply_appearance(appearance)
	if appearance:find("Dark") then
		return {
			color_scheme = "Catppuccin Mocha",
			colors = {
				tab_bar = {
					background = "#11111b",
					active_tab = { bg_color = "#1e1e2e", fg_color = "#cdd6f4" },
					inactive_tab = { bg_color = "#181825", fg_color = "#a6adc8" },
					inactive_tab_hover = { bg_color = "#313244", fg_color = "#cdd6f4" },
					new_tab = { bg_color = "#181825", fg_color = "#a6adc8" },
					new_tab_hover = { bg_color = "#313244", fg_color = "#cdd6f4" },
				},
			},
			window_frame = {
				active_titlebar_bg = "#181825",
				inactive_titlebar_bg = "#181825",
			},
		}
	else
		return {
			color_scheme = "Catppuccin Latte",
			colors = {
				tab_bar = {
					background = "#dce0e8",
					active_tab = { bg_color = "#eff1f5", fg_color = "#4c4f69" },
					inactive_tab = { bg_color = "#e6e9ef", fg_color = "#6c6f85" },
					inactive_tab_hover = { bg_color = "#ccd0da", fg_color = "#4c4f69" },
					new_tab = { bg_color = "#e6e9ef", fg_color = "#6c6f85" },
					new_tab_hover = { bg_color = "#ccd0da", fg_color = "#4c4f69" },
				},
			},
			window_frame = {
				active_titlebar_bg = "#e6e9ef",
				inactive_titlebar_bg = "#e6e9ef",
			},
		}
	end
end

-- Update colors whenever the window loads or system theme changes
wezterm.on("window-config-reloaded", function(window, _)
	local overrides = window:get_config_overrides() or {}
	local theme = apply_appearance(window:get_appearance())

	if overrides.color_scheme ~= theme.color_scheme then
		overrides.color_scheme = theme.color_scheme
		overrides.colors = theme.colors
		overrides.window_frame = theme.window_frame
		window:set_config_overrides(overrides)
	end
end)

return config
