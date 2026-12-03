-- LuaUI/Configs/wmrts_ui_presets.lua
local imgDir = LUAUI_DIRNAME .. "images/menu/"

local Presets = {
	mini = {
		buildordermenu = {
			iconsdimensions = 40,
			margine = 4,
			x_Nicon_build = 5, y_Nicon_build = 3,
			x_Nicon_order = 4, y_Nicon_order = 3,
			x_orderMenu = 220,
			ancora_y = 135,
			intButtonsX = 1, intButtonsY = 1,
			build_texture = ":n:" .. imgDir .. "buildmenu/build_bkgnd_mini.png",
			order_texture = ":n:" .. imgDir .. "buildmenu/order_bkgnd_mini.png",
		},
		resourcebars = {
			sx = 208, sy = 24,
			ancora_x = 7,
			metal_y = 107, energy_y = 135, livrium_y = 163,
			barsy = 4, fontsize = 9, margin = 4,
			icon_sx = 16, icon_sy = 17, icon_ox = -4, icon_oy = 3,
			metal_texture   = ":n:" .. imgDir .. "resourcesmenu/metal_bkgnd_mini.png",
			energy_texture  = ":n:" .. imgDir .. "resourcesmenu/energy_bkgnd_mini.png",
			livrium_texture = ":n:" .. imgDir .. "resourcesmenu/energy_bkgnd_mini.png",
		},
		tooltip = {
			sx = 208, sy = 78,
			ancora_x = 7, ancora_y = 80,
			fontsize = 9, margin = 9,
			texture = ":n:" .. imgDir .. "tooltip/tool_bkgnd_mini.png",
		},
		chatinput = {
			sx = 415, sy = 22,
			ancora_x = 7, ancora_y = 160,
			fontsize = 11, margin = 5,
			texture = ":n:" .. imgDir .. "chatmenu/chatinput_bkgnd_mini.png",
		},
		console = {
			sx = 415,
			ancora_x = 10, ancora_y = 380,
			fontsize = 9, margin = 5,
		},
		minimap = {
			ancora_x = 2, ancora_y = 2,
			sx = 145, sy = 145,
			bsx = 19, bsy = 19,
		},
	},

	standard = {
		buildordermenu = {
			iconsdimensions = 50,
			margine = 5,
			x_Nicon_build = 5, y_Nicon_build = 3,
			x_Nicon_order = 4, y_Nicon_order = 3,
			x_orderMenu = 272,
			ancora_y = 165,
			intButtonsX = 1, intButtonsY = 1,
			build_texture = ":n:" .. imgDir .. "buildmenu/build_bkgnd.png",
			order_texture = ":n:" .. imgDir .. "buildmenu/order_bkgnd.png",
		},
		resourcebars = {
			sx = 260, sy = 29,
			ancora_x = 7,
			metal_y = 131, energy_y = 165, livrium_y = 199,
			barsy = 5, fontsize = 11, margin = 5,
			icon_sx = 20, icon_sy = 21, icon_ox = -5, icon_oy = 3,
			metal_texture   = ":n:" .. imgDir .. "resourcesmenu/metal_bkgnd.png",
			energy_texture  = ":n:" .. imgDir .. "resourcesmenu/energy_bkgnd.png",
			livrium_texture = ":n:" .. imgDir .. "resourcesmenu/energy_bkgnd.png",
		},
		tooltip = {
			sx = 260, sy = 95,
			ancora_x = 7, ancora_y = 97,
			fontsize = 10, margin = 11,
			texture = ":n:" .. imgDir .. "tooltip/tool_bkgnd.png",
		},
		chatinput = {
			sx = 516, sy = 25,
			ancora_x = 7, ancora_y = 195,
			fontsize = 14, margin = 6,
			texture = ":n:" .. imgDir .. "chatmenu/chatinput_bkgnd.png",
		},
		console = {
			sx = 516,
			ancora_x = 10, ancora_y = 450,
			fontsize = 10, margin = 6,
		},
		minimap = {
			ancora_x = 2, ancora_y = 2,
			sx = 180, sy = 180,
			bsx = 23, bsy = 23,
		},
	},

	maxi = {
		buildordermenu = {
			iconsdimensions = 66,
			margine = 7,
			x_Nicon_build = 5, y_Nicon_build = 3,
			x_Nicon_order = 4, y_Nicon_order = 3,
			x_orderMenu = 355,
			ancora_y = 220,
			intButtonsX = 2, intButtonsY = 2,
			build_texture = ":n:" .. imgDir .. "buildmenu/build_bkgnd_maxi.png",
			order_texture = ":n:" .. imgDir .. "buildmenu/order_bkgnd_maxi.png",
		},
		resourcebars = {
			sx = 340, sy = 38,
			ancora_x = 7,
			metal_y = 172, energy_y = 216, livrium_y = 260,
			barsy = 7, fontsize = 14, margin = 7,
			icon_sx = 26, icon_sy = 28, icon_ox = -6, icon_oy = 5,
			metal_texture   = ":n:" .. imgDir .. "resourcesmenu/metal_bkgnd_maxi.png",
			energy_texture  = ":n:" .. imgDir .. "resourcesmenu/energy_bkgnd_maxi.png",
			livrium_texture = ":n:" .. imgDir .. "resourcesmenu/energy_bkgnd_maxi.png",
		},
		tooltip = {
			sx = 340, sy = 125,
			ancora_x = 7, ancora_y = 128,
			fontsize = 13, margin = 14,
			texture = ":n:" .. imgDir .. "tooltip/tool_bkgnd_maxi.png",
		},
		chatinput = {
			sx = 670, sy = 32,
			ancora_x = 7, ancora_y = 256,
			fontsize = 18, margin = 8,
			texture = ":n:" .. imgDir .. "chatmenu/chatinput_bkgnd_maxi.png",
		},
		console = {
			sx = 670,
			ancora_x = 10, ancora_y = 560,
			fontsize = 13, margin = 8,
		},
		minimap = {
			ancora_x = 2, ancora_y = 2,
			sx = 240, sy = 240,
			bsx = 30, bsy = 30,
		},
	},
}

-- Calcola automaticamente ancora_x del buildmenu subito a destra dell'ordermenu
for _, p in pairs(Presets) do
	local b = p.buildordermenu
	b.build_ancora_x = b.x_orderMenu + 2 * b.margine + b.x_Nicon_order * b.iconsdimensions + b.intButtonsX * b.x_Nicon_order + 5
end

return Presets