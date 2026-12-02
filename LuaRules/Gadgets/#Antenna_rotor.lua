function gadget:GetInfo()
    return {
        name      = "Rotating Antenna Feature",
        desc      = "Fa ruotare il rotore dell'antenna e lo elimina se la base viene distrutta",
        author    = "Molixx",
        date      = "2026",
        license   = "GPL v2+",
        layer     = 0,
        enabled   = true,
    }
end

-- ############################################## SPOSTARE IN GADGET MAPPA!!!!!!!!!!!!!!!!!!!!!!!!!! #############################################################

if not gadgetHandler:IsSyncedCode() then
    return
end

local DEBUG = false -- attiva o no il debug

local BASE_DEF_NAME  = "Station_one_antenna_featdyn_base"
local ROTOR_DEF_NAME = "Station_one_antenna_featdyn_rot"

local ROTATION_SPEED = 0.01     -- radianti per gameframe (30 frame = 1 sec)
local LINK_RADIUS    = 64       -- raggio massimo (elmo) per associare base e rotore
local LINK_RADIUS_SQ = LINK_RADIUS * LINK_RADIUS

local TWO_PI = math.pi * 2

local baseDefID  = nil
local rotorDefID = nil

local basePositions    = {} -- [baseFeatureID]  = { x = number, z = number }
local rotatingFeatures = {} -- [rotorFeatureID] = { angle = number, speed = number, baseID = number|nil }
local pendingDestroy   = {} -- [rotorFeatureID] = true

local spGetAllFeatures      = Spring.GetAllFeatures
local spGetFeatureDefID     = Spring.GetFeatureDefID
local spGetFeaturePosition  = Spring.GetFeaturePosition
local spGetFeatureDirection = Spring.GetFeatureDirection
local spSetFeatureDirection = Spring.SetFeatureDirection
local spDestroyFeature      = Spring.DestroyFeature
local spValidFeatureID      = Spring.ValidFeatureID
local sin, cos, atan2       = math.sin, math.cos, math.atan2

local function Log(...)
    if DEBUG then
        Spring.Echo("[Rotating Antenna]", ...)
    end
end

local function ResolveFeatureDefID(name)
    local fDef = FeatureDefNames[name] or FeatureDefNames[string.lower(name)]
    return fDef and fDef.id or nil
end

local function FindClosestBase(rotorID)
    local rx, _, rz = spGetFeaturePosition(rotorID)
    if not rx or not rz then
        return nil
    end

    local bestBaseID = nil
    local bestDistSq = LINK_RADIUS_SQ

    for baseID, pos in pairs(basePositions) do
        if spValidFeatureID(baseID) then
            local dx = rx - pos.x
            local dz = rz - pos.z
            local distSq = dx * dx + dz * dz
            if distSq <= bestDistSq then
                bestDistSq = distSq
                bestBaseID = baseID
            end
        end
    end

    if bestBaseID then
        Log("Collegato rotore", rotorID, "a base", bestBaseID, "distSq:", bestDistSq)
    end
    return bestBaseID
end

local function LinkUnlinkedRotors()
    for rotorID, data in pairs(rotatingFeatures) do
        if not data.baseID and spValidFeatureID(rotorID) then
            data.baseID = FindClosestBase(rotorID)
        end
    end
end

local function RegisterFeature(featureID)
    if not baseDefID or not rotorDefID then
        return
    end

    local defID = spGetFeatureDefID(featureID)
    if not defID then
        return
    end

    if defID == rotorDefID then
        if rotatingFeatures[featureID] then
            return
        end
        local dx, _, dz = spGetFeatureDirection(featureID)
        local startAngle = (dx and dz) and atan2(dx, dz) or 0
        rotatingFeatures[featureID] = {
            angle  = startAngle,
            speed  = ROTATION_SPEED,
            baseID = FindClosestBase(featureID),
        }
        Log("Registrato rotore:", featureID, "baseID:", rotatingFeatures[featureID].baseID)

    elseif defID == baseDefID then
        if basePositions[featureID] then
            return
        end
        local x, _, z = spGetFeaturePosition(featureID)
        if x and z then
            basePositions[featureID] = { x = x, z = z }
            Log("Registrata base:", featureID, x, z)
            LinkUnlinkedRotors()
        end
    end
end

local function ScanAllFeatures()
    if not baseDefID or not rotorDefID then
        return
    end
    for _, featureID in ipairs(spGetAllFeatures()) do
        RegisterFeature(featureID)
    end
end

function gadget:Initialize()
    baseDefID  = ResolveFeatureDefID(BASE_DEF_NAME)
    rotorDefID = ResolveFeatureDefID(ROTOR_DEF_NAME)

    if not baseDefID or not rotorDefID then
        Spring.Echo("[Rotating Antenna] Errore: FeatureDef non trovata ->", BASE_DEF_NAME, baseDefID, ROTOR_DEF_NAME, rotorDefID)
        return
    end

    ScanAllFeatures()
end

function gadget:GameStart()
    ScanAllFeatures()
end

function gadget:FeatureCreated(featureID)
    RegisterFeature(featureID)
end

function gadget:FeatureDestroyed(featureID)
    -- Se è stato distrutto un rotore, lo rimuoviamo ########################## in futuro fare un effetto scenografico (il rotore che cade prima di esplodere)
    if rotatingFeatures[featureID] then
        rotatingFeatures[featureID] = nil
        pendingDestroy[featureID] = nil
    end

    -- Se è stata distrutta una base, accodiamo l'eliminazione dei rotori associati
    local pos = basePositions[featureID]
    if pos then
        Log("Base distrutta:", featureID)
        basePositions[featureID] = nil

        for rotorID, data in pairs(rotatingFeatures) do
            if data.baseID == featureID then
                pendingDestroy[rotorID] = true
            elseif not data.baseID and spValidFeatureID(rotorID) then
                local rx, _, rz = spGetFeaturePosition(rotorID)
                if rx and rz then
                    local dx = rx - pos.x
                    local dz = rz - pos.z
                    if (dx * dx + dz * dz) <= LINK_RADIUS_SQ then
                        pendingDestroy[rotorID] = true
                    end
                end
            end
        end
    end
end

function gadget:GameFrame()
    -- 1. Distruggiamo in sicurezza fuori da FeatureDestroyed, in spring 104 il rotore rimaneva vivo
    if next(pendingDestroy) then
        for rotorID in pairs(pendingDestroy) do
            pendingDestroy[rotorID] = nil
            rotatingFeatures[rotorID] = nil
            if spValidFeatureID(rotorID) then
                Log("Distruggo rotore (da coda):", rotorID)
                spDestroyFeature(rotorID)
            end
        end
    end

    -- 2. Rotazione + controllo di sicurezza sulla validità della base
    for featureID, data in pairs(rotatingFeatures) do
        if not spValidFeatureID(featureID) then
            rotatingFeatures[featureID] = nil
        elseif data.baseID and not spValidFeatureID(data.baseID) then
            Log("Base non più valida -> distruggo rotore:", featureID)
            basePositions[data.baseID] = nil
            rotatingFeatures[featureID] = nil
            spDestroyFeature(featureID)
        else
            data.angle = (data.angle + data.speed) % TWO_PI
            spSetFeatureDirection(featureID, sin(data.angle), 0, cos(data.angle))
        end
    end
end