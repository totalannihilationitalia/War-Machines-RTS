function gadget:GetInfo()
	return {
		name      = "WMRTS Mission Task Construction AI",
		desc      = "Gestore costruzioni per missioni - War Machines RTS",
		author    = "molix & AI",
		date      = "2026",
		license   = "GPL",
		layer     = 100, -- Gira dopo mission_runner affinché GG.mission sia già pronto
		enabled   = true
	}
end

-- rev0 = 10/12/2026 Creo questo Gadget, molix

if (not gadgetHandler:IsSyncedCode()) then return end

--------------------------------------------------------------------------------
-- 1) CONFIGURAZIONE E DATABASE
--------------------------------------------------------------------------------
local attivadebug = true
local CHECK_INTERVAL = 90 -- Controllo ogni 90 frame (3 secondi)

local unitDB = VFS.Include("LuaRules/Configs/WMRTS_AI_mission_db.lua") or {}

-- è possibile pre-compilare i task qui, oppure aggiungerli dinamicamente dai trigger del Mission Editor. Vedere Mission_editor_hints.ods per maggiori dettagli (tab "gestione della AI in missione")
local MISSION_TASKS = {	
}

--------------------------------------------------------------------------------
-- 2) VARIABILI INTERNE
--------------------------------------------------------------------------------
local factoryToTasks = {}      -- [factoryID] = { task1, task2, ... }
local pendingBuilds = {}       -- [unitID] = { task = taskRef, group = builderGroup }

--------------------------------------------------------------------------------
-- 3) FUNZIONI DI SUPPORTO
--------------------------------------------------------------------------------
local function LogDebug(msg)
	if attivadebug then
		Spring.Echo("WMRTS_MissionConstr: " .. msg)
	end
end

-- Verifica che l'unità sia marcata con constructionmanagementignore = true nel DB
local function IsMissionConstructionUnit(udName)
	local info = udName and unitDB[udName]
	return info and info.constructionmanagementignore == true
end

local function CanBuilderBuildThis(builderID, unitDefID)
	local udID = Spring.GetUnitDefID(builderID)
	local ud = udID and UnitDefs[udID]
	if not ud or not ud.buildOptions then return false end
	for _, optID in ipairs(ud.buildOptions) do
		if optID == unitDefID then return true end
	end
	return false
end

local function CanBuilderReachPos(builderID, tx, ty, tz)
	local udID = Spring.GetUnitDefID(builderID)
	local ud = udID and UnitDefs[udID]
	if not ud then return false end

	-- Gli aerei raggiungono qualsiasi punto senza pathfinding terrestre
	if ud.canFly then return true end

	local bx, by, bz = Spring.GetUnitPosition(builderID)
	if not bx then return false end

	local goalRadius = ud.buildDistance or 128
	local dx, dz = tx - bx, tz - bz
	if (dx * dx + dz * dz) <= (goalRadius * goalRadius) then
		return true
	end

	if ud.moveDef and ud.moveDef.id then
		local path = Spring.RequestPath(ud.moveDef.id, bx, by, bz, tx, ty, tz, goalRadius)
		return path ~= nil
	end

	return false
end

local function IsBuilderIdle(uID)
	if Spring.GetUnitIsBuilding(uID) then return false end
	local cmds = Spring.GetUnitCommands(uID, 1)
	return (not cmds) or (#cmds == 0)
end

-- Verifica se un costruttore è già diretto a costruire (o reclamare relitto) su (tx, tz)
local function IsBuilderAssignedToBuildPos(bID, uDefID, tx, tz)
	local cmds = Spring.GetUnitCommands(bID, 10)
	if not cmds then return false end
	for _, cmd in ipairs(cmds) do
		if cmd.id == -uDefID and cmd.params and #cmd.params >= 3 then
			local dx = cmd.params[1] - tx
			local dz = cmd.params[3] - tz
			if (dx * dx + dz * dz) < (48 * 48) then
				return true
			end
		end
	end
	return false
end

-- Verifica se un costruttore sta già riparando/aiutando una specifica unità
local function IsBuilderAssignedToRepair(bID, targetUnitID)
	if not targetUnitID then return false end
	local cmds = Spring.GetUnitCommands(bID, 5)
	if not cmds then return false end
	for _, cmd in ipairs(cmds) do
		if cmd.id == CMD.REPAIR and cmd.params and cmd.params[1] == targetUnitID then
			return true
		end
	end
	return false
end

-- Recupera le unità valide di un gruppo Mission Editor filtrate per DB
local function GetValidGroupUnits(groupName, wantFactory)
	local result = {}
	if not groupName or not GG.mission or not GG.mission.FindUnitsInGroup then
		return result
	end

	local unitSet = GG.mission.FindUnitsInGroup(groupName)
	if not unitSet or not next(unitSet) then
		return result
	end

	for uID in pairs(unitSet) do
		if Spring.ValidUnitID(uID) and not Spring.GetUnitIsDead(uID) then
			local udID = Spring.GetUnitDefID(uID)
			local ud = udID and UnitDefs[udID]
			if ud then
				if IsMissionConstructionUnit(ud.name) then
					if wantFactory then
						if ud.isFactory then
							table.insert(result, uID)
						end
					else
						if (not ud.isFactory) and (ud.canBuild or ud.isBuilder) and ud.buildOptions and (#ud.buildOptions > 0) then
							table.insert(result, uID)
						end
					end
				else
					LogDebug("Unità '" .. ud.name .. "' nel gruppo '" .. groupName .. "' ignorata: manca constructionmanagementignore = true in WMRTS_AI_mission_db.lua")
				end
			end
		end
	end

	return result
end

-- Determina il teamID del task (da configurazione o dedotto dalle unità esistenti)
local function ResolveTaskTeamID(task, factories, builders)
	if task.teamID then return task.teamID end
	if task._resolvedTeamID then return task._resolvedTeamID end

	local sampleID = factories[1] or builders[1]
	if sampleID then
		task._resolvedTeamID = Spring.GetUnitTeam(sampleID)
		return task._resolvedTeamID
	end
	return nil
end

-- Conta quante unità di tipo builderDefID sono già in coda dentro le fabbriche del task
local function CountQueuedInFactories(factories, builderDefID)
	local inQueue = 0
	for _, fID in ipairs(factories) do
		local q = Spring.GetFullBuildQueue(fID)
		if q then
			for _, item in ipairs(q) do
				if item[builderDefID] then
					inQueue = inQueue + item[builderDefID]
				end
			end
		end
	end
	return inQueue
end

-- Cerca una struttura già esistente nello slot (tx, tz)
local function FindExistingStructureAtSlot(teamID, uDefID, tx, ty, tz)
	local nearby = Spring.GetUnitsInSphere(tx, ty, tz, 48)
	for _, uID in ipairs(nearby) do
		if Spring.ValidUnitID(uID) and not Spring.GetUnitIsDead(uID) then
			if (not teamID or Spring.GetUnitTeam(uID) == teamID) and Spring.GetUnitDefID(uID) == uDefID then
				return uID
			end
		end
	end
	return nil
end

-- Dà ordine di costruzione su (tx, ty, tz, facing), gestendo eventuali relitti bloccanti
local function OrderBuildAtSlot(bID, uDefID, tx, ty, tz, facing)
	local buildState = Spring.TestBuildOrder(uDefID, tx, ty, tz, facing)
	local reclaimedFirst = false

	if buildState < 2 then
		local features = Spring.GetFeaturesInSphere(tx, ty, tz, 64)
		for _, fID in ipairs(features) do
			local fdID = Spring.GetFeatureDefID(fID)
			local fd = fdID and FeatureDefs[fdID]
			if fd and fd.reclaimable then
				Spring.GiveOrderToUnit(bID, CMD.RECLAIM, { Game.maxUnits + fID }, {})
				reclaimedFirst = true
				break
			end
		end
	end

	local opts = reclaimedFirst and { "shift" } or {}
	Spring.GiveOrderToUnit(bID, -uDefID, { tx, ty, tz, facing }, opts)
end

--------------------------------------------------------------------------------
-- 4) ELABORAZIONE SINGOLO TASK
--------------------------------------------------------------------------------
local function ProcessTask(taskName, task)
	local builders = GetValidGroupUnits(task.builderGroup, false)

	-- Se il task è disattivato: ferma i costruttori se era appena attivo e salta
	if not task.task_actived then
		if task._wasActive then
			for _, bID in ipairs(builders) do
				Spring.GiveOrderToUnit(bID, CMD.STOP, {}, {})
			end
			task._wasActive = false
			LogDebug("Task '" .. taskName .. "' disattivato.")
		end
		return
	end
	task._wasActive = true

	local factories = GetValidGroupUnits(task.factoryGroup, true)
	local teamID = ResolveTaskTeamID(task, factories, builders)

	-- Aggiorna la mappa factory -> tasks per intercettare le nuove unità in UnitCreated
	for _, fID in ipairs(factories) do
		if not factoryToTasks[fID] then factoryToTasks[fID] = {} end
		table.insert(factoryToTasks[fID], task)
	end

	-- Ricava automaticamente il nome del costruttore se non specificato ma ne esiste uno iniziale
	if (not task.builderUnitName) and builders[1] then
		local udID = Spring.GetUnitDefID(builders[1])
		if udID and UnitDefs[udID] then
			task.builderUnitName = UnitDefs[udID].name
		end
	end

	-- A) MANTENIMENTO COSTRUTTORI TRAMITE FABBRICA
	local wantedCount = task.builderCount or 0
	if (#factories > 0) and task.builderUnitName and wantedCount > 0 then
		local bDef = UnitDefNames[task.builderUnitName]
		if bDef then
			if not IsMissionConstructionUnit(task.builderUnitName) then
				LogDebug("ATTENZIONE: '" .. task.builderUnitName .. "' nel task '" .. taskName .. "' non ha constructionmanagementignore = true!")
			else
				local inQueue = CountQueuedInFactories(factories, bDef.id)
				local missingBuilders = wantedCount - (#builders + inQueue)

				if missingBuilders > 0 then
					for _, fID in ipairs(factories) do
						if missingBuilders <= 0 then break end
						if CanBuilderBuildThis(fID, bDef.id) then
							for _ = 1, missingBuilders do
								Spring.GiveOrderToUnit(fID, -bDef.id, {}, {})
								missingBuilders = missingBuilders - 1
								LogDebug("Task '" .. taskName .. "': ordinato nuovo '" .. task.builderUnitName .. "' a fabbrica " .. fID)
							end
						end
					end
				end
			end
		else
			LogDebug("ERRORE: builderUnitName '" .. tostring(task.builderUnitName) .. "' non trovato in UnitDefNames (task: " .. taskName .. ")")
		end
	end

	-- B) CONTROLLO COSTRUZIONI / RIPARAZIONI
	if #builders == 0 or not task.builds or #task.builds == 0 then
		return
	end

	local idleBuilders = {}
	for _, bID in ipairs(builders) do
		if IsBuilderIdle(bID) then
			table.insert(idleBuilders, bID)
		end
	end
	if #idleBuilders == 0 then
		return -- Tutti i costruttori del task stanno già lavorando
	end

	-- Analizza lo stato di tutti gli slot del task
	local missingSlots = {}
	local repairSlots = {}

	for _, slot in ipairs(task.builds) do
		local uDef = slot.unit and UnitDefNames[slot.unit]
		if uDef then
			local tx = slot.x
			local tz = slot.z
			local ty = slot.y or Spring.GetGroundHeight(tx, tz)
			local facing = slot.facing or 0

			-- Verifica se l'unità memorizzata nello slot è ancora valida
			local existingID = slot._unitID
			if existingID then
				if (not Spring.ValidUnitID(existingID)) or Spring.GetUnitIsDead(existingID)
				or (teamID and Spring.GetUnitTeam(existingID) ~= teamID)
				or (Spring.GetUnitDefID(existingID) ~= uDef.id) then
					existingID = nil
					slot._unitID = nil
				end
			end

			-- Se non memorizzata, cercala sul terreno
			if not existingID then
				existingID = FindExistingStructureAtSlot(teamID, uDef.id, tx, ty, tz)
				slot._unitID = existingID
			end

			if not existingID then
				-- Controlla che nessun costruttore del task stia già andando a costruirla
				local alreadyTargeted = false
				for _, bID in ipairs(builders) do
					if IsBuilderAssignedToBuildPos(bID, uDef.id, tx, tz) then
						alreadyTargeted = true
						break
					end
				end
				if not alreadyTargeted then
					table.insert(missingSlots, {
						uDefID = uDef.id, x = tx, y = ty, z = tz, facing = facing
					})
				end
			else
				local hp, maxHp, _, _, buildProg = Spring.GetUnitHealth(existingID)
				if hp and maxHp and (buildProg < 1 or hp < maxHp) then
					local beingRepaired = false
					for _, bID in ipairs(builders) do
						if IsBuilderAssignedToRepair(bID, existingID) then
							beingRepaired = true
							break
						end
					end
					table.insert(repairSlots, {
						unitID = existingID, x = tx, y = ty, z = tz,
						hasHelper = beingRepaired
					})
				end
			end
		end
	end

	-- 1. Prima assegna gli idleBuilders alle costruzioni mancanti (1 cantiere diverso per ciascuno)
	for _, slot in ipairs(missingSlots) do
		if #idleBuilders == 0 then break end
		for i = #idleBuilders, 1, -1 do
			local bID = idleBuilders[i]
			if CanBuilderBuildThis(bID, slot.uDefID) and CanBuilderReachPos(bID, slot.x, slot.y, slot.z) then
				OrderBuildAtSlot(bID, slot.uDefID, slot.x, slot.y, slot.z, slot.facing)
				table.remove(idleBuilders, i)
				break
			end
		end
	end

	-- 2. Poi manda gli eventuali idleBuilders rimasti a riparare/completare cantieri aperti
	-- (prima quelli senza nessuno che li ripara, poi aiuta quelli già in corso)
	if #idleBuilders > 0 and #repairSlots > 0 then
		table.sort(repairSlots, function(a, b)
			return (not a.hasHelper) and b.hasHelper
		end)

		for _, slot in ipairs(repairSlots) do
			if #idleBuilders == 0 then break end
			for i = #idleBuilders, 1, -1 do
				local bID = idleBuilders[i]
				if CanBuilderReachPos(bID, slot.x, slot.y, slot.z) then
					Spring.GiveOrderToUnit(bID, CMD.REPAIR, { slot.unitID }, {})
					table.remove(idleBuilders, i)
					-- Continua il ciclo per permettere a più costruttori rimasti liberi di assistere se serve
				end
			end
		end
	end
end

--------------------------------------------------------------------------------
-- 5) INTERFACCIA GLOBALE PER MISSION EDITOR (GG)
--------------------------------------------------------------------------------
local function SetupGGInterface()
	GG.WMRTS_MissionTasks = MISSION_TASKS

	-- Crea o sovrascrive un task da uno script del Mission Editor
	GG.RegisterMissionTask = function(taskName, taskData)
		if not taskName or type(taskData) ~= "table" then return false end
		MISSION_TASKS[taskName] = taskData
		LogDebug("Registrato task '" .. taskName .. "'")
		return true
	end

	-- Attiva o disattiva un task durante le fasi della missione
	GG.SetMissionTaskActive = function(taskName, active)
		local task = MISSION_TASKS[taskName]
		if not task then
			Spring.Echo("WMRTS_MissionConstr WARNING: Task '" .. tostring(taskName) .. "' inesistente.")
			return false
		end
		task.task_actived = (active == true)
		return true
	end
end

--------------------------------------------------------------------------------
-- 6) CALLIN DI SPRING
--------------------------------------------------------------------------------
function gadget:Initialize()
	local modOpts = Spring.GetModOptions()
	if not modOpts or tonumber(modOpts.wmrtsmission) ~= 1 then
		gadgetHandler:RemoveGadget(self)
		return
	end
	SetupGGInterface()
	LogDebug("Attivato (wmrtsmission = 1).")
end

function gadget:GameFrame(n)
	if n < 35 then return end
	if (n % CHECK_INTERVAL) ~= 0 then return end
	if not GG.mission then return end

	factoryToTasks = {}
	for taskName, task in pairs(MISSION_TASKS) do
		ProcessTask(taskName, task)
	end
end

function gadget:UnitCreated(unitID, unitDefID, unitTeam, builderID)
	if not builderID then return end
	local tasks = factoryToTasks[builderID]
	if not tasks then return end

	local ud = UnitDefs[unitDefID]
	if not ud then return end

	for _, task in ipairs(tasks) do
		if task.task_actived and task.builderUnitName == ud.name and task.builderGroup then
			pendingBuilds[unitID] = task.builderGroup
			break
		end
	end
end

function gadget:UnitFinished(unitID, unitDefID, unitTeam)
	local groupName = pendingBuilds[unitID]
	if groupName then
		pendingBuilds[unitID] = nil
		if GG.mission and GG.mission.AddUnitGroup then
			GG.mission.AddUnitGroup(unitID, groupName)
			LogDebug("Unità " .. unitID .. " completata e aggiunta al gruppo '" .. groupName .. "'")
		end
	end
end

function gadget:UnitDestroyed(unitID, unitDefID, unitTeam)
	pendingBuilds[unitID] = nil
	factoryToTasks[unitID] = nil
end