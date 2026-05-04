-- ==========================================================
-- GESTIONNAIRE ET BDD DES MISSIONS IRIS
-- ==========================================================
IRISMissionManager = {}

-- ==========================================================
-- BASE DE DONNEES STATIQUE DES MISSIONS
-- ==========================================================
IRISMissionManager.Database = {
    
    -- Mission 0 : Atteindre le Bunker
    ["M_INIT_01"] = {
        id = "M_INIT_01",
        iconKey = "Eye",
        title = "LOCALISER LE QG IRIS",
        statusText = "Statut : [%1]", -- %1 sera remplacé par "En cours" ou "Sur site"
        isBoolean = true,             -- Indique que c'est une mission par drapeau (Flag)
        targetValue = true,
        mapMarkers = {
            { iconKey = "Eye", x = 11000, y = 10000 } -- Coordonnées fictives du Bunker
        },
        onSuccess = function(playerObj)
            IRISDataManager.setFunction("RECRUE", playerObj)
            -- Assigne la première vraie mission logistique une fois le QG trouvé
            IRISMissionManager.assignMission("M_LOG_01", playerObj)
        end
    },
    
    -- Mission 1 : Les Jerricans
    ["M_LOG_01"] = {
        id = "M_LOG_01",
        iconKey = "Jerrycan",
        title = "RAMENER ESSENCE (STATION)",
        statusText = "%1/%2 Jerrican(s)",
        isBoolean = false,
        targetValue = 100,
        -- Les marqueurs de map associés à cette mission
        mapMarkers = {
            { iconKey = "Jerrycan", x = 10638, y = 9746 }
        },
        -- Que se passe-t-il au succès ?
        onSuccess = function(playerObj)
            -- Fait progresser la recherche de 10%
            IRISDataManager.setResearch(IRISDataManager.getResearch() + 10)
            -- Change le titre du joueur
            IRISDataManager.setFunction("LOGISTICIEN SENIOR", playerObj)
            -- On pourrait débloquer la mission suivante ici :
            -- IRISMissionManager.assignMission("M_LOG_02", playerObj)
        end,
        -- Que se passe-t-il à l'échec ?
        onFailure = function(playerObj)
            -- Augmente le niveau d'alerte (max 4)
            IRISDataManager.setAlertLevel(math.min(4, IRISDataManager.getAlertLevel() + 1))
        end
    },

    -- Mission 2 : Le document Arnault
    ["M_INT_01"] = {
        id = "M_INT_01",
        iconKey = "Mic",
        title = "RAPPORTER DONNEES ARNAULT",
        statusText = "[%1/%2] Document",
        isBoolean = false,
        targetValue = 1,
        mapMarkers = {
            { iconKey = "Mic", x = 10600, y = 9800 }
        },
        onSuccess = function(playerObj)
            IRISDataManager.setResearch(IRISDataManager.getResearch() + 25)
        end
    }
}

-- ==========================================================
-- METHODES DU MANAGER
-- ==========================================================

-- Récupérer la définition statique d'une mission
function IRISMissionManager.getMissionDef(missionId)
    return IRISMissionManager.Database[missionId]
end

-- Assigner une nouvelle mission au joueur
function IRISMissionManager.assignMission(missionId, playerObj)
    local player = playerObj or getPlayer()
    if not player then return false end
    
    local activeMissions = IRISDataManager.getRawMissions(player)
    -- Vérification anti-doublon
    for _, m in ipairs(activeMissions) do
        if m.id == missionId then return false end
    end
    
    local def = IRISMissionManager.getMissionDef(missionId)
    local initValue = def.isBoolean and false or 0
    
    table.insert(activeMissions, { id = missionId, currentValue = initValue })
    IRISDataManager.setRawMissions(activeMissions, player)
    return true
end

-- Mettre à jour la progression d'une mission active (ex: le joueur dépose 1 jerrican)
function IRISMissionManager.updateProgress(missionId, newValue, playerObj)
    local player = playerObj or getPlayer()
    if not player then return end
    
    local activeMissions = IRISDataManager.getRawMissions(player)
    local def = IRISMissionManager.getMissionDef(missionId)
    if not def then return end
    
    for i, dynMission in ipairs(activeMissions) do
        if dynMission.id == missionId then
            if def.isBoolean then
                dynMission.currentValue = newValue -- attend un flag (true/false)
            else
                dynMission.currentValue = dynMission.currentValue + newValue -- attend un montant
            end
            IRISDataManager.setRawMissions(activeMissions, player)
            break
        end
    end
end

-- ==========================================================
-- VALIDATION DES MISSIONS (Appelée par le Terminal IA IRIS)
-- ==========================================================
function IRISMissionManager.validateMission(missionId, playerObj)
    local player = playerObj or getPlayer()
    if not player then return false, "Erreur Joueur" end
    
    local activeMissions = IRISDataManager.getRawMissions(player)
    local def = IRISMissionManager.getMissionDef(missionId)
    if not def then return false, "Mission inconnue" end
    
    for i, dynMission in ipairs(activeMissions) do
        if dynMission.id == missionId then
            -- Vérifie si l'objectif est rempli selon le type de mission
            local isComplete = def.isBoolean and (dynMission.currentValue == def.targetValue) or (dynMission.currentValue >= def.targetValue)
            
            if isComplete then
                -- Retire la mission de la liste active
                table.remove(activeMissions, i)
                IRISDataManager.setRawMissions(activeMissions, player)
                
                -- Exécute les récompenses et débloque les suivantes
                if def.onSuccess then def.onSuccess(player) end
                return true, "Mission validée"
            else
                if def.onFailure then def.onFailure(player) end
                return false, "Objectifs incomplets"
            end
        end
    end
    return false, "Mission non active"
end