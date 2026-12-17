function widget:GetInfo()
  return {
    name      = "WMRTS Mission Marker",
    desc      = "Icons and marker for units and maps",
    author    = "Molix",
    layer     = -100, -- 3 
    enabled   = true,
  }
end

-- 28/04/2026 =	diversificate icone. Molix
-- 				aggiunta diversificazione tra aurea (che sta sotto la unità) e icona (che sta sopra le unità)
-- 29/04/2026 = ottimizzato il codice e aggiunto il testo ai marker		
-- 06/04/2026 = aggiunte icone "build" e "select"		
-- 08/05/2026 = aggiungo indicatore per marker, quando sono fuori dalla vista della telecamera, appaiono indicatori per segnalare marcatori. questa versione sostituisce WMRTS_IconObj.luarev1
-- 21/05/2026 = revisione sostituisce "WMRTS_IconObj.luarev2". Si accorpa la logica di Marker per gli estrattori di metallo influenzati dai resonator (verrà loro applicato un marker a seconda che il resonator sia attivo o disattivato, se dentro il suo raggio di funzionamento)
-- 02/07/2026 = si aggiungono le icone degli harvester. Molix
-- 08/07/2026 = si aggiungono le icone delle unit deployed (garage)
-- 21/07/2026 = miglioro il codice, cerco di non fare un check su tutte le unità, ma creo una tabella con le sole unità da controllare, per alleggerire il codice. Molix
-- 15/09/2026 = Aggiungo le icone ai truck di trasporto livrium. Molix
-- 17/12/2026 = risolto bug di nil value per Marker applicati a unità fuori LOS

-- Lista icone x missioni
-- type = 1 -> icone di attacco
-- type = 2 -> icone di difesa
-- type = 3 -> icone di movimento
-- type = 4 -> icona di costruzione ( factory -> unità)
-- type = 5 -> icona di selezione unità
-- type = 6 -> icona di costruzione ( unità -> building)
-- type = 7 -> icona di "DANGER", pericolo

-- Config immagini icone e marcatori per missioni
local icon_attack = "LuaUI/Images/menu/objectives/icon_attack.png"
local aura_attack = "LuaUI/Images/menu/objectives/marker_attack.png"
local icon_defend = "LuaUI/Images/menu/objectives/icon_defend.png"
local aura_defend = "LuaUI/Images/menu/objectives/marker_defend.png"
local icon_move   = "LuaUI/Images/menu/objectives/icon_move.png"
local aura_move   = "LuaUI/Images/menu/objectives/marker_move.png"
local icon_build   = "LuaUI/Images/menu/objectives/icon_build.png" 			--	rev 06/05/2026 aggiunto
local aura_build   = "LuaUI/Images/menu/objectives/marker_build.png"		--	rev 06/05/2026 aggiunto
local icon_select   = "LuaUI/Images/menu/objectives/icon_select.png"		--	rev 06/05/2026 aggiunto
local aura_select   = "LuaUI/Images/menu/objectives/marker_select.png"		--	rev 06/05/2026 aggiunto
local icon_construct   = "LuaUI/Images/menu/objectives/icon_select.png"		--	rev 06/05/2026 aggiunto
local aura_construct   = "LuaUI/Images/menu/objectives/marker_select.png"	--	rev 06/05/2026 aggiunto
local icon_danger   = "LuaUI/Images/menu/objectives/icon_danger.png"		--	rev 06/05/2026 aggiunto
local aura_danger   = "LuaUI/Images/menu/objectives/marker_danger.png"		--	rev 06/05/2026 aggiunto

-- Config immagine indicatore laterale per missioni
local img_edge_attack = "LuaUI/Images/menu/objectives/edge_arrow_attack.png" 
local img_edge_defend = "LuaUI/Images/menu/objectives/edge_arrow_defend.png" 
local img_edge_move = "LuaUI/Images/menu/objectives/edge_arrow_move.png" 
local img_edge_build = "LuaUI/Images/menu/objectives/edge_arrow_build.png" 
local img_edge_select = "LuaUI/Images/menu/objectives/edge_arrow_select.png" 
local img_edge_construct= "LuaUI/Images/menu/objectives/edge_arrow_construct.png" 
local img_edge_danger = "LuaUI/Images/menu/objectives/edge_arrow_danger.png" 

-- Config immagini icone e marcatori per estrattori di metallo nel range dei resonator
local icon_extr_on = "LuaUI/Images/menu/objectives/icon_extron.png"
local icon_extr_off = "LuaUI/Images/menu/objectives/icon_extroff.png"
local aura_extr_on = "LuaUI/Images/menu/objectives/marker_extron.png"
local aura_extr_off = "LuaUI/Images/menu/objectives/marker_extroff.png"

-- Config immagini icone per raffinerie di livrium
local rafinery0 = "LuaUI/Images/menu/objectives/rafinery0.png"
local rafinery1 = "LuaUI/Images/menu/objectives/rafinery1.png"
local rafinery2 = "LuaUI/Images/menu/objectives/rafinery2.png"
local rafinery3 = "LuaUI/Images/menu/objectives/rafinery3.png"


-- Config immagini icone di stato per harvester di livrium 
local icon_harv_0 = "LuaUI/Images/menu/objectives/icon_harv0.png"
local icon_harv_1 = "LuaUI/Images/menu/objectives/icon_harv1.png"
local icon_harv_1bis = "LuaUI/Images/menu/objectives/icon_harv1bis.png"
local icon_harv_2 = "LuaUI/Images/menu/objectives/icon_harv2.png"
local icon_harv_3 = "LuaUI/Images/menu/objectives/icon_harv3.png"
local icon_harv_4 = "LuaUI/Images/menu/objectives/icon_harv4.png"

-- confif immagini icone di stato per truck di trasporto livrium
local icon_truck_0 = "LuaUI/Images/menu/objectives/icon_truck0.png"
local icon_truck_1 = "LuaUI/Images/menu/objectives/icon_truck1.png"
local icon_truck_2 = "LuaUI/Images/menu/objectives/icon_truck2.png"
local icon_truck_3 = "LuaUI/Images/menu/objectives/icon_truck3.png"
local icon_truck_4 = "LuaUI/Images/menu/objectives/icon_truck4.png"

-- Config immagini icone di stato per harvester di livrium 
local icon_garage = "LuaUI/Images/menu/objectives/icon_unitgarage.png"


-- Tabella per i testi automatici delle unità basata sul tipo
local typeToText = {
    [1] = "DESTROY",
    [2] = "DEFEND",
    [3] = "MOVE",
    [4] = "BUILD",
    [5] = "SELECT",	
    [6] = "BUILD",			-- ########## sarebbe costruire edificio,
    [7] = "WARNING",		
    [8] = "INSERTION",	
    [9] = "EXTRACTION",	
    [10] = "ESCORT",		
}

local MAX_FIXED_POINTS = 10 					-- Limite massimo di punti fissi
local vsx, vsy = widgetHandler:GetViewSizes()	-- cattura la dimensione dello schermo
local unitsWithIcons = {} 						-- Tabella unità con icone: [unitID] = {type, height, status, ecc}
--------------------------------------------------------------------------------

-- funzione per rilevare la dimensione dello schermo (risoluzione)
function widget:ViewResize(viewSizeX, viewSizeY)
    vsx = viewSizeX
    vsy = viewSizeY
end


-- Funzione per disegnare il testo
local function DrawLabel(x, y, z, height, text)
    if not text or text == "" then return end
    
    gl.PushMatrix()
    -- Lo posizioniamo più in alto dell'icona (height + offset icona + offset testo)
    gl.Translate(x, y + height + 100, z) 
    gl.Billboard()
    gl.DepthTest(false) -- Visibile sopra tutto
    
    -- gl.Text(testo, x, y, dimensione, opzioni)
    -- "c" = centra orizzontalmente, "o" = contorno nero (outline)
    gl.Text(text, -9, 20, 16, "co")
    
    gl.DepthTest(true)
    gl.PopMatrix()
end

-- Funzione per disegnare l'aurea degli obiettivi (sotto l'unità)
local function DrawAura(x, y, z, type)
    local time = Spring.GetGameSeconds()
    local pulse = 0.5 + math.sin(time * 2) * 0.2
    local rotation = time * 60 
    local tex = aura_move
		if type == 1 then tex = aura_attack
		elseif type == 2 or type == 10 then tex = aura_defend
		elseif type == 3 then tex = aura_move 
		elseif type == 4 then tex = aura_build 		--	rev 06/05/2026 aggiunto
		elseif type == 5 then tex = aura_select 	--	rev 06/05/2026 aggiunto
		elseif type == 6 then tex = aura_build 		--	rev 06/05/2026 aggiunto
		elseif type == 7 then tex = aura_danger 	--	rev 06/05/2026 aggiunto	
		end
    gl.DepthMask(false) -- disabilito la scrittura della profondità
    gl.DepthTest(true)
    gl.Blending(true)
    gl.BlendFunc(GL.SRC_ALPHA, GL.ONE_MINUS_SRC_ALPHA)	
    gl.PushMatrix()        
    gl.Color(1, 1, 1, pulse) 	
    gl.Texture(tex)
    gl.Translate(x, y + 5, z)
    gl.Rotate(rotation, 0, 1, 0)
    gl.Rotate(90, 1, 0, 0) 
    gl.TexRect(-50, -50, 50, 50)
    gl.DepthMask(true)	-- riattivo la scrittura di profondità    
    gl.Texture(false)
    gl.Blending(false)   -- Disabilita blending per non sporcare altri widget	
    gl.PopMatrix()
end

-- Funzione per disegnare l'aurea degli estrattori di metallo (sotto l'unità)
local function DrawMetalAura(x, y, z, type)
-- type sarà 2.0 o 3.0 , quando verrà chiamato questa funzione locale #################################################################################
    local time = Spring.GetGameSeconds()
    local pulse = 0.5 + math.sin(time * 2) * 0.2
    local rotation = time * 60 
    local tex = aura_extr_off
		if type == 2.0 then tex = aura_extr_off
		elseif type == 3.0 then tex = aura_extr_on
		end
    gl.DepthMask(false) -- disabilito la scrittura della profondità
    gl.DepthTest(true)
    gl.Blending(true)
    gl.BlendFunc(GL.SRC_ALPHA, GL.ONE_MINUS_SRC_ALPHA)	
    gl.PushMatrix()        
    gl.Color(1, 1, 1, pulse) 	
    gl.Texture(tex)
    gl.Translate(x, y + 5, z)
    gl.Rotate(rotation, 0, 1, 0)
    gl.Rotate(90, 1, 0, 0) 
    gl.TexRect(-50, -50, 50, 50)
    gl.DepthMask(true)	-- riattivo la scrittura di profondità    
    gl.Texture(false)
    gl.Blending(false)   -- Disabilita blending per non sporcare altri widget	
    gl.PopMatrix()
end

-- Funzione per disegnare l'icona (sopra l'unità)
local function DrawIcon(x, y, z, height, type)
    local time = Spring.GetGameSeconds()
    local bounce = math.sin(time * 3) * 8

    gl.DepthMask(false)
    gl.DepthTest(false) 
    gl.PushMatrix()   
    
    local tex = icon_move
    if type == 1 then tex = icon_attack
    elseif type == 2 or type == 10 then tex = icon_defend
    elseif type == 3 then tex = icon_move 
    elseif type == 4 then tex = icon_build 	
    elseif type == 5 then tex = icon_select 		
    elseif type == 6 then tex = icon_build				-- ####### sistemare e mettere icona di costruzione unità->building 	
    elseif type == 7 then tex = icon_danger 			-- rev 06/05/2026 aggiunto	
	end

    gl.Translate(x, y + height + 25 + bounce, z)
    gl.Billboard()
    gl.Color(1, 1, 1, 1)
    gl.Texture(tex)
    -- Disegna l'icona leggermente alzata rispetto al centro del billboard
    gl.TexRect(-30, 20, 30, 80) 
    
    gl.Texture(false)
    gl.PopMatrix()
end

-- Funzione per disegnare l'icona (sopra il resonator)
local function DrawResonatorIcon(x, y, z, height, type)
--    local time = Spring.GetGameSeconds()
--    local bounce = math.sin(time * 3) * 8 			-- non deve rimbalzare ma rimanere statica

    gl.DepthMask(false)
    gl.DepthTest(false) 
    gl.PushMatrix()   
    
    local tex = icon_extr_off
    if type == 2.0 then tex = icon_extr_off
    elseif type == 3.0 then tex = icon_extr_on
	end

    gl.Translate(x, y + height + 25, z)
    gl.Billboard()
    gl.Color(1, 1, 1, 1)
    gl.Texture(tex)
    -- Disegna l'icona leggermente alzata rispetto al centro del billboard
    gl.TexRect(-15, 6, 15, 20) 
    
    gl.Texture(false)
    gl.PopMatrix()
end

-- Funzione per disegnare l'icona (sopra le raffinerie)
local function DrawRafineryIcon(x, y, z, height, status)
--    local time = Spring.GetGameSeconds()
--    local bounce = math.sin(time * 3) * 8 			-- non deve rimbalzare ma rimanere statica

    gl.DepthMask(false)
    gl.DepthTest(false) 
    gl.PushMatrix()   
    
    local tex = icon_extr_off
    if status == 0 then tex = rafinery0
    elseif status == 1 then tex = rafinery1
    elseif status == 2 then tex = rafinery2
    elseif status == 3 then tex = rafinery3	
	end

    gl.Translate(x, y + height + 25, z)
    gl.Billboard()
    gl.Color(1, 1, 1, 1)
    gl.Texture(tex)
    -- Disegna l'icona leggermente alzata rispetto al centro del billboard
    gl.TexRect(-15, 6, 15, 20) 
    
    gl.Texture(false)
    gl.PopMatrix()
end

-- Funzione per disegnare l'icona sopra l'harvester
local function DrawHarvesterIcon(x, y, z, height, status, harvesting)
--    local time = Spring.GetGameSeconds()
--    local bounce = math.sin(time * 3) * 8 			-- non deve rimbalzare ma rimanere statica

    gl.DepthMask(false)
    gl.DepthTest(false) 
    gl.PushMatrix()   
    
    local tex = icon_harv_0
    if status == 0 then tex = icon_harv_0
    elseif status == 1 and harvesting ==0 then tex = icon_harv_1		-- ossia l'harvester va verso il campo di livrium
	elseif status == 1 and harvesting ==1 then tex = icon_harv_1bis		-- ossia l'harvester sta raccogliendo nel campo di livrium
    elseif status == 2 then tex = icon_harv_2							-- ossia l'harvester torna a casa					
    elseif status == 3 then tex = icon_harv_3							-- ossia l'harvester viene raccolto dalla fabbrica
    elseif status == 4 then tex = icon_harv_4							-- ossia l'harvester viene scaricato dalla fabbrica
	end

    gl.Translate(x, y + height + 25, z)
    gl.Billboard()
    gl.Color(1, 1, 1, 1)
    gl.Texture(tex)
    -- Disegna l'icona leggermente alzata rispetto al centro del billboard
    gl.TexRect(-15, 6, 15, 20) 
    
    gl.Texture(false)
    gl.PopMatrix()
end

-- Funzione per disegnare l'icona sopra i camion di trasporto livrium
local function DrawTruckIcon(x, y, z, height, status)		
--    local time = Spring.GetGameSeconds()
--    local bounce = math.sin(time * 3) * 8 			-- non deve rimbalzare ma rimanere statica

    gl.DepthMask(false)
    gl.DepthTest(false) 
    gl.PushMatrix()   
    
    local tex = icon_harv_0
    if status == 0 then tex = icon_truck_0								-- ossia in attesa / idle
    elseif status == 1 then tex = icon_truck_1							-- ossia il camion si dirige verso la fabbrica				
    elseif status == 2 then tex = icon_truck_2							-- ossia il camion è dentro la fabbrica per il caricamento		
    elseif status == 3 then tex = icon_truck_3							-- ossia il camion è carico e si dirige verso la raffineria
    elseif status == 4 then tex = icon_truck_4							-- ossia il camion è dentro la raffineria per lo scaricamento, poi torna idle (stato = 0)
	end

    gl.Translate(x, y + height + 25, z)
    gl.Billboard()
    gl.Color(1, 1, 1, 1)
    gl.Texture(tex)
    -- Disegna l'icona leggermente alzata rispetto al centro del billboard
    gl.TexRect(-15, 6, 15, 20) 
    
    gl.Texture(false)
    gl.PopMatrix()
end

-- Funzione per disegnare l'icona sopra le unità dispiegate
local function DrawGarageIcon(x, y, z, height)

    gl.DepthMask(false)
    gl.DepthTest(false) 
    gl.PushMatrix()   
    
    local tex = icon_garage 											-- icona del garage

    gl.Translate(x, y + height + 25, z)
    gl.Billboard()
    gl.Color(1, 1, 1, 1)
    gl.Texture(tex)
    -- Disegna l'icona leggermente alzata rispetto al centro del billboard
    gl.TexRect(-15, 6, 15, 20) 
    
    gl.Texture(false)
    gl.PopMatrix()
end

-- funzione per disegnare i marcatori laterali
local function DrawEdgeMarker(wx, wy, wz, type)
	if not wx or not wy or not wz then return end
    local sx, sy, sz = Spring.WorldToScreenCoords(wx, wy, wz)
	if not sx or not sy or not sz then return end
    local margin = 40 -- Distanza dal bordo dello schermo
    
    -- Se sz > 1 l'oggetto è dietro la telecamera
    -- Se sx/sy sono fuori dai limiti [0, vsx] l'oggetto è fuori schermo
    if sz > 1 or sx < 0 or sx > vsx or sy < 0 or sy > vsy then
        local centerX, centerY = vsx * 0.5, vsy * 0.5
        local dx, dy = sx - centerX, sy - centerY
        
        -- Se l'oggetto è dietro, invertiamo i vettori
        if sz > 1 then
            dx, dy = -dx, -dy
        end

        -- Evita divisioni per zero / NaN se dx e dy sono 0
        if dx == 0 and dy == 0 then
            dy = -1
        end		
        
        -- Calcolo dell'angolo per la rotazione della freccia
        local angle = math.atan2(dy, dx)
        local angleDeg = math.deg(angle)
        
        -- Troviamo il punto d'intersezione col bordo dello schermo (clamping)
        local edgeX = centerX + dx
        local edgeY = centerY + dy
        
        local ratioX = (dx ~= 0) and ((vsx * 0.5 - margin) / math.abs(dx)) or math.huge
        local ratioY = (dy ~= 0) and ((vsy * 0.5 - margin) / math.abs(dy)) or math.huge
        local ratio = math.min(ratioX, ratioY)
        
        edgeX = centerX + dx * ratio
        edgeY = centerY + dy * ratio

        -- selezione l'immagine da mostrare
        local edgeTex = img_edge_move 
        if type == 1 then edgeTex = img_edge_attack
        elseif type == 2 or type == 10 then edgeTex = img_edge_defend
        elseif type == 3 then edgeTex = img_edge_move		
        elseif type == 4 then edgeTex = img_edge_build
        elseif type == 5 then edgeTex =img_edge_select
        elseif type == 6 then edgeTex =img_edge_construct		
        elseif type == 7 then edgeTex = img_edge_danger
        end

        -- logica del lampegggio 
        local time = Spring.GetGameSeconds()
        local blink = 0.65 + math.sin(time * 10) * 0.35 
        -- Scegliamo il colore in base al tipo (opzionale, qui bianco)
		
		
        gl.Color(1, 1, 1, blink)
        gl.Texture(edgeTex)
        
        gl.PushMatrix()
        gl.Translate(edgeX, edgeY, 0)
        gl.Rotate(angleDeg - 90, 0, 0, 1) -- Ruota verso l'obiettivo (assume freccia punti UP)
        gl.TexRect(-20, -20, 20, 20)
        gl.PopMatrix()
        
        gl.Texture(false)
        gl.Color(1, 1, 1, 1)
    end
end

-- Disegna le auree (Sotto le unità)
function widget:DrawWorldPreUnit()
	for uID, data in pairs(unitsWithIcons) do
			if Spring.ValidUnitID(uID) and Spring.IsUnitVisible(uID) then
				local x, y, z = Spring.GetUnitPosition(uID)
				if x and y and z then
					if data.objType > 0 then
						DrawAura(x, y, z, data.objType)
					end
					if data.extType > 1.0 then
						DrawMetalAura(x, y, z, data.extType)
					end
				end
			end
		end

    -- Auree Punti Fissi
    for i=1, MAX_FIXED_POINTS do
        local prefix = "obj_marker_" .. i
        if (Spring.GetGameRulesParam(prefix .. "_active") or 0) == 1 then
            local px = Spring.GetGameRulesParam(prefix .. "_x") or 0
            local py = Spring.GetGameRulesParam(prefix .. "_y") or 0
            local pz = Spring.GetGameRulesParam(prefix .. "_z") or 0
            local pt = Spring.GetGameRulesParam(prefix .. "_type") or 3
            DrawAura(px, py, pz, pt)
        end
    end
end

-- Disegna Icone e Testi (Sopra le unità)
function widget:DrawWorld()
    
    -- 1. Gestione UNITA'
    for uID, data in pairs(unitsWithIcons) do
if Spring.ValidUnitID(uID) and Spring.IsUnitVisible(uID) then
            local x, y, z = Spring.GetUnitPosition(uID)
            if x and y and z then
                local h = data.height


            if data.objType > 0 then
                DrawIcon(x, y, z, h, data.objType)
                DrawLabel(x, y, z, h, typeToText[data.objType])
            end
            
            if data.rafStat then
                local s = data.isActive and data.rafStat or 3
                DrawRafineryIcon(x, y, z, h, s)
            end

            if data.extType > 1.0 then
                DrawResonatorIcon(x, y, z, h, data.extType)
            end

            if data.harvStat then
                DrawHarvesterIcon(x, y, z, h, data.harvStat, data.isHarv)
            end
			
            if data.truckStat then
                DrawTruckIcon(x, y, z, h, data.truckStat) 
            end			

            if data.isGarage == 1 then
                DrawGarageIcon(x, y, z, h)
            end
        end -- chiude: if x and y and z
    end -- chiude: if Spring.ValidUnitID
end -- chiude: for uID, data

    -- 2. Gestione PUNTI FISSI (Marker)
    for i=1, MAX_FIXED_POINTS do
        local prefix = "obj_marker_" .. i
        if (Spring.GetGameRulesParam(prefix .. "_active") or 0) == 1 then
            local px = Spring.GetGameRulesParam(prefix .. "_x") or 0
            local py = Spring.GetGameRulesParam(prefix .. "_y") or 0
            local pz = Spring.GetGameRulesParam(prefix .. "_z") or 0
            local pt = Spring.GetGameRulesParam(prefix .. "_type") or 3
            -- Legge il testo personalizzato dal GameRulesParam
            local pText = Spring.GetGameRulesParam(prefix .. "_text")
            
            -- Disegna Icona anche per i punti fissi
            DrawIcon(px, py, pz, 0, pt)
            -- Disegna il testo se presente
            if pText then
                DrawLabel(px, py, pz, 0, pText)
            end
        end
    end
end

-- 1. AGGIORNAMENTO LENTO (Ogni 15 frame / 0.5 sec)
-- Invece di GetAllUnits ogni frame, lo facciamo raramente
function widget:Update()
    if (Spring.GetGameFrame() % 15 ~= 0) then return end
    
    unitsWithIcons = {}
    local allUnits = Spring.GetAllUnits()
    
    for i=1, #allUnits do
        local uID = allUnits[i]
        local objType = Spring.GetUnitRulesParam(uID, "obj_type") or 0
        local extType = Spring.GetUnitRulesParam(uID, "resonator_status") or 0
        local rafStat = Spring.GetUnitRulesParam(uID, "stato_raffineria")
        local harvStat = Spring.GetUnitRulesParam(uID, "stato_raccolta")
		local truckStat = Spring.GetUnitRulesParam(uID, "stato_camion")
        local isGarage = Spring.GetUnitRulesParam(uID, "isgarage")

        -- Salviamo solo se l'unità ha qualcosa da mostrare
        if objType > 0 or extType > 1.0 or rafStat or harvStat or truckStat or isGarage == 1 then
            local udid = Spring.GetUnitDefID(uID)
            unitsWithIcons[uID] = {
                objType = objType,
                extType = extType,
                rafStat = rafStat,
                harvStat = harvStat,
                isHarv = Spring.GetUnitRulesParam(uID, "is_harversting") or 0,
				truckStat = truckStat,
                isGarage = isGarage,
                height = (UnitDefs[udid] and UnitDefs[udid].height or 30),
                isActive = Spring.GetUnitIsActive(uID)
            }
        end
    end
end


-- disegna l'indicatore sull' HUD
function widget:DrawScreen()
    -- 1. Unità Obbiettivo
    for uID, data in pairs(unitsWithIcons) do
--        if data.objType > 0 then
		  if data.objType > 0 and Spring.ValidUnitID(uID) then
            local x, y, z = Spring.GetUnitPosition(uID)
			if x and y and z then
				DrawEdgeMarker(x, y, z, data.objType)
			end
        end
    end

    -- 2. Punti Fissi Obbiettivo
    for i=1, MAX_FIXED_POINTS do
        local prefix = "obj_marker_" .. i
        if (Spring.GetGameRulesParam(prefix .. "_active") or 0) == 1 then
            local px = Spring.GetGameRulesParam(prefix .. "_x") or 0
            local py = Spring.GetGameRulesParam(prefix .. "_y") or 0
            local pz = Spring.GetGameRulesParam(prefix .. "_z") or 0
            local pt = Spring.GetGameRulesParam(prefix .. "_type") or 3
            DrawEdgeMarker(px, py, pz, pt)
        end
    end
end