function widget:GetInfo()
	return {
	version   = "9",
	name      = "Red Build/Order Menu",
	desc      = "Requires Red UI Framework",
	author    = "Regret",
	date      = "29 may 2015",
	license   = "GNU GPL, v2 or later",
	layer     = 0,
	enabled   = true, --enabled by default
	handler   = true, --can use widgetHandler:x()
	}
end
-- 08/04/2026 -- modificato da molix, eliminato il fattore "scaling" per rendere più nitide le immagini. Utilizzati background images. 
-- 03/12/2026 -- aggiungo i preset di scala. molix
-- 11/12/2026 -- aggiungo lampeggia pulsante su richiesta (per le missioni tutorial)


local stateTexture		= LUAUI_DIRNAME.."images/menu/resbar.dds"
local buttonTexture		= LUAUI_DIRNAME.."images/menu/buildmenu/button.png"
local showNoobButtons   = tonumber(Spring.GetConfigInt("XTA_ShowNoobButtons",1) or 1) == 1
local iconsdimensions	= 50
local margine			= 5
local x_Nicon_build		= 5
local y_Nicon_build		= 3
local x_Nicon_order		= 4
local y_Nicon_order		= 3
local x_orderMenu		= 272
local x_buildMenu		= 320	-- viene poi calcolato successivamente, e verrà dopo l'order menu
local intButtonsX		= 1
local intButtonsY		= 1
local NeededFrameworkVersion = 9
local CanvasX,CanvasY = 1272,734 --resolution in which the widget was made (for 1:1 size)
--1272,734 == 1280,768 windowed

--todo: build categories (eco | labs | defences | etc) basically sublists of buildcmds (maybe for regular orders too)

local iconScaling = true
local updatehax = false
local blinkTarget = nil -- verrà modificata da messaggio esterno, diventerà es. "icumetex", per far lampeggiare l'icona corrispondente, oppure nil per spegnere il lampeggio

local UIPresets = VFS.Include("LuaUI/Configs/wmrts_ui_presets.lua") -- carico i preset 03/12/2026 

local Config = {
	buildmenu = { -- menu delle costruzioni (unità)
		menuname = "buildmenu",
		px = -0.5,py = CanvasY - 415, 	--default start position
		ancora_x = x_orderMenu + 2* margine + x_Nicon_order * iconsdimensions + intButtonsX * x_Nicon_order+5,			-- posizione globale da sinistra
		ancora_y = 165,					-- posizione globale dal fondo
		isx = iconsdimensions,
		isy = iconsdimensions, 
		ix = x_Nicon_build,				-- n° icone per riga
		iy = y_Nicon_build, 			-- n° icone per colonna
		
		roundedPercentage = 0.2,		-- 0.25 == iconsize / 4 == cornersize -- era 0.2
		
		iconscale = 1,
		iconhoverscale = 1,
		ispreadx=intButtonsX,			--spazio tra le icone x
		ispready=intButtonsY, 			--spazio tra le icone y
		
		margin = margine, --distance from background border -- offfset del riquadro esterno rispetto i bottoni del menù
		
--		padding = 30, -- 3 for border effect -- riquadro interno, indica l'offset del riquadro interno rispetto il riquadro esterno (rimosso, vedi righe successive)
--		color2 = {0,0,0,1}, -- {0,0,0,0.5} for border effect -- colore riquadro interno (che ho rimosso, vedi righe successive)
		
		fadetime = 0.3, --fade effect time, in seconds
		fadetimeOut = 0.3, --fade effect time, in seconds
		
		ctext = {1,1,1,1}, --color {r,g,b,alpha}
		cbackground = {0,0,0,0}, -- {0.03,0.18,0.3,0.5} lo nascondo per lasciar spazio all'immagine -- molix
		cborder = {0,0,0,0},  -- bordo del riquadro esterno era azzurro {0,0.67,0.99,1} lo nascondo per lasciar spazio all'immagine -- molix
		background_texture = ":n:"..LUAUI_DIRNAME.."images/menu/buildmenu/build_bkgnd.png", -- ############## todo ################ impostare small, medium, big ecc le varie taglie dimensionali. molix
		cbuttonbackground = {0.1,0.1,0.1,0.5},
		dragbutton = {2}, --middle mouse button
		tooltip = {
			background = "In CTRL+F11 mode: Hold \255\255\255\1middle mouse button\255\255\255\255 to drag the buildmenu.",
		},
	},
	
	ordermenu = { -- menu degli ordini
		menuname = "ordermenu",
		px = -0.5,
		py = CanvasY - 415 - 145,
--		ancora_x = 205,			-- posizione globale da sinistra
		ancora_x = x_orderMenu,
		ancora_y = 165,			-- posizione globale dal fondo		
		isx = iconsdimensions,
		isy = iconsdimensions,
		ix = x_Nicon_order,		-- n° icone per riga
		iy = y_Nicon_order, 	-- n° icone per colonna
		
		roundedPercentage = 0.2,	-- 0.25 == iconsize / 4 == cornersize
		
		iconscale = 1,
		iconhoverscale = 1,
		ispreadx=intButtonsX,		--spazio tra le icone x
		ispready=intButtonsY, 		--spazio tra le icone y
		
		margin = margine,
		
--		padding = 4, -- for border effect (rimosso, vedi righe successive)
--		color2 = {0,0,0,1}, -- riquadro interno che ho rimosso (vedi codice successivo)
		
		fadetime = 0.3,
		fadetimeOut = 0.3, --fade effect time, in seconds
		
		ctext = {1,1,1,1},
		cbackground = {0,0,0,0}, -- {0.03,0.18,0.3,0.5} lo nascondo per lasciar spazio all'immagine -- molix
		cborder = {0,0,0,0},  -- bordo del riquadro esterno era azzurro {0,0.67,0.99,1} lo nascondo per lasciar spazio all'immagine -- molix
		background_texture = ":n:"..LUAUI_DIRNAME.."images/menu/buildmenu/order_bkgnd.png", -- ############## todo ################ impostare small, medium, big ecc le varie taglie dimensionali. molix
		cbuttonbackground={0.1,0.1,0.1,0.2},
		
		dragbutton = {2}, --middle mouse button
		tooltip = {
			background = "In CTRL+F11 mode: Hold \255\255\255\1middle mouse button\255\255\255\255 to drag the ordermenu.",
		},
	},
}

local guishaderEnabled = WG['guishader_api'] or false

local sGetSelectedUnitsCount = Spring.GetSelectedUnitsCount
local sGetActiveCommand = Spring.GetActiveCommand
local sGetActiveCmdDescs = Spring.GetActiveCmdDescs
local ssub = string.sub

local function IncludeRedUIFrameworkFunctions()
	New = WG.Red.New(widget)
	Copy = WG.Red.Copytable
	SetTooltip = WG.Red.SetTooltip
	GetSetTooltip = WG.Red.GetSetTooltip
	Screen = WG.Red.Screen
	GetWidgetObjects = WG.Red.GetWidgetObjects
end

local function RedUIchecks()
	local color = "\255\255\255\1"
	local passed = true
	if (type(WG.Red)~="table") then
		Spring.Echo(color..widget:GetInfo().name.." requires Red UI Framework.")
		passed = false
	elseif (type(WG.Red.Screen)~="table") then
		Spring.Echo(color..widget:GetInfo().name..">> strange error.")
		passed = false
	elseif (WG.Red.Version < NeededFrameworkVersion) then
		Spring.Echo(color..widget:GetInfo().name..">> update your Red UI Framework.")
		passed = false
	end
	if (not passed) then
		widgetHandler:ToggleWidget(widget:GetInfo().name)
		return false
	end
	IncludeRedUIFrameworkFunctions()
	return true
end

local function AutoResizeObjects(force)
	if (LastAutoResizeX==nil) then
		LastAutoResizeX = CanvasX
		LastAutoResizeY = CanvasY
	end
	local lx,ly = LastAutoResizeX,LastAutoResizeY
	local vsx,vsy = Screen.vsx,Screen.vsy
	
	if (force or (lx ~= vsx) or (ly ~= vsy)) then
		local objects = GetWidgetObjects(widget)
		local scale = vsy/ly

		-- 1. Identifichiamo quali oggetti sono "Slaves" (figli) di altri
		-- In questo widget, le icone sono slaves del background.
		local isSlave = {}
		for i=1,#objects do
			local o = objects[i]
			if (o.movableslaves) then
				for j=1,#o.movableslaves do
					isSlave[o.movableslaves[j]] = true
				end
			end
		end

		-- 2. Processiamo gli oggetti
		for i=1,#objects do
			local o = objects[i]
			
			-- Processiamo solo i "Master" (i contenitori che non sono slave di nessuno)
			if not isSlave[o] then
				local oldPx, oldPy = o.px, o.py
				
				-- Scaliamo la posizione del contenitore principale
--				if (o.px) then o.px = o.px * scale end -- originale
--				if (o.py) then o.py = o.py * scale end -- originale
--				if (o.py) then o.py = vsy-150 end  -- funzionante ma per tutti i menu (inserire if then ecc)
               if (o.ancora_x) then 
                    o.px = math.floor(o.ancora_x + 0.5) --o.px = o.ancora_x  -- Fissato a sinistra (es. 10px)
                end
                
                if (o.ancora_y) then 
                    o.py = math.floor(vsy - o.ancora_y + 0.5) --o.py = vsy - o.ancora_y -- Fissato dal fondo (es. vsy - 150)
                end

				
				-- NON scaliamo o.sx e o.sy (dimensioni fisse richieste)
				
				-- 3. Se il Master si è spostato, trasciniamo i figli mantenendo l'offset fisso
				if (o.movableslaves) then
					local dx = (o.px or 0) - (oldPx or 0)
					local dy = (o.py or 0) - (oldPy or 0)
					
					for j=1,#o.movableslaves do
						local s = o.movableslaves[j]
						if (s.px) then s.px = math.floor(s.px + dx + 0.5) end --if (s.px) then s.px = s.px + dx end
						if (s.py) then s.py = math.floor(s.py + dy + 0.5) end --if (s.py) then s.py = s.py + dy end
						-- Dimensioni e font degli slave restano invariati (pixel fissi)
					end
				end
			end
		end

		-- 4. Logica di "Adjust" (per non far finire il menu fuori dallo schermo)
		for i=1,#objects do
			local o = objects[i]
			if not isSlave[o] and o.sx then
				local adjust = (o.px + o.sx) - vsx
				if (adjust > 0) then
					o.px = o.px - adjust
					if (o.movableslaves) then
						for j=1,#o.movableslaves do
							o.movableslaves[j].px = o.movableslaves[j].px - adjust
						end
					end
				end
			end
		end

		LastAutoResizeX,LastAutoResizeY = vsx,vsy
	end
end

local function SetBlinkTarget(target)
	if not target or target == "" or target == "off" or target == "none" or target == "stop" then
		blinkTarget = nil
	else
		blinkTarget = target:lower()
	end
end

local function CmdMatchesBlink(cmd, target)
	if not target or not cmd then return false end
	if cmd.action then
		local act = cmd.action:lower()
		if act == target or act == ("buildunit_" .. target) then
			return true
		end
	end
	if cmd.id and cmd.id < 0 then
		local udef = UnitDefs[-cmd.id]
		if udef and udef.name and udef.name:lower() == target then
			return true
		end
	end
	if cmd.name and cmd.name:lower() == target then
		return true
	end
	return false
end

local function CreateGrid(r)

	local background = {"rectangle",
		px=r.px,py=r.py,
		sx=r.isx*r.ix+r.ispreadx*(r.ix-1) +r.margin*2,
		sy=r.isy*(r.iy)+r.ispready*(r.iy) +r.margin*2,
        texture = r.background_texture,
        texturecolor = {1,1,1,1}, 		
		color=r.cbackground,
		border=r.cborder,
		movable=r.dragbutton,
		obeyscreenedge = true,
		overrideclick = {1},
		ancora_x = r.ancora_x, 
		ancora_y = r.ancora_y,		
		padding=r.padding,
		
		effects = {
			fadein_at_activation = r.fadetime,
			fadeout_at_deactivation = r.fadetimeOut,
		},
		onupdate=function(self)
		end,
	}
	
	local selecthighlight = {"rectanglerounded",
		roundedsize = math.floor(r.isy*r.roundedPercentage),
		px=0,py=0,
		sx=r.isx,sy=r.isy,
		iconscale=(iconScaling and r.iconscale or 1),
		color={1,1,1,0},
		border={0.8,0,0,0},
		glone=0.12,
		texture = LUAUI_DIRNAME.."Images/menu/buildmenu/button-pushed.png", -- bottone premuto???
		texturecolor={1,1,1,1},
		
		active=false,
		onupdate=function(self)
			self.active = false
		end,
	}
	
	local mouseoverhighlight = Copy(selecthighlight,true)
	mouseoverhighlight.color={1,1,1,0.17}
	mouseoverhighlight.border={1,1,1,0} ----- riquadro highlight disabilitato
	mouseoverhighlight.texture = LUAUI_DIRNAME.."Images/menu/buildmenu/button-hover.png"
	mouseoverhighlight.texturecolor={1,1,1,0.9}
	
	local heldhighlight = Copy(selecthighlight,true)
	heldhighlight.color={1,0.8,0,0.2}
	heldhighlight.border={1,1,0,0}
	heldhighlight.texture = LUAUI_DIRNAME.."Images/menu/buildmenu/button-pushed_test.png"
	heldhighlight.texturecolor={1,0.8,0,0.2}
	
	local blinkhighlight = Copy(selecthighlight, true)
	blinkhighlight.texture = nil -- usa colore e bordo pieni (oppure metti una tua PNG dedicata)
	blinkhighlight.texturecolor = nil
	blinkhighlight.color = {1, 0.85, 0, 0.35}
	blinkhighlight.border = {1, 1, 0, 1}
	blinkhighlight.onupdate = nil
	blinkhighlight.active = false
	
	local icon = {"rectangle",
		px=0,py=0,
		sx=r.isx,sy=r.isy,
		iconscale=(iconScaling and r.iconscale or 1),
		iconhoverscale=(iconScaling and r.iconhoverscale or 1),
		iconnormalscale=(iconScaling and r.iconscale or 1),
		roundedsize = math.floor(r.isy*r.roundedPercentage),
		color={0,0,0,0},
		border={0,0,0,0},
		options="n", --disable colorcodes
		captioncolor=r.ctext,
		
		overridecursor = true,
		overrideclick = {3},
		
		mouseheld={
			{1,function(mx,my,self)
				self.iconscale=(iconScaling and self.iconhoverscale or 1)
				heldhighlight.iconscale=(iconScaling and self.iconhoverscale or 1)
				heldhighlight.px = self.px
				heldhighlight.py = self.py
				heldhighlight.active = nil
			end},
		},
		
		mouseover=function(mx,my,self)
			self.iconscale=(iconScaling and self.iconhoverscale or 1)
			mouseoverhighlight.iconscale=(iconScaling and self.iconhoverscale or 1)
			mouseoverhighlight.px = self.px
			mouseoverhighlight.py = self.py
			mouseoverhighlight.active = nil
			SetTooltip(self.tooltip)
		end,
		
		onupdate=function(self)
			local _,_,_,curcmdname = sGetActiveCommand()
			self.iconscale= (iconScaling and self.iconnormalscale or 1)
			selecthighlight.iconscale = (iconScaling and self.iconhoverscale or 1)
			if (curcmdname ~= nil) then
				if (self.cmdname == curcmdname) then
					selecthighlight.px = self.px
					selecthighlight.py = self.py
					selecthighlight.active = nil
				end
			end
		end,
		
		effects = background.effects,
		
		active=false,
	}
	
	New(background)
	
	local backward = New(Copy(icon,true))
	backward.texture = LUAUI_DIRNAME.."Images/menu/buildmenu/backward.png"

	local forward = New(Copy(icon,true))
	forward.texture = LUAUI_DIRNAME.."Images/menu/buildmenu/forward.png"
	
	local indicator = New({"rectangle",
		px=0,py=0,
		sx=r.isx,sy=r.isy,
		captioncolor=r.ctext,
		options = "n",
		
		effects = background.effects,
	})
	background.movableslaves={backward,forward,indicator}
	
	local icons = {}
	for y=1,r.iy do
		for x=1,r.ix do
			local b = New(Copy(icon,true))
			b.px = background.px +r.margin + (x-1)*(r.ispreadx + r.isx)
			b.py = background.py +r.margin + (y-1)*(r.ispready + r.isy)
			table.insert(background.movableslaves,b)
			icons[#icons+1] = b
			if ((y==r.iy) and (x==r.ix)) then
				backward.px = icons[#icons-r.ix+1].px
				forward.px = icons[#icons].px
				indicator.px = (forward.px + backward.px)/2
				
				backward.py = icons[#icons-r.ix].py + r.isy + r.ispready
				forward.py = backward.py
				indicator.py = backward.py
			end
		end
	end
	
	local staterect = {"rectangle",
		border = r.cborder,
		texture = stateTexture,
		texturecolor = r.cborder,
		effects = background.effects,
	}
	local staterectangles = {}
	
	New(selecthighlight)
	New(mouseoverhighlight)
	New(heldhighlight)
	New(blinkhighlight)
	
	--tooltip
	background.mouseover = function(mx,my,self) SetTooltip(r.tooltip.background) end
	
	return {
		["menuname"] = r.menuname,
		["background"] = background,
		["icons"] = icons,
		["backward"] = backward,
		["forward"] = forward,
		["indicator"] = indicator,
		["staterectangles"] = staterectangles,
		["staterect"] = staterect,
		["selecthighlight"] = selecthighlight,
		["mouseoverhighlight"] = mouseoverhighlight,
		["heldhighlight"] = heldhighlight,	
		["blinkhighlight"] = blinkhighlight,		
	}
end


local function UpdateGrid(g,cmds,ordertype)
	if (#cmds==0) then
		g.background.active = false
--		g.background2.active = false -- rimuovo riquadro interno
	else
		g.background.active = nil
--		g.background2.active = nil -- rimuovo riquadro interno
	end

	local curpage = g.page
	local icons = g.icons
	local page = {{}}
	
	local visibleIconCount = #icons
	if #cmds > #icons then
		visibleIconCount = visibleIconCount - Config[g.menuname].ix
	end
	for i=1,#cmds do
		local index = i-(#page-1)*visibleIconCount
		page[#page][index] = cmds[i]
		if ((i == (visibleIconCount*#page)) and (i~=#cmds)) then
			page[#page+1] = {}
		end
	end
	g.pagecount = #page
	
	
	if (curpage > g.pagecount) then
		curpage = 1
	end
-- cerco se l'icona da lampeggiare si trova in un altra pagina del menu --	
	g.blinkPageDir = nil
	if blinkTarget and #page > 1 then
		local onCurPage = false
		for i = 1, #page[curpage] do
			if CmdMatchesBlink(page[curpage][i], blinkTarget) then
				onCurPage = true
				break
			end
		end
		if not onCurPage then
			for p = 1, #page do
				if p ~= curpage then
					for i = 1, #page[p] do
						if CmdMatchesBlink(page[p][i], blinkTarget) then
							g.blinkPageDir = (p > curpage) and 1 or -1
							break
						end
					end
				end
				if g.blinkPageDir then break end
			end
		end
	end
-- 	
	local iconsleft = (#icons-#page[curpage])
	if (iconsleft > 0) then
		for i=iconsleft+#page[curpage],#page[curpage]+1,-1 do
			icons[i].active = false --deactivate
		end
	end
	
	for i=1,#g.staterectangles do
		g.staterectangles[i].active = false
	end
	local usedstaterectangles = 0
	
	for i=1,#page[curpage] do
		local cmd = page[curpage][i]
		local icon = icons[i]
		icon.tooltip = cmd.tooltip
		icon.active = nil --activate
		icon.cmdname = cmd.name
		icon.cmdid = cmd.id
		icon.cmdaction = cmd.action
		icon.unitname = (cmd.id and cmd.id < 0 and UnitDefs[-cmd.id]) and UnitDefs[-cmd.id].name or nil		
		icon.texture = nil
		if (cmd.texture) then
			if (cmd.texture ~= "") then
				icon.texture = cmd.texture
			end
		end
		if (cmd.disabled) then
			icon.texturecolor = {0.5,0.5,0.5,0.2}	
		else
			icon.texturecolor = {1,1,1,1}
		end
		
		icon.mouseclick = {
			{1,function(mx,my,self)
				Spring.SetActiveCommand(Spring.GetCmdDescIndex(cmd.id),1,true,false,Spring.GetModKeyState())
			end},
			{3,function(mx,my,self)
				Spring.SetActiveCommand(Spring.GetCmdDescIndex(cmd.id),3,false,true,Spring.GetModKeyState())
			end},
		}
		
		if (ordertype == 1) then --build orders
			icon.texture = "#"..cmd.id*-1
			if (cmd.params[1]) then
				icon.options = "o"
				icon.caption = "\n\n"..cmd.params[1].."        "
			else
				icon.caption = nil
			end
		else
			if buttonTexture ~= nil then
				icon.texture = buttonTexture
			end
			if (cmd.type == 5) then --state cmds (fire at will, etc)
				icon.caption = " "..(cmd.params[cmd.params[1]+2] or cmd.name).." "
				
				local statecount = #cmd.params-1 --number of states for the cmd
				local curstate = cmd.params[1]+1
				
				local scale = icon.iconscale * 0.9
				local px = icon.px + ((icon.sx * (1-scale))/2)
				local py = icon.py + ((icon.sy * (1-scale))/2)
				local sx = icon.sx * scale
				local sy = icon.sy * scale
					
				for i=1,statecount do
					usedstaterectangles = usedstaterectangles + 1
					local s = g.staterectangles[usedstaterectangles]
					if (s == nil) then
						s = New(Copy(g.staterect,true))
						g.staterectangles[usedstaterectangles] = s
						table.insert(g.background.movableslaves,s)
					end
					s.active = nil --activate
					
					
					local spread = 2
					s.sx = (sx-(spread*(statecount-1+2)))/statecount
					s.sy = (sy/6.75)
					s.px = px+spread + (s.sx+spread)*(i-1)
					s.py = py + sy - s.sy -spread
					
					--s.sx = (icon.sx-(spread*(statecount-1+2)))/statecount
					--s.sy = (icon.sy/7)
					--s.px = icon.px+spread + (s.sx+spread)*(i-1)
					--s.py = icon.py + icon.sy - s.sy -spread
					
					if (i == curstate) then
						if (statecount < 4) then
							if (i == 1) then
								s.color = {0.8,0,0,1}
							elseif (i == 2) then
								if (statecount == 3) then
									s.color = {0.8,0.8,0,1}
								else
									s.color = {0,0.8,0,1}
								end
							elseif (i == 3) then
								s.color = {0,0.8,0,1}
							end
						else
							s.color = {0.8,0.8,0.8,1}
						end
					else
						s.color = nil
					end
					if s.color == nil then
						s.texturecolor = s.border
					else
						s.texturecolor = s.color
					end
				end
			else
				icon.caption = " "..cmd.name.." "
			end
		end
	end
	
	if (#page>1) then
		g.forward.mouseclick={
			{1,function(mx,my,self)
				g.page = g.page + 1
				if (g.page > g.pagecount) then
					g.page = 1
				end
				UpdateGrid(g,cmds,ordertype)
			end},
		}
		g.backward.mouseclick={
			{1,function(mx,my,self)
				g.page = g.page - 1
				if (g.page < 1) then
					g.page = g.pagecount
				end
				UpdateGrid(g,cmds,ordertype)
			end},
		}
		g.backward.active = nil --activate
		g.forward.active = nil
		g.indicator.active = nil
		g.indicator.caption = "   "..curpage.." / "..#page.."   "
	else
		g.backward.active = false
		g.forward.active = false
		g.indicator.active = false
	end
end

local function SyncConfigFromPreset(sizeName)
	local p = (UIPresets[sizeName] or UIPresets.standard).buildordermenu
	local o = Config.ordermenu
	local b = Config.buildmenu

	o.isx, o.isy = p.iconsdimensions, p.iconsdimensions
	o.ix,  o.iy  = p.x_Nicon_order, p.y_Nicon_order
	o.ispreadx, o.ispready = p.intButtonsX, p.intButtonsY
	o.margin   = p.margine
	o.ancora_x = p.x_orderMenu
	o.ancora_y = p.ancora_y
	o.background_texture = p.order_texture

	b.isx, b.isy = p.iconsdimensions, p.iconsdimensions
	b.ix,  b.iy  = p.x_Nicon_build, p.y_Nicon_build
	b.ispreadx, b.ispready = p.intButtonsX, p.intButtonsY
	b.margin   = p.margine
	b.ancora_x = p.build_ancora_x
	b.ancora_y = p.ancora_y
	b.background_texture = p.build_texture
end

local function ResizeGrid(g, r)
	local bg = g.background
	bg.sx = r.isx * r.ix + r.ispreadx * (r.ix - 1) + r.margin * 2
	bg.sy = r.isy * r.iy + r.ispready * r.iy + r.margin * 2
	bg.texture = r.background_texture
	bg.ancora_x = r.ancora_x
	bg.ancora_y = r.ancora_y

	local rsize = math.floor(r.isy * r.roundedPercentage)
	for _, h in ipairs({g.selecthighlight, g.mouseoverhighlight, g.heldhighlight, g.blinkhighlight}) do
		if h then
			h.sx = r.isx
			h.sy = r.isy
			h.roundedsize = rsize
		end
	end

	local idx = 0
	for y = 1, r.iy do
		for x = 1, r.ix do
			idx = idx + 1
			local ic = g.icons[idx]
			ic.sx = r.isx
			ic.sy = r.isy
			ic.roundedsize = rsize
			ic.px = bg.px + r.margin + (x - 1) * (r.ispreadx + r.isx)
			ic.py = bg.py + r.margin + (y - 1) * (r.ispready + r.isy)
			if (y == r.iy) and (x == r.ix) then
				g.backward.px  = g.icons[idx - r.ix + 1].px
				g.forward.px   = g.icons[idx].px
				g.indicator.px = (g.forward.px + g.backward.px) / 2
				g.backward.py  = g.icons[idx - r.ix].py + r.isy + r.ispready
				g.forward.py   = g.backward.py
				g.indicator.py = g.backward.py
				for _, nav in ipairs({g.backward, g.forward, g.indicator}) do
					nav.sx = r.isx
					nav.sy = r.isy
				end
			end
		end
	end
end

local function ApplySizePreset(sizeName)
	Spring.SetConfigString("WMRTS_UISize", sizeName)
	SyncConfigFromPreset(sizeName)
	if ordermenu and buildmenu then
		ResizeGrid(ordermenu, Config.ordermenu)
		ResizeGrid(buildmenu, Config.buildmenu)
		AutoResizeObjects(true)
		updatehax = true
	end
end

function widget:TextCommand(command)
	local size = command:match("^wmrts_uisize%s+(%S+)$")
	if size and UIPresets[size] and PassedStartupCheck then
		ApplySizePreset(size)
	end
	if (string.find(command, "iconspace") == 1  and  string.len(command) == 9) then 
		iconScaling = not iconScaling
		--AutoResizeObjects()
		Spring.ForceLayoutUpdate()
		if iconScaling then
			Spring.Echo("Build/order menu icon spacing:  enabled")
		else
			Spring.Echo("Build/order menu icon spacing:  disabled")
		end
	end
	if PassedStartupCheck then
		if command == "blink" then
			SetBlinkTarget(nil)
			updatehax = true
		else
			local blinkArg = command:match("^blink%s+(.+)$")
			if blinkArg then
				SetBlinkTarget(blinkArg:match("^%s*(.-)%s*$"))
				updatehax = true
			end
		end
	end	
end

function widget:Initialize()
--	widgetHandler:DisableWidget("CtrlPanel Improved")
--	widgetHandler:DisableWidget("XTA Layout")
	widgetHandler:EnableWidget("Red_UI_Framework")
	widgetHandler:EnableWidget("Red_Drawing")
	PassedStartupCheck = RedUIchecks()
	if (not PassedStartupCheck) then return end
	
	local savedSize = Spring.GetConfigString("WMRTS_UISize", "standard")
	SyncConfigFromPreset(savedSize)	
	
	ordermenu = CreateGrid(Config.ordermenu)
	buildmenu = CreateGrid(Config.buildmenu)		-- the list with the largest grid must be last or it will get buggy with mousehovers
	
	buildmenu.page = 1
	ordermenu.page = 1
	
	AutoResizeObjects(true)
end

local function onNewCommands(buildcmds,othercmds)
	if (SelectedUnitsCount==0) then
		buildmenu.page = 1
		ordermenu.page = 1
	end

	UpdateGrid(ordermenu,othercmds,2)
	UpdateGrid(buildmenu,buildcmds,1)
end

local function onWidgetUpdate() --function widget:Update()
	AutoResizeObjects()
	SelectedUnitsCount = sGetSelectedUnitsCount()
end

--save/load stuff
--currently only position
function widget:GetConfigData() --save config
--[[
	if (PassedStartupCheck) then
		local vsy = Screen.vsy
		local unscale = CanvasY/vsy --needed due to autoresize, stores unresized variables
		Config.buildmenu.px = buildmenu.background.px * unscale
		Config.buildmenu.py = buildmenu.background.py * unscale
		Config.ordermenu.px = ordermenu.background.px * unscale
		Config.ordermenu.py = ordermenu.background.py * unscale
		return {Config=Config, iconScaling=iconScaling}
	end
]]--	
end
function widget:SetConfigData(data) --load config
	if (data.Config ~= nil) then
		Config.buildmenu.px = data.Config.buildmenu.px
		Config.buildmenu.py = data.Config.buildmenu.py
		Config.ordermenu.px = data.Config.ordermenu.px
		Config.ordermenu.py = data.Config.ordermenu.py
		if (data.iconScaling ~= nil) then
			iconScaling = data.iconScaling
		end
	end
end











--lots of hacks under this line ------------- overrides/disables default spring menu layout and gets current orders + filters out some commands

local CMD_GUARD 					= CMD.GUARD
local CMD_ATTACK					= CMD.ATTACK
local CMD_GUARD						= CMD.GUARD
local CMD_AREA_GUARD				= 14001
local CMD_PATROL					= CMD.PATROL
local CMD_FIGHT						= CMD.FIGHT
local CMD_DGUN						= CMD.DGUN
local CMD_REPAIR					= CMD.REPAIR
local CMD_WAIT						= CMD.WAIT -- "Wait" ID = "5"
local CMD_STOP						= CMD.STOP -- "Stop" ID = "0"
local CMD_MOVE						= CMD.MOVE -- "Move" ID = "10"
local CMD_MOVESTATE					= CMD.MOVE_STATE -- "Move state" ID = "50"
local CMD_FIRESTATE					= CMD.FIRE_STATE -- "Fire state" ID = "45"

local hijackedlayout = false
function widget:Shutdown()
	if (hijackedlayout) then
		widgetHandler:ConfigLayoutHandler(true)
		Spring.ForceLayoutUpdate()
	end
end
local function GetCommands()
	local hiddencmds = {
		[76] = true, --load units clone
		[65] = not showNoobButtons, --selfd
		[9] = true, --gatherwait
		[8] = true, --squadwait
		[7] = true, --deathwait
		[6] = true, --timewait
		[CMD_GUARD] = true,
		[CMD_MOVE]	= not showNoobButtons,
		[CMD_FIGHT]	= not showNoobButtons,
		[CMD_PATROL]= not showNoobButtons,
		[CMD_ATTACK]= not showNoobButtons,
		[CMD_WAIT]= not showNoobButtons,
		[CMD_DGUN]= not showNoobButtons,
		[CMD_STOP]= not showNoobButtons,
		[CMD_GUARD]= not showNoobButtons,
		[CMD_AREA_GUARD]= not showNoobButtons,
		[CMD_REPAIR]= not showNoobButtons,
		
	}
	local buildcmds = {}
	local statecmds = {}
	local othercmds = {}
	local buildcmdscount = 0
	local statecmdscount = 0
	local othercmdscount = 0
	for index,cmd in pairs(sGetActiveCmdDescs()) do
		if (type(cmd) == "table") then
			if (
			(not hiddencmds[cmd.id]) and
			(cmd.action ~= nil) and
			--(not cmd.disabled) and
			(cmd.type ~= 21) and
			(cmd.type ~= 18) and
			(cmd.type ~= 17)
			) then
				if ((cmd.type == 20) --build building
				or (ssub(cmd.action,1,10) == "buildunit_")) then
					buildcmdscount = buildcmdscount + 1
					buildcmds[buildcmdscount] = cmd
				elseif (cmd.type == 5) then
					statecmdscount = statecmdscount + 1
					statecmds[statecmdscount] = cmd
				else
					othercmdscount = othercmdscount + 1
					othercmds[othercmdscount] = cmd
				end
			end
		end
	end
	local tempcmds = {}
	for i=1,statecmdscount do
		tempcmds[i] = statecmds[i]
	end
	for i=1,othercmdscount do
		tempcmds[i+statecmdscount] = othercmds[i]
	end
	othercmdscount = othercmdscount + statecmdscount
	othercmds = tempcmds
	
	return buildcmds,othercmds
end
local hijackattempts = 0
local layoutping = 54352 --random number
local function hijacklayout()
	if (hijackattempts>5) then
		Spring.Echo(widget:GetInfo().name.." failed to hijack config layout.")
		widgetHandler:ToggleWidget(widget:GetInfo().name)
		return
	end
	local function dummylayouthandler(xIcons, yIcons, cmdCount, commands) --gets called on selection change
		WG.layoutpinghax = 54352
		widgetHandler.commands = commands
		widgetHandler.commands.n = cmdCount
		widgetHandler:CommandsChanged() --call widget:CommandsChanged()
		local iconList = {[1337]=9001}
		return "", xIcons, yIcons, {}, {}, {}, {}, {}, {}, {}, iconList
	end
	widgetHandler:ConfigLayoutHandler(dummylayouthandler) --override default build/ordermenu layout
	Spring.ForceLayoutUpdate()
	hijackedlayout = true
	hijackattempts = hijackattempts + 1
end

local updatehax2 = true
local firstupdate = true
local function haxlayout()
	if (WG.layoutpinghax~=layoutping) then
		hijacklayout()
	end
	WG.layoutpinghax = nil
	updatehax = true
end
function widget:CommandsChanged()
	haxlayout()
end
local sec = 0
local guishaderCheckInterval = 1

local function UpdateBlinkHighlight(g)
	if not g or not g.blinkhighlight then return end
	local bh = g.blinkhighlight

	if not blinkTarget or g.background.active == false then
		bh.active = false
		return
	end

	local targetObj = nil
	for i = 1, #g.icons do
		local ic = g.icons[i]
		if ic.active ~= false then
			if (ic.unitname and ic.unitname:lower() == blinkTarget)
			or (ic.cmdaction and (ic.cmdaction:lower() == blinkTarget or ic.cmdaction:lower() == ("buildunit_" .. blinkTarget)))
			or (ic.cmdname and ic.cmdname:lower() == blinkTarget) then
				targetObj = ic
				break
			end
		end
	end

	-- Se la costruzione è su un'altra pagina del buildmenu, fa lampeggiare la freccia pagina
	if not targetObj and g.blinkPageDir then
		if g.blinkPageDir > 0 and g.forward.active ~= false then
			targetObj = g.forward
		elseif g.blinkPageDir < 0 and g.backward.active ~= false then
			targetObj = g.backward
		end
	end

	if targetObj then
		local pulse = 0.5 + 0.5 * math.sin(os.clock() * 8) -- velocità lampeggio
		bh.px = targetObj.px
		bh.py = targetObj.py
		bh.sx = targetObj.sx
		bh.sy = targetObj.sy
		bh.iconscale = (iconScaling and targetObj.iconscale or 1)
		bh.color = {1, 0.85, 0, 0.15 + 0.45 * pulse}
		bh.border = {1, 1, 0, 0.35 + 0.65 * pulse}
		bh.active = nil -- "nil" = visibile nel Red UI Framework
	else
		bh.active = false
	end
end

function widget:Update(dt)
	sec=sec+dt
	if (sec>1/guishaderCheckInterval) then
		sec = 0
		if (WG['guishader_api'] ~= guishaderEnabled) then
			guishaderEnabled = WG['guishader_api']
			if (guishaderEnabled) then
				Config.buildmenu.fadetimeOut = 0.02
				Config.ordermenu.fadetimeOut = 0.02
			else
				Config.buildmenu.fadetimeOut = Config.buildmenu.fadetime*0.66
				Config.ordermenu.fadetimeOut = Config.ordermenu.fadetime*0.66
			end
		end
	end
	onWidgetUpdate()
	if (updatehax or firstupdate) then
		if (firstupdate) then
			haxlayout()
			firstupdate = nil
		end
		onNewCommands(GetCommands())
		updatehax = false
		updatehax2 = true
	end
	if (updatehax2) then
		if (SelectedUnitsCount == 0) then
			onNewCommands({},{}) --flush
			updatehax2 = false
		end
	end
	UpdateBlinkHighlight(buildmenu)
	UpdateBlinkHighlight(ordermenu)	
end
