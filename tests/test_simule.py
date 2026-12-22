from lupa import LuaRuntime
L=LuaRuntime(unpack_returned_tuples=True)
L.execute('''
T,keys,pos=0,{}, {441.0,-981.9,30.7}
local n=100; ents={}
LOG=false
SEEN={}
BLIPS=0
Velora={Print=function(m) if LOG then print(m) end if m:find("Erreur") then ERR=m end end, DeleteEntity=function(i) ents[i]=nil end}
local F={GET_GAME_TIMER=function() return T end, PLAYER_PED_ID=function() return 1 end, PLAYER_ID=function() return 0 end,
 GET_HASH_KEY=function(s) local h=1 for i=1,#s do h=(h*31+s:byte(i))%1000003 end return h end,
 GET_ENTITY_COORDS=function(e) return pos[1],pos[2],pos[3] end,
 IS_CONTROL_PRESSED=function(_,id) return keys[id]==true end,
 NETWORK_IS_SESSION_ACTIVE=function() return false end, IS_PED_IN_ANY_VEHICLE=function() return false end,
 DOES_ENTITY_EXIST=function(i) return i==1 or ents[i]~=nil end, IS_ENTITY_DEAD=function() return false end,
 GET_ENTITY_MODEL=function(i) return ents[i] or 5 end, HAS_MODEL_LOADED=function() return true end,
 CREATE_PED=function(t,h) n=n+1; ents[n]=h; return n end, IS_SCREEN_FADED_IN=function() return true end, IS_MODEL_IN_CDIMAGE=function() return true end,
 ADD_BLIP_FOR_COORD=function() BLIPS=BLIPS+1; return 77 end, SET_BLIP_DISPLAY=function() return true end,
 ADD_TEXT_COMPONENT_SUBSTRING_PLAYER_NAME=function(s) SEEN[s]=true end}
Native=setmetatable({},{__index=function(_,k) return F[k] or function() return false end end})
io=nil
''')
script=open('A_COPIER_SUR_PS4/SENTINEL.lua',encoding='utf-8').read().replace(
    'import("main")', 'SENTINEL_TEST_IMPORT=import; import("main")')
L.execute(script)
L.execute('''
function run(k) for i=1,k do T=T+50; onFrame() end end
function press(id) keys[id]=true; run(1); keys[id]=nil; run(2) end
run(20)
keys[37]=true; keys[44]=true; run(1); keys[37]=nil; keys[44]=nil; run(3)
local menuSeen, startupSeen = false, false
for text in pairs(SEEN) do
  if text:find("SENTINEL  /", 1, true) then menuSeen = true end
  if text:find("lancé ! Appuie sur L1 + R1 pour ouvrir le menu.", 1, true) then startupSeen = true end
end
assert(menuSeen, "L1 + R1 did not open the menu")
assert(startupSeen, "startup notification missing")
''')
L.execute('''
local emergency = SENTINEL_TEST_IMPORT("missions.emergency")
emergency.start({ owner = "test", opts = {}, suspects = {} })
assert(BLIPS == 0, "accepting an emergency still creates a map blip")
''')
L.execute('''
press(177)
SEEN={}
keys[37]=true; run(1); keys[44]=true; run(1); keys[37]=nil; keys[44]=nil; run(3)
local l1First = false
for text in pairs(SEEN) do if text:find("SENTINEL  /", 1, true) then l1First = true end end
assert(l1First, "L1 then R1 did not open the menu")
press(177)
SEEN={}
keys[44]=true; run(1); keys[37]=true; run(1); keys[37]=nil; keys[44]=nil; run(3)
local r1First = false
for text in pairs(SEEN) do if text:find("SENTINEL  /", 1, true) then r1First = true end end
assert(r1First, "R1 then L1 did not open the menu")
press(177)
local c=0 for _ in pairs(ents) do c=c+1 end; print("PNJ", c)
press(175); press(176); run(3)  -- accueil
for _,p in ipairs({{448.4,-973.2,30.7},{440,-986,30.7},{452.6,-992.8,30.7},{438,-994,30.7},{443,-975.5,30.7},{459.6,-994.2,24.9},{468,-996,24.9},{454.6,-1017.4,28.4},{434,-981.9,30.7}}) do
  press(177); press(177); pos=p; run(3); press(175); run(5); for i=1,3 do press(173) end; press(177) end
pos={0,0,0}; run(40); c=0 for _ in pairs(ents) do c=c+1 end; print("PNJ apres depart", c)
onShutdown(); print("ERREUR", ERR)
''')
L.execute('''for _,t in ipairs({"ACCUEIL — MISSION ROW","COMMISSAIRE","BRIEFING","VESTIAIRE","BUREAUX","RADIO","CELLULES (registre)","INTERROGATOIRE (simulé)","VÉHICULES","ENTRÉE","SENTINEL  /  RECRUE"}) do
 local ok=false for s in pairs(SEEN) do if s:find(t,1,true) then ok=true end end print(ok,t) end''')
