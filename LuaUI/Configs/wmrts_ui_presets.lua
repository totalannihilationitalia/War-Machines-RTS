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
			ancora_x = 7,
			ancora_y = 165,          -- regola questo numero per mini
			ancora_y_livrium = 195,  -- regola questo numero per mini quando c'è Livrium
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
			ancora_x = 7,
			ancora_y = 195,          -- regola questo numero per standard
			ancora_y_livrium = 230,  -- regola questo numero per standard quando c'è Livrium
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
			ancora_x = 7,
			ancora_y = 265,          -- alza questo numero finché non supera il buildmenu
			ancora_y_livrium = 305,  -- alza questo numero finché non supera il livrium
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
	
	maxi2 = {
		buildordermenu = {
			iconsdimensions = 100,
			margine = 10,
			x_Nicon_build = 5, y_Nicon_build = 3,
			x_Nicon_order = 4, y_Nicon_order = 3,
			x_orderMenu = 544,
			ancora_y = 330,
			intButtonsX = 2, intButtonsY = 2,
			build_texture = ":l:" .. imgDir .. "buildmenu/build_bkgnd_maxi.png",
			order_texture = ":l:" .. imgDir .. "buildmenu/order_bkgnd_maxi.png",
		},
		resourcebars = {
			sx = 520, sy = 58,
			ancora_x = 14,
			metal_y = 262, energy_y = 330, livrium_y = 398,
			barsy = 10, fontsize = 22, margin = 10,
			icon_sx = 40, icon_sy = 42, icon_ox = -10, icon_oy = 6,
			metal_texture   = ":l:" .. imgDir .. "resourcesmenu/metal_bkgnd_maxi.png",
			energy_texture  = ":l:" .. imgDir .. "resourcesmenu/energy_bkgnd_maxi.png",
			livrium_texture = ":l:" .. imgDir .. "resourcesmenu/energy_bkgnd_maxi.png",
		},
		tooltip = {
			sx = 520, sy = 190,
			ancora_x = 14, ancora_y = 194,
			fontsize = 20, margin = 22,
			texture = ":l:" .. imgDir .. "tooltip/tool_bkgnd_maxi.png",
		},
		chatinput = {
			sx = 1032, sy = 50,
			ancora_x = 14, ancora_y = 390,
			fontsize = 28, margin = 12,
			texture = ":l:" .. imgDir .. "chatmenu/chatinput_bkgnd_maxi.png",
		},
		console = {
			sx = 1032,
			ancora_x = 20, ancora_y = 900,
			fontsize = 20, margin = 12,
		},
		minimap = {
			ancora_x = 4, ancora_y = 4,
			sx = 360, sy = 360,
			bsx = 46, bsy = 46,
		},
	},	
}



-- Calcola automaticamente ancora_x del buildmenu subito a destra dell'ordermenu
for _, p in pairs(Presets) do
	local b = p.buildordermenu
	b.build_ancora_x = b.x_orderMenu + 2 * b.margine + b.x_Nicon_order * b.iconsdimensions + b.intButtonsX * b.x_Nicon_order + 5
end

return Presets