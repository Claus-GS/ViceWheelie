-- ViceWheelie: starting values. The menu (F11, or R1 + D-pad down held) changes most of these too, and what you
-- change there is kept on top of this file ("Reset all settings" in the menu goes back to it). Save this file while
-- the game runs and the mod reloads. Leave a line out to get its default. Speeds are in metres per second (km/h
-- divided by 3.6), lengths in metres, angles in degrees.
return {
  mod_on = true,             -- the whole mod: false is the game as it comes (the menu's top switch)

  -- ==== STARTING THE ENGINE (motorbikes and quads) ===================================================================
  -- Hold the throttle and the kick's display comes up by the bike. Take the left stick to the top, then flick
  -- it to the bottom in one quick stroke. A bike you have been on starts with one kick; a new one takes one to three,
  -- and one that stalled takes one. On the keyboard the two lean keys are the lever: forward, then back, within half a
  -- second.
  -- The brake walks the bike backwards meanwhile, without a kick.
  kickstart = true,          -- false: every bike starts by itself, as the game has it

  -- ==== WHEELIES, STOPPIES AND THE BUNNY HOP =======================================================================
  wheelies = true,           -- false: no balance wheelies, no assists and no dial: the game's own wheelie
  -- Wheelies and stoppies. Throttle with the left stick pulled back brings the front up, and a small round dial
  -- shows beside the bike. Keep its needle on the green spot: the throttle lifts the nose, the brake brings it down
  -- (the save when it is going over), and the stick trims it (back = up, forward = down). The spot goes up the dial
  -- with the speed, and the needle gets livelier the longer the wheelie lasts. A stoppie is the same the other way
  -- round: the brake with the stick pushed forward.
  wheelie_auto = false,      -- true: the wheelie balances itself (the menu's "Automatic"). Hold the stick back on a
                             -- little throttle and the front comes up to the wheelie angle (balance_point) and
                             -- stays there; the throttle and the brake only set the speed. Let the stick go and it
                             -- comes down. No dial. A stoppie the same way, on the brake with the stick forward.
                             -- false: you balance it, on the dial, with the settings below
  wheelie_assist = true,     -- full throttle and the stick pulled back bring the front up by themselves (the
                             -- menu's "Wheelie start assist"). false: you get it up, the dial takes it from there
  stoppie_assist = true,     -- a hard brake with the stick pushed forward lifts the back wheel ("Stoppie start
                             -- assist")
  wheelie_difficulty = 5,    -- how hard a wheelie is to keep, 1 to 10 (the menu's slider). 1: it holds itself on the
                             -- throttle. 5: the mod forgives a little. 10: all yours, and the needle is lively.
                             -- (Under it are balance_assist, 0 to 100 % of the balancing done for you, and
                             -- balance_difficulty, 0.3 to 2.5, how lively the needle is: write either here to
                             -- set it yourself. The menu's slider, once moved, sets both again.)
  wheelie_steering = 1,      -- how much the bike or the quad is helped round a bend while its front is up (the menu's
                             -- "Wheelie steering", 0 to 2). 1: about twice the turn the game gives a motorbike on its
                             -- back wheel, and a quad, that didn't turn at all, turns too (a little less). 0: the
                             -- game's own.
                             -- Only in a wheelie the mod carries: on all wheels nothing is changed
  wheelie_hold_speed = false,  -- true: a wheelie is held at one speed, wheelie_speed, to get through traffic with (the
                             -- menu's "Hold a medium speed"). The throttle then only balances the bike; the brake
                             -- still slows it. Only in a wheelie the mod carries
  wheelie_speed = 60,        -- that speed, km/h (30 to 120)
  balance_point = 32,        -- how high the front rides (the menu's "Wheelie angle", 20 to 60): the angle at the
                             -- middle of a motorbike's dial (degrees nose up). The dial runs from a low wheelie to
                             -- a steep one about it (14 to 50 degrees at 32), and where on it the bike rides is
                             -- the green spot's doing: low when slow, higher when fast. (Steeper is slower: in the
                             -- game a bike with its nose over 35 degrees has half its drive, over 45 next to none.
                             -- wheelie_hold_speed helps it along a little.)
  balance_point_bicycle = 32,
  balance_point_quad = 30,
  loop_out = true,           -- the needle off the back end loops the bike out over its back wheel ("Flip over
                             -- when too far back"). false: it only drops the front back down
  soft_set_down = true,      -- the front comes back down gently when a wheelie ends, not slapped down

  -- Bunny hop: flick the left stick from its bottom straight to its top. Just after leaving a ramp's lip too, for a
  -- higher jump. Not in a wheelie or a stoppie, nor on the brake: the stick has other work there.
  hop = true,                -- false: no bunny hop
  hop_flick = true,          -- false: not on the stick, only on a button or a key set below
  pad_hop = "",              -- a button too, if you want one, e.g. "rs" for R3: hold it to preload and let go to pop
                             -- (a longer preload hops higher), from a wheelie as well. On a bike ViceWheelie.asi
                             -- then keeps it from the game (without it R3 also looks behind)
  pad_hop_bicycle = "",      -- and on bicycles
  key_hop = "B",             -- the keyboard's hop: held and let go the same way. "" for none
  hop_height = 1.1,          -- the highest hop on a motorbike (metres, 0.2 to 2.5)
  hop_height_bicycle = 1.0,
  hop_height_quad = 0.7,

  -- Riding on the keyboard: two keys lean the rider, as the stick does. Throttle + back brings the front up, brake +
  -- forward the back; then hold the throttle (a stoppie: the brake) and keep the needle on the green with these two.
  -- Several keys: "Z, NUMPAD5". Pick keys the game doesn't use. Either one "": no balance wheelie on the keyboard,
  -- only the game's own with the dial as a guide.
  key_lean_back = "Z",
  key_lean_forward = "T",
  invert_stick = false,      -- true if pulling the stick back pushes the front down instead (a pad read the other
                             -- way up)

  -- ==== WHAT IS SHOWN ===============================================================================================
  units = "kmh",             -- or "mph"
  balance_dial = true,       -- the balance dial ("Balance dial")
  wheelie_length = true,     -- when a wheelie is over, its length and the longest so far, under where the dial
                             -- was ("Wheelie length")
  dial_x = 0.61,             -- where the dial sits: its middle, 0 to 1 across the screen
  dial_y = 0.58,             -- and down it (just right of the bike, so the eyes stay on the wheelie)
  dial_back = false,         -- true puts a dark disc behind the dial (easier to read over bright ground)
  dial_scale = 1.0,

  -- ==== KEYS AND BUTTONS ============================================================================================
  -- The menu's Buttons page changes them too: press a row there, then the new button or key. ("" for none)
  key_menu = "F11",          -- opens the menu (beside ViceDriftCam, which has F11 for its cameras: F2)
  pad_menu = "rb+down",      -- on the pad: R1 and D-pad down held together for half a second open and close the menu.
                             -- Other buttons with + between them (ls+rs: both sticks clicked in)

  -- ==== VEHICLES ====================================================================================================
  -- By their spawn-list names (ViceHook.log names each one you get in)
  skip_models = {            -- these the whole mod leaves alone
    -- "bus", "faggio",
  },
  car_models = {             -- a car the mod isn't sure of, or took for a bike: the key, and never the kick
    -- "newbuggy",
  },
  bike_models = {            -- a motorbike it doesn't know: the kick, and never the key. (One it doesn't know is also
    -- "newbike",            -- found by the way it leans into turns, a few corners in)
  },
  quad_models = {            -- quads it doesn't know
    -- "newquad",
  },
  unknown_models = true,     -- false: vehicles ViceHook's lists don't name are left alone

  -- ==== FOR REPORTS =================================================================================================
  record = false,            -- true: each wheelie and hop goes to bikelog-<model>.csv beside this file
  debug = false,             -- true: what the bike side sees, each tenth of a second, in ViceHook.log
}
