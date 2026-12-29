-- ViceWheelie: wheelies and stoppies with a balance dial or balanced by themselves, a bunny hop and a kickstart for
-- motorbikes, quads and bicycles, for GTA VI story mode (MIT licence).
--
-- How it is put together:
--   settings.lua  every setting, one table for all of them
--   core.lua      what the player is on, who may turn its engine off, the one word to ViceWheelie.asi, and when to
--                 keep off the screen
--   beside.lua    the other Vice mods: whose menu is open, and when to rest
--   wheelie.lua   the wheelies, the hop and the kick
--   menu.lua      the menu (buttons.lua: its pages for the buttons and the keys)
--   keys.lua      the keys and the buttons, bound and said in one place
-- A part that fails is stopped, gives back what it held and is said to be off.
--
-- A ViceHook Lua mod (it runs under ViceLua or ViceMenu), with a small native plugin, ViceWheelie.asi.
local C = require("core")
local SET = require("settings")
local keys = require("keys")
local buttons = require("buttons")
local cfg, try = SET.cfg, C.try
local TAG = C.TAG

-- The parts, in the order of a frame.
local PARTS = {{file = "wheelie", what = "the bike side"}}

local menu
local function off(part, err)
  if part.mod then pcall(part.mod.stop) end
  part.mod, part.failed = nil, true
  vh.log(string.format("%s: %s stopped after an error: %s", TAG, part.what, tostring(err)))
  C.note(string.format("%s: %s stopped after an error (see ViceHook.log)", TAG, part.what))
end

for _, part in ipairs(PARTS) do
  local ok, mod = pcall(require, part.file)
  if ok and type(mod) == "table" and type(mod.frame) == "function" then part.mod = mod else off(part, mod) end
end
menu = require("menu")
local beside = require("beside")
local function tellMenu() menu.use(PARTS[1].mod) end
tellMenu()
keys.bind()
-- F11 is ViceDriftCam's camera key as well: beside it this menu is on F2, unless another key was picked for it
beside.onDriftCam = function(on)
  if on and cfg.key_menu == "F11" then
    cfg.key_menu = "F2"
    C.note(TAG .. ": its menu is on F2 beside ViceDriftCam, which has F11")
  elseif not on and cfg.key_menu == "F2" then
    cfg.key_menu = "F11"
  end
  keys.bind()
end

-- Switched off in its menu the mod does nothing at all. Once in a run it says so, the first time the player is then
-- seen getting into something: a slip of the thumb turns it off, and nothing else would ever say why nothing works.
local foot, looked, said = false, -1e9, false
local function offNote(now)
  if cfg.mod_on then foot = false return end
  if said or now - looked < 1000 then return end
  looked = now
  local me = try("PLAYER::PLAYER_PED_ID")
  local car = me and try("PED::GET_VEHICLE_PED_IS_USING", me, false)
  if not car or car == 0 then foot = true return end
  if not foot then return end  -- (in it already as the mod went off: he has just been told)
  said = true
  local with = C.opener()
  C.note(TAG .. " is switched off" .. (with and ": " .. with .. " opens its menu" or ""))
end

-- ViceUnleashed is there: everything is given back, once, and nothing is done or said from then on but the one line
-- that says so.
local resting = false
local function rests(now)
  if not resting then
    resting = true
    for _, part in ipairs(PARTS) do if part.mod then pcall(part.mod.stop) end end
    menu.shut()
    C.menuTold(true)
    keys.free()
    C.hide, C.arrowHide, C.arrowWait, C.drive, C.capHide = {}, 0, 0, nil, nil
  end
  C.drawNote(now)
  C.finish(now)
end

local failed = false
local function frame()
  local now = vh.ticks()
  C.begin(now)
  beside.frame(now)
  if C.rival then return rests(now) end
  buttons.tick(now)
  menu.combo(now)
  if not C.paused then offNote(now) end
  for _, part in ipairs(PARTS) do
    if part.mod then
      local ok, err = pcall(part.mod.frame, now)
      if not ok then
        off(part, err)
        tellMenu()
      end
    end
  end
  if C.paused or C.shy then menu.shut() end
  menu.draw()
  C.menuTold()
  C.drawNote(now)
  C.finish(now)
end

vh.on_frame(function()
  if failed then return end
  local ok, err = pcall(frame)
  if ok then return end
  failed = true
  for _, part in ipairs(PARTS) do if part.mod then pcall(part.mod.stop) end end
  pcall(menu.shut)
  pcall(C.menuTold, true)
  C.stopped = true
  vh.log(TAG .. ": stopped after an error: " .. tostring(err))
  vh.notify(TAG .. " stopped after an error (see ViceHook.log). Save config.lua to start it again.")
end)

vh.on_unload(function()
  for _, part in ipairs(PARTS) do if part.mod then pcall(part.mod.unload or part.mod.stop) end end
  pcall(menu.unload)
  pcall(C.menuTold, true)
  pcall(keys.free)
end)

-- What the mod is doing, for other mods and the offline tests: a copy, so nothing can change it from outside.
-- (the names ViceShift, ViceRally and ViceManual go by are "kick" and "wheelie")
vh.exports.state = function()
  local W = PARTS[1].mod
  local t = W and W.state() or {}
  local v = W and W.S.car and C.nowOn(W.S.car)
  t.version, t.vehicle, t.sure, t.menu = C.VERSION, v and v.name, v and v.sure, C.menuOpen
  t.drew, t.stopped, t.aside = C.drewLast == true, C.stopped, C.rival
  t.note, t.noteAt = C.said and C.said.text, C.said and C.said.at
  t.staging, t.locked = C.staging, C.locked
  t.bike = W and W.state()
  return t
end

vh.log(string.format("%s %s loaded: hop %s, kickstart %s, menu on %s", TAG, C.VERSION, cfg.hop and "on" or "off",
  cfg.kickstart and "on" or "off", C.opener() or "nothing"))
