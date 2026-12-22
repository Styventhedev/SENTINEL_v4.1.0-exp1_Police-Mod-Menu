-- SENTINEL : GTA V PS4, architecture multi-menu expérimentale.
-- Compatibilité réelle à valider avec les API documentées de chaque hôte.
-- Fichier autonome généré à partir de src/. Modifie src/, pas ce fichier.
local modules, loaded = {}, {}
local function import(name)
    if loaded[name] == nil then
        local factory = modules[name]
        if not factory then error("module inconnu : " .. tostring(name)) end
        loaded[name] = false
        loaded[name] = factory(import)
    elseif loaded[name] == false then error("import circulaire : " .. name) end
    return loaded[name]
end

modules["config"] = function(import)
-- config.lua : tous les réglages du projet. Aucune native ici.
local C = {
    version = "4.1.0-exp1",

    -- Politique de contexte : autorise les environnements réseau privés compatibles.
    -- Cela ne crée aucune synchronisation réseau à elle seule.
    runtime = { allowNetwork = false },
    name = "SENTINEL",

    input = { holdL1Ms = 150, repeatDelayMs = 380, repeatMs = 110 },

    -- Réglages modifiables dans le menu (sauvegardés si le stockage fonctionne)
    options = {
        hud = true,           -- bandeau de service en bas de l'écran
        shield = true,        -- pas d'étoiles / police neutre pendant le service
        autoEnter = true,     -- monter directement dans le véhicule de service
        sound = true,         -- petit son d'interface
        doors = true,         -- déverrouiller les portes de Mission Row
        fleePercent = 18,     -- chance qu'un conducteur contrôlé prenne la fuite
        eventSeconds = 75,    -- délai moyen entre deux événements de patrouille
    },

    spawn = { loadTimeoutMs = 8000, tries = 10, maxEntities = 26 },
    clean = { farDistance = 90.0, maxAgeMs = 90000, retryMs = 500, warnTries = 20 },
    maxErrors = 5,

    ranks = {
        { name = "Recrue",     xp = 0,    units = 1 },
        { name = "Officier",   xp = 500,  units = 1 },
        { name = "Sergent",    xp = 1500, units = 2 },
        { name = "Lieutenant", xp = 3500, units = 3 },
    },

    -- rank = grade minimum (1 à 4)
    vehicles = {
        { model = "police",    label = "Police Cruiser (Stanier)",  rank = 1 },
        { model = "sheriff",   label = "Sheriff Cruiser",           rank = 1 },
        { model = "police2",   label = "Police Buffalo",            rank = 2 },
        { model = "policeb",   label = "Moto de police",            rank = 2 },
        { model = "sheriff2",  label = "Sheriff SUV",               rank = 2 },
        { model = "police3",   label = "Police Interceptor",        rank = 3 },
        { model = "police4",   label = "Cruiser banalisé",          rank = 3 },
        { model = "policet",   label = "Fourgon de transport",      rank = 3 },
        { model = "fbi",       label = "FIB Buffalo",               rank = 4 },
        { model = "fbi2",      label = "FIB Granger",               rank = 4 },
        { model = "riot",      label = "Fourgon anti-émeute",       rank = 4 },
    },

    -- Armes prêtées pendant le service, reprises seulement si on les a données
    equipment = {
        { "WEAPON_NIGHTSTICK", 1 }, { "WEAPON_STUNGUN", 1 },
        { "WEAPON_FLASHLIGHT", 1 }, { "WEAPON_PISTOL", 90 },
    },

    units = {
        patrol  = { label = "Patrouille LSPD", vehicle = "police",   ped = "s_m_y_cop_01",     rank = 1, weapon = "WEAPON_PISTOL" },
        sheriff = { label = "Unité du shérif", vehicle = "sheriff2", ped = "s_m_y_sheriff_01", rank = 2, weapon = "WEAPON_PISTOL" },
        swat    = { label = "Équipe tactique", vehicle = "riot",     ped = "s_m_y_swat_01",    rank = 4, weapon = "WEAPON_CARBINERIFLE" },
    },
    backupCooldownMs = 40000,

    civilCars = { "asea", "premier", "fugitive", "tailgater", "buffalo", "primo", "stanier", "washington" },
    civilPeds = { "a_m_y_business_01", "a_m_m_skater_01", "a_m_y_downtown_01", "a_f_y_business_01", "a_m_m_eastsa_01" },
    thugPeds  = { "g_m_y_lost_01", "g_m_y_ballaeast_01", "g_m_y_mexgoon_01", "g_m_y_salvagoon_01" },

    policeModels = { "police", "police2", "police3", "police4", "policeb", "policet", "sheriff",
        "sheriff2", "fbi", "fbi2", "riot", "pranger", "ambulance", "firetruk" },

    drive = {
        normal = 786603,      -- respecte le trafic (valeur déjà utilisée en v1.1)
        rushed = 1074528293,  -- pressé, évite le trafic
        reckless = 786468,    -- évite tout, ignore les feux
        missionFlee = 8,      -- TASK_VEHICLE_MISSION : fuir la cible
    },

    pursuit = { escapeDistance = 380.0, escapeMs = 15000, stopSpeed = 2.0, stopMs = 3500,
        suspectSpeed = 34.0, wearMs = 150000 },

    xp = { traffic = 80, trafficWrong = 20, pursuit = 180, emergency = 150, patrolTick = 40,
        custody = 50, dead = 0.4, failed = 5 },
    money = { traffic = 120, pursuit = 400, emergency = 300, patrolTick = 60, custody = 100 },

    -- Positions extérieures connues du jeu (z approximatif, corrigé au sol à la création)
    stations = {
        { "Mission Row",    425.1,  -979.5,  30.7 }, { "Vespucci", -1108.4, -845.8, 19.3 },
        { "Davis",          360.9, -1584.0,  29.3 }, { "Vinewood",   638.5,    1.7, 82.8 },
        { "La Mesa",        826.8, -1290.0,  28.2 }, { "Sandy Shores", 1853.2, 3686.6, 34.3 },
        { "Paleto Bay",    -448.0,  6012.0,  31.7 },
    },
    headquarters = { stationIndex = 1, accessRadius = 3.8 },
    places = {
        { "Legion Square",       195.2,  -933.8, 30.7 }, { "Strawberry",         24.5, -1352.0, 29.3 },
        { "Davis, Grove Street", 105.0, -1940.0, 20.8 }, { "Aéroport",        -1037.0, -2737.0, 20.2 },
        { "Hôpital Pillbox",     298.0,  -584.0, 43.3 }, { "Vespucci Beach",  -1223.0, -1491.0,  4.4 },
        { "Jetée de Del Perro", -1850.0, -1231.0, 13.0 }, { "Pacific Standard", 229.0,   214.0, 105.6 },
        { "Vanilla Unicorn",     129.0, -1299.0, 29.2 }, { "Vespucci Canals", -1222.9,  -902.0, 12.2 },
        { "Sandy Shores",       1965.0,  3738.0, 32.3 }, { "Paleto Bay",       -113.0,  6462.0, 31.5 },
        { "Davis, station LTD",  -53.0, -1757.0, 29.4 }, { "Mirror Park",      1157.0,  -326.0, 69.2 },
    },
    emergencyLimitMs = 420000,
    save = { paths = { "/data/SENTINEL/", "/data/", "/data/Velora/lua/", "/data/Velora/" }, file = "SENTINEL" },
}
return C

end

modules["core.natives"] = function(import)
-- core/natives.lua : couche d'adaptation entre SENTINEL et le mod menu hôte.
-- Les opérations dépendantes du menu hôte passent par SENTINEL_HOST.
-- Contrat optionnel : SENTINEL_HOST = {
--   id = "nom_hote", version = "...", native(name), print(text), deleteEntity(id),
--   capabilities = { networkSessions = false },
--   now(), registerFrame(fn), registerShutdown(fn)
-- }.
-- Les signatures doivent être confirmées par la documentation de chaque menu.
local N = { warned = {}, found = {}, failed = {} }

------------------------------------------------------------ Hôte / adaptateur
local function host()
    if type(SENTINEL_HOST) == "table" then return SENTINEL_HOST end
    return nil
end

function N.hostInfo()
    local h = host()
    if not h then return { id = "legacy", adapter = false } end
    return { id = tostring(h.id or "custom"), version = tostring(h.version or "unknown"), adapter = true }
end

function N.log(msg)
    local h = host()
    local fn = h and h.print
    if type(fn) == "function" then
        pcall(fn, "[SENTINEL] " .. tostring(msg)); return
    end
    if Velora and type(Velora.Print) == "function" then
        pcall(Velora.Print, "[SENTINEL] " .. tostring(msg))
    end
end

function N.logOnce(key, msg)
    if not N.warned[key] then N.warned[key] = true; N.log(msg) end
end

function N.canDelete()
    local h = host()
    return (h and type(h.deleteEntity) == "function")
        or (Velora ~= nil and type(Velora.DeleteEntity) == "function")
end

function N.deleteEntity(id)
    local h = host()
    local fn = h and h.deleteEntity or (Velora and Velora.DeleteEntity)
    if type(fn) ~= "function" then return false end
    local ok, err = pcall(fn, id)
    if not ok then N.logOnce("delete", "Suppression d'entité : " .. tostring(err)) end
    return ok
end

------------------------------------------------------------ Natives GTA V
function N.resolve(name)
    local h = host()
    if h and type(h.native) == "function" then
        local ok, f = pcall(h.native, name)
        if ok and type(f) == "function" then return f end
    end
    if Native ~= nil then
        local ok, f = pcall(function() return Native[name] end)
        if ok and type(f) == "function" then return f end
    end
end

function N.has(name)
    if N.found[name] then return true end
    local f = N.resolve(name)
    if f then N.found[name] = f; return true end
    return false
end

-- Renvoie ok, puis les valeurs. Une native qui lève 3 erreurs de suite est coupée.
function N.call(name, ...)
    if not N.has(name) or (N.failed[name] or 0) >= 3 then return false end
    local ok, a, b, c = pcall(N.found[name], ...)
    if not ok then
        N.failed[name] = (N.failed[name] or 0) + 1
        N.logOnce(name, "Erreur " .. name .. " : " .. tostring(a))
        return false
    end
    N.failed[name] = nil
    return true, a, b, c
end

function N.get(name, ...)
    local ok, a, b, c = N.call(name, ...)
    if ok then return a, b, c end
end

function N.yes(v) return v == true or (type(v) == "number" and v ~= 0) end
function N.flag(name, ...) return N.yes(N.get(name, ...)) end

function N.id(name, ...)                      -- identifiant valide, ou nil
    local v = N.get(name, ...)
    if type(v) == "number" and v ~= 0 and v ~= -1 then return v end
end

function N.num(name, ...)
    local v = N.get(name, ...)
    if type(v) == "number" then return v end
end

function N.str(name, ...)
    local v = N.get(name, ...)
    if type(v) == "string" and v ~= "" then return v end
end

------------------------------------------------------------ Conversions
function N.F(x) return x + 0.0 end           -- flottant explicite (Lua 5.3+)
function N.I(x) return math.floor(x + 0.5) end

function N.vector(v, y, z)                   -- accepte x,y,z / table.x / tableau
    if type(v) == "number" then
        if type(y) == "number" and type(z) == "number" then return v + 0.0, y + 0.0, z + 0.0 end
        return nil
    end
    if v == nil then return nil end
    local ok, a, b, c = pcall(function() return v.x or v[1], v.y or v[2], v.z or v[3] end)
    if ok and type(a) == "number" and type(b) == "number" and type(c) == "number" then
        return a + 0.0, b + 0.0, c + 0.0
    end
end

function N.coords(e) return N.vector(N.get("GET_ENTITY_COORDS", e, false)) end

function N.offset(e, x, y, z)
    return N.vector(N.get("GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", e, x + 0.0, y + 0.0, z + 0.0))
end

local hashes = {}
function N.hash(name)
    if not hashes[name] then
        local h = N.get("GET_HASH_KEY", name)
        if type(h) ~= "number" or h == 0 then return nil end
        hashes[name] = h
    end
    return hashes[name]
end

function N.sameHash(a, b)                    -- compare signé / non signé
    return type(a) == "number" and type(b) == "number" and a % 4294967296 == b % 4294967296
end

------------------------------------------------------------ Diagnostic par fonctionnalité
-- Sans "Noyau", le script se désactive. Les autres groupes ne coupent que leur fonction.
N.groups = {
    { "Noyau", true, { "PLAYER_PED_ID", "GET_GAME_TIMER", "GET_HASH_KEY", "GET_ENTITY_COORDS",
        "GET_ENTITY_HEADING", "GET_ENTITY_MODEL", "DOES_ENTITY_EXIST", "IS_ENTITY_DEAD",
        "GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "IS_PED_IN_ANY_VEHICLE",
        "BEGIN_TEXT_COMMAND_DISPLAY_TEXT", "ADD_TEXT_COMPONENT_SUBSTRING_PLAYER_NAME",
        "END_TEXT_COMMAND_DISPLAY_TEXT" } },
    { "Création", false, { "REQUEST_MODEL", "HAS_MODEL_LOADED", "SET_MODEL_AS_NO_LONGER_NEEDED",
        "SET_ENTITY_AS_MISSION_ENTITY", "CREATE_VEHICLE", "CREATE_PED", "CREATE_PED_INSIDE_VEHICLE" } },
    { "Menu graphique", false, { "DRAW_RECT", "SET_TEXT_FONT", "SET_TEXT_SCALE", "SET_TEXT_COLOUR",
        "SET_TEXT_CENTRE", "SET_TEXT_OUTLINE", "SET_TEXT_WRAP", "SET_TEXT_RIGHT_JUSTIFY",
        "DISABLE_CONTROL_ACTION" } },
    { "Carte", false, { "ADD_BLIP_FOR_COORD", "ADD_BLIP_FOR_ENTITY", "DOES_BLIP_EXIST", "SET_BLIP_SPRITE",
        "SET_BLIP_COLOUR", "SET_BLIP_ROUTE", "SET_BLIP_ROUTE_COLOUR", "SET_BLIP_COORDS", "SET_BLIP_DISPLAY",
        "SET_NEW_WAYPOINT", "SET_WAYPOINT_OFF" } },
    { "Trafic", false, { "GET_CLOSEST_VEHICLE", "GET_PED_IN_VEHICLE_SEAT", "GET_VEHICLE_PED_IS_IN",
        "IS_VEHICLE_SEAT_FREE", "IS_POINT_ON_ROAD", "IS_THIS_MODEL_A_CAR", "GET_ENTITY_SPEED",
        "GET_VEHICLE_NUMBER_PLATE_TEXT", "GET_DISPLAY_NAME_FROM_VEHICLE_MODEL", "IS_VEHICLE_DRIVEABLE" } },
    { "Conduite des PNJ", false, { "TASK_VEHICLE_DRIVE_WANDER", "TASK_VEHICLE_TEMP_ACTION",
        "TASK_VEHICLE_MISSION_PED_TARGET", "TASK_VEHICLE_CHASE", "TASK_VEHICLE_FOLLOW",
        "TASK_VEHICLE_DRIVE_TO_COORD", "SET_VEHICLE_ENGINE_ON", "SET_VEHICLE_ON_GROUND_PROPERLY",
        "SET_VEHICLE_TYRE_BURST" } },
    { "Comportement des PNJ", false, { "TASK_LEAVE_VEHICLE", "TASK_HANDS_UP", "TASK_SMART_FLEE_PED",
        "TASK_COMBAT_PED", "TASK_GO_TO_ENTITY", "TASK_WANDER_STANDARD",
        "SET_ENABLE_HANDCUFFS", "SET_PED_INTO_VEHICLE", "SET_BLOCKING_OF_NON_TEMPORARY_EVENTS",
        "SET_PED_KEEP_TASK", "SET_PED_RELATIONSHIP_GROUP_HASH", "SET_PED_ACCURACY", "IS_PED_IN_VEHICLE",
        "IS_PED_MALE", "IS_PED_RAGDOLL", "IS_PED_BEING_STUNNED", "GET_ENTITY_HEALTH",
        "IS_PLAYER_FREE_AIMING_AT_ENTITY" } },
    { "Équipement et étoiles", false, { "PLAYER_ID", "GIVE_WEAPON_TO_PED", "HAS_PED_GOT_WEAPON",
        "REMOVE_WEAPON_FROM_PED", "SET_MAX_WANTED_LEVEL", "GET_MAX_WANTED_LEVEL",
        "SET_POLICE_IGNORE_PLAYER", "CLEAR_PLAYER_WANTED_LEVEL" } },
    { "Véhicule de service", false, { "SET_VEHICLE_SIREN", "SET_VEHICLE_HAS_MUTED_SIRENS",
        "SET_VEHICLE_FIXED" } },
    { "Contexte du jeu", false, { "GET_MISSION_FLAG", "IS_CUTSCENE_ACTIVE", "IS_PLAYER_SWITCH_IN_PROGRESS",
        "IS_SCREEN_FADED_IN", "IS_PAUSE_MENU_ACTIVE", "PLAY_SOUND_FRONTEND" } },
}

function N.anyOf(...)
    for _, n in ipairs({ ... }) do if N.has(n) then return true end end
    return false
end

function N.diagnose()
    N.report, N.ready = {}, true
    for _, g in ipairs(N.groups) do
        local missing = {}
        for _, n in ipairs(g[3]) do if not N.has(n) then missing[#missing + 1] = n end end
        if g[1] == "Noyau" then
            if not N.anyOf("IS_CONTROL_PRESSED", "IS_DISABLED_CONTROL_PRESSED") then
                missing[#missing + 1] = "IS_(DISABLED_)CONTROL_PRESSED"
            end
        elseif g[1] == "Création" and not N.canDelete() then
            missing[#missing + 1] = "deleteEntity (hôte)"
        end
        N.report[#N.report + 1] = { name = g[1], total = #g[3], missing = missing }
        N.log(string.format("%s : %s", g[1],
            #missing == 0 and "OK" or ("ABSENT " .. table.concat(missing, ", "))))
        if g[2] and #missing > 0 then N.ready = false end
        if g[1] == "Création" then N.canSpawn = #missing == 0 end
    end
    return N.ready
end

return N

end

modules["core.input"] = function(import)
-- core/input.lua : manette. Fronts calculés ici, sans dépendre de *_JUST_PRESSED.
local C, N = import("config"), import("core.natives")
local I = { state = {} }

local BUTTONS = {
    up = { 172, 188 }, down = { 173, 187 }, left = { 174, 189 }, right = { 175, 190 },
    accept = { 176, 201 }, back = { 177, 202 },     l1 = { 37, 205 }, r1 = { 44, 206 },
}
local REPEAT = { up = true, down = true, left = true, right = true }
-- Actions du jeu coupées quand le menu est ouvert (la conduite et la caméra restent actives)
local MENU_BLOCK = { 19, 20, 21, 22, 27, 44, 45, 46, 51, 52, 73, 74, 80, 85, 140, 141, 142, 143, 172, 173, 174, 175, 176, 177, 206 }

local function down(ids)
    for _, id in ipairs(ids) do
        if N.flag("IS_CONTROL_PRESSED", 0, id) or N.flag("IS_DISABLED_CONTROL_PRESSED", 0, id) then return true end
    end
    return false
end

function I.block(list)
    for _, id in ipairs(list) do N.call("DISABLE_CONTROL_ACTION", 0, id, true) end
end

function I.reset() I.state = {}; I.wait = true end

function I.update(now, menuOpen)
    local any = false
    for name, ids in pairs(BUTTONS) do
        local s = I.state[name]
        if not s then s = {}; I.state[name] = s end
        local d = down(ids)
        any = any or d
        s.hit = false
        if d and not s.down then
            s.hit, s.since, s.next = true, now, now + C.input.repeatDelayMs
        elseif d and REPEAT[name] and menuOpen and now >= s.next then
            s.hit, s.next = true, now + C.input.repeatMs
        end
        s.down = d
    end
    -- après une ouverture ou une réinitialisation : tout relâcher d'abord
    if I.wait then
        if any then for _, s in pairs(I.state) do s.hit = false end else I.wait = false end
    end
    if menuOpen then I.block(MENU_BLOCK)
    elseif I.state.l1.down then I.block({ 44, 52, 85, 206 }) end
end

function I.hit(name)
    local s = I.state[name]
    if s and s.hit then s.hit = false; return true end   -- un appui = une seule action
    return false
end

function I.menuCombo(now)
    local l1, r1 = I.state.l1, I.state.r1
    return l1 and l1.down and r1 and r1.down and now - l1.since >= C.input.holdL1Ms
end

return I

end

modules["core.ui"] = function(import)
-- core/ui.lua : dessin. Si DRAW_RECT manque, tout reste lisible en texte avec contour.
local C, N = import("config"), import("core.natives")
local U = { queue = {}, now = 0 }

U.color = {
    white = { 255, 255, 255, 255 }, grey = { 155, 160, 170, 255 }, black = { 8, 10, 14, 255 },
    blue = { 155, 70, 255, 255 }, navy = { 24, 10, 42, 245 }, red = { 225, 50, 60, 255 },
    gold = { 240, 200, 80, 255 }, green = { 90, 205, 120, 255 }, panel = { 6, 9, 15, 205 },
}

function U.rect(x, y, w, h, c)               -- x,y = coin haut gauche
    N.call("DRAW_RECT", x + w / 2, y + h / 2, w + 0.0, h + 0.0, c[1], c[2], c[3], c[4], false)
end

-- Une composante de texte GTA est limitée à 99 octets : découpe sans casser l'UTF-8.
local function chunks(s)
    local out = {}
    while #s > 0 and #out < 4 do
        local n = math.min(#s, 96)
        while n < #s and n > 1 do
            local b = s:byte(n + 1)
            if b >= 128 and b < 192 then n = n - 1 else break end
        end
        out[#out + 1] = s:sub(1, n)
        s = s:sub(n + 1)
    end
    return out
end

function U.text(s, x, y, scale, c, o)
    o = o or {}
    N.call("SET_TEXT_FONT", o.font or 0)
    N.call("SET_TEXT_SCALE", 0.0, scale + 0.0)
    N.call("SET_TEXT_COLOUR", c[1], c[2], c[3], c[4])
    N.call("SET_TEXT_CENTRE", o.center == true)
    if o.right then
        N.call("SET_TEXT_RIGHT_JUSTIFY", true)
        N.call("SET_TEXT_WRAP", 0.0, o.right + 0.0)
        x = N.has("SET_TEXT_RIGHT_JUSTIFY") and 0.0 or o.right - 0.05
    elseif o.wrap then
        N.call("SET_TEXT_WRAP", o.wrap[1] + 0.0, o.wrap[2] + 0.0)
    end
    if o.outline or not N.has("DRAW_RECT") then N.call("SET_TEXT_OUTLINE") end
    N.call("BEGIN_TEXT_COMMAND_DISPLAY_TEXT", "STRING")
    for _, part in ipairs(chunks(tostring(s))) do
        N.call("ADD_TEXT_COMPONENT_SUBSTRING_PLAYER_NAME", part)
    end
    N.call("END_TEXT_COMMAND_DISPLAY_TEXT", x + 0.0, y + 0.0, 0)
end

function U.length(s)                         -- caractères, pas octets
    local n = 0
    for i = 1, #s do local b = s:byte(i); if b < 128 or b >= 192 then n = n + 1 end end
    return n
end

function U.lines(s, perLine) return math.max(1, math.ceil(U.length(s) / perLine)) end

function U.short(s, n)                      -- coupe proprement à n caractères
    if U.length(s) <= n then return s end
    local count, i = 0, 1
    while i <= #s do
        local b = s:byte(i)
        if b < 128 or b >= 192 then
            count = count + 1
            if count > n - 3 then return s:sub(1, i - 1) .. "..." end
        end
        i = i + 1
    end
    return s
end

function U.sound(name)
    if C.options.sound then N.call("PLAY_SOUND_FRONTEND", -1, name, "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
end

------------------------------------------------------------ Messages
function U.radio(from, text, ms)
    U.queue[#U.queue + 1] = { from = from, text = text, ms = ms or 6500 }
    if #U.queue > 4 then table.remove(U.queue, 1) end
    N.log(from .. " : " .. text)
end

function U.notify(text) U.radio(C.name, text, 4000) end
function U.objective(text) U.goal = text end
function U.prompt(text) U.help = text end    -- à rappeler à chaque image

function U.clear() U.queue, U.current, U.goal, U.help = {}, nil, nil, nil end

function U.draw(now, status)
    U.now = now
    if not U.current and U.queue[1] then
        U.current = table.remove(U.queue, 1)
        U.current.till = now + U.current.ms
    end
    local m = U.current
    if m then
        local n = U.lines(m.text, 66)
        local h = 0.040 + 0.024 * n
        U.rect(0.335, 0.030, 0.33, h, U.color.panel)
        U.rect(0.335, 0.030, 0.003, h, math.floor(now / 350) % 2 == 0 and U.color.blue or U.color.red)
        U.text(m.from, 0.345, 0.034, 0.30, U.color.blue, { font = 4 })
        U.text(m.text, 0.345, 0.055, 0.31, U.color.white, { wrap = { 0.345, 0.660 } })
        if now >= m.till or (#U.queue > 0 and now >= m.till - m.ms + 2500) then U.current = nil end
    end
    if U.goal then
        U.text(U.goal, 0.5, 0.875, 0.42, U.color.white, { center = true, outline = true, wrap = { 0.2, 0.8 } })
    end
    if U.help then
        U.text(U.help, 0.5, 0.835, 0.40, U.color.gold, { center = true, outline = true, wrap = { 0.2, 0.8 } })
        U.help = nil
    end
    if status and C.options.hud then
        U.rect(0.36, 0.952, 0.28, 0.026, U.color.panel)
        U.rect(0.36, 0.976, 0.28 * math.max(0.0, math.min(1.0, status.progress)), 0.002, U.color.blue)
        U.text(status.text, 0.5, 0.953, 0.29, U.color.white, { center = true, font = 4 })
    end
end

return U

end

modules["core.menu"] = function(import)
-- core/menu.lua : menu à pile de pages. Une page = fonction renvoyant
-- { title, items = { {label, right, desc, locked, run, page, change} } }.
local C, N, I, U = import("config"), import("core.natives"), import("core.input"), import("core.ui")
local M = { stack = {} }
local X, Y, W, ROW, VISIBLE = 0.020, 0.045, 0.245, 0.0345, 9

function M.isOpen() return #M.stack > 0 end

function M.push(builder)
    M.stack[#M.stack + 1] = { build = builder, sel = 1, top = 1 }
    M.dirty = true
end

function M.open(builder)
    M.stack = {}
    M.push(builder)
    I.reset()
    U.sound("SELECT")
end

function M.close() M.stack = {}; I.reset() end
function M.back()
    table.remove(M.stack)
    M.dirty = true
    U.sound("BACK")
    if #M.stack == 0 then I.reset() end
end
function M.refresh() M.dirty = true end

local function build(page, now)
    if M.dirty or not page.data or now >= (page.nextBuild or 0) then
        page.data, page.nextBuild, M.dirty = page.build(), now + 300, false
        page.sel = math.max(1, math.min(page.sel, #page.data.items))
    end
    return page.data
end

local function handle(page, data)
    local n = #data.items
    if n == 0 then if I.hit("back") then M.back() end return end
    if I.hit("up") then page.sel = page.sel > 1 and page.sel - 1 or n; U.sound("NAV_UP_DOWN") end
    if I.hit("down") then page.sel = page.sel < n and page.sel + 1 or 1; U.sound("NAV_UP_DOWN") end
    local item = data.items[page.sel]
    local left, right = I.hit("left"), I.hit("right")
    if item.change and not item.locked and (left or right) then
        item.change(right and 1 or -1); M.dirty = true; U.sound("NAV_LEFT_RIGHT")
    end
    if I.hit("back") then return M.back() end
    if I.hit("accept") then
        if item.locked then U.sound("ERROR"); return U.notify(item.locked) end
        U.sound("SELECT")
        if item.page then return M.push(item.page) end
        if item.change and not item.run then item.change(1) end
        if item.run then item.run() end
        M.dirty = true
    end
end

local function draw(page, data, now)
    local n, c = #data.items, U.color
    if page.sel < page.top then page.top = page.sel end
    if page.sel >= page.top + VISIBLE then page.top = page.sel - VISIBLE + 1 end
    page.top = math.max(1, math.min(page.top, math.max(1, n - VISIBLE + 1)))
    -- en-tête
    U.rect(X, Y, W, 0.070, c.navy)
    local flash = math.floor(now / 400) % 2 == 0
    U.rect(X, Y, W / 2, 0.004, flash and c.blue or c.red)
    U.rect(X + W / 2, Y, W / 2, 0.004, flash and c.red or c.blue)
    U.text(C.name, X + 0.010, Y + 0.014, 0.62, c.white, { font = 4 })
    local y = Y + 0.070
    U.rect(X, y, W, 0.030, c.black)
    U.text(data.title, X + 0.008, y + 0.004, 0.30, c.blue, {})
    U.text(page.sel .. " / " .. n, 0.0, y + 0.004, 0.30, c.grey, { right = X + W - 0.006 })
    y = y + 0.030
    -- lignes
    for i = page.top, math.min(n, page.top + VISIBLE - 1) do
        local item, on = data.items[i], i == page.sel
        U.rect(X, y, W, ROW, on and { 220, 195, 255, 245 } or c.panel)
        if on then U.rect(X, y, 0.003, ROW, c.blue) end
        local tone = item.locked and (on and { 95, 100, 110, 255 } or c.grey) or on and c.black or c.white
        if on and not N.has("DRAW_RECT") then tone = c.gold end
        U.text(item.label, X + 0.009, y + 0.0055, 0.325, tone, {})
        local side = item.right or (item.page and ">") or nil
        if item.change and on then side = "< " .. tostring(item.right) .. " >" end
        if side then U.text(tostring(side), 0.0, y + 0.0055, 0.325, tone, { right = X + W - 0.006 }) end
        y = y + ROW
    end
    -- description
    local item = data.items[page.sel]
    local desc = item and (item.locked or item.desc)
    if desc then
        local h = 0.012 + 0.0225 * U.lines(desc, 50)
        U.rect(X, y + 0.004, W, h, c.panel)
        U.rect(X, y + 0.004, W, 0.002, c.blue)
        U.text(desc, X + 0.008, y + 0.009, 0.29, item.locked and c.red or c.white, { wrap = { X + 0.008, X + W - 0.006 } })
        y = y + 0.004 + h
    end
    U.text("Flèches : naviguer   X : valider   Rond : retour", X + 0.008, y + 0.006, 0.26, c.grey, { outline = true })
end

function M.tick(now)
    local page = M.stack[#M.stack]
    if not page then return end
    handle(page, build(page, now))
    page = M.stack[#M.stack]
    if page then draw(page, build(page, now), now) end
end

return M

end

modules["core.player"] = function(import)
-- core/player.lua : état du joueur, contexte du jeu, équipement, étoiles.
local C, N = import("config"), import("core.natives")
local P = { x = 0.0, y = 0.0, z = 0.0, given = {} }

function P.update()
    P.ped = N.id("PLAYER_PED_ID")
    if not P.ped then return end
    P.index = N.num("PLAYER_ID") or 0
    local x, y, z = N.coords(P.ped)
    if x then P.x, P.y, P.z = x, y, z end
    P.inVehicle = N.flag("IS_PED_IN_ANY_VEHICLE", P.ped, false)
    P.vehicle = P.inVehicle and N.id("GET_VEHICLE_PED_IS_IN", P.ped, false) or nil
end

function P.distance(x, y, z)
    if not x then return 1e9 end
    return math.sqrt((x - P.x) ^ 2 + (y - P.y) ^ 2 + ((z or P.z) - P.z) ^ 2)
end

function P.distanceTo(entity) return P.distance(N.coords(entity)) end

-- Hors ligne seulement si toutes les réponses connues sont "non".
function P.offline()
    local known = false
    for _, n in ipairs({ "NETWORK_IS_SESSION_ACTIVE", "NETWORK_IS_GAME_IN_PROGRESS" }) do
        if N.has(n) then
            local ok, v = N.call(n)
            if not ok or (type(v) ~= "boolean" and type(v) ~= "number") or N.yes(v) then return false end
            known = true
        end
    end
    return known
end

-- "stop" : le service s'arrête. "wait" : on suspend sans rien perdre.
function P.context()
    -- Le réseau n'est accepté que si l'adaptateur hôte l'annonce explicitement.
    -- Une simple présence d'un menu ou d'un serveur ne suffit pas.
    local h = type(SENTINEL_HOST) == "table" and SENTINEL_HOST or nil
    local caps = h and type(h.capabilities) == "table" and h.capabilities or nil
    local hostAllowsNetwork = caps and caps.networkSessions == true
    if not C.runtime.allowNetwork and not hostAllowsNetwork and not P.offline() then
        return "stop", "mode histoire requis : aucun adaptateur réseau déclaré"
    end
    if N.flag("IS_PLAYER_SWITCH_IN_PROGRESS") then return "stop", "changement de personnage" end
    if N.flag("GET_MISSION_FLAG") then return "stop", "mission de l'histoire en cours" end
    if N.flag("IS_CUTSCENE_ACTIVE") then return "stop", "cinématique" end
    if not P.ped then return "wait", "joueur introuvable" end
    if N.flag("IS_ENTITY_DEAD", P.ped, false) then return "dead", "tu es à terre" end
    if N.has("IS_SCREEN_FADED_IN") then
        local ok, v = N.call("IS_SCREEN_FADED_IN")
        if ok and not N.yes(v) then return "wait", "écran de chargement" end
    end
    if N.flag("IS_PAUSE_MENU_ACTIVE") then return "wait", "menu pause" end
end

------------------------------------------------------------ Étoiles
function P.shield(on)
    if on and not P.shielded then
        P.previousMax = N.num("GET_MAX_WANTED_LEVEL") or 5
        N.call("CLEAR_PLAYER_WANTED_LEVEL", P.index)
        N.call("SET_MAX_WANTED_LEVEL", 0)
        N.call("SET_POLICE_IGNORE_PLAYER", P.index, true)
        P.shielded = true
    elseif not on and P.shielded then
        N.call("SET_MAX_WANTED_LEVEL", N.I(P.previousMax > 0 and P.previousMax or 5))
        N.call("SET_POLICE_IGNORE_PLAYER", P.index, false)
        P.shielded = false
    end
end

------------------------------------------------------------ Équipement
function P.equip()
    if not N.has("HAS_PED_GOT_WEAPON") then return end   -- sans ça, on risquerait de retirer ses armes
    for _, w in ipairs(C.equipment) do
        local h = N.hash(w[1])
        if h and not N.flag("HAS_PED_GOT_WEAPON", P.ped, h, false)
            and N.call("GIVE_WEAPON_TO_PED", P.ped, h, w[2], false, false) then
            P.given[#P.given + 1] = { ped = P.ped, hash = h }
        end
    end
end

function P.unequip()
    for _, w in ipairs(P.given) do
        if N.flag("DOES_ENTITY_EXIST", w.ped) then N.call("REMOVE_WEAPON_FROM_PED", w.ped, w.hash) end
    end
    P.given = {}
end

return P

end

modules["core.entities"] = function(import)
-- core/entities.lua : modèles, file de création, suivi, nettoyage et repères sur la carte.
-- Une seule création par image. Toute entité est enregistrée AVANT d'être utilisée.
local C, N, P = import("config"), import("core.natives"), import("core.player")
local E = { list = {}, queue = {}, models = {}, blips = {}, now = 0 }

------------------------------------------------------------ Suivi
local function status(item)
    local ok, exists = N.call("DOES_ENTITY_EXIST", item.id)
    if not ok then return "unknown" end
    if not N.yes(exists) then return "gone" end
    local model = N.get("GET_ENTITY_MODEL", item.id)
    if type(model) ~= "number" then return "unknown" end
    if not N.sameHash(model, item.model) then return "gone" end  -- identifiant repris par autre chose
    return "present"
end

function E.find(id)
    for _, it in ipairs(E.list) do if it.id == id then return it end end
end

function E.exists(id)
    local it = id and E.find(id)
    return it ~= nil and status(it) == "present"
end

function E.alive(id) return E.exists(id) and not N.flag("IS_ENTITY_DEAD", id, false) end

function E.track(id, kind, owner)            -- entité créée, ou PNJ du trafic pris en charge
    local it = E.find(id)
    if it then it.owner, it.trash = owner, nil; return it end
    local model = N.num("GET_ENTITY_MODEL", id)
    if not model then return nil end
    it = { id = id, kind = kind, model = model, owner = owner }
    E.list[#E.list + 1] = it
    N.call("SET_ENTITY_AS_MISSION_ENTITY", id, true, true)
    return it
end

------------------------------------------------------------ File de création
-- job : kind (vehicle|ped|pedin), model, owner, where() -> x,y,z,h ; vehicle, seat ; done(id, erreur)
function E.spawn(job)
    if not N.canSpawn then return job.done(nil, "création indisponible (voir Diagnostic)") end
    if #E.list + #E.queue >= C.spawn.maxEntities then return job.done(nil, "trop d'entités actives") end
    E.queue[#E.queue + 1] = job
end

local function finish(job, id, err)
    table.remove(E.queue, 1)
    if job.hash then N.call("SET_MODEL_AS_NO_LONGER_NEEDED", job.hash) end
    if err then N.log("Création " .. job.model .. " : " .. err) end
    job.done(id, err)
end

local function create(job)
    if job.kind == "pedin" then
        if not E.exists(job.vehicle) then return nil, "véhicule disparu" end
        return N.id("CREATE_PED_INSIDE_VEHICLE", job.vehicle, job.pedType or 4, job.hash, job.seat, false, false)
    end
    local x, y, z, h = job.where()
    if not x then return nil end
    if job.kind == "vehicle" then
        return N.id("CREATE_VEHICLE", job.hash, x, y, z, N.F(h or 0), false, false, false)
    end
    return N.id("CREATE_PED", job.pedType or 4, job.hash, x, y, z, N.F(h or 0), false, false)
end

local function tickQueue()
    local job = E.queue[1]
    if not job then return end
    if not job.hash then
        local h = N.hash(job.model)
        if not h then return finish(job, nil, "nom de modèle invalide") end
        if N.has("IS_MODEL_IN_CDIMAGE") and not N.flag("IS_MODEL_IN_CDIMAGE", h) then
            return finish(job, nil, "modèle absent du jeu")
        end
        job.hash, job.deadline, job.tries = h, E.now + C.spawn.loadTimeoutMs, 0
        N.call("REQUEST_MODEL", h)
        return
    end
    if not N.flag("HAS_MODEL_LOADED", job.hash) then
        if E.now > job.deadline then finish(job, nil, "chargement trop long") else N.call("REQUEST_MODEL", job.hash) end
        return
    end
    local id, err = create(job)
    if id then
        -- modèle connu : on enregistre même si GET_ENTITY_MODEL échoue
        local it = { id = id, kind = job.kind == "vehicle" and "vehicle" or "ped", model = job.hash, owner = job.owner }
        E.list[#E.list + 1] = it
        N.call("SET_ENTITY_AS_MISSION_ENTITY", id, true, true)
        if it.kind == "vehicle" then
            N.call("SET_VEHICLE_ON_GROUND_PROPERLY", id, 5.0)
        elseif job.calm ~= false then
            N.call("SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", id, true)
        end
        return finish(job, id)
    end
    job.tries = job.tries + 1
    if err or job.tries >= C.spawn.tries then finish(job, nil, err or "aucune position valide") end
end

------------------------------------------------------------ Nettoyage
local function occupied(it) return it.kind == "vehicle" and P.vehicle == it.id end

local function destroy(it)                   -- true = n'existe plus
    local st = status(it)
    if st == "gone" then return true end
    if st == "unknown" or occupied(it) then return false end
    N.call("SET_ENTITY_AS_MISSION_ENTITY", it.id, true, true)
    N.deleteEntity(it.id)
    return status(it) == "gone"
end

-- now = false : l'entité disparaît quand le joueur est loin (ou après un délai).
function E.release(owner, immediate)
    for i = #E.queue, 1, -1 do
        if E.queue[i].owner == owner then
            local job = table.remove(E.queue, i)
            if job.hash then N.call("SET_MODEL_AS_NO_LONGER_NEEDED", job.hash) end
        end
    end
    for _, it in ipairs(E.list) do
        if it.owner == owner then it.owner = nil; E.discard(it.id, immediate) end
    end
end

function E.discard(id, immediate)
    local it = E.find(id)
    if it then it.trash, it.tries = immediate and 0 or (E.now + C.clean.maxAgeMs), 0 end
end

function E.releaseAll()
    for _, job in ipairs(E.queue) do if job.hash then N.call("SET_MODEL_AS_NO_LONGER_NEEDED", job.hash) end end
    E.queue = {}
    for _, it in ipairs(E.list) do it.owner, it.trash, it.tries = nil, 0, 0 end
    E.nextClean = 0
end

-- Passe complète, PNJ avant véhicules. Renvoie le nombre d'entités restantes.
function E.sweep(force)
    for pass = 1, 2 do
        for i = #E.list, 1, -1 do
            local it = E.list[i]
            if (pass == 1) == (it.kind == "ped") then
                local due = force or (it.trash and (E.now >= it.trash or P.distanceTo(it.id) > C.clean.farDistance))
                if due then
                    if destroy(it) then table.remove(E.list, i)
                    elseif not occupied(it) then
                        it.tries = (it.tries or 0) + 1
                        if it.tries == C.clean.warnTries then
                            N.log("Suppression refusée par le jeu, entité " .. tostring(it.id) .. " : recharge la sauvegarde")
                        end
                    end
                elseif status(it) == "gone" then
                    table.remove(E.list, i)
                end
            end
        end
    end
    return #E.list
end

function E.tick(now)
    E.now = now
    tickQueue()
    if now >= (E.nextClean or 0) then E.nextClean = now + C.clean.retryMs; E.sweep(false) end
end

------------------------------------------------------------ Carte
-- REMOVE_BLIP attend un pointeur : on cache et on réutilise un repère par usage.
local function style(b, sprite, colour, route)
    if sprite then N.call("SET_BLIP_SPRITE", b, sprite) end
    N.call("SET_BLIP_COLOUR", b, colour)
    N.call("SET_BLIP_DISPLAY", b, 2)
    N.call("SET_BLIP_ROUTE", b, route == true)
    if route then N.call("SET_BLIP_ROUTE_COLOUR", b, colour) end
end

function E.blipCoord(key, x, y, z, sprite, colour, route)
    local slot = E.blips[key] or {}
    E.blips[key] = slot
    if not N.has("ADD_BLIP_FOR_COORD") or not N.has("SET_BLIP_DISPLAY") then
        slot.waypoint = N.call("SET_NEW_WAYPOINT", x + 0.0, y + 0.0)
        return
    end
    if slot.coord and N.flag("DOES_BLIP_EXIST", slot.coord) then
        N.call("SET_BLIP_COORDS", slot.coord, x + 0.0, y + 0.0, z + 0.0)
    else
        slot.coord = N.id("ADD_BLIP_FOR_COORD", x + 0.0, y + 0.0, z + 0.0)
    end
    if slot.coord then style(slot.coord, sprite, colour, route) end
end

function E.blipEntity(key, entity, sprite, colour)
    if not N.has("SET_BLIP_DISPLAY") then return end   -- sans masquage, il resterait affiché
    local slot = E.blips[key] or {}
    E.blips[key] = slot
    if slot.entity == entity then return end
    E.hideEntityBlip(slot)
    slot.entity, slot.handle = entity, N.id("ADD_BLIP_FOR_ENTITY", entity)
    if slot.handle then style(slot.handle, sprite, colour, false) end
end

function E.hideEntityBlip(slot)
    if slot.handle and N.flag("DOES_BLIP_EXIST", slot.handle) then N.call("SET_BLIP_DISPLAY", slot.handle, 0) end
    slot.entity, slot.handle = nil, nil
end

function E.unblip(key)
    local slot = E.blips[key]
    if not slot then return end
    if slot.waypoint then N.call("SET_WAYPOINT_OFF"); slot.waypoint = nil end
    if slot.coord and N.flag("DOES_BLIP_EXIST", slot.coord) then
        N.call("SET_BLIP_ROUTE", slot.coord, false)
        N.call("SET_BLIP_DISPLAY", slot.coord, 0)
    end
    E.hideEntityBlip(slot)
end

function E.unblipAll() for key in pairs(E.blips) do E.unblip(key) end end

return E

end

modules["systems.progression"] = function(import)
-- systems/progression.lua : grades, XP, primes fictives, statistiques, historique, sauvegarde.
-- Sauvegarde : activée seulement si un essai réel écriture + relecture réussit sur la console.
local C, N, U = import("config"), import("core.natives"), import("core.ui")
local G = { cases = {}, reports = {}, points = {}, xp = 0, money = 0, stats = {}, history = {}, counter = 0, storage = "non testé" }

G.statLabels = {
    { "missions", "Missions réussies" }, { "failed", "Missions échouées" },
    { "traffic", "Contrôles routiers" }, { "pursuit", "Poursuites gagnées" },
    { "emergency", "Interventions urgentes" }, { "events", "Événements de patrouille" },
    { "arrests", "Arrestations" }, { "fines", "Amendes" }, { "custody", "Suspects conduits au poste" },
    { "deaths", "Suspects décédés" }, { "backups", "Renforts appelés" }, { "minutes", "Minutes de service" }, { "reports", "Rapports rédigés" },
}

function G.add(stat, n) G.stats[stat] = (G.stats[stat] or 0) + (n or 1) end

function G.rank()
    local r = 1
    for i, k in ipairs(C.ranks) do if G.xp >= k.xp then r = i end end
    return r, C.ranks[r]
end

function G.progress()
    local r, k = G.rank()
    local nextRank = C.ranks[r + 1]
    if not nextRank then return 1.0, "grade max" end
    return (G.xp - k.xp) / (nextRank.xp - k.xp), G.xp .. " / " .. nextRank.xp .. " XP"
end

function G.reward(xp, money)
    local before = G.rank()
    xp, money = math.floor(xp), math.floor(money or 0)
    G.xp, G.money = G.xp + xp, G.money + money
    local r, k = G.rank()
    if r > before then
        U.radio("PROMOTION", "Tu passes " .. k.name .. ". Nouveaux véhicules et renforts disponibles.", 8000)
        U.sound("RANK_UP")
    end
end

function G.log(label, result, xp)
    table.insert(G.history, 1, { label = label, result = result, xp = math.floor(xp or 0) })
    while #G.history > 20 do table.remove(G.history) end
end

------------------------------------------------------------ Format texte simple, avec somme de contrôle
local function checksum(s)
    local h = 7
    for i = 1, #s do h = (h * 31 + s:byte(i)) % 1000003 end
    return h
end

local function clean(s) return (tostring(s):gsub("[%c|=]", " ")) end

function G.encode()
    local t = { "v=2", "n=" .. G.counter, "xp=" .. G.xp, "money=" .. G.money }
    for _, s in ipairs(G.statLabels) do t[#t + 1] = "s." .. s[1] .. "=" .. (G.stats[s[1]] or 0) end
    for _, k in ipairs({ "hud", "shield", "autoEnter", "sound", "doors" }) do
        t[#t + 1] = "o." .. k .. "=" .. (C.options[k] and 1 or 0)
    end
    t[#t + 1] = "o.fleePercent=" .. C.options.fleePercent
    t[#t + 1] = "o.eventSeconds=" .. C.options.eventSeconds
    for _, h in ipairs(G.history) do
        t[#t + 1] = "h=" .. clean(h.label) .. "|" .. clean(h.result) .. "|" .. h.xp
    end
    for _, c in ipairs(G.cases) do t[#t + 1] = "c=" .. clean(c.name) .. "|" .. (c.heard and 1 or 0) end
    for _, r in ipairs(G.reports) do t[#t + 1] = "r=" .. clean(r) end
    for k, p in pairs(G.points) do t[#t + 1] = string.format("p=%s|%.2f|%.2f|%.2f", k, p[1], p[2], p[3]) end
    local body = table.concat(t, "\n") .. "\n"
    return body .. "sum=" .. checksum(body) .. "\n"
end

function G.decode(raw)
    local body, sum = raw:match("^(.*\n)sum=(%d+)\n?$")
    if not body or tonumber(sum) ~= checksum(body) then return nil end
    local d = { stats = {}, options = {}, history = {}, cases = {}, reports = {}, points = {} }
    for k, v in body:gmatch("([%w%.]+)=([^\n]*)\n") do
        local num = tonumber(v)
        if k == "c" then
            local name, heard = v:match("^(.-)|(%d)$")
            if name then d.cases[#d.cases + 1] = { name = name, heard = heard == "1" } end
        elseif k == "r" then d.reports[#d.reports + 1] = v
        elseif k == "p" then
            local key, x, y, z = v:match("^(%a+)|([^|]+)|([^|]+)|([^|]+)$")
            if tonumber(x) and tonumber(y) and tonumber(z) then d.points[key] = { tonumber(x), tonumber(y), tonumber(z) } end
        elseif k == "h" then
            local a, b, c = v:match("^(.-)|(.-)|(%-?%d+)$")
            if a then d.history[#d.history + 1] = { label = a, result = b, xp = math.floor(tonumber(c)) } end
        elseif num and k:sub(1, 2) == "s." then d.stats[k:sub(3)] = math.floor(num)
        elseif num and k:sub(1, 2) == "o." then d.options[k:sub(3)] = math.floor(num)
        elseif num then d[k] = math.floor(num) end
    end
    return d.xp and d.n and d or nil
end

local function read(path)
    local ok, data = pcall(function()
        local f = io.open(path, "rb")
        if not f then return nil end
        local s = f:read("*a")
        f:close()
        return s
    end)
    return ok and data or nil
end

local function write(path, data)
    local ok, done = pcall(function()
        local f = io.open(path, "wb")
        if not f then return false end
        local w = f:write(data)
        f:close()
        return w and true or false
    end)
    return ok and done and read(path) == data
end

-- Deux fichiers alternés (A puis B) : une coupure pendant l'écriture n'en abîme qu'un.
function G.save()
    if not G.base then return false end
    G.counter = G.counter + 1
    local ok = write(G.base .. (G.counter % 2 == 0 and "_A.sav" or "_B.sav"), G.encode())
    if not ok then
        G.base, G.storage = nil, "écriture perdue, progression en session"
        N.log("Sauvegarde : " .. G.storage)
    end
    return ok
end

function G.load()
    if type(io) ~= "table" or type(io.open) ~= "function" then
        G.storage = "indisponible (pas de module io)"
        return N.log("Sauvegarde : " .. G.storage)
    end
    for _, dir in ipairs(C.save.paths) do
        local base = dir .. C.save.file
        if write(base .. "_test.tmp", "test-" .. C.version) then
            G.base, G.storage = base, "active (" .. dir .. ")"
            if type(os) == "table" and type(os.remove) == "function" then pcall(os.remove, base .. "_test.tmp") end
            break
        end
    end
    if not G.base then
        G.storage = "indisponible (dossier non accessible)"
        return N.log("Sauvegarde : " .. G.storage)
    end
    local best
    for _, slot in ipairs({ "_A.sav", "_B.sav" }) do
        local raw = read(G.base .. slot)
        local d = raw and G.decode(raw)
        if d and (not best or d.n > best.n) then best = d end
    end
    if best then
        G.xp, G.money, G.counter = best.xp, best.money or 0, best.n
        G.stats, G.history = best.stats, best.history
        G.cases, G.reports, G.points = best.cases, best.reports, best.points
        for k, v in pairs(best.options) do
            if type(C.options[k]) == "boolean" then C.options[k] = v == 1
            elseif type(C.options[k]) == "number" then C.options[k] = v end
        end
    end
    N.log("Sauvegarde : " .. G.storage .. (best and ", progression rechargée" or ", nouvelle carrière"))
end

function G.reset()
    G.xp, G.money, G.stats, G.history, G.cases, G.reports = 0, 0, {}, {}, {}, {}
    G.save()
end

return G

end

modules["systems.world"] = function(import)
-- systems/world.lua : recherche dans le trafic, points de route, lieux, identités.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local W = {}

function W.pick(t) return t[math.random(#t)] end
function W.chance(percent) return math.random(100) <= percent end

------------------------------------------------------------ Trafic
local function isPolice(model)
    for _, name in ipairs(C.policeModels) do if N.sameHash(N.hash(name), model) then return true end end
    return false
end

-- Véhicule civil avec un conducteur seul, vivant, pas déjà suivi par le script.
local function civil(v)
    if not v or v == P.vehicle or E.find(v) or not N.flag("DOES_ENTITY_EXIST", v) then return nil end
    local model = N.num("GET_ENTITY_MODEL", v)
    if not model or isPolice(model) then return nil end
    if N.has("IS_THIS_MODEL_A_CAR") and not N.flag("IS_THIS_MODEL_A_CAR", model) then return nil end
    local driver = N.id("GET_PED_IN_VEHICLE_SEAT", v, -1, false)
    if not driver or driver == P.ped or E.find(driver) or N.flag("IS_ENTITY_DEAD", driver, false) then return nil end
    if N.has("IS_VEHICLE_SEAT_FREE") and not N.flag("IS_VEHICLE_SEAT_FREE", v, 0, false) then return nil end
    return { vehicle = v, driver = driver, model = model }
end

local function closest(x, y, z, radius)
    if not x then return nil end
    return N.id("GET_CLOSEST_VEHICLE", x, y, z, radius + 0.0, 0, 70)
end

function W.vehicleAhead()                    -- devant le joueur, de 6 à 26 m
    if not P.ped then return nil end
    local from = P.vehicle or P.ped
    for _, d in ipairs({ 9.0, 17.0, 26.0 }) do
        local x, y, z = N.offset(from, 0, d, 0)
        local c = civil(closest(x, y, z, 7.0))
        if c then return c end
    end
end

function W.vehicleAround(minD, maxD)         -- un véhicule du trafic, dans une direction au hasard
    local a, d = math.random() * 6.2831, minD + math.random() * (maxD - minD)
    local c = civil(closest(P.x + math.cos(a) * d, P.y + math.sin(a) * d, P.z, 45.0))
    if c and P.distanceTo(c.vehicle) >= minD * 0.6 then return c end
end

-- Prend en charge un véhicule du trafic pour une mission.
function W.adopt(c, owner)
    if not (E.track(c.vehicle, "vehicle", owner) and E.track(c.driver, "ped", owner)) then return false end
    N.call("SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", c.driver, true)
    return true
end

------------------------------------------------------------ Points de route
-- 1) derrière un véhicule du trafic (hauteur et sens corrects) ; 2) décalage sur route.
function W.roadPoint(minD, maxD, side)
    for _ = 1, 3 do
        local a, d = math.random() * 6.2831, minD + math.random() * (maxD - minD)
        local v = closest(P.x + math.cos(a) * d, P.y + math.sin(a) * d, P.z, 40.0)
        if v and v ~= P.vehicle and not E.find(v) then
            local x, y, z = N.offset(v, 0, -10.0, 0.5)
            local dist = P.distance(x, y, z)
            if x and dist >= minD * 0.7 and dist <= maxD * 1.6
                and (not N.has("IS_POINT_ON_ROAD") or N.flag("IS_POINT_ON_ROAD", x, y, z, 0)) then
                return x, y, z, N.num("GET_ENTITY_HEADING", v) or 0.0
            end
        end
    end
    local from = P.vehicle or P.ped
    if not from then return nil end
    local heading = N.num("GET_ENTITY_HEADING", from) or 0.0
    for _ = 1, 6 do
        local d = (minD + math.random() * (maxD - minD)) * (side or 1)
        local x, y, z = N.offset(from, math.random(-4, 4), d, 0.8)
        if x and (not N.has("IS_POINT_ON_ROAD") or N.flag("IS_POINT_ON_ROAD", x, y, z, 0)) then
            return x, y, z, heading
        end
    end
end

-- Repli si le trafic est vide : on crée nous-mêmes un véhicule civil et son conducteur.
function W.spawnCivil(owner, minD, maxD, done)
    E.spawn({ kind = "vehicle", model = W.pick(C.civilCars), owner = owner,
        where = function() return W.roadPoint(minD, maxD, 1) end,
        done = function(v)
            if not v then return done(nil) end
            E.spawn({ kind = "pedin", model = W.pick(C.civilPeds), owner = owner, vehicle = v, seat = -1,
                done = function(ped)
                    if not ped then return done(nil) end
                    N.call("SET_VEHICLE_ENGINE_ON", v, true, true, false)
                    N.call("TASK_VEHICLE_DRIVE_WANDER", ped, v, 14.0, C.drive.normal)
                    done({ vehicle = v, driver = ped, model = N.num("GET_ENTITY_MODEL", v) or 0 })
                end })
        end })
end

------------------------------------------------------------ Lieux et noms
function W.nearest(list)
    local best, bestD
    for _, s in ipairs(list) do
        local d = P.distance(s[2], s[3], s[4])
        if not bestD or d < bestD then best, bestD = s, d end
    end
    return best, bestD
end

function W.callPlace()                       -- lieu à distance raisonnable, sinon le plus proche hors de portée
    local ok, far = {}, {}
    for _, s in ipairs(C.places) do
        local d = P.distance(s[2], s[3], s[4])
        if d > 250 and d < 2600 then ok[#ok + 1] = s elseif d >= 2600 then far[#far + 1] = s end
    end
    if #ok > 0 then return W.pick(ok) end
    return (W.nearest(far)) or C.places[1]
end

function W.vehicleName(model)
    local s = N.str("GET_DISPLAY_NAME_FROM_VEHICLE_MODEL", model)
    if not s or s == "CARNOTFOUND" then return "véhicule civil" end
    return s:sub(1, 1):upper() .. s:sub(2):lower()
end

local function randomPlate()
    local t = {}
    for i = 1, 8 do t[i] = (i > 2 and i < 6) and string.char(math.random(65, 90)) or tostring(math.random(0, 9)) end
    return table.concat(t)
end

function W.plate(vehicle)
    local s = N.str("GET_VEHICLE_NUMBER_PLATE_TEXT", vehicle)
    s = s and s:gsub("[^%w ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    return s and s ~= "" and s or randomPlate()
end

------------------------------------------------------------ Identités fictives
local MEN = { "Marcus", "Dario", "Kevin", "Luis", "Owen", "Terrell", "Nolan", "Ivan", "Hugo", "Samir" }
local WOMEN = { "Clara", "Denise", "Maya", "Sofia", "Tessa", "Renee", "Nadia", "Paula", "Iris", "Jade" }
local NAMES = { "Alvarez", "Beckett", "Coleman", "Duval", "Everhart", "Fontana", "Grady", "Holloway", "Mercer", "Okafor", "Quinn", "Vance" }
local REASONS = { "excès de vitesse", "feu rouge grillé", "téléphone au volant", "feu arrière cassé", "ligne continue franchie" }

function W.identity(ped)
    local male = not N.has("IS_PED_MALE") or N.flag("IS_PED_MALE", ped)
    local r = math.random(100)
    local id = {
        name = W.pick(male and MEN or WOMEN) .. " " .. W.pick(NAMES),
        born = math.random(1955, 2006), reason = W.pick(REASONS),
        licence = r <= 78 and "valide" or r <= 91 and "expiré" or "suspendu",
        alcohol = W.chance(80) and math.random(0, 4) / 10 or math.random(6, 19) / 10,
        wanted = W.chance(9), contraband = W.chance(11), stolen = W.chance(6),
    }
    -- décision attendue : 3 arrestation, 2 amende, 1 avertissement
    if id.wanted or id.contraband or id.stolen or id.alcohol >= 0.8 then id.expected = 3
    elseif id.licence ~= "valide" or id.alcohol >= 0.5 or id.reason == REASONS[1] or id.reason == REASONS[2] then id.expected = 2
    else id.expected = 1 end
    return id
end

return W

end

modules["systems.suspects"] = function(import)
-- systems/suspects.lua : comportement des suspects (fuite, reddition, combat, menottage, transport).
-- modes : calm, stopped, flee_car, bail, flee_foot, fight, surrender, cuffed, riding, done, dead, gone, escaped
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local W, I, U, G = import("systems.world"), import("core.input"), import("core.ui"), import("systems.progression")
local S = {}

function S.new(ped, vehicle, armed)
    return { ped = ped, vehicle = vehicle, armed = armed, mode = "calm", since = E.now }
end

local function set(s, mode) s.mode, s.since, s.timer = mode, E.now, nil end
local function inCar(s)
    if not s.vehicle or not E.exists(s.vehicle) then return false end
    if N.has("IS_PED_IN_VEHICLE") then return N.flag("IS_PED_IN_VEHICLE", s.ped, s.vehicle, false) end
    return N.flag("IS_PED_IN_ANY_VEHICLE", s.ped, false)
end
S.inCar = inCar

------------------------------------------------------------ Ordres
local function driveAway(s)
    s.nextOrder = E.now + 12000
    if N.call("TASK_VEHICLE_MISSION_PED_TARGET", s.ped, s.vehicle, P.ped, C.drive.missionFlee,
        C.pursuit.suspectSpeed, C.drive.reckless, 500.0, 0.0, true) then return end
    N.call("TASK_VEHICLE_DRIVE_WANDER", s.ped, s.vehicle, C.pursuit.suspectSpeed, C.drive.reckless)
end

function S.fleeCar(s)
    N.call("SET_VEHICLE_ENGINE_ON", s.vehicle, true, true, false)
    set(s, "flee_car")
    s.chaseStart = E.now
    driveAway(s)
end

function S.fleeFoot(s)
    set(s, "flee_foot")
    N.call("TASK_SMART_FLEE_PED", s.ped, P.ped, 400.0, -1, false, false)
    s.nextOrder = E.now + 8000
end

function S.fight(s)
    set(s, "fight")
    local h = N.hash("WEAPON_PISTOL")
    if h then N.call("GIVE_WEAPON_TO_PED", s.ped, h, 60, false, true) end
    N.call("SET_PED_ACCURACY", s.ped, 18)
    N.call("TASK_COMBAT_PED", s.ped, P.ped, 0, 16)
end

function S.surrender(s)
    set(s, "surrender")
    N.call("TASK_HANDS_UP", s.ped, -1, P.ped, -1, 0)
    U.radio("SUSPECT", "Ne tirez pas, je me rends !", 3500)
end

function S.bail(s)                           -- quitte la voiture, puis choisit
    set(s, "bail")
    N.call("TASK_LEAVE_VEHICLE", s.ped, s.vehicle, 256)
end

local function decide(s)
    if s.armed and W.chance(60) then return S.fight(s) end
    if W.chance(45) then return S.surrender(s) end
    S.fleeFoot(s)
end

function S.cuff(s)
    set(s, "cuffed")
    N.call("SET_ENABLE_HANDCUFFS", s.ped, true)
    N.call("TASK_HANDS_UP", s.ped, -1, 0, -1, 0)
    G.add("arrests")
    U.sound("WAYPOINT_SET")
    U.radio("TOI", "Suspect interpellé.", 3000)
end

------------------------------------------------------------ Un pas de simulation
function S.tick(s, now)
    local m = s.mode
    if m == "done" or m == "dead" or m == "gone" or m == "escaped" then return end
    if not E.exists(s.ped) then return set(s, "gone") end
    if not E.alive(s.ped) then G.add("deaths"); return set(s, "dead") end
    local d = P.distanceTo(s.ped)
    s.distance = d

    if m == "flee_car" then
        local speed = N.num("GET_ENTITY_SPEED", s.vehicle)
        if not inCar(s) then return decide(s) end
        if N.has("IS_VEHICLE_DRIVEABLE") and not N.flag("IS_VEHICLE_DRIVEABLE", s.vehicle, false) then return S.bail(s) end
        if d > C.pursuit.escapeDistance then
            s.lost = s.lost or now
            if now - s.lost > C.pursuit.escapeMs then return set(s, "escaped") end
        else s.lost = nil end
        if speed and speed < C.pursuit.stopSpeed and d < 35 and now - s.chaseStart > 4000 then
            s.slow = s.slow or now
            if now - s.slow > C.pursuit.stopMs then return S.bail(s) end
        else s.slow = nil end
        -- après un long suivi rapproché, le suspect finit par abandonner
        if d < 45 and now - s.chaseStart > C.pursuit.wearMs then return S.bail(s) end
        if now > s.nextOrder and speed and speed < 6 then driveAway(s) end
    elseif m == "bail" then
        if not inCar(s) then return decide(s) end
        if now - s.since > 6000 then S.surrender(s) end
    elseif m == "flee_foot" then
        if d > 170 then
            s.lost = s.lost or now
            if now - s.lost > 10000 then return set(s, "escaped") end
        else s.lost = nil end
        if N.flag("IS_PED_BEING_STUNNED", s.ped, 0) or N.flag("IS_PED_RAGDOLL", s.ped) then s.hurt = s.hurt or now end
        if s.hurt and now - s.hurt > 1200 then return S.surrender(s) end
        if d < 22 and N.flag("IS_PLAYER_FREE_AIMING_AT_ENTITY", P.index, s.ped) then
            s.aimed = s.aimed or now
            if now - s.aimed > 1200 then
                s.aimed = now + 2500         -- nouvelle chance plus tard
                if W.chance(65) then return S.surrender(s) end
            end
        elseif s.aimed and now > s.aimed then s.aimed = nil end
        if now > s.nextOrder then S.fleeFoot(s) end
    elseif m == "fight" then
        local health = N.num("GET_ENTITY_HEALTH", s.ped)
        if N.flag("IS_PED_BEING_STUNNED", s.ped, 0) then s.hurt = s.hurt or now end
        if s.hurt and now - s.hurt > 1500 then return S.surrender(s) end
        if health and health < 135 and not s.tested then
            s.tested = true
            if W.chance(55) then return S.surrender(s) end
        end
        if d > 260 then return set(s, "escaped") end
    end

    -- menottage : à pied, au contact
    if (s.mode == "surrender" or s.mode == "flee_foot") and d < 3.0 and not P.inVehicle and not inCar(s) then
        U.prompt("Flèche droite : menotter le suspect")
        if I.hit("right") then S.cuff(s) end
    end
end

function S.settled(s)
    return s.mode == "cuffed" or s.mode == "dead" or s.mode == "gone" or s.mode == "escaped" or s.mode == "done"
end

------------------------------------------------------------ Garde à vue (commune à toutes les missions)
-- car = véhicule de service. Renvoie true quand tous les suspects menottés sont traités.
local function custodyTick(k, now)
    if k.phase == "choice" then
        local near = k.car and E.exists(k.car) and N.has("SET_PED_INTO_VEHICLE") and P.distanceTo(k.car) < 14
        if near then
            U.objective("Embarque le suspect dans ton véhicule, ou laisse une unité s'en charger")
            U.prompt("Flèche droite : embarquer")
            if I.hit("right") then
                local seat = 1
                for _, s in ipairs(k.list) do
                    if seat <= 2 and s.mode == "cuffed" then
                        N.call("SET_PED_INTO_VEHICLE", s.ped, k.car, seat)
                        if N.flag("IS_PED_IN_ANY_VEHICLE", s.ped, false) then s.mode = "riding"; k.riding = (k.riding or 0) + 1 end
                        seat = seat + 1
                    end
                end
                if k.riding then
                    k.phase, k.station = "drive", (W.nearest(C.stations))
                    E.blipCoord("goal", k.station[2], k.station[3], k.station[4], 60, 3, true)
                    U.radio("CENTRAL", "Bien reçu. Conduis le suspect au poste de " .. k.station[1] .. ".")
                    return false
                end
                U.notify("Pas de place à l'arrière : une unité prend le relais.")
                return true
            end
        else
            U.objective("Suspect menotté. Rapproche ton véhicule, ou attends l'unité de transport")
        end
        if now - k.since > 25000 then
            U.radio("CENTRAL", "Une unité de transport prend le suspect en charge.")
            return true
        end
    elseif k.phase == "drive" then
        local st = k.station
        U.objective("Conduis le suspect au poste de " .. st[1])
        if not E.exists(k.car) then U.radio("CENTRAL", "Véhicule perdu. Une autre unité prend le relais."); return true end
        if P.distance(st[2], st[3], st[4]) < 35 then
            U.prompt("Flèche droite : remettre le suspect au poste")
            if I.hit("right") then
                for _, s in ipairs(k.list) do
                    if s.mode == "riding" then
                        E.discard(s.ped, true); G.add("custody")
                        if st[1] == "Mission Row" and #G.cases < 6 then
                            G.cases[#G.cases + 1] = { name = "Détenu n° " .. (G.stats.custody or 1), heard = false }
                        end
                    end
                end
                G.reward(C.xp.custody * k.riding, C.money.custody * k.riding)
                U.radio("CENTRAL", "Suspect remis. Bon travail.")
                return true
            end
        end
        if now - k.since > 900000 then return true end
    end
    return false
end

-- Traite le groupe : tick de chacun, puis garde à vue. Renvoie nil, ou un bilan final.
function S.group(list, now, state, car)
    local settled, tally = true, { cuffed = 0, dead = 0, escaped = 0 }
    for _, s in ipairs(list) do
        S.tick(s, now)
        if not S.settled(s) and s.mode ~= "riding" then settled = false end
        if s.mode == "cuffed" or s.mode == "riding" then tally.cuffed = tally.cuffed + 1
        elseif s.mode == "dead" then tally.dead = tally.dead + 1
        else tally.escaped = tally.escaped + 1 end
    end
    if not settled then return nil end
    if tally.cuffed == 0 then return tally end
    local k = state.custody
    if not k then
        k = { phase = "choice", list = list, since = now, car = car }
        state.custody = k
    end
    k.best = k.best or tally
    if custodyTick(k, now) then E.unblip("goal"); return k.best end
end

return S

end

modules["systems.vehicles"] = function(import)
-- systems/vehicles.lua : véhicule de service, gyrophares et sirène.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local U = import("core.ui")
local V = { siren = 0 }                      -- 0 éteint, 1 gyrophares seuls, 2 gyrophares + sirène
V.sirenNames = { [0] = "Éteints", [1] = "Gyrophares", [2] = "Gyro + sirène" }

function V.car() return V.id and E.exists(V.id) and V.id or nil end

local function near()
    for _, d in ipairs({ 7.0, 11.0, 16.0 }) do
        local x, y, z = N.offset(P.ped, 0, d, 0.6)
        if x and (not N.has("IS_POINT_ON_ROAD") or N.flag("IS_POINT_ON_ROAD", x, y, z, 0)) then
            return x, y, z, N.num("GET_ENTITY_HEADING", P.ped) or 0.0
        end
    end
    local x, y, z = N.offset(P.ped, 0, 7.0, 0.6)
    return x, y, z, N.num("GET_ENTITY_HEADING", P.ped) or 0.0
end

function V.request(entry)
    if V.pending then return U.notify("Un véhicule arrive déjà.") end
    if P.inVehicle then return U.notify("Descends d'abord de ton véhicule.") end
    local previous = V.car()
    if not previous then V.siren = 0 end
    V.pending = true
    E.spawn({ kind = "vehicle", model = entry.model, owner = "service", where = near,
        done = function(id, err)
            V.pending = false
            if not id then return U.notify("Véhicule impossible : " .. err) end
            if previous then
                N.call("SET_VEHICLE_SIREN", previous, false)
                N.call("SET_VEHICLE_HAS_MUTED_SIRENS", previous, false)
                E.discard(previous, true)
            end
            V.id, V.label = id, entry.label
            V.siren = 0
            E.blipEntity("car", id, 56, 3)
            if C.options.autoEnter and P.ped then N.call("SET_PED_INTO_VEHICLE", P.ped, id, -1) end
            U.notify(entry.label .. " prêt.")
        end })
end

function V.setSiren(mode)
    local car = V.car()
    if not car then return U.notify("Aucun véhicule de service.") end
    V.siren = mode % 3
    N.call("SET_VEHICLE_HAS_MUTED_SIRENS", car, V.siren == 1)
    N.call("SET_VEHICLE_SIREN", car, V.siren > 0)
end

function V.repair()
    local car = V.car()
    if car and N.call("SET_VEHICLE_FIXED", car) then U.notify("Véhicule réparé.") else U.notify("Réparation indisponible.") end
end

function V.tick()
    if V.id and not V.car() then
        V.id, V.siren = nil, 0
        E.unblip("car")
    end
end

function V.reset() V.id, V.pending, V.siren = nil, false, 0; E.unblip("car") end

return V

end

modules["systems.backup"] = function(import)
-- systems/backup.lua : unités de renfort (véhicule + 2 policiers) et patrouille autonome (v1.1).
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local U, W, G = import("core.ui"), import("systems.world"), import("systems.progression")
local B = { units = {}, ready = 0, serial = 0 }

function B.max() local _, k = G.rank(); return k.units end

function B.count(role)
    local n = 0
    for _, u in ipairs(B.units) do if not role or u.role == role then n = n + 1 end end
    return n
end

local function siren(u, on)
    N.call("SET_VEHICLE_SIREN", u.vehicle, on)
    N.call("SET_VEHICLE_HAS_MUTED_SIRENS", u.vehicle, false)
end

-- role "support" : aide sur la mission ; "wander" : patrouille seule dans la ville
function B.request(kind, role)
    local def = C.units[kind]
    if role == "support" and E.now < B.ready then
        return U.radio("CENTRAL", "Unités occupées, rappelle dans " .. math.ceil((B.ready - E.now) / 1000) .. " s.")
    end
    if role == "wander" and B.count("wander") > 0 then return U.notify("Une patrouille autonome roule déjà.") end
    if role == "support" and B.count("support") >= B.max() then
        return U.radio("CENTRAL", "Négatif, plus d'unité disponible pour ton grade.")
    end
    B.serial = B.serial + 1
    local u = { def = def, role = role, peds = {}, state = "loading", owner = "unit" .. B.serial }
    B.units[#B.units + 1] = u
    if role == "support" then
        B.ready = E.now + C.backupCooldownMs
        G.add("backups")
        U.radio("CENTRAL", def.label .. " en route vers ta position.")
    else U.radio("CENTRAL", "Une patrouille autonome prend son secteur.") end

    local function fail() u.state = "failed" end
    local function crew(seat)
        E.spawn({ kind = "pedin", model = def.ped, owner = u.owner, vehicle = u.vehicle, seat = seat, pedType = 6,
            done = function(id)
                if not id then return fail() end
                u.peds[#u.peds + 1] = id
                local g, w = N.hash("PLAYER"), N.hash(def.weapon)
                if g then N.call("SET_PED_RELATIONSHIP_GROUP_HASH", id, g) end   -- ne tire pas sur le joueur
                if w then N.call("GIVE_WEAPON_TO_PED", id, w, 120, false, false) end
                if seat == -1 then return crew(0) end
                N.call("SET_VEHICLE_ENGINE_ON", u.vehicle, true, true, false)
                u.state = "active"
                siren(u, role == "support")
            end })
    end
    E.spawn({ kind = "vehicle", model = def.vehicle, owner = u.owner,
        where = function() return W.roadPoint(role == "wander" and 25 or 55, role == "wander" and 60 or 110, -1) end,
        done = function(id, err)
            if not id then
                U.radio("CENTRAL", "Renfort impossible : " .. tostring(err) .. ".")
                return fail()
            end
            u.vehicle = id
            crew(-1)
        end })
end

function B.dismiss(role)
    for i = #B.units, 1, -1 do
        local u = B.units[i]
        if not role or u.role == role then
            if u.state == "active" then
                siren(u, false)
                if E.alive(u.peds[1]) then
                    N.call("TASK_VEHICLE_DRIVE_WANDER", u.peds[1], u.vehicle, 14.0, C.drive.normal)
                end
            end
            E.release(u.owner, false)
            table.remove(B.units, i)
        end
    end
end

------------------------------------------------------------ Conduite des unités
local function order(u, key, fn)             -- un ordre n'est donné que s'il change, ou toutes les 15 s
    if u.order ~= key or E.now > (u.again or 0) then
        u.order, u.again = key, E.now + 15000
        fn()
    end
end

local function driver(u) return u.peds[1] end

local function aboard(u, ped)
    if N.has("IS_PED_IN_VEHICLE") then return N.flag("IS_PED_IN_VEHICLE", ped, u.vehicle, false) end
    return N.flag("IS_PED_IN_ANY_VEHICLE", ped, false)
end

local function support(u, target)
    local s = target
    local d = driver(u)
    if s and s.mode == "flee_car" then
        if aboard(u, d) then
            order(u, "chase" .. s.ped, function()
                if not N.call("TASK_VEHICLE_CHASE", d, s.ped) then
                    N.call("TASK_VEHICLE_FOLLOW", d, u.vehicle, s.ped, 38.0, C.drive.reckless, 6)
                end
            end)
        end
    elseif s and (s.mode == "fight" or s.mode == "flee_foot" or s.mode == "surrender") then
        local far = P.distanceTo(u.vehicle) > 45
        for i, ped in ipairs(u.peds) do
            if E.alive(ped) then
                if aboard(u, ped) then
                    if far then
                        if i == 1 then order(u, "join", function()
                            N.call("TASK_VEHICLE_FOLLOW", d, u.vehicle, P.ped, 28.0, C.drive.rushed, 12)
                        end) end
                    elseif E.now > (u["l" .. i] or 0) then
                        u["l" .. i], u.order = E.now + 6000, "foot"
                        N.call("TASK_LEAVE_VEHICLE", ped, u.vehicle, 0)
                    end
                elseif s.mode == "fight" and u["c" .. i] ~= s.ped then
                    u["c" .. i] = s.ped
                    N.call("TASK_COMBAT_PED", ped, s.ped, 0, 16)
                elseif s.mode ~= "fight" and E.now > (u["g" .. i] or 0) then
                    u["g" .. i] = E.now + 4000
                    N.call("TASK_GO_TO_ENTITY", ped, s.ped, -1, 4.0, 2.5, 2.0, 0)
                end
            end
        end
    elseif aboard(u, d) then
        order(u, "follow", function()
            N.call("TASK_VEHICLE_FOLLOW", d, u.vehicle, P.vehicle or P.ped, 26.0, C.drive.rushed, 12)
        end)
    end
end

-- target() renvoie le suspect prioritaire de la mission en cours, ou nil
function B.tick(target)
    if E.now < (B.nextTick or 0) then return end
    B.nextTick = E.now + 400
    for i = #B.units, 1, -1 do
        local u = B.units[i]
        local lost = u.state == "failed"
            or u.state == "active" and (not E.exists(u.vehicle) or not E.alive(driver(u)))
        if lost then
            if u.state == "active" then U.radio("CENTRAL", "On a perdu le contact avec une unité.") end
            E.release(u.owner, false)
            table.remove(B.units, i)
        elseif u.state == "active" then
            if u.role == "wander" then
                order(u, "wander" .. tostring(u.stuck), function()
                    N.call("TASK_VEHICLE_DRIVE_WANDER", driver(u), u.vehicle, 14.0, C.drive.normal)
                    N.call("SET_PED_KEEP_TASK", driver(u), true)
                    u.again = E.now + 60000
                end)
                if P.distanceTo(u.vehicle) > 450 then
                    E.release(u.owner, true)
                    table.remove(B.units, i)
                end
            else support(u, target) end
        end
    end
end

function B.reset() B.units, B.ready, B.nextTick = {}, 0, 0 end

return B

end

modules["systems.dispatch"] = function(import)
-- systems/dispatch.lua : central radio, codes et vérifications.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local U, W = import("core.ui"), import("systems.world")
local D = { unit = math.random(10, 49), log = {} }

function D.say(text)
    U.radio("CENTRAL", text)
    table.insert(D.log, 1, text)
    if #D.log > 8 then table.remove(D.log) end
end

function D.me(text) U.radio("UNITÉ " .. D.unit, text, 3500) end

function D.position()
    local place, d = W.nearest(C.places)
    D.me("Unité " .. D.unit .. " en service, secteur " .. place[1] .. ".")
    D.say("Reçu unité " .. D.unit .. ", position notée à " .. math.floor(d) .. " m de " .. place[1] .. ".")
end

function D.checkPlate(plateOf)               -- plateOf : véhicule d'une mission, sinon celui devant le joueur
    local v = plateOf or (W.vehicleAhead() or {}).vehicle
    if not v then return D.say("Aucun véhicule devant toi, répète la plaque.") end
    local plate = W.plate(v)
    D.me("Demande de vérification, plaque " .. plate .. ".")
    -- même plaque, même réponse
    local h = 0
    for i = 1, #plate do h = (h * 31 + plate:byte(i)) % 997 end
    D.say("Plaque " .. plate .. " : " .. (h % 9 == 0 and "signalée volée. Prudence." or h % 5 == 0
        and "assurance expirée." or "rien à signaler."))
end

return D

end

modules["systems.missions"] = function(import)
-- systems/missions.lua : cycle de vie des missions, récompenses, historique.
-- Une mission : { label, needsCar, start(ctx), tick(ctx, now) -> nil | résultat, stop(ctx) }
-- résultat : { ok, text, xp, money, stat } ou { switch = id, opts = {...} }
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local U, Menu = import("core.ui"), import("core.menu")
local G, D, B, W = import("systems.progression"), import("systems.dispatch"), import("systems.backup"), import("systems.world")
local M = { defs = {}, serial = 0 }

M.order = { "patrol", "traffic", "emergency", "pursuit" }

function M.register(id, def) M.defs[id] = def end

function M.create(id, opts, owner)
    M.serial = M.serial + 1
    local ctx = { id = id, def = M.defs[id], label = M.defs[id].label, opts = opts or {},
        owner = owner or ("mission" .. M.serial), t0 = E.now, suspects = {} }
    ctx.def.start(ctx)
    return ctx
end

local function dispose(ctx, immediate)
    if ctx.def.stop then ctx.def.stop(ctx, immediate) end
    for _, key in ipairs({ "goal", "target" }) do E.unblip(key) end
    E.release(ctx.owner, immediate)
    U.objective(nil)
    if ctx.menuOpen then Menu.close(); ctx.menuOpen = nil end
end
M.dispose = dispose

-- Fait avancer ctx. Renvoie ctx (ou la mission qui l'a remplacé), puis le résultat s'il est fini.
function M.step(ctx, now)
    local r = ctx.def.tick(ctx, now)
    if not r then return ctx end
    if r.switch then
        if ctx.menuOpen then Menu.close() end
        E.unblip("target")
        return M.create(r.switch, r.opts, ctx.owner)
    end
    dispose(ctx, false)
    B.dismiss("support")
    if r.ok then
        G.add("missions")
        if r.stat then G.add(r.stat) end
        if G.briefed then r.xp, G.briefed = (r.xp or 0) * 1.1, false end
        G.reward(r.xp or 0, r.money or 0)
        table.insert(G.reports, 1, ctx.label)
        while #G.reports > 6 do table.remove(G.reports) end
        G.log(ctx.label, "Réussie", r.xp)
        D.say(r.text .. " +" .. math.floor(r.xp or 0) .. " XP.")
        U.sound("CHECKPOINT_PERFECT")
    else
        G.add("failed")
        G.reward(C.xp.failed, 0)
        G.log(ctx.label, "Échouée", C.xp.failed)
        D.say(r.text)
    end
    G.save()
    return nil, r
end

function M.start(id, opts)
    if M.current then return U.notify("Termine d'abord la mission en cours.") end
    if not N.canSpawn then return U.notify("Missions indisponibles : natives de création absentes.") end
    M.current = M.create(id, opts)
end

function M.abort(reason, immediate)
    local ctx = M.current
    if not ctx then return end
    M.current = nil
    dispose(ctx, immediate)
    B.dismiss("support")
    G.log(ctx.label, "Interrompue", 0)
    if reason then U.notify("Mission interrompue : " .. reason .. ".") end
end

function M.tick(now)
    if M.current then M.current = M.step(M.current, now) end
end

-- Suspect prioritaire (pour les renforts), y compris dans l'événement d'une patrouille
function M.target()
    local ctx = M.current
    if ctx and ctx.sub then ctx = ctx.sub end
    if not ctx then return nil end
    local best
    for _, s in ipairs(ctx.suspects) do
        if s.mode == "fight" then return s end
        if s.mode == "flee_car" or s.mode == "flee_foot" or s.mode == "surrender" then best = best or s end
    end
    return best
end

function M.active() local c = M.current; return c and (c.sub or c) end

-- Outils communs ------------------------------------------------------------
-- Bilan d'un groupe de suspects vers un résultat de mission.
function M.outcome(tally, baseXp, baseMoney, stat)
    if tally.cuffed > 0 then
        return { ok = true, stat = stat, xp = baseXp + 30 * (tally.cuffed - 1), money = baseMoney,
            text = "Situation sous contrôle, " .. tally.cuffed .. " interpellation(s)." }
    end
    if tally.dead > 0 then
        return { ok = true, stat = stat, xp = baseXp * C.xp.dead, money = baseMoney * C.xp.dead,
            text = "Menace neutralisée. Un rapport sera demandé." }
    end
    return { ok = false, text = "Les suspects ont disparu. Fin de l'intervention." }
end

return M

end

modules["missions.traffic_stop"] = function(import)
-- missions/traffic_stop.lua : contrôle routier complet.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local U, I, Menu = import("core.ui"), import("core.input"), import("core.menu")
local W, S, G, V, D = import("systems.world"), import("systems.suspects"), import("systems.progression"),
    import("systems.vehicles"), import("systems.dispatch")
local T = { label = "Contrôle routier" }

function T.start(ctx)
    ctx.phase = "search"
    ctx.since, ctx.started = E.now, E.now
    if ctx.opts.vehicle then ctx.found = ctx.opts end
    D.say("Contrôle routier autorisé. Place-toi derrière un véhicule.")
end

local function take(ctx, c)
    if not E.find(c.vehicle) and not W.adopt(c, ctx.owner) then return false end
    ctx.car, ctx.driver = c.vehicle, c.driver
    ctx.name, ctx.plate = W.vehicleName(c.model or 0), W.plate(c.vehicle)
    ctx.suspect = S.new(c.driver, c.vehicle, W.chance(25))
    ctx.suspects = { ctx.suspect }
    E.blipEntity("target", c.vehicle, 225, 5)
    return true
end

local function search(ctx, now)
    U.objective("Trouve un véhicule à contrôler : roule derrière lui")
    if now >= (ctx.scan or 0) then ctx.scan = now + 350; ctx.candidate = W.vehicleAhead() end
    local f = ctx.found
    if f and (not N.flag("DOES_ENTITY_EXIST", f.vehicle) or P.distanceTo(f.vehicle) > 350) then
        E.unblip("target")                   -- véhicule signalé perdu : on repart sur le trafic
        if E.find(f.vehicle) then E.discard(f.vehicle, false); E.discard(f.driver, false) end
        ctx.found, ctx.requested, ctx.since = nil, nil, now
    end
    if now - ctx.started > 420000 then return { ok = false, text = "Aucun véhicule contrôlé. Reprends ta patrouille." } end
    local c = ctx.found or ctx.candidate
    if c and N.flag("DOES_ENTITY_EXIST", c.vehicle) and P.distanceTo(c.vehicle) < 32 then
        U.prompt("Flèche droite : contrôler " .. W.vehicleName(c.model or 0))
        if I.hit("right") and take(ctx, c) then
            ctx.phase, ctx.since = "order", now
            if V.car() and P.vehicle == V.car() then V.setSiren(1) end
            D.me("Contrôle d'une " .. ctx.name .. ", plaque " .. ctx.plate .. ".")
        end
    elseif now - ctx.since > 45000 and not ctx.requested then  -- trafic vide : véhicule créé
        ctx.requested = true
        W.spawnCivil(ctx.owner, 35, 70, function(v)
            if v then ctx.found = v; E.blipEntity("target", v.vehicle, 225, 5); D.say("Véhicule suspect signalé devant toi.")
            else ctx.requested, ctx.since = nil, now end
        end)
    end
end

local function order(ctx, now)               -- le conducteur obéit ou s'enfuit
    U.objective("Reste derrière le véhicule, il se range")
    if not ctx.decided and now - ctx.since > 1800 then
        ctx.decided = true
        if W.chance(C.options.fleePercent) then
            U.radio("CENTRAL", "Le véhicule refuse d'obtempérer ! Poursuite autorisée.")
            return { switch = "pursuit", opts = { vehicle = ctx.car, driver = ctx.driver, model = ctx.name, plate = ctx.plate, fleeing = true } }
        end
        local x, y, z = N.offset(ctx.car, 3.2, 28.0, 0)
        if x then
            N.call("TASK_VEHICLE_DRIVE_TO_COORD", ctx.driver, ctx.car, x, y, z, 9.0, 0,
                N.num("GET_ENTITY_MODEL", ctx.car) or 0, C.drive.normal, 3.0, 6.0)
        end
        ctx.halt = now + 3500
    end
    if ctx.halt and now >= ctx.halt then
        ctx.halt = now + 4000                -- entretient l'arrêt
        N.call("TASK_VEHICLE_TEMP_ACTION", ctx.driver, ctx.car, 27, 6000)
    end
    local speed = N.num("GET_ENTITY_SPEED", ctx.car)
    if ctx.decided and now - ctx.since > 5500 and ((speed and speed < 0.6) or (not speed and now - ctx.since > 12000)) then
        ctx.phase, ctx.who = "approach", W.identity(ctx.driver)
        U.radio("TOI", "Coupez le moteur. Motif : " .. ctx.who.reason .. ".", 5000)
    elseif now - ctx.since > 60000 then
        return { ok = false, text = "Le véhicule ne s'est pas rangé. Contrôle abandonné." }
    end
end

------------------------------------------------------------ Dialogue avec le conducteur
local function interaction(ctx)
    return function()
        local id = ctx.who
        local function decide(level) return function() ctx.decision = level; Menu.close(); ctx.menuOpen = nil end end
        return { title = id.name .. "  -  " .. ctx.plate, items = {
            { label = "Demander les papiers", right = ctx.sawPapers and id.licence or "?",
              desc = ctx.sawPapers and (id.name .. ", né(e) en " .. id.born .. ". Permis " .. id.licence .. ". "
                  .. (id.wanted and "FICHE DE RECHERCHE ACTIVE." or "Casier vierge.")) or "Identité, permis et fichier des personnes recherchées.",
              run = function() ctx.sawPapers = true end },
            { label = "Contrôler la plaque", right = ctx.sawPlate and (id.stolen and "volée" or "en règle") or "?",
              desc = ctx.sawPlate and (id.stolen and "Véhicule déclaré VOLÉ." or "Véhicule en règle.") or "Interroge le central.",
              run = function() ctx.sawPlate = true end },
            { label = "Test d'alcoolémie", right = ctx.sawAlcohol and string.format("%.1f g/l", id.alcohol) or "?",
              desc = "Amende dès 0,5 g/l, arrestation dès 0,8 g/l.", run = function() ctx.sawAlcohol = true end },
            { label = "Fouiller le véhicule", right = ctx.sawSearch and (id.contraband and "suspect" or "rien") or "?",
              desc = ctx.sawSearch and (id.contraband and "Marchandise illégale trouvée." or "Rien d'illégal.") or "Coffre et habitacle.",
              run = function() ctx.sawSearch = true end },
            { label = "Donner un avertissement", desc = "Motif du contrôle : " .. id.reason .. ".", run = decide(1) },
            { label = "Dresser une amende", desc = "Vitesse, feu rouge, permis non valide ou alcool dès 0,5 g/l.", run = decide(2) },
            { label = "Arrêter le conducteur", desc = "Personne recherchée, véhicule volé, marchandise illégale ou alcool dès 0,8 g/l.", run = decide(3) },
        } }
    end
end

local function conclude(ctx, level)
    local right = level == ctx.who.expected
    if level == 2 then G.add("fines") end
    local text = right and "Contrôle terminé, bonne décision."
        or level > ctx.who.expected and "Contrôle terminé. Sanction jugée trop sévère."
        or "Contrôle terminé. Des infractions sont passées."
    return { ok = true, stat = "traffic", text = text, xp = right and C.xp.traffic or C.xp.trafficWrong,
        money = right and C.money.traffic or 0 }
end

local function approach(ctx, now)
    if now >= ctx.halt then
        ctx.halt = now + 4000
        N.call("TASK_VEHICLE_TEMP_ACTION", ctx.driver, ctx.car, 27, 6000)
    end
    local near = not P.inVehicle and P.distanceTo(ctx.driver) < 3.8
    if not ctx.menuOpen then
        U.objective(P.inVehicle and "Descends et va voir le conducteur" or "Approche-toi du conducteur")
        if near then
            U.prompt("Flèche droite : parler au conducteur")
            if I.hit("right") then ctx.menuOpen = true; U.objective(nil); Menu.open(interaction(ctx)) end
        end
    elseif not Menu.isOpen() or not near then
        if Menu.isOpen() then Menu.close() end
        ctx.menuOpen = nil
    end
    local level = ctx.decision
    if level == 3 then
        ctx.phase = "arrest"
        if W.chance(18) then
            return { switch = "pursuit", opts = { vehicle = ctx.car, driver = ctx.driver, model = ctx.name, plate = ctx.plate, fleeing = true } }
        end
        N.call("TASK_LEAVE_VEHICLE", ctx.driver, ctx.car, 0)
        ctx.suspect.mode, ctx.suspect.since = "bail_calm", now
    elseif level then
        N.call("SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", ctx.driver, false)
        N.call("TASK_VEHICLE_DRIVE_WANDER", ctx.driver, ctx.car, 14.0, C.drive.normal)
        return conclude(ctx, level)
    end
end

function T.tick(ctx, now)
    if ctx.car and ctx.phase ~= "arrest" then
        if not E.exists(ctx.car) or not E.exists(ctx.driver) then return { ok = false, text = "Véhicule perdu de vue." } end
        if not E.alive(ctx.driver) then return { ok = false, text = "Le conducteur est mort. Contrôle annulé." } end
        if P.distanceTo(ctx.car) > 220 then return { ok = false, text = "Tu t'es trop éloigné. Contrôle annulé." } end
    end
    if ctx.phase == "search" then return search(ctx, now) end
    if ctx.phase == "order" then return order(ctx, now) end
    if ctx.phase == "approach" then return approach(ctx, now) end
    -- arrestation
    local s = ctx.suspect
    if s.mode == "bail_calm" then
        if not S.inCar(s) or now - s.since > 5000 then
            if W.chance(15) then S.fleeFoot(s) else S.surrender(s) end
        end
        return
    end
    U.objective(s.mode == "surrender" and "Menotte le conducteur" or s.mode == "flee_foot" and "Rattrape le suspect !" or nil)
    local tally = S.group(ctx.suspects, now, ctx, V.car())
    if not tally then return end
    if tally.cuffed > 0 then return conclude(ctx, 3) end
    if tally.dead > 0 then return { ok = false, text = "Le conducteur est mort. Une enquête est ouverte." } end
    return { ok = false, text = "Le conducteur s'est échappé." }
end

return T

end

modules["missions.pursuit"] = function(import)
-- missions/pursuit.lua : véhicule recherché, poursuite, renforts, herse, interpellation.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local U, W, S = import("core.ui"), import("systems.world"), import("systems.suspects")
local V, D = import("systems.vehicles"), import("systems.dispatch")
local M = import("systems.missions")
local X = { label = "Poursuite" }

local function setTarget(ctx, v)
    ctx.car = v.vehicle
    ctx.name = type(v.model) == "string" and v.model or W.vehicleName(v.model or 0)
    ctx.plate = v.plate or W.plate(v.vehicle)
    ctx.suspect = S.new(v.driver, v.vehicle, W.chance(35))
    ctx.suspects = { ctx.suspect }
    E.blipEntity("target", v.vehicle, 225, 1)
    ctx.phase, ctx.since = "approach", E.now
end

function X.start(ctx)
    ctx.phase, ctx.since = "find", E.now
    if ctx.opts.vehicle then
        setTarget(ctx, ctx.opts)
        if ctx.opts.fleeing then S.fleeCar(ctx.suspect); ctx.phase = "chase" end
    else D.say("Recherche d'un véhicule signalé dans ton secteur...") end
end

local function announce(ctx)
    D.say("Véhicule recherché : " .. ctx.name .. ", plaque " .. ctx.plate .. ". Rattrape-le.")
end

function X.spikes()                          -- action du menu radio (Sergent et plus)
    local ctx = M.active()
    if not ctx or ctx.id ~= "pursuit" or ctx.phase ~= "chase" then return U.notify("Aucune poursuite en cours.") end
    if ctx.spiked then return U.notify("Herse déjà utilisée sur cette poursuite.") end
    if ctx.suspect.mode ~= "flee_car" or P.distanceTo(ctx.car) > 150 then return U.notify("Rapproche-toi du véhicule (150 m).") end
    local done
    for _, wheel in ipairs({ 0, 1, 4, 5 }) do
        if N.call("SET_VEHICLE_TYRE_BURST", ctx.car, wheel, false, 1000.0) then done = true end
    end
    if not done then return U.notify("Herse indisponible sur cette version.") end
    ctx.spiked = true
    D.say("Herse déployée, ses pneus sont touchés !")
end

function X.tick(ctx, now)
    if ctx.phase == "find" then
        U.objective("Le central localise le véhicule recherché")
        if now >= (ctx.scan or 0) and not ctx.requested then
            ctx.scan = now + 700
            local c = W.vehicleAround(60, 130)
            if c and W.adopt(c, ctx.owner) then setTarget(ctx, c); announce(ctx)
            elseif now - ctx.since > 12000 then
                ctx.requested = true
                W.spawnCivil(ctx.owner, 70, 120, function(v)
                    if v then setTarget(ctx, v); announce(ctx)
                    else ctx.requested, ctx.since, ctx.misses = nil, now, (ctx.misses or 0) + 1 end
                end)
            end
        end
        if (ctx.misses or 0) >= 3 then return { ok = false, text = "Aucun véhicule localisé. Rejoins une route fréquentée." } end
        return
    end

    local s = ctx.suspect
    if ctx.phase == "approach" then
        if not E.exists(ctx.car) or not E.exists(ctx.driver or s.ped) then return { ok = false, text = "Véhicule perdu de vue." } end
        local d = P.distanceTo(ctx.car)
        U.objective("Rejoins la " .. ctx.name .. " recherchée (" .. math.floor(d) .. " m)")
        if d < 32 then
            U.radio("CENTRAL", "Il t'a vu, il accélère ! Poursuite autorisée.")
            S.fleeCar(s)
            ctx.phase = "chase"
        elseif d > 650 or now - ctx.since > 300000 then
            return { ok = false, text = "Trace du véhicule perdue." }
        end
        return
    end

    if s.mode == "flee_car" then
        U.objective(s.lost and "Tu le perds, accélère !" or "Suis le véhicule et force-le à s'arrêter (" .. math.floor(s.distance or 0) .. " m)")
        if not ctx.hint and now - s.chaseStart > 15000 then
            ctx.hint = true
            D.say("Tu peux demander des renforts dans le menu (L1 + R1).")
        end
    elseif s.mode == "flee_foot" then
        U.objective("Il fuit à pied : vise-le, taser ou rattrape-le")
        E.blipEntity("target", s.ped, 1, 1)
    elseif s.mode == "fight" then
        U.objective("Suspect armé ! Neutralise-le")
        E.blipEntity("target", s.ped, 1, 1)
    elseif s.mode == "surrender" then U.objective("Le suspect se rend : menotte-le") end
    local tally = S.group(ctx.suspects, now, ctx, V.car())
    if tally then return M.outcome(tally, C.xp.pursuit, C.money.pursuit, "pursuit") end
end

return X

end

modules["missions.emergency"] = function(import)
-- missions/emergency.lua : appel radio, trajet, scène, résolution.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local U, I, W, S = import("core.ui"), import("core.input"), import("systems.world"), import("systems.suspects")
local V, D = import("systems.vehicles"), import("systems.dispatch")
local M = import("systems.missions")
local X = { label = "Intervention urgente" }

-- act : ce que font les suspects quand le joueur arrive
local CALLS = {
    { name = "Braquage",       call = "Braquage en cours", count = 2, armed = 100, act = "fight" },
    { name = "Bagarre",        call = "Bagarre sur la voie publique", count = 2, armed = 0, act = "brawl" },
    { name = "Individu armé",  call = "Individu armé signalé", count = 1, armed = 100, act = "mixed" },
    { name = "Vol à l'arraché", call = "Voleur repéré par un témoin", count = 1, armed = 20, act = "flee" },
    { name = "Cambriolage",    call = "Cambriolage signalé", count = 2, armed = 40, act = "mixed" },
}

function X.start(ctx)
    ctx.call, ctx.place = W.pick(CALLS), W.callPlace()
    ctx.phase, ctx.since = "travel", E.now
    ctx.label = X.label .. " : " .. ctx.call.name
    local p = ctx.place
    E.blipCoord("goal", p[2], p[3], p[4], 161, 1, true)
    D.say(ctx.call.call .. ", " .. p[1] .. ". Toutes unités, code 3.")
end

local function spawnScene(ctx)
    ctx.phase, ctx.pending = "spawning", ctx.call.count
    local p = ctx.place
    for i = 1, ctx.call.count do
        E.spawn({ kind = "ped", model = W.pick(C.thugPeds), owner = ctx.owner,
            where = function()
                local x, y = p[2] + math.random(-50, 50) / 10 + i * 1.6, p[3] + math.random(-50, 50) / 10
                return x, y, p[4] + 0.6, math.random(0, 359) + 0.0
            end,
            done = function(id)
                ctx.pending = ctx.pending - 1
                if id then
                    local s = S.new(id, nil, W.chance(ctx.call.armed))
                    ctx.suspects[#ctx.suspects + 1] = s
                    N.call("TASK_WANDER_STANDARD", id, 10.0, 10)
                end
            end })
    end
end

local function react(ctx)                    -- le joueur est repéré
    local act = ctx.call.act
    ctx.phase = "resolve"
    for _, s in ipairs(ctx.suspects) do
        if act == "brawl" then
            if W.chance(60) then S.surrender(s) else S.fleeFoot(s) end
        elseif act == "flee" or (act == "mixed" and not s.armed) then S.fleeFoot(s)
        elseif act == "mixed" and W.chance(35) then S.surrender(s)
        else S.fight(s) end
    end
    U.radio("TOI", "Police ! Plus un geste !", 3000)
end

function X.tick(ctx, now)
    local p = ctx.place
    if ctx.phase == "travel" then
        local d = P.distance(p[2], p[3], p[4])
        U.objective("Rends-toi à " .. p[1] .. " (" .. math.floor(d) .. " m)")
        if d < 130 then spawnScene(ctx)
        elseif now - ctx.since > C.emergencyLimitMs then
            return { ok = false, text = "Trop tard, une autre unité a pris l'appel." }
        end
    elseif ctx.phase == "spawning" then
        U.objective("Approche avec prudence")
        if ctx.pending <= 0 then
            if #ctx.suspects == 0 then return { ok = false, text = "Fausse alerte, personne sur place." } end
            ctx.phase = "arrive"
            E.unblip("goal")
            E.blipEntity("target", ctx.suspects[1].ped, 1, 1)
            if ctx.call.act == "brawl" and #ctx.suspects == 2 then
                N.call("TASK_COMBAT_PED", ctx.suspects[1].ped, ctx.suspects[2].ped, 0, 16)
                N.call("TASK_COMBAT_PED", ctx.suspects[2].ped, ctx.suspects[1].ped, 0, 16)
            end
        end
    elseif ctx.phase == "arrive" then
        U.objective("Interviens sur la scène")
        local near = 1e9
        for _, s in ipairs(ctx.suspects) do
            if E.alive(s.ped) then near = math.min(near, P.distanceTo(s.ped)) end
        end
        if near < 25 then react(ctx)
        elseif near > 1e8 then return { ok = false, text = "Les suspects ont quitté les lieux." }
        elseif now - ctx.since > C.emergencyLimitMs + 180000 then return { ok = false, text = "Intervention abandonnée." } end
    else
        local open
        for _, s in ipairs(ctx.suspects) do if not S.settled(s) and s.mode ~= "riding" then open = open or s end end
        if open then
            E.blipEntity("target", open.ped, 1, 1)
            U.objective(open.mode == "fight" and "Suspect armé ! Neutralise-le" or open.mode == "surrender"
                and "Menotte le suspect" or "Il fuit : vise-le, taser ou rattrape-le")
        end
        local tally = S.group(ctx.suspects, now, ctx, V.car())
        if tally then return M.outcome(tally, C.xp.emergency, C.money.emergency, "emergency") end
    end
end

return X

end

modules["missions.patrol"] = function(import)
-- missions/patrol.lua : patrouille libre, événements aléatoires, XP régulière.
local C, P, E = import("config"), import("core.player"), import("core.entities")
local U, I, W = import("core.ui"), import("core.input"), import("systems.world")
local G, D, V = import("systems.progression"), import("systems.dispatch"), import("systems.vehicles")
local M = import("systems.missions")
local X = { label = "Patrouille" }

local EVENTS = {
    { id = "pursuit",   text = "Véhicule recherché repéré près de toi." },
    { id = "emergency", text = "Appel urgent dans ton secteur." },
    { id = "traffic",   text = "Conduite dangereuse signalée près de toi." },
}

local function plan(ctx, now)
    local base = C.options.eventSeconds * 1000
    ctx.nextEvent = now + base * (0.6 + math.random() * 0.8)
end

function X.start(ctx)
    ctx.nextTick, ctx.done = E.now + 180000, 0
    plan(ctx, E.now)
    D.say("Patrouille libre. On t'appelle dès qu'il se passe quelque chose.")
end

function X.stop(ctx, immediate)
    if ctx.sub then M.dispose(ctx.sub, immediate); ctx.sub = nil end
end

function X.tick(ctx, now)
    if ctx.sub then                          -- événement accepté en cours
        local result
        ctx.sub, result = M.step(ctx.sub, now)
        if not ctx.sub then
            if result and result.ok then G.add("events"); ctx.done = ctx.done + 1 end
            plan(ctx, now)
        end
        return
    end
    if now >= ctx.nextTick then              -- rouler paie aussi, à condition de bouger
        if not ctx.x or P.distance(ctx.x, ctx.y, ctx.z) > 150 then
            G.reward(C.xp.patrolTick, C.money.patrolTick)
            U.notify("Patrouille : +" .. C.xp.patrolTick .. " XP")
        end
        ctx.nextTick, ctx.x, ctx.y, ctx.z = now + 180000, P.x, P.y, P.z
    end
    if ctx.offer then
        U.objective(ctx.offer.text)
        U.prompt("Flèche droite : accepter")
        if I.hit("right") then
            local id = ctx.offer.id
            ctx.offer = nil
            D.me("Reçu, je prends l'appel.")
            ctx.sub = M.create(id, {})
        elseif now > ctx.offerEnd then
            ctx.offer = nil
            D.say("Appel transmis à une autre unité.")
            plan(ctx, now)
        end
        return
    end
    U.objective(nil)
    if now >= ctx.nextEvent then
        ctx.offer, ctx.offerEnd = W.pick(EVENTS), now + 20000
        U.radio("CENTRAL", ctx.offer.text .. " Qui est disponible ?")
        U.sound("Event_Message_Purple")
    end
end

return X

end

modules["systems.service"] = function(import)
-- systems/service.lua : prise et fin de service.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local U, G, D = import("core.ui"), import("systems.progression"), import("systems.dispatch")
local V, B, M = import("systems.vehicles"), import("systems.backup"), import("systems.missions")
local S = { on = false }

function S.start()
    if S.on then return end
    local kind, why = P.context()
    if kind then return U.notify("Impossible : " .. why .. ".") end
    S.on, S.since, S.minuteAt = true, E.now, E.now + 60000
    if C.options.shield then P.shield(true) end
    P.equip()
    local _, rank = G.rank()
    D.say("Unité " .. D.unit .. " en service. Bonne garde, " .. rank.name .. ".")
    if not N.canSpawn then U.notify("Création de véhicules et PNJ indisponible : voir Paramètres > Diagnostic.") end
end

-- immediate : tout supprimer maintenant (contexte interdit, erreur, fermeture)
function S.stop(reason, immediate)
    if not S.on then return end
    M.abort(nil, immediate)
    B.dismiss()
    S.on = false
    P.shield(false)
    P.unequip()
    V.reset()
    E.unblipAll()
    if immediate then E.releaseAll() else E.release("service", true) end
    G.save()
    U.goal = nil
    U.radio("CENTRAL", reason and ("Fin de service : " .. reason .. ".") or "Fin de service enregistrée. Repose-toi.")
end

function S.tick(now)
    if now >= S.minuteAt then S.minuteAt = now + 60000; G.add("minutes") end
    V.tick()
    M.tick(now)
    B.tick(M.target())
end

return S

end

modules["systems.pages"] = function(import)
-- systems/pages.lua : contenu du menu principal et de ses sous-menus.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local Menu, U = import("core.menu"), import("core.ui")
local G, S, M, V, B, D = import("systems.progression"), import("systems.service"), import("systems.missions"),
    import("systems.vehicles"), import("systems.backup"), import("systems.dispatch")
local Pursuit = import("missions.pursuit")
local A = {}

local OFF = "Prends d'abord ton service."
local function needDuty() return not S.on and OFF or nil end
local function needRank(r)
    if not S.on then return OFF end
    if G.rank() < r then return "Grade requis : " .. C.ranks[r].name .. "." end
end

function A.missions()
    local items = {}
    if M.current then
        items[1] = { label = "Abandonner la mission", desc = "En cours : " .. M.active().label .. ".",
            run = function() M.abort("abandon", false); Menu.refresh() end }
    end
    local desc = {
        patrol = "Roule librement. Des événements aléatoires te sont proposés.",
        traffic = "Trouve un véhicule, fais-le s'arrêter, contrôle le conducteur, décide.",
        emergency = "Appel radio, destination sur la carte, intervention sur place.",
        pursuit = "Un véhicule recherché est dans le secteur. Retrouve-le et arrête-le.",
    }
    for _, id in ipairs(M.order) do
        items[#items + 1] = { label = M.defs[id].label, desc = desc[id],
            locked = needDuty() or (M.current and "Termine d'abord la mission en cours.") or nil,
            run = function() Menu.close(); M.start(id) end }
    end
    return { title = "MISSIONS", items = items }
end

function A.vehicles()
    local car = V.car()
    local items = {
        { label = "Gyrophares", right = V.sirenNames[V.siren], locked = not car and "Aucun véhicule de service." or nil,
          desc = "Éteints, lumières seules, ou lumières et sirène.",
          change = function(d) V.setSiren(V.siren + d) end },
        { label = "Réparer", locked = not car and "Aucun véhicule de service." or nil, run = V.repair },
    }
    for _, v in ipairs(C.vehicles) do
        items[#items + 1] = { label = v.label, right = v.rank > 1 and C.ranks[v.rank].name or nil, locked = needRank(v.rank),
            desc = "Apparaît devant toi et remplace le véhicule actuel.",
            run = function() Menu.close(); V.request(v) end }
    end
    return { title = "VÉHICULES", items = items }
end

function A.backup()
    local items = {}
    for _, k in ipairs({ "patrol", "sheriff", "swat" }) do
        local u = C.units[k]
        items[#items + 1] = { label = u.label, right = u.rank > 1 and C.ranks[u.rank].name or nil, locked = needRank(u.rank),
            desc = "Deux policiers en véhicule. Actives : " .. B.count("support") .. " / " .. B.max() .. ".",
            run = function() B.request(k, "support") end }
    end
    items[#items + 1] = { label = "Patrouille autonome", locked = needDuty(), desc = "Une voiture patrouille seule en ville (fonction de la v1.1).",
        run = function() B.request("patrol", "wander") end }
    items[#items + 1] = { label = "Renvoyer les unités", locked = needDuty(), run = function() B.dismiss(); U.notify("Unités renvoyées.") end }
    return { title = "RENFORTS", items = items }
end

function A.radio()
    local lock = needDuty()
    local ctx = M.active()
    return { title = "RADIO", items = {
        { label = "Annoncer ma position", locked = lock, run = D.position },
        { label = "Vérifier une plaque", locked = lock, desc = "Véhicule de la mission, sinon celui devant toi.",
          run = function() D.checkPlate(ctx and ctx.car) end },
        { label = "Demander des renforts", locked = lock, page = A.backup },
        { label = "Demander une herse", right = "Sergent", locked = needRank(3), desc = "Crève les pneus du fuyard, une fois par poursuite.",
          run = Pursuit.spikes },
        { label = "Répéter la mission", locked = lock, run = function()
            D.say(ctx and ("Mission en cours : " .. ctx.label .. ".") or "Aucune mission en cours.") end },
        { label = "Derniers messages", page = function()
            local items = {}
            for i, t in ipairs(D.log) do items[i] = { label = i .. ". " .. U.short(t, 38), desc = t } end
            if #items == 0 then items[1] = { label = "Aucun message" } end
            return { title = "DERNIERS MESSAGES", items = items }
        end },
    } }
end

function A.profile()
    local r, k = G.rank()
    local _, text = G.progress()
    local items = {
        { label = "Grade", right = k.name },
        { label = "Expérience", right = text },
        { label = "Primes (fictives)", right = G.money .. " $", desc = "N'ajoute aucun argent dans ta partie." },
        { label = "Unité", right = tostring(D.unit) },
        { label = "Renforts simultanés", right = tostring(k.units) },
        { label = "Historique des missions", page = function()
            local list = {}
            for i, h in ipairs(G.history) do list[i] = { label = U.short(h.label, 30), right = h.result, desc = h.label .. ". +" .. h.xp .. " XP." } end
            if #list == 0 then list[1] = { label = "Aucune mission pour l'instant" } end
            return { title = "HISTORIQUE", items = list }
        end },
    }
    for i, rank in ipairs(C.ranks) do
        items[#items + 1] = { label = rank.name, right = i <= r and "obtenu" or (rank.xp .. " XP") }
    end
    return { title = "PROFIL POLICIER", items = items }
end

function A.stats()
    local items = {}
    for _, s in ipairs(G.statLabels) do items[#items + 1] = { label = s[2], right = tostring(G.stats[s[1]] or 0) } end
    return { title = "STATISTIQUES", items = items }
end

function A.diagnostic()
    local items = { { label = "Lua", right = _VERSION }, { label = "Sauvegarde", desc = "État : " .. G.storage .. "." } }
    for _, g in ipairs(N.report or {}) do
        local ok = g.total - #g.missing
        items[#items + 1] = { label = g.name, right = #g.missing == 0 and "OK" or (math.max(0, ok) .. " / " .. g.total),
            desc = #g.missing == 0 and "Toutes les natives sont présentes." or "Absentes : " .. U.short(table.concat(g.missing, ", "), 220) }
    end
    return { title = "DIAGNOSTIC", items = items }
end

function A.settings()
    local o = C.options
    local function toggle(label, key, desc, after)
        return { label = label, right = o[key] and "Oui" or "Non", desc = desc,
            change = function() o[key] = not o[key]; if after then after() end; G.dirty = true end }
    end
    local function number(label, key, lo, hi, step, unit, desc)
        return { label = label, right = o[key] .. unit, desc = desc,
            change = function(d) o[key] = math.max(lo, math.min(hi, o[key] + d * step)); G.dirty = true end }
    end
    return { title = "PARAMÈTRES", items = {
        toggle("Bandeau de service", "hud", "Grade, XP et mission en bas de l'écran."),
        toggle("Pas d'étoiles en service", "shield", "La police te laisse tranquille pendant le service.",
            function() if S.on then P.shield(o.shield) end end),
        toggle("Monter directement", "autoEnter", "Tu apparais au volant du véhicule demandé."),
        toggle("Sons du menu", "sound"),
        toggle("Portes de Mission Row", "doors", "Tente de déverrouiller les portes."),
        number("Refus d'obtempérer", "fleePercent", 0, 60, 6, " %", "Chance qu'un conducteur contrôlé s'enfuie."),
        number("Événements de patrouille", "eventSeconds", 30, 240, 15, " s", "Délai moyen entre deux événements."),
        { label = "Diagnostic", page = A.diagnostic, desc = "Fonctions natives et capacités exposées par le menu hôte." },
        { label = "Supprimer les entités du script", desc = "En cas de blocage : arrête la mission et nettoie tout.",
          run = function() S.stop("nettoyage demandé", true); E.releaseAll(); U.notify("Nettoyage lancé.") end },
        { label = A.confirm and "Confirmer la remise à zéro" or "Remettre la carrière à zéro",
          run = function() if A.confirm then G.reset(); U.notify("Carrière remise à zéro.") end; A.confirm = not A.confirm end },
    } }
end

function A.reception()
    local r, k = G.rank()
    local _, progress = G.progress()
    local last = G.history[1]
    return { title = "ACCUEIL — MISSION ROW", items = {
        { label = "Statut du service", right = S.on and "EN SERVICE" or "HORS SERVICE",
            desc = S.on and "Ton unité est enregistrée comme active." or "Tu n'es pas actuellement en service." },
        { label = "Grade", right = k.name, desc = progress },
        { label = "Dernier rapport", right = last and last.result or "Aucun",
            desc = last and (last.label .. " — " .. last.xp .. " XP") or "Aucune intervention enregistrée." },
        { label = "Ouvrir le profil", page = A.profile },
        { label = "Consulter les communications", page = A.radio },
    } }
end

function A.headquarters()
    local H = import("systems.headquarters")
    return { title = "QG MISSION ROW", items = {
        { label = "Locaux (entrer / sortir)", page = H.travel, desc = "Aller directement dans une salle." },
        { label = "Accueil / registre", page = A.reception },
        { label = "Missions", page = A.missions },
        { label = "Calibrer les salles", page = H.calibrate, desc = "Corriger les points qui sont mal placés sur ta console." },
    } }
end

-- Pages générales du mod menu : joueur, monde et téléportation.
function A.player()
    local ped = P.ped
    local health = ped and (N.num("GET_ENTITY_HEALTH", ped) or 0) or 0
    local maxHealth = ped and (N.num("GET_ENTITY_MAX_HEALTH", ped) or 200) or 200
    local armour = ped and (N.num("GET_PED_ARMOUR", ped) or 0) or 0
    return { title = "JOUEUR", items = {
        { label = "Santé", right = tostring(health) .. " / " .. tostring(maxHealth), desc = "État actuel du personnage." },
        { label = "Armure", right = tostring(armour), desc = "Protection actuelle du personnage." },
        { label = "Restaurer la santé", desc = "Restaure la santé du personnage en jeu.", run = function()
            if not ped then return U.notify("Personnage indisponible.") end
            N.call("SET_ENTITY_HEALTH", ped, maxHealth)
            U.notify("Santé restaurée.")
        end },
        { label = "Remplir l'armure", desc = "Règle l'armure du personnage au maximum standard.", run = function()
            if not ped then return U.notify("Personnage indisponible.") end
            N.call("SET_PED_ARMOUR", ped, 100)
            U.notify("Armure réglée à 100.")
        end },
        { label = "Retirer l'armure", run = function()
            if ped then N.call("SET_PED_ARMOUR", ped, 0); U.notify("Armure retirée.") end
        end },
    } }
end

local WEATHER = { "EXTRASUNNY", "CLEAR", "CLOUDS", "OVERCAST", "RAIN", "THUNDER", "FOGGY", "SMOG", "SNOW" }
local WEATHER_LABELS = { "Très ensoleillé", "Dégagé", "Nuageux", "Couvert", "Pluie", "Orage", "Brouillard", "Pollution", "Neige" }
local weatherIndex, clockHour, clockMinute = 2, 12, 0
function A.world()
    local items = {
        { label = "Météo", right = WEATHER_LABELS[weatherIndex], desc = "Gauche / droite pour changer la météo.", change = function(d)
            weatherIndex = ((weatherIndex - 1 + d) % #WEATHER) + 1
            N.call("SET_WEATHER_TYPE_NOW_PERSIST", WEATHER[weatherIndex])
            U.notify("Météo : " .. WEATHER_LABELS[weatherIndex])
        end },
        { label = "Heure", right = string.format("%02d:%02d", clockHour, clockMinute), desc = "Gauche / droite pour avancer ou reculer d'une heure.", change = function(d)
            clockHour = (clockHour + d) % 24
            N.call("SET_CLOCK_TIME", clockHour, clockMinute, 0)
        end },
        { label = "Midi", run = function() clockHour, clockMinute = 12, 0; N.call("SET_CLOCK_TIME", 12, 0, 0); U.notify("Heure réglée sur midi.") end },
        { label = "Minuit", run = function() clockHour, clockMinute = 0, 0; N.call("SET_CLOCK_TIME", 0, 0, 0); U.notify("Heure réglée sur minuit.") end },
        { label = "Météo dynamique", desc = "Rend la main au cycle météo du jeu.", run = function()
            N.call("CLEAR_OVERRIDE_WEATHER"); N.call("CLEAR_WEATHER_TYPE_PERSIST"); U.notify("Cycle météo du jeu rétabli.")
        end },
    }
    return { title = "MONDE", items = items }
end

function A.teleport()
    local items = {}
    local function add(label, x, y, z)
        items[#items + 1] = { label = label, desc = "Déplacement du joueur vers ce point.", run = function()
            local ped = N.id("PLAYER_PED_ID")
            if not ped then return U.notify("Personnage indisponible.") end
            local ok = N.call("SET_ENTITY_COORDS_NO_OFFSET", ped, x + 0.0, y + 0.0, z + 0.0, false, false, false)
            if ok then U.notify("Destination : " .. label) else U.notify("Native de téléportation indisponible.") end
        end }
    end
    for _, v in ipairs(C.stations) do add("Commissariat : " .. v[1], v[2], v[3], v[4]) end
    for _, v in ipairs(C.places) do add(v[1], v[2], v[3], v[4]) end
    return { title = "TÉLÉPORTATION", items = items }
end

function A.main()
    A.confirm = false
    local _, k = G.rank()
    return { title = "SENTINEL  /  " .. k.name:upper(), items = {
        { label = "Joueur", page = A.player, desc = "Santé, armure et état du personnage." },
        { label = "Police : quartier général", page = A.headquarters },
        S.on and { label = "Quitter son service", right = "En service", desc = "Rend le véhicule, l'équipement et renvoie les unités.",
            run = function() S.stop() end }
        or { label = "Prendre son service", right = "Hors service", desc = "Active les missions, les véhicules et les renforts.", run = S.start },
        { label = "Missions", page = A.missions, right = M.current and "en cours" or nil },
        { label = "Véhicules", page = A.vehicles },
        { label = "Renforts", page = A.backup },
        { label = "Communications radio", page = A.radio },
        { label = "Téléportation", page = A.teleport, desc = "Commissariats et lieux prédéfinis." },
        { label = "Monde", page = A.world, desc = "Météo et heure de la partie." },
        { label = "Profil policier", page = A.profile },
        { label = "Statistiques", page = A.stats },
        { label = "Paramètres", page = A.settings, desc = "Version " .. C.version .. ". Sauvegarde : " .. G.storage .. "." },
    } }
end

return A

end

modules["systems.headquarters"] = function(import)
-- systems/headquarters.lua : Mission Row (salles, portes, policiers PNJ, services).
-- TOUTES les coordonnées sont À VÉRIFIER sur PS4 : recalibrables dans Paramètres.
local C, N, P, E, I = import("config"), import("core.natives"), import("core.player"), import("core.entities"), import("core.input")
local U, Menu, Pages, M = import("core.ui"), import("core.menu"), import("systems.pages"), import("systems.missions")
local G, S, V, D = import("systems.progression"), import("systems.service"), import("systems.vehicles"), import("systems.dispatch")
local H = { officers = {}, saved = {} }

H.order = { "entry", "reception", "chief", "briefing", "locker", "offices", "radio", "cells", "interro", "garage" }
H.rooms = {
    entry     = { "Entrée principale",        434.0,  -981.9, 30.7 },
    reception = { "Accueil",                  441.0,  -981.9, 30.7 },
    chief     = { "Bureau du commissaire",    448.4,  -973.2, 30.7 },
    briefing  = { "Salle de briefing",        440.0,  -986.0, 30.7 },
    locker    = { "Vestiaires",               452.6,  -992.8, 30.7 },
    offices   = { "Bureaux des officiers",    438.0,  -994.0, 30.7 },
    radio     = { "Radio et dispatch",        443.0,  -975.5, 30.7 },
    cells     = { "Cellules",                 459.6,  -994.2, 24.9 },
    interro   = { "Salle d'interrogatoire",   468.0,  -996.0, 24.9 },
    garage    = { "Garage",                   454.6, -1017.4, 28.4 },
}
-- modèle de porte, x, y, z
local DOORS = {
    { "v_ilev_ph_door01", 434.7, -980.6, 30.8 }, { "v_ilev_ph_door002", 434.7, -983.2, 30.8 },
    { "v_ilev_ph_gendoor004", 449.6, -986.4, 30.6 }, { "v_ilev_ph_gendoor002", 447.2, -980.6, 30.6 },
    { "v_ilev_ph_cellgate", 463.8, -992.6, 24.9 }, { "v_ilev_ph_cellgate", 462.3, -993.6, 24.9 },
    { "v_ilev_gtdoor", 463.4, -1003.5, 25.0 },
}
-- modèle, x, y, z, cap, scénario
local STAFF = {
    { "s_m_y_cop_01", 441.0, -978.9, 30.7, 180.0, "WORLD_HUMAN_CLIPBOARD", "Agent d'accueil" },
    { "s_f_y_cop_01", 439.0, -987.5, 30.7,   0.0, "WORLD_HUMAN_COP_IDLES", "Instructrice" },
    { "s_m_y_cop_01", 453.5, -1015.0, 28.4, 90.0, "WORLD_HUMAN_CLIPBOARD", "Chef de garage" },
}
local TALK = {
    "Bonne garde. Pense à remettre ton rapport après chaque intervention.",
    "Le central a des appels en attente, passe à la salle radio.",
    "Un briefing avant de partir rapporte un bonus sur ta prochaine mission.",
}

function H.point(key)
    local o = G.points[key]
    if o then return o[1], o[2], o[3] end
    local r = H.rooms[key]
    return r[2], r[3], r[4]
end

local function busy()
    local c = M.current
    return c and (c.id ~= "patrol" or c.sub or c.offer)
end

function H.teleport(key)
    if P.inVehicle then return U.notify("Descends d'abord du véhicule.") end
    if busy() then return U.notify("Impossible pendant une intervention.") end
    if not N.has("SET_ENTITY_COORDS_NO_OFFSET") then return U.notify("Déplacement non disponible.") end
    local x, y, z = H.point(key)
    Menu.close()
    N.call("REQUEST_COLLISION_AT_COORD", x, y, z)
    N.call("SET_ENTITY_COORDS_NO_OFFSET", P.ped, x, y, z, false, false, false)
end

------------------------------------------------------------ Services
local function item(label, run, desc, locked) return { label = label, run = run, desc = desc, locked = locked } end
local function duty() return not S.on and "Prends d'abord ton service." or nil end
local function page(title, items) return { title = title, items = items } end

local S_PAGES = {}
function S_PAGES.reception()
    local p = Pages.reception()
    p.items[#p.items + 1] = item(S.on and "Quitter le service" or "Prendre le service",
        function() if S.on then S.stop() else S.start() end end)
    return p
end

function S_PAGES.chief()
    local _, k = G.rank()
    local _, text = G.progress()
    return page("COMMISSAIRE", {
        { label = "Évaluation", right = k.name, desc = text .. ". Rapports en attente : " .. #G.reports .. "." },
        { label = "Matricule", right = "SN-" .. D.unit, desc = "Attribué pour cette session." },
        { label = "Dossier et historique", page = Pages.profile },
        { label = "Statistiques", page = Pages.stats },
    })
end

function S_PAGES.briefing()
    return page("BRIEFING", {
        item(G.briefed and "Briefing déjà suivi" or "Suivre le briefing", function()
            G.briefed = true
            local place = C.places[math.random(#C.places)]
            U.radio("BRIEFING", "Secteur à surveiller : " .. place[1] .. ". Restez en contact radio.")
            U.radio("BRIEFING", "Bonus de 10 % d'XP sur votre prochaine mission réussie.")
        end, "+10 % d'XP sur la prochaine mission.", duty() or (G.briefed and "Bonus déjà actif.") or nil),
        { label = "Choisir une mission", page = Pages.missions },
    })
end

local TOP = { { 11, "Haut" }, { 8, "Sous-couche" }, { 3, "Bras" }, { 4, "Pantalon" }, { 6, "Chaussures" } }
function H.restore()
    for comp, v in pairs(H.saved) do
        if H.savedPed == P.ped then N.call("SET_PED_COMPONENT_VARIATION", P.ped, comp, v[1], v[2], 0) end
    end
    H.saved, H.savedPed = {}, nil
end

function S_PAGES.locker()
    local items = {
        item("Gilet pare-balles", function()
            N.call("SET_PED_ARMOUR", P.ped, 100); U.notify("Gilet équipé.") end, "Armure à 100.", duty()),
        item("Reprendre l'équipement", function()
            for _, g in ipairs(P.given) do N.call("SET_PED_AMMO", g.ped, g.hash, 90) end
            P.equip(); U.notify("Équipement vérifié.") end, "Complète l'équipement prêté.", duty()),
    }
    for _, t in ipairs(TOP) do
        local comp = t[1]
        local cur = N.num("GET_PED_DRAWABLE_VARIATION", P.ped, comp)
        local max = N.num("GET_NUMBER_OF_PED_DRAWABLE_VARIATIONS", P.ped, comp)
        if cur and max and max > 1 then
            items[#items + 1] = { label = t[2], right = cur + 1 .. " / " .. max, locked = duty(),
                desc = "Variantes de ton personnage. Ce ne sont pas forcément des uniformes.",
                change = function(d)
                    if H.savedPed ~= P.ped then H.saved, H.savedPed = {}, P.ped end
                    if not H.saved[comp] then
                        H.saved[comp] = { cur, N.num("GET_PED_TEXTURE_VARIATION", P.ped, comp) or 0 }
                    end
                    N.call("SET_PED_COMPONENT_VARIATION", P.ped, comp, (cur + d) % max, 0, 0)
                end }
        end
    end
    items[#items + 1] = item("Remettre la tenue civile", H.restore)
    return page("VESTIAIRE", items)
end

function S_PAGES.offices()
    local items = {}
    for i, label in ipairs(G.reports) do
        items[i] = { label = "Rapport : " .. U.short(label, 24), desc = "Gauche/droite ou X pour choisir la conclusion.", page = function()
            local function send(kind)
                if not table.remove(G.reports, i) then return end
                G.add("reports"); G.reward(25, 0); G.dirty = true
                G.log("Rapport " .. label, kind, 25)
                Menu.back(); U.notify("Rapport enregistré : +25 XP.")
            end
            return page("RÉDIGER", {
                item("Intervention sans incident", function() send("Sans incident") end),
                item("Interpellation effectuée", function() send("Interpellation") end),
                item("Usage de la force", function() send("Force") end),
            })
        end }
    end
    if #items == 0 then items[1] = { label = "Aucun rapport en attente" } end
    return page("BUREAUX", items)
end

function S_PAGES.radio()
    local p = Pages.radio()
    table.insert(p.items, 1, item("Prendre un appel en attente", function()
        local ids = { "traffic", "emergency", "pursuit" }
        Menu.close(); M.start(ids[math.random(#ids)])
    end, "Le central t'affecte une mission.", duty() or (M.current and "Termine la mission en cours.") or nil))
    return p
end

function S_PAGES.cells()
    local items = {}
    for i, c in ipairs(G.cases) do
        items[i] = item(c.name, function()
            table.remove(G.cases, i); G.dirty = true
            G.reward(20, 0); U.notify(c.name .. " : détention clôturée, +20 XP.")
        end, c.heard and "Entendu. X : clôturer le dossier." or "Passe d'abord en salle d'interrogatoire.",
            duty() or (not c.heard and "Pas encore interrogé.") or nil)
    end
    if #items == 0 then items[1] = { label = "Cellules vides", desc = "Remets un suspect à Mission Row." } end
    return page("CELLULES (registre)", items)
end

function S_PAGES.interro()
    local items = {}
    for i, c in ipairs(G.cases) do
        if not c.heard then
            local function ask(chance)
                return function()
                    c.heard, G.dirty = true, true
                    local ok = math.random(100) <= chance
                    if ok then G.reward(30, 0) end
                    U.radio(c.name, ok and "D'accord... je reconnais les faits." or "Je ne dirai rien sans avocat.")
                    Menu.back()
                end
            end
            items[#items + 1] = { label = c.name, locked = duty(), page = function()
                return page("INTERROGATOIRE", { item("Rester calme", ask(50)),
                    item("Présenter les preuves", ask(65)), item("Mettre la pression", ask(30)) })
            end }
        end
    end
    if #items == 0 then items[1] = { label = "Personne à interroger" } end
    return page("INTERROGATOIRE (simulé)", items)
end

function S_PAGES.garage()
    local p = Pages.vehicles()
    local car = V.car()
    table.insert(p.items, 1, item("Rentrer le véhicule", function()
        E.discard(V.id, true); V.reset(); U.notify("Véhicule rendu au garage.")
    end, "Le véhicule de service doit être à moins de 15 m.",
        (not car or P.distanceTo(car) > 15) and "Aucun véhicule de service à proximité." or nil))
    return p
end

function S_PAGES.entry()
    return page("ENTRÉE", { item("Entrer (accueil)", function() H.teleport("reception") end,
        "À utiliser si la porte reste fermée.") })
end

function H.travel()
    local items = {}
    for _, key in ipairs(H.order) do
        items[#items + 1] = item(H.rooms[key][1], function() H.teleport(key) end,
            key == "entry" and "Sortir du commissariat." or "Déplacement direct (point à vérifier).")
    end
    return page("LOCAUX", items)
end

function H.calibrate()
    local items = {}
    for _, key in ipairs(H.order) do
        items[#items + 1] = { label = H.rooms[key][1], right = G.points[key] and "réglé" or "défaut",
            desc = "X : enregistrer ta position actuelle comme point de cette salle.",
            run = function() G.points[key] = { P.x, P.y, P.z }; G.dirty = true; U.notify("Point enregistré.") end }
    end
    items[#items + 1] = item("Restaurer les points par défaut", function() G.points = {}; G.dirty = true end)
    return page("CALIBRAGE", items)
end

------------------------------------------------------------ Vie du poste
function H.reset()
    E.release("hq", true)
    H.officers, H.spawned = {}, false
end

local function staff(x, y, z)
    local near = P.distance(x, y, z) < 55
    if not near then if H.spawned then H.reset() end return end
    if H.spawned or not N.canSpawn then return end
    H.spawned = true
    for _, s in ipairs(STAFF) do
        E.spawn({ kind = "ped", pedType = 6, model = s[1], owner = "hq",
            where = function() return s[2], s[3], s[4] - 1.0, s[5] end,
            done = function(id)
                if not id then return end
                H.officers[#H.officers + 1] = { id = id, name = s[7] }
                N.call("TASK_START_SCENARIO_IN_PLACE", id, s[6], 0, true)
            end })
    end
end

local function doors(now)
    if not C.options.doors or now < (H.nextDoor or 0) then return end
    H.nextDoor = now + 2000
    for _, d in ipairs(DOORS) do
        local h = N.hash(d[1])
        if h then N.call("SET_STATE_OF_CLOSEST_DOOR_OF_TYPE", h, d[2], d[3], d[4], false, 0.0, false) end
    end
end

function H.tick()
    if not P.ped then return end
    if not S.on and next(H.saved) then H.restore() end
    local e = H.rooms.entry
    staff(e[2], e[3], e[4])
    if P.distance(e[2], e[3], e[4]) > 80 then return end
    doors(E.now)
    if Menu.isOpen() or P.inVehicle or busy() then return end
    for _, key in ipairs(H.order) do
        if P.distance(H.point(key)) < 1.8 then
            U.prompt(H.rooms[key][1] .. " — Flèche droite : interagir")
            if I.hit("right") then Menu.open(S_PAGES[key]) end
            return
        end
    end
    for _, o in ipairs(H.officers) do
        if E.alive(o.id) and P.distanceTo(o.id) < 2.0 then
            U.prompt(o.name .. " — Flèche droite : parler")
            if I.hit("right") then U.radio(o.name, TALK[math.random(#TALK)]) end
            return
        end
    end
end

return H
end

modules["main"] = function(import)
-- main.lua : assemblage ; hooks standards conservés pour compatibilité.
local C, N, P, E = import("config"), import("core.natives"), import("core.player"), import("core.entities")
local I, U, Menu = import("core.input"), import("core.ui"), import("core.menu")
local M = import("systems.missions")
M.register("patrol", import("missions.patrol"))
M.register("traffic", import("missions.traffic_stop"))
M.register("pursuit", import("missions.pursuit"))
M.register("emergency", import("missions.emergency"))
local G, S, V, B = import("systems.progression"), import("systems.service"), import("systems.vehicles"), import("systems.backup")
local Pages = import("systems.pages")
local Headquarters = import("systems.headquarters")

local app = { errors = 0 }

local function hardReset()                   -- partie rechargée ou personnage changé
    S.stop("changement de partie ou de personnage", true)
    Menu.close()
    U.clear()
    B.reset()
    E.releaseAll()
    Headquarters.reset()
    Headquarters.saved = {}
end

local function frame()
    local now = N.num("GET_GAME_TIMER")
    if not now then return end
    local rewound = app.now and now < app.now
    app.now, E.now = now, now
    local previous = P.ped
    P.update()
    if rewound or (previous and P.ped and previous ~= P.ped) then hardReset() end

    local kind, why = P.context()
    if kind == "stop" then
        if S.on then S.stop(why, true) end
        if Menu.isOpen() then Menu.close() end
        Headquarters.reset()
        if #E.list + #E.queue > 0 then E.tick(now) end
        return U.draw(now)
    elseif kind == "dead" then
        if M.current then M.abort(why, false) end
        if Menu.isOpen() then Menu.close() end
        E.tick(now)
        return U.draw(now)
    elseif kind == "wait" then
        I.reset()
        return
    end

    I.update(now, Menu.isOpen())
    if not Menu.isOpen() and I.menuCombo(now) then Menu.open(Pages.main) end
    Headquarters.tick()
    E.tick(now)
    if S.on then S.tick(now) end
    Menu.tick(now)
    if G.dirty and not Menu.isOpen() then G.dirty = false; G.save() end

    local status
    if S.on then
        local _, k = G.rank()
        local part, text = G.progress()
        local ctx = M.active()
        status = { progress = part, text = k.name:upper() .. "   |   " .. text .. "   |   " .. (ctx and ctx.def.label or "Disponible") }
    end
    U.draw(now, status)
end

local function boot()
    app.booted = true
    if type(os) == "table" and type(os.time) == "function" then pcall(function() math.randomseed(os.time()) end)
    else math.randomseed(N.num("GET_GAME_TIMER") or 1) end
    if not N.diagnose() then
        app.disabled = true
        return N.log("Script désactivé : le groupe Noyau est incomplet (voir ci-dessus).")
    end
    G.load()
    U.notify(C.name .. " " .. C.version .. " lancé ! Maintiens L1 + R1 pour ouvrir le menu.")
end

local function shutdown()
    if app.closed then return end
    app.closed = true
    pcall(Headquarters.restore)
    pcall(S.stop, "fermeture du script", true)
    pcall(E.releaseAll)
    local left = #E.list
    for _ = 1, 3 do
        local ok, n = pcall(E.sweep, true)
        if ok then left = n end
        if left == 0 then break end
    end
    N.log(left == 0 and "Fermeture : nettoyage terminé."
        or "Fermeture : " .. left .. " entité(s) restante(s) (véhicule occupé ou suppression refusée).")
end

local function tick()
    if app.disabled or app.closed then return end
    local ok, err = pcall(app.booted and frame or boot)
    if ok then return end
    app.errors = app.errors + 1
    N.log("Erreur " .. app.errors .. " : " .. tostring(err))
    pcall(Menu.close)
    pcall(S.stop, "erreur interne", true)
    pcall(E.releaseAll)
    if app.errors >= C.maxErrors then
        shutdown()
        app.disabled = true
        N.log("Trop d'erreurs : script désactivé.")
    end
end

-- Rechargement sans fermeture : l'ancienne instance se nettoie d'abord.
if type(SENTINEL) == "table" and type(SENTINEL.shutdown) == "function" then
    pcall(SENTINEL.shutdown)
end
SENTINEL = { version = C.version, shutdown = shutdown }

function onFrame() tick() end
function onShutdown() shutdown() end

local hi = N.hostInfo()
N.log(C.name .. " v" .. C.version .. " chargé (" .. tostring(_VERSION) .. ", hôte=" .. hi.id .. ").")
return app

end

import("main")
