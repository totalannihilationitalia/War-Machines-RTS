--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--
--  file:    WMRTS_mainmenu.lua
--  brief:   War Machines RTS options mainmenu
--  author:  Dario Molinaroli ( Molixx81 )
--
--  Copyright (C) 2024.
--  Licensed under the terms of the GNU GPL, v2 or later.
--
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

function widget:GetInfo()
  return {
    name      = "WMRTS_menusetting",
    desc      = "Setting the WMRTS menu",
    author    = "molixx81",
    date      = "24 Dicember, 2024",
    license   = "GNU GPL, v2 or later",
    layer     = 0,
    enabled   = true -- true from 10/12/2026 :) Molix
  }
end

--------------------------------------------------------------------------------
--[[
to do list 
-- pulsanti piccoli / grossi del minimenu
-- Le immagini dei comandanti di fianco al menu principale (on/off)
-- Configurazione del widget IDLE (mostra zzzzZZZ sulle unità idle? ) 
-- Mostra wind/tidal/los/snd ecc button? -- puoi mostrare o no i singoli pulsanti del minimenu
]]--
--------------------------------------------------------------------------------
-- rev 0 by molix
-- designing WMRTS main-menù


--------------------------------------------------------------------------------
-- VARIABILI MENU E GRAFICA
--------------------------------------------------------------------------------
local sincronizzato_all_avvio = false
local vsx, vsy = widgetHandler:GetViewSizes()
local uimenu_attivo = false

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

local pagina_corrente = 1
local hovered_rect    = nil
local hovered_btn     = nil
local active_slider   = nil

-- Immagini
local backgroundmainmenu = "LuaUI/Images/menu/mainmenu/graph_menu_bkgnd.png"
local selettore          = "LuaUI/Images/menu/mainmenu/menu_options_selection.png"
local selettore_button   = "LuaUI/Images/menu/mainmenu/main_menu_buttonselection.png"
local icona_on           = "LuaUI/Images/menu/mainmenu/graphics_on.png"
local icona_off          = "LuaUI/Images/menu/mainmenu/graphics_off.png"
local icona_prec         = "LuaUI/Images/menu/mainmenu/graphics_prec.png"
local icona_succ         = "LuaUI/Images/menu/mainmenu/graphics_succ.png"
local icona_uimenu       = "LuaUI/Images/menu/mainmenu/menu_visual_icon.png" -- sostituisci se crei un'icona dedicata
local button_back        = "LuaUI/Images/menu/mainmenu/menu_back.png"
local button_next        = "LuaUI/Images/menu/mainmenu/menu_next.png"
local button_close       = "LuaUI/Images/menu/mainmenu/menu_close.png"

local font_intestazione = gl.LoadFont("FreeSansBold.otf", 14, 1.9, 40)
local font_generale     = gl.LoadFont("FreeSansBold.otf", 12, 1.9, 40)

--------------------------------------------------------------------------------
-- ETICHETTE E CHIAVI PRESET (allineate a wmrts_ui_presets.lua)
--------------------------------------------------------------------------------
local size_labels = {
  [1] = "Small",
  [2] = "Standard",
  [3] = "Large",
  [4] = "Maxi",
}

local size_keys = {
  [1] = "mini",
  [2] = "standard",
  [3] = "maxi",
  [4] = "maxi2",
}

--------------------------------------------------------------------------------
-- DEFINIZIONE OPZIONI A TABELLA
--------------------------------------------------------------------------------
-- Oltre a config (int/float), supporta:
--   configString = "ChiaveStringaSpring" (es. "WMRTS_UISize")
--   defaultKey   = "standard"
--   valueKeys    = tabella { [1]="mini", [2]="standard", ... }
--   onChange     = function(val, key) ... end
local pagine = {
  -- ==================== PAGINA 1 ====================
  {
    {
      tipo = "select",
      label = "Main menu size",
      tooltip = "Imposta la dimensione del menu principale",
      configString = "WMRTS_MainMenuSize", defaultKey = "standard", default = 2,
      min = 1, max = 4,
      options = size_labels,
      valueKeys = size_keys,
      onChange = function(val, key)
        -- Esempio futuro quando collegherai il Main Menu a wmrts_ui_presets.lua:
        -- Spring.SendCommands("luaui wmrts_mainmenusize " .. key)
      end,
    },
    {
      tipo = "select",
      label = "Menu bar size",
      tooltip = "Imposta la dimensione della barra dei menu",
      configString = "WMRTS_MenuBarSize", defaultKey = "standard", default = 2,
      min = 1, max = 4,
      options = size_labels,
      valueKeys = size_keys,
      onChange = function(val, key)
        -- Spring.SendCommands("luaui wmrts_menubarsize " .. key)
      end,
    },
    {
      tipo = "select",
      label = "Build menu size",
      tooltip = "Imposta la dimensione del menu di costruzione e ordini",
      configString = "WMRTS_UISize", defaultKey = "standard", default = 2,
      min = 1, max = 4,
      options = size_labels,
      valueKeys = size_keys,
      onChange = function(val, key)
        if key then
          Spring.SendCommands("luaui wmrts_uisize " .. key)
        end
      end,
    },
    {
      tipo = "select",
      label = "Minimap size",
      tooltip = "Imposta la dimensione della minimappa",
      configString = "WMRTS_MinimapSize", defaultKey = "standard", default = 2,
      min = 1, max = 4,
      options = size_labels,
      valueKeys = size_keys,
      onChange = function(val, key)
        -- Spring.SendCommands("luaui wmrts_minimapsize " .. key)
      end,
    },
    {
      tipo = "select",
      label = "Player list size",
      tooltip = "Imposta la dimensione della lista giocatori",
      configString = "WMRTS_PlayerListSize", defaultKey = "standard", default = 2,
      min = 1, max = 4,
      options = size_labels,
      valueKeys = size_keys,
      onChange = function(val, key)
        -- Spring.SendCommands("luaui wmrts_playerlistsize " .. key)
      end,
    },
  },
}

--------------------------------------------------------------------------------
-- PULSANTI IN BASSO
--------------------------------------------------------------------------------
local pulsanti_basso = {
  {
    id = "back", text = "MAIN MENU", rx = 11, ry = -10, w = 76, h = 25, tex = button_back, textOx = 45, textOy = 9,
    onClick = function()
      Spring.SendCommands("open_WMRTS_menu")
      Spring.SendCommands("close_WMRTS_ui")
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
      Spring.SendCommands("close_WMRTS_ui")
    end
  },
}

--------------------------------------------------------------------------------
-- LOGICA DI CARICAMENTO, APPLICAZIONE E GEOMETRIA
--------------------------------------------------------------------------------
local function GetSelectBounds(opt)
  local minV = opt.min
  local maxV = opt.max
  if opt.options then
    if minV == nil then
      minV = (opt.options[0] ~= nil) and 0 or 1
    end
    if maxV == nil then
      maxV = #opt.options
    end
  end
  return minV or 0, maxV or 1
end

local function SyncAtStart()
  for _, pagina in ipairs(pagine) do
    for _, opt in ipairs(pagina) do
      if opt.widget then
        if opt.value == 0 then
          Spring.SendCommands("luaui disablewidget " .. opt.widget)
        else
          Spring.SendCommands("luaui enablewidget " .. opt.widget)
        end
      end
      if opt.syncOnStart and opt.onChange then
        local key = opt.valueKeys and opt.valueKeys[opt.value]
        opt.onChange(opt.value, key)
      end
    end
  end
end

local function LoadAllOptions()
  for _, pagina in ipairs(pagine) do
    for _, opt in ipairs(pagina) do
      if opt.configString and opt.valueKeys then
        local strVal = Spring.GetConfigString(opt.configString, opt.defaultKey or "")
        local found = nil
        for idx, k in pairs(opt.valueKeys) do
          if k == strVal then
            found = idx
            break
          end
        end
        opt.value = found or opt.default or 1
      elseif opt.config then
        if opt.isFloat then
          opt.value = Spring.GetConfigFloat(opt.config, opt.default or 0)
        else
          opt.value = Spring.GetConfigInt(opt.config, opt.default or 0)
        end
      else
        opt.value = opt.default or 0
      end

      if opt.tipo == "select" then
        local minV, maxV = GetSelectBounds(opt)
        if opt.value < minV then opt.value = minV end
        if opt.value > maxV then opt.value = maxV end
      elseif opt.tipo == "slider" then
        local minV, maxV = opt.min or 0, opt.max or 100
        if opt.value < minV then opt.value = minV end
        if opt.value > maxV then opt.value = maxV end
      end
    end
  end
end

local function ApplyOption(opt, newVal)
  opt.value = newVal
  local key = opt.valueKeys and opt.valueKeys[newVal]

  if opt.configString and key then
    Spring.SetConfigString(opt.configString, key)
  elseif opt.config then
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
    Spring.SendCommands(opt.cmd .. " " .. tostring(key or newVal))
  end
  if opt.onChange then
    opt.onChange(newVal, key)
  end
end

local function GetOptionLayout(idx)
  local col = (idx <= righe_per_colonna) and 0 or 1
  local row = ((idx - 1) % righe_per_colonna) + 1

  local colX = Pos_x_mainmenu + col * (larghezza_mainmenu / 2)
  local relY = 200 - (row - 1) * 25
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
  if command == 'open_WMRTS_ui' then
    uimenu_attivo = true
    LoadAllOptions()
  elseif command == 'close_WMRTS_ui' then
    uimenu_attivo = false
    if WG['guishader_api'] then WG['guishader_api'].RemoveRect('WMRTS_UI_Guishader') end
  end
end

function widget:KeyPress(key)
  if uimenu_attivo and not Spring.IsGUIHidden() and key == 27 then
    uimenu_attivo = false
    Spring.SendCommands("close_WMRTS_minimenu")
    Spring.SendCommands("close_WMRTS_ui")
    if WG['guishader_api'] then WG['guishader_api'].RemoveRect('WMRTS_UI_Guishader') end
    return true
  end
  return false
end

function widget:Update()
  if not sincronizzato_all_avvio then
    SyncAtStart()
    sincronizzato_all_avvio = true
  end
  if not uimenu_attivo or Spring.IsGUIHidden() then return end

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
  if not uimenu_attivo or Spring.IsGUIHidden() then return false end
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
  if not uimenu_attivo or Spring.IsGUIHidden() then return end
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
  return "Interface options menu"
end

function widget:MousePress(x, y, button)
  if not uimenu_attivo or Spring.IsGUIHidden() or button ~= 1 then return false end
  if Spring.GetGameSeconds() < 0.1 then return false end

  local lista = pagine[pagina_corrente] or {}
  for i, opt in ipairs(lista) do
    local L = GetOptionLayout(i)

    if opt.tipo == "toggle" and PointInRect(x, y, L.icon1) then
      ApplyOption(opt, (opt.value == 1) and 0 or 1)
      return true

    elseif opt.tipo == "select" then
      local minV, maxV = GetSelectBounds(opt)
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
      return true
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
  if not uimenu_attivo then return end

  gl.Color(1, 1, 1, 1)
  gl.Texture(backgroundmainmenu)
  gl.TexRect(Pos_x_mainmenu, Pos_y_mainmenu, Pos_x_mainmenu + larghezza_mainmenu, Pos_y_mainmenu + altezza_mainmenu)
  gl.Texture(false)

  font_intestazione:SetTextColor(1, 1, 1, 1)
  font_intestazione:Begin()
  font_intestazione:Print("Interface settings", Pos_x_mainmenu + 70, Pos_y_mainmenu + 245, 14, 'ds')
  font_intestazione:End()

  gl.Color(1, 1, 1, 1)
  gl.Texture(icona_uimenu)
  gl.TexRect(Pos_x_mainmenu + 20, Pos_y_mainmenu + altezza_mainmenu - 30, Pos_x_mainmenu + 60, Pos_y_mainmenu + altezza_mainmenu + 10)
  gl.Texture(false)

  local lista = pagine[pagina_corrente] or {}
  for i, opt in ipairs(lista) do
    local L = GetOptionLayout(i)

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

      gl.Color(0.2, 0.2, 0.2, 0.9)
      gl.Rect(s.x1, s.y1, s.x2, s.y2)
      gl.Color(0.2, 0.7, 1.0, 0.9)
      gl.Rect(s.x1, s.y1, s.x1 + frac * (s.x2 - s.x1), s.y2)
      local knobX = s.x1 + frac * (s.x2 - s.x1)
      gl.Color(1, 1, 1, 1)
      gl.Rect(knobX - 3, s.y1 - 2, knobX + 3, s.y2 + 2)
    end
  end

  if hovered_rect then
    gl.Color(1, 1, 1, 1)
    gl.Texture(selettore)
    gl.TexRect(hovered_rect.x, hovered_rect.y, hovered_rect.x + larghezza_mainmenu / 2, hovered_rect.y + altezza_selettore)
    gl.Texture(false)
  end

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
      local tx = bx1 + (btn.textOx or (btn.w / 2))
      local ty = by1 + (btn.textOy or 9)
      font_generale:Print(btn.text, tx, ty, 9, btn.textFlag or "ocn")
      font_generale:End()
    end
  end

  if #pagine > 1 then
    font_generale:SetTextColor(1, 1, 1, 1)
    font_generale:Begin()
    font_generale:Print("Page " .. pagina_corrente .. " / " .. #pagine, Pos_x_mainmenu + larghezza_mainmenu / 2, Pos_y_mainmenu - 1, 10, "ocn")
    font_generale:End()
  end

  if hovered_btn then
    gl.Color(1, 1, 1, 1)
    gl.Texture(selettore_button)
    gl.TexRect(hovered_btn.x, hovered_btn.y, hovered_btn.x + hovered_btn.w, hovered_btn.y + hovered_btn.h)
    gl.Texture(false)
  end

  if WG['guishader_api'] then
    WG['guishader_api'].InsertRect(Pos_x_mainmenu, Pos_y_mainmenu, Pos_x_mainmenu + larghezza_mainmenu, Pos_y_mainmenu + altezza_mainmenu, 'WMRTS_UI_Guishader')
  end
end

function widget:Shutdown()
  if WG['guishader_api'] then WG['guishader_api'].RemoveRect('WMRTS_UI_Guishader') end
  gl.DeleteFont(font_intestazione)
  gl.DeleteFont(font_generale)
end