function widget:GetInfo()
  return {
    name      = "WMRTS_visuals",
    desc      = "WMRTS visuals options",
    author    = "molixx81",
    date      = "2025",
    license   = "GNU GPL, v2 or later",
    layer     = 0,
    enabled   = true
  }
end
-- rev 0 by molix -- 31/03/2025 -- designing WMRTS visuals menu
-- rev 1 by molix -- 04/12/2026 -- rifaccio il codice con l' AI per rendere meno macchinoso il codice.
--------------------------------------------------------------------------------
-- VARIABILI MENU E GRAFICA 
--------------------------------------------------------------------------------
local sincronizzato_all_avvio = false				-- evita che certi widget partano di default quando invece la tabella indica il contrario. Abilitando questa opzione, tutti i widget vengono forzati (la prima partita assoluta) a seguire la tabella delle opzioni
local vsx, vsy = widgetHandler:GetViewSizes()
local visualsmenu_attivo = false

local larghezza_mainmenu = 700
local altezza_mainmenu   = 276
local Pos_x_mainmenu     = 0
local Pos_y_mainmenu     = 0

local margine_sx_scritte    = 80
local distanzax_icone_testi = -6
local distanzay_icone_testi = 2
local larghezza_icona       = 20
local altezza_icona         = 20
local interpazio_icone      = larghezza_icona + 4
local altezza_selettore     = 24
local righe_per_colonna     = 8
local opzioni_per_pagina    = righe_per_colonna * 2 -- 16

local pagina_corrente = 1
local hovered_rect    = nil -- per disegnare il selettore opzioni
local hovered_btn     = nil -- per disegnare il selettore pulsanti in basso
local active_slider   = nil -- opzione slider attualmente trascinata col mouse

-- Immagini
local backgroundmainmenu = "LuaUI/Images/menu/mainmenu/graph_menu_bkgnd.png"
local selettore          = "LuaUI/Images/menu/mainmenu/menu_options_selection.png"
local selettore_button   = "LuaUI/Images/menu/mainmenu/main_menu_buttonselection.png"
local icona_on           = "LuaUI/Images/menu/mainmenu/graphics_on.png"
local icona_off          = "LuaUI/Images/menu/mainmenu/graphics_off.png"
local icona_prec         = "LuaUI/Images/menu/mainmenu/graphics_prec.png"
local icona_succ         = "LuaUI/Images/menu/mainmenu/graphics_succ.png"
local icona_visualsmenu  = "LuaUI/Images/menu/mainmenu/menu_visual_icon.png"
local button_back        = "LuaUI/Images/menu/mainmenu/menu_back.png"
local button_next        = "LuaUI/Images/menu/mainmenu/menu_next.png"
local button_close       = "LuaUI/Images/menu/mainmenu/menu_close.png"

local font_intestazione = gl.LoadFont("FreeSansBold.otf", 14, 1.9, 40)
local font_generale     = gl.LoadFont("FreeSansBold.otf", 12, 1.9, 40)

--------------------------------------------------------------------------------
-- DEFINIZIONE OPZIONI A TABELLA 
--------------------------------------------------------------------------------
-- Campi disponibili per ogni opzione:
--   tipo      = "toggle" | "select" | "slider"
--   label     = "Testo mostrato"
--   tooltip   = "Descrizione al passaggio del mouse"
--   config    = "ChiaveSpringConfig" (opzionale, salva/carica in Springsettings)
--   default   = valore di default
--   isFloat   = true (solo se vuoi usare GetConfigFloat/SetConfigFloat negli slider)
--   options   = {"Off", "Basso", "Alto"} (per "select" con etichette da indice 0)
--   min, max, step = numeri (per "select" numerico o "slider")
--   widget    = "NomeWidget" (attiva/disattiva widget automaticamente)
--   cmd       = "ComandoSpring" (esegue "ComandoSpring <valore>")
--   onChange  = function(val) ... end (azione personalizzata)

local pagine = {
  -- ==================== PAGINA 1 ====================
  {
    {
      tipo = "toggle",
      label = "Show initial spawn position",
      tooltip = "Mostra i punti di spawn iniziali sulla mappa",
      config = "optvisual_howspawnpos", default = 1,
      widget = "Start Point Adder",
    },
    {
      tipo = "toggle",
      label = "Show units rank",
      tooltip = "Mostra le icone di grado sulle unità veterane",
      config = "optvisual_ShowUnitRank", default = 1,
      widget = "Rank Icons",
    },
    {
      tipo = "toggle",
      label = "Show ETA bars",
      tooltip = "Mostra il tempo stimato di completamento costruzione",
      config = "optvisual_BuildETA", default = 1,
      widget = "BuildETA",
    },
    {
      tipo = "toggle",
      label = "Camera shake during explosions",
      tooltip = "Vibrazione della camera durante le esplosioni",
      config = "optvisual_CameraShake", default = 1,
      widget = "CameraShake",
    },
    {
      tipo = "toggle",
      label = "Multiplayer: Teammates selected units",
      tooltip = "Mostra le unità selezionate dagli alleati",
      config = "optvisual_teammateselunits", default = 1,
      widget = "Ally Selected Units",
    },
    {
      tipo = "toggle",
      label = "Edge camera move (require restart)",
      tooltip = "Sposta la camera ai bordi in modalità finestra",
      config = "WindowedEdgeMove", default = 1,
      cmd = "WindowedEdgeMove",
    },
    {
      tipo = "select",
      label = "Commander name tag",
      tooltip = "Dimensione nome sopra il Comandante",
      config = "optvisual_comnametag", default = 2,
      options = { [0] = "OFF", [1] = "Small", [2] = "Big" },
      onChange = function(val)
        -- Qui metti il comando reale per il tuo widget del nametag!
      end,
    },
    {
      tipo = "select",
      label = "Camera mode",
      tooltip = "Cambia la modalità della telecamera (0-5)",
      config = "CamMode", default = 3,
      min = 0, max = 5,
      onChange = function(val)
        Spring.SendCommands("CamMode" .. val)
      end,
    },

    -- --- COLONNA DESTRA PAGINA 1 (voci 9..16) ---
    {
      tipo = "toggle",
      label = "Show game speed",
      tooltip = "Mostra la velocità di gioco nell'interfaccia",
      config = "ShowSpeed", default = 0,
      cmd = "ShowSpeed",
    },
    {
      tipo = "toggle",
      label = "Show units health",
      tooltip = "Mostra le barre della salute delle unità",
      config = "optvisual_HealthBars", default = 1,
      widget = "HealthBars",
    },
    {
      tipo = "toggle",
      label = "Show units aura",
      tooltip = "Mostra l'aura/cerchio di selezione sotto le unità",
      config = "optvisual_Spotter", default = 1,
      widget = "Spotter",
    },
    {
      tipo = "toggle",
      label = "Show vertical lines",
      tooltip = "Linee verticali sui punti radar per le unità aeree",
      config = "optvisual_verticalline", default = 1,
      widget = "Vertical Line on Radar Dots",
    },
    {
      tipo = "toggle",
      label = "Show ingame alerts",
      tooltip = "Abilita gli avvisi in partita",
      config = "optvisual_showingamealert", default = 0,
      widget = "alert",
    },
    {
      tipo = "toggle",
      label = "Show DPS",
      tooltip = "Mostra i danni al secondo",
      config = "optvisual_DisplayDPS", default = 0,
      widget = "Display DPS",
    },
    {
      tipo = "select",
      label = "Teammates cursor",
      tooltip = "Visualizzazione cursori degli alleati",
      config = "optvisual_allycur", default = 1,
      options = { [0] = "Off", [1] = "Show", [2] = "With Name" },
      onChange = function(val)
        if val == 0 then
          Spring.SendCommands("luaui disablewidget AllyCursors")
        else
          Spring.SendCommands("luaui enablewidget AllyCursors")
        end
      end,
    },
    {
      tipo = "slider",
      label = "Esempio Slider",
      tooltip = "Regola un valore numerico trascinando la barra",
      config = "optvisual_example_slider", default = 50,
      min = 0, max = 100, step = 5,
      onChange = function(val)
        -- applica il valore dello slider
      end,
    },	
  },

  -- ==================== PAGINA 2 ====================
  {
    {
      tipo = "toggle",
      label = "Extra option 1 (Pagina 2)",
      tooltip = "Descrizione opzione extra 1",
      config = "optvisual_extra1", default = 0,
    },
    -- aggiungi qui altre voci fino a 16 per pagina 2...
  },
}

--------------------------------------------------------------------------------
-- PULSANTI IN BASSO (Back, Prev Page, Next Page, Close)
--------------------------------------------------------------------------------
local larghezza_btn = 76
local altezza_btn   = 25
local pulsanti_basso = {
  {
    id = "back", text = "MAIN MENU", rx = 11, ry = -10, w = 76, h = 25, tex = button_back, textOx = 45, textOy = 9,
    onClick = function()
      Spring.SendCommands("open_WMRTS_menu")
      Spring.SendCommands("close_WMRTS_visuals")
    end
  },
  {
    id = "prev_page", text = "< PREV", rx = 220, ry = -10, w = 76, h = 25, tex = button_back,
    visible = function() return #pagine > 1 end,
    onClick = function()
      if pagina_corrente > 1 then pagina_corrente = pagina_corrente - 1 end
    end
  },
  {
    id = "next_page", text = "NEXT >", rx = 404, ry = -10, w = 76, h = 25, tex = button_next,
    visible = function() return #pagine > 1 end,
    onClick = function()
      if pagina_corrente < #pagine then pagina_corrente = pagina_corrente + 1 end
    end
  },
  {
    id = "close", text = "CLOSE", rx = 611, ry = -10, w = 76, h = 25, tex = button_close,
    onClick = function()
      Spring.SendCommands("close_WMRTS_minimenu")
      Spring.SendCommands("close_WMRTS_visuals")
    end
  },
}

--------------------------------------------------------------------------------
-- LOGICA DI CARICAMENTO, APPLICAZIONE E GEOMETRIA UNICA
--------------------------------------------------------------------------------
local function SyncWidgetsAtStart()		-- se 
  for _, pagina in ipairs(pagine) do
    for _, opt in ipairs(pagina) do
      -- Sincronizza all'avvio solo i widget (non i comandi di Spring che gestisce già lui)
      if opt.widget then
        if opt.value == 0 then
          Spring.SendCommands("luaui disablewidget " .. opt.widget)
        else
          Spring.SendCommands("luaui enablewidget " .. opt.widget)
        end
      end
    end
  end
end

local function LoadAllOptions()
  for _, pagina in ipairs(pagine) do
    for _, opt in ipairs(pagina) do
      if opt.config then
        if opt.isFloat then
          opt.value = Spring.GetConfigFloat(opt.config, opt.default or 0)
        else
          opt.value = Spring.GetConfigInt(opt.config, opt.default or 0)
        end
      else
        opt.value = opt.default or 0
      end
    end
  end
end

local function ApplyOption(opt, newVal)
  opt.value = newVal
  if opt.config then
    if opt.isFloat then
      Spring.SetConfigFloat(opt.config, newVal)
    else
      Spring.SetConfigInt(opt.config, newVal)
    end
  end
  if opt.widget then
    if newVal == 0 then
      Spring.SendCommands("luaui disablewidget " .. opt.widget)
    else
      Spring.SendCommands("luaui enablewidget " .. opt.widget)
    end
  end
  if opt.cmd then
    Spring.SendCommands(opt.cmd .. " " .. tostring(newVal))
  end
  if opt.onChange then
    opt.onChange(newVal)
  end
end

-- Calcola tutte le coordinate di un'opzione dato il suo indice (1..16) nella pagina
local function GetOptionLayout(idx)
  local col = (idx <= righe_per_colonna) and 0 or 1
  local row = ((idx - 1) % righe_per_colonna) + 1 -- 1 in alto, 8 in basso

  local colX = Pos_x_mainmenu + col * (larghezza_mainmenu / 2)
  local relY = 200 - (row - 1) * 25 -- da 200 (riga8) fino a 25 (riga1)
  local baseY = Pos_y_mainmenu + relY

  local icon1_x1 = colX + margine_sx_scritte - larghezza_icona * 2 - distanzax_icone_testi - interpazio_icone
  local icon1_x2 = icon1_x1 + larghezza_icona
  local icon2_x1 = colX + margine_sx_scritte - larghezza_icona * 2 - distanzax_icone_testi
  local icon2_x2 = icon2_x1 + larghezza_icona
  local icon_y1  = baseY - distanzay_icone_testi
  local icon_y2  = icon_y1 + altezza_icona

  return {
    colX     = colX,
    textX    = colX + margine_sx_scritte,
    textY    = baseY,
    selX     = icon1_x1 - 20,
    selY     = icon_y1 - 2,
    icon1    = { x1 = icon1_x1, y1 = icon_y1, x2 = icon1_x2, y2 = icon_y2 },
    icon2    = { x1 = icon2_x1, y1 = icon_y1, x2 = icon2_x2, y2 = icon_y2 },
    -- Barra slider posizionata a destra nella colonna (puoi regolarla facilmente)
    slider   = { x1 = colX + 225, y1 = icon_y1 + 4, x2 = colX + 335, y2 = icon_y2 - 4 },
  }
end

local function PointInRect(x, y, r)
  return x >= r.x1 and x <= r.x2 and y >= r.y1 and y <= r.y2
end

local function UpdateSliderFromMouse(opt, rSlider, mx)
  local t = (mx - rSlider.x1) / (rSlider.x2 - rSlider.x1)
  if t < 0 then t = 0 elseif t > 1 then t = 1 end
  local minV  = opt.min or 0
  local maxV  = opt.max or 100
  local stepV = opt.step or 1
  local raw   = minV + t * (maxV - minV)
  local val   = math.floor((raw - minV) / stepV + 0.5) * stepV + minV
  if val ~= opt.value then
    ApplyOption(opt, val)
  end
end

local function UpdateGeometry()
  Pos_x_mainmenu = vsx / 2 - larghezza_mainmenu / 2
  Pos_y_mainmenu = vsy / 2 - altezza_mainmenu / 2
end

--------------------------------------------------------------------------------
-- CALLBACK SPRING
--------------------------------------------------------------------------------
function widget:Initialize()
  UpdateGeometry()
  LoadAllOptions()
end

function widget:ViewResize(viewSizeX, viewSizeY)
  vsx, vsy = viewSizeX, viewSizeY
  UpdateGeometry()
end

function widget:TextCommand(command)
  if command == 'open_WMRTS_visuals' then
    visualsmenu_attivo = true
    LoadAllOptions()
  elseif command == 'close_WMRTS_visuals' then
    visualsmenu_attivo = false
    if WG['guishader_api'] then WG['guishader_api'].RemoveRect('WMRTS_Guishader') end
  end
end

function widget:KeyPress(key)
  if visualsmenu_attivo and not Spring.IsGUIHidden() and key == 27 then
    visualsmenu_attivo = false
    Spring.SendCommands("close_WMRTS_minimenu")
    Spring.SendCommands("close_WMRTS_visuals")
    if WG['guishader_api'] then WG['guishader_api'].RemoveRect('WMRTS_Guishader') end
    return true
  end
  return false
end

function widget:Update()
  if not sincronizzato_all_avvio then
    SyncWidgetsAtStart()
    sincronizzato_all_avvio = true
  end
  if not visualsmenu_attivo or Spring.IsGUIHidden() then return end
  local mx, my = Spring.GetMouseState()
  hovered_rect = nil
  hovered_btn  = nil

  local lista = pagine[pagina_corrente] or {}
  for i, opt in ipairs(lista) do
    local L = GetOptionLayout(i)
    local hit = false
    if opt.tipo == "toggle" then
      hit = PointInRect(mx, my, L.icon1)
    elseif opt.tipo == "select" then
      hit = PointInRect(mx, my, L.icon1) or PointInRect(mx, my, L.icon2)
    elseif opt.tipo == "slider" then
      hit = PointInRect(mx, my, L.slider)
    end
    if hit then
      hovered_rect = { x = L.selX, y = L.selY }
      return
    end
  end

  for _, btn in ipairs(pulsanti_basso) do
    if not btn.visible or btn.visible() then
      local r = {
        x1 = Pos_x_mainmenu + btn.rx, y1 = Pos_y_mainmenu + btn.ry,
        x2 = Pos_x_mainmenu + btn.rx + btn.w, y2 = Pos_y_mainmenu + btn.ry + btn.h
      }
      if PointInRect(mx, my, r) then
        hovered_btn = { x = r.x1, y = r.y1, w = btn.w, h = btn.h }
        return
      end
    end
  end
end

function widget:IsAbove(x, y)
  if not visualsmenu_attivo or Spring.IsGUIHidden() then return false end
  -- Se restituisci true su tutto il pannello, eviti anche click accidentali sulla mappa sotto al menu!
  -- Oppure controlla solo gli elementi interattivi come prima:
  local lista = pagine[pagina_corrente] or {}
  for i, opt in ipairs(lista) do
    local L = GetOptionLayout(i)
    if opt.tipo == "toggle" and PointInRect(x, y, L.icon1) then return true end
    if opt.tipo == "select" and (PointInRect(x, y, L.icon1) or PointInRect(x, y, L.icon2)) then return true end
    if opt.tipo == "slider" and PointInRect(x, y, L.slider) then return true end
  end
  for _, btn in ipairs(pulsanti_basso) do
    if not btn.visible or btn.visible() then
      local r = {
        x1 = Pos_x_mainmenu + btn.rx, y1 = Pos_y_mainmenu + btn.ry,
        x2 = Pos_x_mainmenu + btn.rx + btn.w, y2 = Pos_y_mainmenu + btn.ry + btn.h
      }
      if PointInRect(x, y, r) then return true end
    end
  end
  return false
end

function widget:GetTooltip(x, y)
  if not visualsmenu_attivo or Spring.IsGUIHidden() then return end
  local lista = pagine[pagina_corrente] or {}
  for i, opt in ipairs(lista) do
    local L = GetOptionLayout(i)
    local hit = (opt.tipo == "toggle" and PointInRect(x, y, L.icon1))
             or (opt.tipo == "select" and (PointInRect(x, y, L.icon1) or PointInRect(x, y, L.icon2)))
             or (opt.tipo == "slider" and PointInRect(x, y, L.slider))
    if hit and opt.tooltip then
      return opt.tooltip
    end
  end
  return "Visual options menu"
end

function widget:MousePress(x, y, button)
  if not visualsmenu_attivo or Spring.IsGUIHidden() or button ~= 1 then return false end
  if Spring.GetGameSeconds() < 0.1 then return false end

  local lista = pagine[pagina_corrente] or {}
  for i, opt in ipairs(lista) do
    local L = GetOptionLayout(i)

    if opt.tipo == "toggle" and PointInRect(x, y, L.icon1) then
      ApplyOption(opt, (opt.value == 1) and 0 or 1)
      return true

    elseif opt.tipo == "select" then
      local minV = opt.min or 0
      local maxV = opt.max or (opt.options and #opt.options or 1)
      if PointInRect(x, y, L.icon1) then
        ApplyOption(opt, math.max(minV, (opt.value or minV) - 1))
        return true
      elseif PointInRect(x, y, L.icon2) then
        ApplyOption(opt, math.min(maxV, (opt.value or minV) + 1))
        return true
      end

    elseif opt.tipo == "slider" and PointInRect(x, y, L.slider) then
      active_slider = { opt = opt, rect = L.slider }
      UpdateSliderFromMouse(opt, L.slider, x)
      return true -- cattura MouseMove e MouseRelease!
    end
  end

  for _, btn in ipairs(pulsanti_basso) do
    if not btn.visible or btn.visible() then
      local r = {
        x1 = Pos_x_mainmenu + btn.rx, y1 = Pos_y_mainmenu + btn.ry,
        x2 = Pos_x_mainmenu + btn.rx + btn.w, y2 = Pos_y_mainmenu + btn.ry + btn.h
      }
      if PointInRect(x, y, r) then
        btn.onClick()
        return true
      end
    end
  end

  return false
end

function widget:MouseMove(x, y, dx, dy, button)
  if active_slider then
    UpdateSliderFromMouse(active_slider.opt, active_slider.rect, x)
  end
end

function widget:MouseRelease(x, y, button)
  if active_slider then
    UpdateSliderFromMouse(active_slider.opt, active_slider.rect, x)
    active_slider = nil
  end
end

--------------------------------------------------------------------------------
-- DISEGNO
--------------------------------------------------------------------------------
function widget:DrawScreen()
  if not visualsmenu_attivo then return end

  -- Background & intestazione
  gl.Color(1, 1, 1, 1)
  gl.Texture(backgroundmainmenu)
  gl.TexRect(Pos_x_mainmenu, Pos_y_mainmenu, Pos_x_mainmenu + larghezza_mainmenu, Pos_y_mainmenu + altezza_mainmenu)
  gl.Texture(false)

  font_intestazione:SetTextColor(1, 1, 1, 1)
  font_intestazione:Begin()
  font_intestazione:Print("Visual settings", Pos_x_mainmenu + 70, Pos_y_mainmenu + 245, 14, 'ds')
  font_intestazione:End()

  gl.Color(1, 1, 1, 1)
  gl.Texture(icona_visualsmenu)
  gl.TexRect(Pos_x_mainmenu + 20, Pos_y_mainmenu + altezza_mainmenu - 30, Pos_x_mainmenu + 60, Pos_y_mainmenu + altezza_mainmenu + 10)
  gl.Texture(false)

  -- Opzioni della pagina corrente
  local lista = pagine[pagina_corrente] or {}
  for i, opt in ipairs(lista) do
    local L = GetOptionLayout(i)

    -- Testo opzione
    local testo = opt.label
    if opt.tipo == "select" then
      local valStr = (opt.options and opt.options[opt.value]) or tostring(opt.value)
      testo = opt.label .. ": " .. valStr
    elseif opt.tipo == "slider" then
      testo = opt.label .. ": " .. tostring(opt.value)
    end

    local tx = (opt.tipo == "slider") and (L.colX + 22) or L.textX
    font_generale:SetTextColor(1, 1, 1, 1)
    font_generale:Begin()
    font_generale:Print(testo, tx, L.textY, 12, 'ds')
    font_generale:End()

    -- Controllo grafico (toggle / select / slider)
    gl.Color(1, 1, 1, 1)
    if opt.tipo == "toggle" then
      gl.Texture(opt.value == 1 and icona_on or icona_off)
      gl.TexRect(L.icon1.x1, L.icon1.y1, L.icon1.x2, L.icon1.y2)
      gl.Texture(false)

    elseif opt.tipo == "select" then
      gl.Texture(icona_prec)
      gl.TexRect(L.icon1.x1, L.icon1.y1, L.icon1.x2, L.icon1.y2)
      gl.Texture(icona_succ)
      gl.TexRect(L.icon2.x1, L.icon2.y1, L.icon2.x2, L.icon2.y2)
      gl.Texture(false)

    elseif opt.tipo == "slider" then
      local s = L.slider
      local minV, maxV = opt.min or 0, opt.max or 100
      local frac = (opt.value - minV) / math.max(0.0001, maxV - minV)
      if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end

      -- Barra sfondo
      gl.Color(0.2, 0.2, 0.2, 0.9)
      gl.Rect(s.x1, s.y1, s.x2, s.y2)
      -- Barra riempita
      gl.Color(0.2, 0.7, 1.0, 0.9)
      gl.Rect(s.x1, s.y1, s.x1 + frac * (s.x2 - s.x1), s.y2)
      -- Cursore (pallino/rettangolo)
      local knobX = s.x1 + frac * (s.x2 - s.x1)
      gl.Color(1, 1, 1, 1)
      gl.Rect(knobX - 3, s.y1 - 2, knobX + 3, s.y2 + 2)
    end
  end

  -- Selettore hover opzione
  if hovered_rect then
    gl.Color(1, 1, 1, 1)
    gl.Texture(selettore)
    gl.TexRect(hovered_rect.x, hovered_rect.y, hovered_rect.x + larghezza_mainmenu / 2, hovered_rect.y + altezza_selettore)
    gl.Texture(false)
  end

  -- Pulsanti in basso + numero pagina
  for _, btn in ipairs(pulsanti_basso) do
    if not btn.visible or btn.visible() then
      local bx1 = Pos_x_mainmenu + btn.rx
      local by1 = Pos_y_mainmenu + btn.ry
      gl.Color(1, 1, 1, 1)
      gl.Texture(btn.tex)
      gl.TexRect(bx1, by1, bx1 + btn.w, by1 + btn.h)
      gl.Texture(false)

      font_generale:SetTextColor(1, 1, 1, 1)
      font_generale:Begin()
--      font_generale:Print(btn.text, bx1 + btn.w / 2, by1 + 9, 9, "ocn")
	  local tx = bx1 + (btn.textOx or (btn.w / 2))
      local ty = by1 + (btn.textOy or 9)
      font_generale:Print(btn.text, tx, ty, 9, btn.textFlag or "ocn") --
      font_generale:End()
    end
  end

  if #pagine > 1 then
    font_generale:SetTextColor(1, 1, 1, 1)
    font_generale:Begin()
    font_generale:Print("Page " .. pagina_corrente .. " / " .. #pagine, Pos_x_mainmenu + larghezza_mainmenu / 2, Pos_y_mainmenu - 1, 10, "ocn")
    font_generale:End()
  end

  -- Selettore hover pulsanti in basso
  if hovered_btn then
    gl.Color(1, 1, 1, 1)
    gl.Texture(selettore_button)
    gl.TexRect(hovered_btn.x, hovered_btn.y, hovered_btn.x + hovered_btn.w, hovered_btn.y + hovered_btn.h)
    gl.Texture(false)
  end

  if WG['guishader_api'] then
    WG['guishader_api'].InsertRect(Pos_x_mainmenu, Pos_y_mainmenu, Pos_x_mainmenu + larghezza_mainmenu, Pos_y_mainmenu + altezza_mainmenu, 'WMRTS_Guishader')
  end
end

function widget:Shutdown()
  if WG['guishader_api'] then WG['guishader_api'].RemoveRect('WMRTS_Guishader') end
  gl.DeleteFont(font_intestazione)
  gl.DeleteFont(font_generale)
end