function gadget:GetInfo()
  return {
    name      = "Feature Explosion Spawner",
    desc      = "Crea esplosioni CEG quando specifiche feature vengono distrutte",
    author    = "molix",
    date      = "2026",
    license   = "GNU GPL, v2 or later",
    layer     = 0,
    enabled   = true
  }
end
--
-- 25/03/2026 realizzato questo gadget. Molix
-- 16/04/2026 aggiunta unità "fantoccio" che esplodono con la features, per aggiungere i detriti. Molix
-- 27/11/2026 eplosione solo se distrutta, se la feature viene raccolta scompare (sarà l'altro gadget a creare l'effetto reclaim). Molix
-- TODO
-- abbinare anche il suono alla feature (ogni feature avrà la sua esplosione visiva e sonora)
-- 

if (not gadgetHandler:IsSyncedCode()) then
  return
end

-------------------
-- Variabili
-------------------

local config = {
  pala001_feature   = "building_effects",
  pala002_feature   = "building_effects",
  pala003_feature   = "building_effects",
  pala004_feature   = "building_effects",
  pala005_feature   = "building_effects",
  pala006_feature   = "building_effects",
  pala007_feature   = "building_effects",
  pala008_feature   = "building_effects",
  pala009_feature   = "building_effects",
  pala010_feature   = "building_effects",
  pala011_feature   = "building_effects",
  Station_one_antenna_feature = "COMMANDER_BLAST", -- ################### Inserire anche la versione dinamica!!!!! ##########
  station_one_tunnel_n_feature = "building_effects",
  station_one_tunnel_s_feature = "building_effects",
  station_one_tunnel_o_feature = "building_effects",
  station_one_tunnel_e_feature = "building_effects",
  station_one_scudi_n_feature = "building_effects",
  station_one_scudi_s_feature = "building_effects",
  station_one_scudi_o_feature = "building_effects",
  station_one_scudi_e_feature = "building_effects",
  station_one_antenna_small_no_feature = "building_effects",
  station_one_antenna_small_ne_feature = "building_effects",
  station_one_antenna_small_so_feature = "building_effects",
  station_one_antenna_small_se_feature = "building_effects"
}

local featureNamesToCEG = {}
local killedByHit = {} -- Tiene traccia solo delle feature la cui vita è finita per colpi ricevuti

function gadget:Initialize()
  for fName, cegName in pairs(config) do
    local fDef = FeatureDefNames[fName]
    if fDef then
      featureNamesToCEG[fDef.id] = cegName
    else
      Spring.Log(gadget:GetInfo().name, LOG.WARNING, "Feature non trovata: " .. fName)
    end
  end
end

-- Scatta solo quando una feature riceve danni (MAI durante il reclaim)
function gadget:FeatureDamaged(featureID, featureDefID, featureTeam, damage, weaponDefID, projectileID, attackerID, attackerDefID, attackerTeam)
  if not featureNamesToCEG[featureDefID] then
    return
  end

  -- weaponDefID >= 0 significa colpo di un'arma/esplosione (esclude terreno, fuoco, crush, kill Lua).
  -- Se vuoi che esploda anche se schiacciata da un'unità o bruciata, togli "and weaponDefID and weaponDefID >= 0".
  if damage and damage > 0 and weaponDefID and weaponDefID >= 0 then
    local health = Spring.GetFeatureHealth(featureID)
    if health and health <= 0 then
      killedByHit[featureID] = true
    end
  end
end

-- Quando la feature sparisce, esplode SOLO se era stata uccisa dai colpi
function gadget:FeatureDestroyed(featureID, allyTeamID)
  local wasKilledByHit = killedByHit[featureID]
  killedByHit[featureID] = nil -- Pulizia immediata della tabella

  if not wasKilledByHit then
    return
  end

  local fDefID = Spring.GetFeatureDefID(featureID)
  local cegName = featureNamesToCEG[fDefID]

  if cegName then
    local _, _, _, _, reclaimLeft = Spring.GetFeatureResources(featureID)
    if reclaimLeft and reclaimLeft <= 0 then
      return
    end

    local x, y, z = Spring.GetFeaturePosition(featureID)
    if x then
      local detriti = Spring.CreateUnit("pala_macerie", x, y, z, 0, Spring.GetGaiaTeamID())
      if detriti then
        Spring.DestroyUnit(detriti, true)
      end
      Spring.SpawnCEG(cegName, x, y, z, 0, 1, 0)
      Spring.PlaySoundFile("sounds/bertha6.wav", 1.0, x, y, z)
    end
  end
end