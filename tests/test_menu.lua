-- The menu: one short page with the tricks on it, and three behind it.
local H = dofile("tests/support/bikesim.lua")

local function open(opts)
  local w = H.sim(opts or {})
  w.step(10, 0)
  fake.press("F12")
  w.step(3, 0)
  return w
end
local ALL = {{}, {"Wheelie settings >"}, {"Screen >"}, {"Options >"}, {"Options >", "Buttons >"},
  {"Options >", "Buttons >", "Keyboard >"}}
local function to(w, name)
  fake.mouse_state = nil
  for _ = 1, 20 do
    if (w.hot() or ""):find(name, 1, true) then return true end
    w.key("DOWN")
  end
  error("no row " .. name)
end

test("the first page: the bike, its tricks, the places to go, and nothing of a car's", function()
  local w = open()
  local got = table.concat(w.rows(), "|")
  ok(got:find("Motorbike: akuma|Wheelies: You balance|Wheelie settings|Bunny hop", 1, true), got)
  for _, s in ipairs({"Hop height", "Kick to start", "Screen: km/h", "Options"}) do ok(got:find(s, 1, true), s .. ": " .. got) end
  for _, s in ipairs({"Cars", "Camera", "Rally", "Drag", "Aircraft", "Airboat", "Gears"}) do
    ok(not got:find(s, 1, true), "no " .. s .. ": " .. got)
  end
end)

test("looking through every page changes nothing, every page fits the screen, and every row says what it does", function()
  for _, kind in ipairs({"motorbike", "quad", "bicycle"}) do
    fake.reset()
    local w = open({kind = kind})
    for _, way in ipairs(ALL) do
      local name = kind .. ", " .. (way[#way] or "first")
      ok(w.go(table.unpack(way)), "to " .. name)
      fake.mouse_state = nil
      local first, n = w.hot(), 0
      repeat
        local foot = w.foot()
        ok(foot and #foot >= 6, name .. ", " .. tostring(w.hot()) .. ": " .. tostring(foot))
        for _, d in ipairs(fake.draws) do
          if d.kind == "text" and d.font >= 64 then
            ok(d.y + d.size <= 0.85, name .. ": too low: " .. d.text)
            ok(not d.text:find("%.%.$"), name .. ": cut short: " .. d.text)
          end
        end
        w.key("DOWN")
        n = n + 1
      until w.hot() == first or n > 30
      ok(n >= 2 and n <= 30, name .. ": rows: " .. n)
    end
    eq(w.store(), "", "nothing kept")
  end
end)

test("Back and Escape: the cursor is on the row that led there", function()
  local w = open()
  to(w, "Screen")
  w.key("RETURN")
  w.step(2, 0)
  ok(w.has("Balance dial"), "in")
  w.key("ESCAPE")
  w.step(2, 0)
  ok(w.hot():find("Screen", 1, true), "out, on its row: " .. tostring(w.hot()))
end)

test("Reset asks once, then puts everything back", function()
  local w = open({store = '{"menu":{"units":"mph","hop":false,"wheelie_difficulty":9}}'})
  ok(w.has("mph"), "as it was kept")
  ok(w.click("Reset all settings"), "pressed")
  ok(w.has("Sure? Press again") and w.store():find('"units":"mph"', 1, true), "asked; nothing lost yet")
  ok(w.click("Sure? Press again"), "pressed again")
  ok(not w.store():find('"menu"', 1, true), w.store())
  ok(fake.noted("every setting is back at its default"), "said")
end)

test("the wheelie angle is that of the bike he is on", function()
  for kind, key in pairs({motorbike = "balance_point", quad = "balance_point_quad", bicycle = "balance_point_bicycle"}) do
    fake.reset()
    local w = open({kind = kind})
    ok(w.go("Wheelie settings >"), kind .. ": the page")
    to(w, "Wheelie angle")
    w.key("RIGHT")
    local want = kind == "quad" and 31 or 33
    ok(w.store():find('"' .. key .. '":' .. want, 1, true), kind .. ": " .. w.store())
  end
end)

test("the automatic wheelie is one step to the side, and its settings leave out what it has no use for", function()
  local w = open()
  to(w, "Wheelies")
  w.key("LEFT")
  ok(w.has("Automatic") and w.has("Hold the stick back: it balances itself"), "picked")
  ok(w.store():find('"wheelie_auto":true', 1, true), "kept")
  ok(w.go("Wheelie settings >"), "its settings")
  ok(w.has("Wheelie angle") and w.has("Wheelie steering") and not w.has("medium speed") and not w.has("Wheelie speed"))
  for _, s in ipairs({"Difficulty", "Flip over", "Wheelie start assist"}) do ok(not w.has(s), "no " .. s) end
end)

test("the settings ViceWheelie 1.5.2 kept are taken over, under their new names", function()
  local w = open({store = '{"menu":{"hud":false,"readout":false,"wheelie_difficulty":8},"best":{"wheelie":50}}'})
  ok(not w.logged("unknown setting"), "nothing unknown")
  local kept = w.store()
  ok(kept:find('"balance_dial":false', 1, true) and kept:find('"wheelie_length":false', 1, true), kept)
  ok(kept:find('"wheelie_difficulty":8', 1, true) and kept:find('"wheelie":50', 1, true), "the rest as it was: " .. kept)
end)

test("config.lua has a line for every setting, and settings.lua the same starting value", function()
  local t = assert(load(H.SHIPPED or H.CONFIG))()
  local s = assert(io.open("mod/settings.lua")):read("a")
  local D = assert(load("return " .. s:match("M%.DEFAULTS = (%b{})")))()
  local n = 0
  for k, v in pairs(D) do
    if k ~= "balance_assist" and k ~= "balance_difficulty" and k ~= "key_menu" and k ~= "pad_menu" then
      n = n + 1
      ok(t[k] ~= nil, "config.lua has no " .. k)
      ok(type(v) == "table" or t[k] == v, k .. ": " .. tostring(t[k]) .. " and " .. tostring(v))
    end
  end
  ok(n > 30, "looked at " .. n)
end)

test("as it is shipped, R1 and the down arrow held open it, and the same shuts it", function()
  local DOWN = 1 << 12
  local w = H.sim({config = H.with({pad_menu = '"rb+down"', key_menu = '"F11"'})})
  fake.pad_state = {lx = 0, ly = 0}
  w.step(30, 0)
  fake.pad_state.rb = true
  w.step(3, 0)
  ok(w.st.hide & DOWN ~= 0, "the arrow is kept from the game with R1 held")
  fake.pad_state.down = true
  w.step(45, 0)
  ok(w.menuUp(), "open")
  fake.pad_state.rb, fake.pad_state.down = false, false
  w.step(5, 0)
  fake.pad_state.rb = true
  w.step(3, 0)
  fake.pad_state.down = true
  w.step(45, 0)
  ok(not w.menuUp(), "shut")
end)
