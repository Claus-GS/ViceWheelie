-- The menu: a short first page (Wheelies, Screen, Options with the bunny hop and the kick), and a page for the rest.
--
-- Worked with the arrows, the D-pad or the mouse. Escape or Circle goes back a page, the cursor on the row that led
-- there. The line at the foot says what the row under the cursor does. What is set once and left (positions, the finer
-- numbers) is in config.lua only. panel.lua draws it and has the cursor.
--
-- In a stage of ViceRally's (C.locked) it doesn't open: no setting can be changed until the stage is over.
local C = require("core")
local SET = require("settings")
local keys = require("keys")
local buttons = require("buttons")
local panel = require("panel")
local cfg, HAS = SET.cfg, C.HAS
local TAG = C.TAG
local W  -- wheelie.lua: given by main.lua, nil if it failed

local M = {}

local DIM, GOOD, WARN, BAD, SUN = 0xE8BFD4FF, 0x7DF5B0FF, 0xFFB000FF, 0xFF6B5BFF, 0xFFD45AFF

local PAGES = {}        -- every page by its name (below)
local page = nil        -- the page shown (nil: the first one)
local closing = false   -- a row asked for the menu to close
local from = {}         -- the row each page was opened from

-- ---- the rows ------------------------------------------------------------------------------------------------------

local STEP = {wheelie_difficulty = 1, hop_height = 0.1, hop_height_bicycle = 0.1, hop_height_quad = 0.1,
  balance_point = 1, balance_point_bicycle = 1, balance_point_quad = 1}
local UNIT = {hop_height = " m", hop_height_bicycle = " m", hop_height_quad = " m", balance_point = "\u{B0}",
  balance_point_bicycle = "\u{B0}", balance_point_quad = "\u{B0}"}

local function clamp(x, a, b) if x < a then return a elseif x > b then return b end return x end
local function number(v)
  if math.type(v) == "integer" then return tostring(v) end
  local t = string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")
  return t == "-0" and "0" or t
end

-- Each row says what it does in a few words (TIP), for the line at the menu's foot.
local row = {}
M.row = row  -- (what the pages of the other parts are drawn with)

-- Words that no cursor stands on; VALUE at their right
function row.label(text, color, value) panel.row({kind = "label", text = text, color = color, value = value}) end
function row.line() panel.row({kind = "line"}) end
-- Something that is done at once
function row.button(text, tip, value) return (panel.row({kind = "action", text = text, tip = tip, value = value})) end
-- The same, but it asks once more first: WARN is what is lost
function row.sure(id, text, tip, warn, value)
  local r = {kind = "action", text = text, tip = tip, value = value}
  local done = panel.sure(id, (panel.row(r)))
  if panel.asks(id) and r.i == panel.hot then r.text, r.tip, r.value = "Sure? Press again", warn, nil end
  return done
end
-- A switch over any value: what it is now
function row.check(text, on, tip)
  local r = {kind = "switch", text = text, tip = tip, on = on == true}
  if panel.row(r) then r.on = not r.on end
  return r.on
end
-- A setting's switch, kept as it changes. FLIP: the setting is the other way round. True if it was changed.
function row.switch(key, text, tip, flip)
  local on = row.check(text, cfg[key] ~= (flip == true), tip)
  return SET.keep(key, on ~= (flip == true))
end
-- A slider over any value, from LOW to HIGH in steps; it stops at both ends
function row.slide(text, v, low, high, step, tip, unit)
  local r = {kind = "slider", text = text, tip = tip}
  local _, way = panel.row(r)
  if way ~= 0 then
    v = clamp(low + math.floor((v - low) / step + 0.5 + way) * step, low, high)
    if math.type(step) == "integer" then v = math.floor(v + 0.5)
    else v = tonumber(string.format("%.4f", v)) + 0.0 end
  end
  r.value, r.part = number(v) .. (unit or ""), (v - low) / (high - low)
  return v, way ~= 0
end
-- A setting's, over its whole range. A value is only kept when the player moved it, never because the menu was opened.
function row.slider(key, text, tip)
  local r = SET.RANGES[key]
  local got, moved = row.slide(text, cfg[key], r[1], r[2], STEP[key], tip, UNIT[key])
  if not moved then return false end
  if math.type(cfg[key]) == "float" then got = got + 0.0 end
  return SET.keep(key, got)
end
-- The same for a share, in percent
function row.percent(key, text, tip)
  local r = SET.RANGES[key]
  local low, high = math.floor(r[1] * 100 + 0.5), math.floor(r[2] * 100 + 0.5)
  local got, moved = row.slide(text, math.floor(cfg[key] * 100 + 0.5), low, high, 5, tip, " %")
  if moved then SET.keep(key, got / 100) end
end
-- One of a few, by name (from 1, or from 0): left, right and Cross go through them and round. The new one, or nil.
function row.pick(text, names, was, tip)
  local r = {kind = "pick", text = text, tip = tip}
  local _, way = panel.row(r)
  local low = names[0] and 0 or 1
  local now = (was + way - low) % (#names - low + 1) + low
  r.value = tostring(names[now])
  return now ~= was and now or nil
end
-- Into a page, the cursor on its top row. VALUE: how that part stands
function row.page(name, text, tip, value, icon)
  if not panel.row({kind = "page", text = text, tip = tip, value = value, icon = icon}) then return false end
  M.go(name)
  return true
end

-- ---- what the player is on -----------------------------------------------------------------------------------------

local NAMES = {car = "Car", motorbike = "Motorbike", quad = "Quad", bicycle = "Bicycle"}
-- One line at the top: what is wrong if anything is, else what the mod takes the vehicle for.
local function status()
  if C.rival then return "Off beside " .. C.rival, BAD end
  if C.plugin == nil then return "Waiting for ViceWheelie.asi...", DIM end
  if C.plugin == false then return "ViceWheelie.asi missing: buttons not hidden", WARN end
  if (tonumber(C.pluginInfo.version) or 1) < C.PROTOCOL then return "ViceWheelie.asi is old: update it", WARN end
  if not W then return "Stopped: ViceHook.log says why", BAD end
  local v = W.S.car and C.nowOn(W.S.car)
  if not v then return "On foot: get on a bike", DIM end
  local what = (NAMES[v.kind] or "Not a bike") .. (v.name and ": " .. v.name or "")
  if v.skip then return what .. ", left alone (config.lua)", DIM end
  if v.kind == "other" or v.kind == "car" and v.sure then return what .. ", left alone", DIM end
  if not v.sure then return (v.name or "This") .. ": car or bike? Engine left to the game", WARN end
  if C.kickWaiting(W.S.car) then return what .. ", engine off: kick it over", SUN end
  return what, GOOD
end

-- ---- the pages -----------------------------------------------------------------------------------------------------

-- [name] = {title, up: the page Back goes to (or what says which; nil: the first one), status: the line under the
-- title, or what gives it and its colour, draw: its rows, foot: what gives a line in the tip's place}

-- The wheelie's two switches as one choice
local WHEELIES = {"Game's own", "Automatic", "You balance"}
local WHEELIE_TIPS = {"The game's own, with no dial", "Hold the stick back: it balances itself",
  "You hold the balance yourself, on the dial"}
-- The speed a wheelie is held at, in the units on the screen
local function wheelieSpeed()
  local mph = cfg.units == "mph"
  local per = mph and 1.609344 or 1
  local got, moved = row.slide("Wheelie speed", math.floor(cfg.wheelie_speed / per + 0.5), mph and 20 or 30,
    mph and 70 or 120, 5, "The speed a wheelie is held at", mph and " mph" or " km/h")
  if moved then SET.keep("wheelie_speed", math.floor(got * per + 0.5)) end
end
-- (the first page's own rows: everything about a bike but the wheelie's finer settings)
local function tricks()
  local how = not cfg.wheelies and 1 or cfg.wheelie_auto and 2 or 3
  local new = row.pick("Wheelies", WHEELIES, how, how == 2 and W and W.S.keys and
    "Hold the lean back key: it balances itself" or WHEELIE_TIPS[how])
  if new then
    SET.keep("wheelies", new > 1)
    if new > 1 then SET.keep("wheelie_auto", new == 2) end
  end
  if cfg.wheelies then
    row.page("wheelie", "Wheelie settings", cfg.wheelie_auto and "Angle, steering, a steady speed" or
      "Difficulty, angle, steering, a steady speed", nil, "bikes")
  end
  row.switch("hop", "Bunny hop", W and W.S.keys and "Hold its key for a higher hop, let go to jump" or
    "Flick the left stick from bottom to top")
  if cfg.hop then
    local kind = W and W.S.kind and W.S.kind.name
    row.slider(kind == "bicycle" and "hop_height_bicycle" or kind == "quad" and "hop_height_quad" or "hop_height",
      "Hop height", "How high a full hop goes")
  end
  row.switch("kickstart", "Kick to start", W and W.S.keys and
    "Hold the throttle: lean key forward, then back" or "Hold the throttle: left stick up, then down")
  if W and W.S.keys and not W.S.guide then row.label(W.keysSay()) end
end

PAGES.wheelie = {title = "Wheelies", draw = function()
  local auto = cfg.wheelie_auto  -- (nothing to balance: no difficulty, no flip, and the stick alone lifts the front)
  if not auto and
     row.slider("wheelie_difficulty", "Difficulty", "Now: " .. SET.LEVEL_NAME[cfg.wheelie_difficulty]) then
    SET.applyLevel()
  end
  row.slider(W and W.angleKey() or "balance_point", "Wheelie angle",
    (auto and "The angle it holds" or "How high the front rides") .. ". Over 35\u{B0} you lose speed")
  row.percent("wheelie_steering", "Wheelie steering", "How well you turn with the front up. 0: as in the game")
  if not auto then
    row.switch("loop_out", "Flip over when too far back", "Off: the front only drops, the bike never flips")
  end
  row.switch("wheelie_hold_speed", "Hold a medium speed", "A wheelie stays at one speed, to weave with")
  if cfg.wheelie_hold_speed then wheelieSpeed() end
  if not auto then
    row.switch("wheelie_assist", "Wheelie start assist", W and W.S.keys and
      "Always on when you ride on the keyboard" or "Full throttle + stick back lifts the front wheel")
  end
  row.switch("stoppie_assist", "Stoppie start assist", W and W.S.keys and
    "Always on when you ride on the keyboard" or "Hard brake + stick forward lifts the back wheel")
end}

PAGES.screen = {title = "Screen", draw = function()
  row.switch("balance_dial", "Balance dial", "The round dial in a wheelie")
  row.switch("wheelie_length", "Wheelie length", "Its metres and your best, as a wheelie ends")
  local units = row.pick("Speed in", {"km/h", "mph"}, cfg.units == "mph" and 2 or 1,
    "Everywhere the mod shows a speed")
  if units then SET.keep("units", units == 2 and "mph" or "kmh") end
end}

local OFF = "Everything is off: the game as it comes"
PAGES.options = {title = "Options", status = function() if not cfg.mod_on then return OFF, SUN end end,
  draw = function()
  if row.switch("mod_on", TAG, "The whole mod, on or off") then
    C.note(cfg.mod_on and TAG .. " ON" or TAG .. " OFF: the game as it comes")
  end
  if not cfg.mod_on then return end
  row.page("buttons", "Buttons", "Change the pad's buttons and the keyboard's keys")
  if row.sure("all", "Reset all settings", "Every setting back to the config file's value",
     "What you set in this menu will be lost") then
    SET.reset()
    if W then W.reset() end
    keys.bind()
    C.note(TAG .. ": every setting is back at its default")
  end
end}

for k, p in pairs(buttons.pages(M, function()
  SET.check()
  keys.bind()
  M.held()
end)) do PAGES[k] = p end

-- The first page, with how each part stands beside its name
local FIRST = {title = TAG, status = function()
  if not cfg.mod_on then return OFF, SUN end
  return status()
end, draw = function()
  if not cfg.mod_on then return row.page("options", "Options", "Turn the mod back on here", "Mod is off", "options") end
  tricks()
  row.page("screen", "Screen", "Balance dial, wheelie length, km/h or mph", cfg.units == "mph" and "mph" or "km/h",
    "screen")
  row.page("options", "Options", "Mod on or off, buttons, reset", nil, "options")
end}

-- ---- the window ----------------------------------------------------------------------------------------------------

-- To another page, the cursor on its top row
function M.go(name)
  if not PAGES[name] or name == page then return end
  from[name] = panel.hot
  page = name
  panel.to(1)
end
local function back()
  local was = page
  if not was then closing = true return end
  local up = PAGES[was].up
  if type(up) == "function" then up = up() end
  page = up and PAGES[up] and up or nil
  panel.to(from[was] or 1)
end

-- Are the menu's own buttons being pressed (all but its arrow down)? Then the arrow moves nothing in it.
local ARROW = {up = true, down = true, left = true, right = true}
local function combing()
  local pad, combo = C.pad(), cfg.menu_combo
  -- (R1 with an arrow opens the other Vice mods' menus: that arrow is not for this one either)
  if pad and pad.rb == true then return true end
  if not (pad and combo) then return false end
  local arrow = false
  for _, b in ipairs(combo) do
    if ARROW[b] then arrow = true elseif pad[b] ~= true then return false end
  end
  return arrow
end

function M.draw()
  if not C.menuOpen then return end
  if C.locked then return M.shut() end  -- (a stage of ViceRally's has begun)
  if page and page ~= "options" and not cfg.mod_on then page = nil panel.to(1) end
  local still = buttons.waits(C.now)
  local function how()
    local p = page and PAGES[page] or FIRST
    local says, color = p.status, nil
    if type(says) == "function" then says, color = says() end
    local title = p.title
    if type(title) == "function" then title = title() end
    return {title = title, status = says, status_color = color, home = page == nil, stage = false,
      still = still, mute = combing()}
  end
  panel.begin(how())
  if still then
    -- (Circle is a button like the others for the row that waits; Escape and Backspace end the wait)
    if buttons.on and not buttons.keys and panel.wantsOut() then buttons.stop(C.now) end
  elseif panel.wantsBack() then
    back()
    if closing then return M.shut() end
    panel.again(how())
  end
  for _ = 1, 6 do  -- (a row that leads to another page: that one is drawn in the same frame)
    local was = page
    local p = was and PAGES[was] or FIRST
    p.draw()
    if closing then return M.shut() end
    if page == was then break end
    panel.again(how())
  end
  local said, color
  local p = page and PAGES[page]
  if p and p.foot then said, color = p.foot() end
  C.drew = true
  panel.finish(said, color)
end

-- ---- opening and closing -------------------------------------------------------------------------------------------

local CAN = HAS.draw and vh.has("draw.text") and vh.has("draw.poly") and vh.has("key_pressed")

function M.shut()
  if not C.menuOpen then return end
  buttons.stop(C.now)
  C.menuOpen, closing, page = false, false, nil
end
local function show(name)
  C.menuOpen, closing, page, from = true, false, name, {}
  panel.open()
end

function M.toggle()
  if not CAN then return vh.notify(TAG .. ": this ViceHook can't draw its menu (needs 0.24 or newer)") end
  if C.rival then return end  -- (that mod has a menu of its own on these buttons)
  if C.menuOpen then return M.shut() end
  for by, name in pairs(C.staysOpen) do
    if C.menuOf(by) then return C.note("Close " .. name .. "'s menu first") end
  end
  if C.locked then return C.note("Not in a stage") end
  if C.paused or C.shy then return end  -- (not over the pause menu, the map or one of the game's hold menus)
  show()
end

-- From the pad: pad_menu's buttons held together for half a second open it, and close it again, once for each hold.
-- Closing it so, the combo's arrow works the open menu as well and moves the row under the cursor. So the settings
-- are noted as the first of the combo's buttons that work the menu goes down, before the menu sees it, and put back
-- when the combo closes the menu.
local HOLD_MS = 500
local WORKS = {up = true, down = true, left = true, right = true, a = true, b = true}
local since, done, kept
-- What is held in this moment was pressed for a row that waited: it is no combo until it is let go
function M.held() since, done, kept = nil, true, nil end
function M.combo(now)
  if buttons.waits(now) then return M.held() end
  local combo = cfg.menu_combo
  local pad = combo and not C.paused and C.pad() or nil
  local all, works = pad ~= nil, false
  if pad then
    for _, b in ipairs(combo) do
      all = all and pad[b] == true
      works = works or (pad[b] == true and WORKS[b] == true)
    end
  end
  if not (works or all) then kept = nil
  elseif C.menuOpen and not kept and not done then kept = SET.snapshot() end
  if not all then
    since, done = nil, false
    return
  end
  -- (with the phone out D-pad up is the phone's, whatever is held with it)
  if not C.menuOpen and pad.up and C.phoneOpen() then since, done = nil, true return end
  since = since or now
  if done or now - since < HOLD_MS then return end
  done = true
  local was = C.menuOpen and kept
  M.toggle()
  if was then SET.restore(was) end
  if was then SET.check() end
  kept = nil
end

function M.use(wheelies) W = wheelies end
function C.otherMenu() M.shut() end
-- The menu opened on a page, by the mod itself. False if it can't be now.
function M.open(name)
  if not CAN or C.menuOpen or C.paused or C.shy or not PAGES[name] then return false end
  if C.locked then return false end
  show(name)
  return true
end

keys.on("key_menu", "menu", M.toggle)
keys.pad("pad_menu", "menu")
function M.unload() M.shut() end

return M
