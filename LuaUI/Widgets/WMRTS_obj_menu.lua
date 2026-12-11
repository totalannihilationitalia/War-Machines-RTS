--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--
--  file:    WMRTS_obj_menu.lua
--  brief:   War Machines RTS objectives menu
--  author:  Dario Molinaroli ( Molixx81 )
--
--  Copyright (C) 2024.
--  Licensed under the terms of the GNU GPL, v2 or later.
--
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

function widget:GetInfo()
	return {
		name    = "WMRTS_objmenu",
		desc    = "Shows War Machines RTS objectives during missions",
		author  = "Molix",
		date    = "23/12/2024",
		license = "GNU GPL, v2 or later",
		layer   = 0,
		enabled = true
	}
-- rev 0 by molix -- 23/12/2024 -- New WMRTS obj interface, integrated with WMRTS minimenu
-- rev 1 by molix -- 03/01/2025 -- risolto problema di memoria e relativo crash in Spring 
-- rev 2 by molix -- 26/09/2025 -- rimosso il gui shader quando si riceve il comando di chiudere obj menu
-- rev 3 by molix -- 24/10/2025 -- le missioni si aggiornano dopo il comando blink_WMRTS_obj. In questo modo il widget non controlla ogni secondo le stesse informazioni.
-- rev 4 by molix -- 11/12/2026 -- lettura dinamica di GameRulesParam ("obj:<id>:<campo>"), obiettivi illimitati, ordinamento per priorità, hover riga, click su coordinate (centerToXY) o singola unità (centerToUnit), countdown live
end

--------------------------------------------------------------------------------
-- VARIABILI E GEOMETRIA
--------------------------------------------------------------------------------
local vsx, vsy = widgetHandler:GetViewSizes()

local altezza_briefing          = 70
local larghezza_menu            = 400
local posx_menu                 = vsx/2 - larghezza_menu/2
local posy_menu                 = vsy/2 - altezza_briefing/2
local mostra_objsetting         = false

local larghezza_menu_buttons    = 76
local altezza_briefing_buttons  = 25
local posx_menu_button          = 11
local posy_menu_button          = -10
local distance_x_menu_button    = 300

local margine_sx                = 30
local interasse_righe_missioni  = 20

local selettore_buttons_visibile = false
local posx_selettore_buttons     = 0
local posy_selettore_buttons     = 0
local hoveredRowIndex            = nil
local posizione_riga_calcolata   = 0

-- Immagini
local basePath            = "LuaUI/Images/menu/mainmenu/"
local main_background     = basePath .. "sfondo_obj.png"
local icona_menu_obj      = basePath .. "menu_obj_icon.png"
local buttons_close       = basePath .. "menu_close.png"
local selettore_button    = basePath .. "main_menu_buttonselection.png"
local row_backgroundObj   = basePath .. "sfondo_rowobj.png"
local row_backgroundEnd   = basePath .. "sfondo_rowobjend.png"
local row_selector        = basePath .. "sfondo_rowobj_sel.png" -- immagine hover sulla riga obiettivo

-- Tipi di icona ammessi
local VALID_TYPES = {
	completed = true,
	defend    = true,
	destroy   = true,
	failed    = true,
	mining    = true,
	move      = true,
	none      = true,
	secure    = true,
	waiting   = true,
}

-- Font e colori
local myFont          = gl.LoadFont("FreeSansBold.otf", 12, 1.9, 40)
local titolo_menu_col = {0.8, 0.8, 1.0, 1}
local titolo_menu_dim = gl.LoadFont("FreeSansBold.otf", 14, 1.9, 40)
local timer_col       = {1.0, 0.85, 0.25, 1}

-- Lista ordinata delle righe visibili: { id, prio, obj, iconPath, yTop, yBottom }
local visibleRows = {}

--------------------------------------
-- UTILITY
--------------------------------------
local function ToBool(val, default)
	if val == nil then return default end
	return (val == true or val == 1 or val == "1" or val == "true")
end

local function GetIconPath(objType)
	if type(objType) == "string" and VALID_TYPES[objType] then
		return basePath .. "obj_" .. objType .. ".png"
	end
	return basePath .. "obj_none.png"
end

local function FormatCountdown(expiryFrame)
	if type(expiryFrame) ~= "number" or expiryFrame <= 0 then
		return nil
	end
	local framesLeft = expiryFrame - Spring.GetGameFrame()
	if framesLeft <= 0 then
		return "00:00"
	end
	local totalSec = math.ceil(framesLeft / 30)
	local hours    = math.floor(totalSec / 3600)
	local mins     = math.floor((totalSec % 3600) / 60)
	local secs     = totalSec % 60
	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, mins, secs)
	end
	return string.format("%02d:%02d", mins, secs)
end

--------------------------------------
-- LAYOUT E CARICAMENTO OBIETTIVI
--------------------------------------
local function RecalculateRowPositions()
	local offset = 0
	for i = 1, #visibleRows do
		local row = visibleRows[i]
		row.yTop    = posy_menu - offset
		row.yBottom = posy_menu - offset - interasse_righe_missioni
		offset = offset + interasse_righe_missioni
	end
	posizione_riga_calcolata = offset + interasse_righe_missioni
end

local function LoadObjectivesFromGameRules()
	local rawObjs = {}

	-- Legge tutti i GameRulesParam nel formato "obj:<nome_obiettivo>:<campo>"
	for _, pair in ipairs(Spring.GetGameRulesParams()) do
		local key, val = next(pair)
		if type(key) == "string" then
			local objId, field = string.match(key, "^obj:([^:]+):(.+)$")
			if objId and field then
				rawObjs[objId] = rawObjs[objId] or {}
				rawObjs[objId][field] = val
			end
		end
	end

	local list = {}
	for id, data in pairs(rawObjs) do
		if ToBool(data.visibile, true) then
			data.attiva = ToBool(data.attiva, false)
			local prio = tonumber(data.priorita or data["priorità"]) or 999
			list[#list + 1] = {
				id       = id,
				prio     = prio,
				obj      = data,
				iconPath = GetIconPath(data.type),
			}
		end
	end

	-- Ordina per priorità crescente; a parità di priorità usa il nome obiettivo per stabilità
	table.sort(list, function(a, b)
		if a.prio ~= b.prio then
			return a.prio < b.prio
		end
		return a.id < b.id
	end)

	visibleRows = list
	RecalculateRowPositions()
end

--------------------------------------
-- AGGIORNAMENTO DELLA GEOMETRIA
--------------------------------------
local function UpdateGeometry()
	posx_menu = vsx/2 - larghezza_menu/2
	posy_menu = vsy/2 - altezza_briefing/2
	RecalculateRowPositions()
end

function widget:ViewResize(viewSizeX, viewSizeY)
	vsx = viewSizeX
	vsy = viewSizeY
	UpdateGeometry()
end

local function CloseMenu()
	mostra_objsetting = false
	selettore_buttons_visibile = false
	hoveredRowIndex = nil
	if WG['guishader_api'] ~= nil then
		WG['guishader_api'].RemoveRect('WMRTS_obj_option')
	end
end

function widget:Initialize()
	LoadObjectivesFromGameRules()
end

function widget:Shutdown()
	CloseMenu()
end

--------------------------------------
-- AZIONE AL CLICK SU UN OBIETTIVO
--------------------------------------
-- Sposta la telecamera mantenendo l'angolazione e lo zoom attuali del giocatore
local function CenterCameraAt(x, y, z)
	if x and z then
		local targetY = y or Spring.GetGroundHeight(x, z) or 0
		Spring.SetCameraTarget(x, targetY, z, 0.5)
	end
end

local function HandleObjectiveClick(row)
	if not row or not row.obj or not row.obj.attiva then
		return
	end

	local obj    = row.obj
	local action = obj.al_click

	if not action or action == "none" then
		return
	elseif action == "centerToXY" then
		local x = tonumber(obj.centrox)
		local z = tonumber(obj.centroy)
		CenterCameraAt(x, nil, z)
	elseif action == "centerToUnit" then
		local uid = tonumber(obj.unit_id)
		if uid and uid > 0 and Spring.ValidUnitID(uid) then
			local ux, uy, uz = Spring.GetUnitPosition(uid)
			if ux and uz then
				CenterCameraAt(ux, uy, uz)
				return
			end
		end
		-- Fallback su centrox/centroy se l'unità è morta o coperta da Fog of War
		local fx = tonumber(obj.centrox)
		local fz = tonumber(obj.centroy)
		if fx and fz then
			CenterCameraAt(fx, nil, fz)
		end
	end
end

--------------------------------------
-- COMANDI TESTUALI INTERNI AL GIOCO
--------------------------------------
function widget:TextCommand(command)
	if command == 'open_WMRTS_obj' then
		LoadObjectivesFromGameRules()
		mostra_objsetting = true
	elseif command == 'close_WMRTS_obj' then
		CloseMenu()
	elseif command == 'blink_WMRTS_obj' then
		LoadObjectivesFromGameRules()
	end
end

--------------------------------------
-- TASTIERA
--------------------------------------
function widget:KeyPress(key, mods, isRepeat)
	if mostra_objsetting and not Spring.IsGUIHidden() then
		if key == 0x01B then -- ESC
			CloseMenu()
			Spring.SendCommands("close_WMRTS_obj")
			return true
		end
	end
	return false
end

--------------------------------------
-- HITBOX HELPERS
--------------------------------------
local function IsMouseOverCloseButton(x, y)
	local bx1 = posx_menu + posx_menu_button + distance_x_menu_button
	local bx2 = bx1 + larghezza_menu_buttons
	local by1 = posy_menu + posy_menu_button - posizione_riga_calcolata
	local by2 = by1 + altezza_briefing_buttons
	return (x >= bx1 and x <= bx2 and y >= by1 and y <= by2), bx1, by1
end

local function FindHoveredActiveRow(x, y)
	if x < posx_menu or x > posx_menu + larghezza_menu then
		return nil
	end
	for i = 1, #visibleRows do
		local row = visibleRows[i]
		if y <= row.yTop and y >= row.yBottom then
			if row.obj.attiva then
				return i
			end
			return nil
		end
	end
	return nil
end

--------------------------------------
-- UPDATE (HOVER MOUSE)
--------------------------------------
function widget:Update(dt)
	if not (mostra_objsetting and not Spring.IsGUIHidden()) then
		selettore_buttons_visibile = false
		hoveredRowIndex = nil
		return
	end

	local mousex, mousey = Spring.GetMouseState()
	local overClose, bx1, by1 = IsMouseOverCloseButton(mousex, mousey)
	if overClose then
		selettore_buttons_visibile = true
		posx_selettore_buttons = bx1
		posy_selettore_buttons = by1
		hoveredRowIndex = nil
	else
		selettore_buttons_visibile = false
		hoveredRowIndex = FindHoveredActiveRow(mousex, mousey)
	end
end

--------------------------------------
-- MOUSE IS ABOVE / TOOLTIP
--------------------------------------
function widget:IsAbove(x, y)
	if mostra_objsetting and not Spring.IsGUIHidden() then
		if IsMouseOverCloseButton(x, y) then
			return true
		end
		if FindHoveredActiveRow(x, y) ~= nil then
			return true
		end
	end
	return false
end

function widget:GetTooltip(x, y)
	if mostra_objsetting and not Spring.IsGUIHidden() then
		local rowIdx = FindHoveredActiveRow(x, y)
		if rowIdx then
			local obj = visibleRows[rowIdx].obj
			if obj.al_click == "centerToUnit" or obj.al_click == "centerToXY" then
				return "Clicca per centrare la telecamera sull'obiettivo"
			end
		end
		return "Objectives"
	end
end

--------------------------------------
-- MOUSE PRESS (TASTO SINISTRO)
--------------------------------------
function widget:MousePress(x, y, button)
	if not (mostra_objsetting and not Spring.IsGUIHidden()) then
		return false
	end

	if button == 1 then
		if IsMouseOverCloseButton(x, y) then
			CloseMenu()
			Spring.SendCommands("close_WMRTS_obj")
			return true
		end

		local rowIdx = FindHoveredActiveRow(x, y)
		if rowIdx then
			HandleObjectiveClick(visibleRows[rowIdx])
			return true
		end

		if x >= posx_menu and x <= posx_menu + larghezza_menu
			and y <= posy_menu + altezza_briefing
			and y >= posy_menu - posizione_riga_calcolata
		then
			return true
		end
	end

	return false
end

--------------------------------------
-- DISEGNO DEL MENU
--------------------------------------
function widget:DrawScreen()
	if not mostra_objsetting or Spring.IsGUIHidden() then
		if WG['guishader_api'] ~= nil then
			WG['guishader_api'].RemoveRect('WMRTS_obj_option')
		end
		return
	end

	-- Sfondo testata
	gl.Color(1, 1, 1, 1)
	gl.Texture(main_background)
	gl.TexRect(posx_menu, posy_menu, posx_menu + larghezza_menu, posy_menu + altezza_briefing)
	gl.Texture(false)

	-- Icona menu
	gl.Color(1, 1, 1, 1)
	gl.Texture(icona_menu_obj)
	gl.TexRect(posx_menu + 20, posy_menu + altezza_briefing - 30, posx_menu + 60, posy_menu + altezza_briefing + 10)
	gl.Texture(false)

	-- Titolo menu
	titolo_menu_dim:SetTextColor(titolo_menu_col)
	titolo_menu_dim:Begin()
	titolo_menu_dim:Print("Objectives", posx_menu + 70, posy_menu + altezza_briefing - 30, 14, 'ds')
	titolo_menu_dim:End()

	-- Righe dinamiche degli obiettivi
	for i = 1, #visibleRows do
		local row  = visibleRows[i]
		local obj  = row.obj
		local yTop = row.yTop
		local yBot = row.yBottom

		-- Sfondo riga
		gl.Color(1, 1, 1, 1)
		gl.Texture(row_backgroundObj)
		gl.TexRect(posx_menu, yBot, posx_menu + larghezza_menu, yTop)
		gl.Texture(false)

		-- Effetto selezione hover sulla riga attiva
		if hoveredRowIndex == i then
			gl.Color(1, 1, 1, 1)
			gl.Texture(row_selector)
			gl.TexRect(posx_menu, yBot, posx_menu + larghezza_menu, yTop)
			gl.Texture(false)
		end

		-- Icona tipo obiettivo
		gl.Color(1, 1, 1, 1)
		gl.Texture(row.iconPath)
		gl.TexRect(posx_menu + 10, yTop - 15, posx_menu + 23, yTop - 2)
		gl.Texture(false)

		-- Testi: stato, descrizione ed eventuale countdown
		myFont:Begin()
		myFont:SetTextColor(1, 1, 1, 1)
		myFont:Print(obj.status or "-", posx_menu + margine_sx, yTop - 8, 12, 'vs')
		myFont:Print(obj.descrizione or "-", posx_menu + margine_sx + 100, yTop - 8, 12, 'vs')

		if type(obj.timer) == "string" and obj.timer ~= "" then
			local expiry = Spring.GetGameRulesParam("countdown:" .. obj.timer)
			local timeText = FormatCountdown(expiry)
			if timeText then
				myFont:SetTextColor(timer_col)
				myFont:Print(timeText, posx_menu + larghezza_menu - 12, yTop - 8, 12, 'rvs')
			end
		end
		myFont:End()
	end

	-- Sfondo riga terminale
	local endYTop = posy_menu - (posizione_riga_calcolata - interasse_righe_missioni)
	local endYBot = posy_menu - posizione_riga_calcolata
	gl.Color(1, 1, 1, 1)
	gl.Texture(row_backgroundEnd)
	gl.TexRect(posx_menu, endYBot, posx_menu + larghezza_menu, endYTop)
	gl.Texture(false)

	-- Pulsante Close
	local closeX1 = posx_menu + posx_menu_button + distance_x_menu_button
	local closeY1 = posy_menu + posy_menu_button - posizione_riga_calcolata
	gl.Color(1, 1, 1, 1)
	gl.Texture(buttons_close)
	gl.TexRect(closeX1, closeY1, closeX1 + larghezza_menu_buttons, closeY1 + altezza_briefing_buttons)
	gl.Texture(false)

	myFont:Begin()
	myFont:SetTextColor(1, 1, 1, 1)
	myFont:Print("CLOSE", closeX1 + 45, closeY1 + 9, 9, "ocn")
	myFont:End()

	-- Selettore pulsante Close
	if selettore_buttons_visibile then
		gl.Color(1, 1, 1, 1)
		gl.Texture(selettore_button)
		gl.TexRect(posx_selettore_buttons, posy_selettore_buttons, posx_selettore_buttons + larghezza_menu_buttons, posy_selettore_buttons + altezza_briefing_buttons)
		gl.Texture(false)
	end

	-- Gui shader esteso a tutto il pannello
	if WG['guishader_api'] ~= nil then
		WG['guishader_api'].InsertRect(posx_menu, posy_menu - posizione_riga_calcolata, posx_menu + larghezza_menu, posy_menu + altezza_briefing, 'WMRTS_obj_option')
	end
end