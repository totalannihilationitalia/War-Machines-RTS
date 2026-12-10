--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--
--  file:    WMRTS_graphics.lua
--  brief:   War Machines RTS graphics options menu (table-driven)
--  author:  Dario Molinaroli ( Molixx81 )
--
--  Copyright (C) 2024-2026.
--  Licensed under the terms of the GNU GPL, v2 or later.
--
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

function widget:GetInfo()
  return {
    name      = "WMRTS_graphics",
    desc      = "WMRTS graphics options",
    author    = "molixx81",
    date      = "07 Gennaio, 2025",
    license   = "GNU GPL, v2 or later",
    layer     = 0,
    enabled   = true
  }
end


--------------------------------------------------------------------------------
--[[
to do list 
-- inserire la condizione mouse sopra pulsante back o close e  gestirne le funzionalità
-- inserire la condizione dei riquadri sulle opzioni, se sulla funzione on/off o sulla funzione +o- selettore on sull'intera voce dell'opzione
-- fare apparire una volta sola la voce "				Echo("Restart is require for changes to take effect") " quando si modifica l' Antialiasing.
-- includere GroundDecals
-- includere MaxParticles
-- includere MaxNanoParticles
]]--
--------------------------------------------------------------------------------
-- rev 0 by molix -- 07/01/2025 -- designing WMRTS graphics menu
-- rev 1 by molix -- 15/01/2025 -- adding mapBorder, Vsync options. Simplified the code
-- rev 2 by molix -- 27/01/2025 -- add back shaderd to this menu
-- rev 3 by molix -- 31/01/2025 -- add back and close buttons code
-- rev 4 by molix -- 31/03/2025 -- add fullscreen variable
-- rev 5 by molix -- 09/12/2026 -- usaata l'AI eper generare un codice migliore cosi da editare più facilmente il menu


--------------------------------------------------------------------------------
-- COMANDI E VARIABILI MENU
--------------------------------------------------------------------------------
local Echo = Spring.Echo
local vsx, vsy = widgetHandler:GetViewSizes()
local graphicsmenu_attivo = false

local larghezza_mainmenu = 700
local altezza_mainmenu   = 276 -- usare sempre numeri pari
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

local pagina_corrente       = 1
local hovered_rect          = nil
local hovered_btn           = nil
local active_slider         = nil
local sincronizzato_avvio   = false
local msaa_avviso_mostrato  = false

-- Icona principale menu
local larghezza_icona_menu  = 40
local altezza_icona_menu    = 40
local margine_sx_icona_menu = 20
local margine_su_icona_menu = -30

-- Immagini
local backgroundmainmenu = "LuaUI/Images/menu/mainmenu/graph_menu_bkgnd.png"
local selettore          = "LuaUI/Images/menu/mainmenu/menu_options_selection.png"
local selettore_button   = "LuaUI/Images/menu/mainmenu/main_menu_buttonselection.png"
local icona_on           = "LuaUI/Images/menu/mainmenu/graphics_on.png"
local icona_off          = "LuaUI/Images/menu/mainmenu/graphics_off.png"
local icona_prec         = "LuaUI/Images/menu/mainmenu/graphics_prec.png"
local icona_succ         = "LuaUI/Images/menu/mainmenu/graphics_succ.png"
local icona_graphicsmenu = "LuaUI/Images/menu/mainmenu/menu_graphics_icon.png"
local button_back        = "LuaUI/Images/menu/mainmenu/menu_back.png"
local button_next        = "LuaUI/Images/menu/mainmenu/menu_next.png"
local button_close       = "LuaUI/Images/menu/mainmenu/menu_close.png"

-- Fonts
local font_intestazione = gl.LoadFont("FreeSansBold.otf", 14, 1.9, 40)
local font_generale     = gl.LoadFont("FreeSansBold.otf", 12, 1.9, 40)

--------------------------------------------------------------------------------
-- TABELLA OPZIONI (1..8 = colonna SX dall'alto, 9..16 = colonna DX dall'alto)
--------------------------------------------------------------------------------
local pagine = {
  -- ==================== PAGINA 1 ====================
  {
    -- COLONNA SINISTRA (righe 8 -> 1)
    {
      tipo = "toggle",
      label = "Map borders",
      tooltip = "Show/hide map borders",
      config = "MapBorder", default = 1,
      cmd = "MapBorder",
    },
    {
      tipo = "toggle",
      label = "Use advanced map shading",
      tooltip = "Enable advanced terrain shading (may require restart)",
      config = "AdvMapShading", default = 1,
      onChange = function(val)
        Spring.SendCommands("AdvMapShading " .. val)
        if val == 1 then
          Echo("May require a reboot for the changes to take effect")
        end
      end,
    },
    {
      tipo = "toggle",
      label = "Show grass on maps",
      tooltip = "Enable/disable 3D grass rendering on terrain",
      config = "GrassDetail", default = 1,
      cmd = "GrassDetail",
    },
    {
      tipo = "toggle",
      label = "Use LUPS effects",
      tooltip = "Enable Lua Particle System visual effects",
      config = "LupsActive", default = 1,
      widgets = { "Lups", "LupsManager" },
    },
    {
      tipo = "toggle",
      label = "Show ground projectile light",
      tooltip = "Projectiles cast dynamic light on the ground",
      config = "ShowProjectile", default = 1,
      widget = "Projectile lights",
    },
    {
      tipo = "toggle",
      label = "Fullscreen",
      tooltip = "Toggle fullscreen / windowed mode",
      config = "Fullscreen", default = 1,
      cmd = "Fullscreen",
    },
    {
      tipo = "select",
      label = "Shadows",
      tooltip = "Set shadows quality (OFF, Full, Only units)",
      config = "Shadows", default = 1,
      min = 0, max = 2,
      options = {
        [-1] = "Force OFF",
        [0]  = "OFF",
        [1]  = "Full (Units + Terrains)",
        [2]  = "Only units",
      },
      cmd = "Shadows",
    },
    {
      tipo = "select",
      label = "Antialiasing level",
      tooltip = "Set MSAA level (0-32). Restart required to take effect",
      config = "MSAALevel", default = 0,
      min = 0, max = 8,				-- setto ad 8
      onChange = function(val)
        Spring.SendCommands("MSAALevel " .. val)
        if not msaa_avviso_mostrato then
          Echo("Restart is require for changes to take effect")
          msaa_avviso_mostrato = true
        end
      end,
    },

    -- COLONNA DESTRA (righe 8 -> 1)
    {
      tipo = "toggle",
      label = "Blinking units",
      tooltip = "Uncontrolled team units blink",
      config = "TeamHighlight", default = 1,
      cmd = "TeamHighlight",
    },
    {
      tipo = "toggle",
      label = "Use advanced unit shading",
      tooltip = "Enable advanced shader rendering on 3D unit models",
      config = "AdvModelShading", default = 1,
      cmd = "AdvModelShading",
    },
    {
      tipo = "toggle",
      label = "Use hardware cursor",
      tooltip = "Use OS hardware mouse cursor",
      config = "HardwareCursor", default = 0,
      cmd = "HardwareCursor",
    },
    {
      tipo = "toggle",
      label = "Use bloom shader",
      tooltip = "Enable post-processing bloom glow effect",
      config = "BloomshaderActive", default = 1,
      widget = "Bloom Shader",
    },
    {
      tipo = "toggle",
      label = "Use X-ray effects on units",
      tooltip = "Enable X-ray outline shader on units",
      config = "XrayActive", default = 1,
      widget = "XrayShader",
    },
    {
      tipo = "toggle",
      label = "Standard VSync",
      tooltip = "Synchronize framerate with monitor refresh rate",
      config = "VSync", default = 0,
      cmd = "VSync",
    },
    {
      tipo = "toggle",
      label = "Show environment effects (snow, rain, etc)",
      tooltip = "Enable weather effects on supported maps",
      config = "EnviroActive", default = 1,
      widget = "Snow",
    },
    {
      tipo = "select",
      label = "Water render",
      tooltip = "Defines the type of water rendering",
      config = "Water", default = 1,
      min = 0, max = 4,
      options = {
        [0] = "Basic",
        [1] = "Reflective",
        [2] = "Reflective and Refractive",
        [3] = "Dynamic water",
        [4] = "Bumpmapped water",
      },
      cmd = "Water",
    },
  },

  -- ==================== PAGINA 2 (OPZIONI EXTRA / TODO LIST) ====================
  {
    {
      tipo = "toggle",
      label = "Ground decals",
      tooltip = "Show explosion craters, tracks and building scars on ground",
      config = "GroundDecals", default = 1,
      cmd = "GroundDecals",
    },
    {
      tipo = "slider",
      label = "Max particles",
      tooltip = "Maximum number of explosion/smoke particles",
      config = "MaxParticles", default = 10000,
      min = 0, max = 20000, step = 1000,
      cmd = "MaxParticles",
    },
    {
      tipo = "slider",
      label = "Max nano particles",
      tooltip = "Maximum number of constructor nano particles",
      config = "MaxNanoParticles", default = 2000,
      min = 0, max = 10000, step = 500,
      cmd = "MaxNanoParticles",
    },
    -- Aggiungi qui altre opzioni fino a 16 per questa pagina!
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
      Spring.SendCommands("close_WMRTS_graphics")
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
      Spring.SendCommands("close_WMRTS_graphics")
    end
  },
}

--------------------------------------------------------------------------------
-- FUNZIONI DI SUPPORTO (CONFIG, WIDGET, GEOMETRIA)
--------------------------------------------------------------------------------
local function SetOptionWidgets(opt, enable)
  local cmd = enable and "luaui enablewidget " or "luaui disablewidget "
  if opt.widget then
    Spring.SendCommands(cmd .. opt.widget)
  end
  if opt.widgets then
    for _, wName in ipairs(opt.widgets) do
      Spring.SendCommands(cmd .. wName)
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

-- Soluzione A: allinea all'avvio tutti i widget gestiti dal menu con i valori letti dal config
local function SyncWidgetsAtStart()
  for _, pagina in ipairs(pagine) do
    for _, opt in ipairs(pagina) do
      if opt.widget or opt.widgets then
        SetOptionWidgets(opt, opt.value ~= 0)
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
  if opt.widget or opt.widgets then
    SetOptionWidgets(opt, newVal ~= 0)
  end
  if opt.cmd then
    Spring.SendCommands(opt.cmd .. " " .. tostring(newVal))
  end
  if opt.onChange then
    opt.onChange(newVal)
  end
end

local function GetOptionLayout(idx)
  local col = (idx <= righe_per_colonna) and 0 or 1
  local row = ((idx - 1) % righe_per_colonna) + 1 -- 1 (alto = 200) -> 8 (basso = 25)

  local colX  = Pos_x_mainmenu + col * (larghezza_mainmenu / 2)
  local baseY = Pos_y_mainmenu + (200 - (row - 1) * 25)

  local icon1_x1 = colX + margine_sx_scritte - larghezza_icona * 2 - distanzax_icone_testi - interpazio_icone
  local icon1_x2 = icon1_x1 + larghezza_icona
  local icon2_x1 = colX + margine_sx_scritte - larghezza_icona * 2 - distanzax_icone_testi
  local icon2_x2 = icon2_x1 + larghezza_icona
  local icon_y1  = baseY - distanzay_icone_testi
  local icon_y2  = icon_y1 + altezza_icona

  return {
    colX   = colX,
    textX  = colX + margine_sx_scritte,
    textY  = baseY,
    selX   = icon1_x1 - 20,
    selY   = icon_y1 - 2,
    icon1  = { x1 = icon1_x1, y1 = icon_y1, x2 = icon1_x2, y2 = icon_y2 },
    icon2  = { x1 = icon2_x1, y1 = icon_y1, x2 = icon2_x2, y2 = icon_y2 },
    slider = { x1 = colX + 225, y1 = icon_y1 + 4, x2 = colX + 335, y2 = icon_y2 - 4 },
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

function widget:Shutdown()
  if WG['guishader_api'] then
    WG['guishader_api'].RemoveRect('WMRTS_Guishader')
  end
  gl.DeleteFont(font_intestazione)
  gl.DeleteFont(font_generale)
end

function widget:ViewResize(viewSizeX, viewSizeY)
  vsx, vsy = viewSizeX, viewSizeY
  UpdateGeometry()
end

function widget:TextCommand(command)
  if command == 'open_WMRTS_graphics' then
    graphicsmenu_attivo = true
    LoadAllOptions()
  elseif command == 'close_WMRTS_graphics' then
    graphicsmenu_attivo = false
    if WG['guishader_api'] then
      WG['guishader_api'].RemoveRect('WMRTS_Guishader')
    end
  end
end

function widget:KeyPress(key, mods, isRepeat)
  if graphicsmenu_attivo and not Spring.IsGUIHidden() and key == 27 then
    graphicsmenu_attivo = false
    Spring.SendCommands("close_WMRTS_minimenu")
    Spring.SendCommands("close_WMRTS_graphics")
    if WG['guishader_api'] then
      WG['guishader_api'].RemoveRect('WMRTS_Guishader')
    end
    return true
  end
  return false
end

function widget:Update(dt)
  if not sincronizzato_avvio then
    SyncWidgetsAtStart()
    sincronizzato_avvio = true
  end

  if not graphicsmenu_attivo or Spring.IsGUIHidden() then return end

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
  if not graphicsmenu_attivo or Spring.IsGUIHidden() then return false end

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
  if not graphicsmenu_attivo or Spring.IsGUIHidden() then return end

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

  if Spring.GetGameSeconds() < 0.1 then
    return "Graphics options menu (only works in game)"
  else
    return "Graphics options menu"
  end
end

function widget:MousePress(x, y, button)
  if not graphicsmenu_attivo or Spring.IsGUIHidden() or button ~= 1 then return false end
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
-- DISEGNO MENU
--------------------------------------------------------------------------------
function widget:DrawScreen()
  if not graphicsmenu_attivo then return end

  -- Background
  gl.Color(1, 1, 1, 1)
  gl.Texture(backgroundmainmenu)
  gl.TexRect(Pos_x_mainmenu, Pos_y_mainmenu, Pos_x_mainmenu + larghezza_mainmenu, Pos_y_mainmenu + altezza_mainmenu)
  gl.Texture(false)

  -- Intestazione
  font_intestazione:SetTextColor(1, 1, 1, 1)
  font_intestazione:Begin()
  font_intestazione:Print("Graphics settings", Pos_x_mainmenu + 70, Pos_y_mainmenu + 245, 14, 'ds')
  font_intestazione:End()

  -- Icona principale
  gl.Color(1, 1, 1, 1)
  gl.Texture(icona_graphicsmenu)
  gl.TexRect(
    Pos_x_mainmenu + margine_sx_icona_menu,
    Pos_y_mainmenu + altezza_mainmenu + margine_su_icona_menu,
    Pos_x_mainmenu + margine_sx_icona_menu + larghezza_icona_menu,
    Pos_y_mainmenu + altezza_mainmenu + margine_su_icona_menu + altezza_icona_menu
  )
  gl.Texture(false)

  -- Disegno opzioni della pagina corrente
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

  -- Selettore hover opzione
  if hovered_rect then
    gl.Color(1, 1, 1, 1)
    gl.Texture(selettore)
    gl.TexRect(hovered_rect.x, hovered_rect.y, hovered_rect.x + larghezza_mainmenu / 2, hovered_rect.y + altezza_selettore)
    gl.Texture(false)
  end

  -- Pulsanti in basso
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

  -- Guishader
  if WG['guishader_api'] then
    WG['guishader_api'].InsertRect(Pos_x_mainmenu, Pos_y_mainmenu, Pos_x_mainmenu + larghezza_mainmenu, Pos_y_mainmenu + altezza_mainmenu, 'WMRTS_Guishader')
  end
end