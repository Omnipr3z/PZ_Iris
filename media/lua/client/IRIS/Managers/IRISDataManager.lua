-- ==========================================================
-- GESTIONNAIRE DE DONNEES IRIS (DATA MANAGER)
-- ==========================================================
IRISDataManager = {}

local GLOBAL_KEY = "IRIS_Damocles_Global"
local PLAYER_KEY = "IRIS_Damocles_Player"

-- ==========================================================
-- INITIALISATION (HOOKS)
-- ==========================================================

-- Initialisation des données du Monde (Recherche, Alerte)
function IRISDataManager.initGlobalData()
    local data = ModData.getOrCreate(GLOBAL_KEY)
    if not data.isInitialized then
        data.researchProgress = 40
        data.alertLevel = 2
        data.isInitialized = true
    end
end

-- Initialisation des données du Joueur (Fonction, Missions)
function IRISDataManager.initPlayerData(playerNum, playerObj)
    local player = playerObj or getPlayer()
    if not player then return end
    
    local pData = player:getModData()
    -- Création de la table IRIS pour le joueur si elle n'existe pas
    if not pData[PLAYER_KEY] then
        pData[PLAYER_KEY] = {}
    end
    
    local data = pData[PLAYER_KEY]
    if not data.isInitialized then
        data.operatorFunction = "CIVIL"
        data.activeMissions = {
            -- La seule mission de départ : trouver le QG
            { id = "M_INIT_01", currentValue = false }
        }
        data.isInitialized = true
    end
end

-- On attache l'initialisation aux événements du moteur du jeu
Events.OnInitGlobalModData.Add(IRISDataManager.initGlobalData)
Events.OnCreatePlayer.Add(IRISDataManager.initPlayerData)

-- ==========================================================
-- ACCESSEURS (GETTERS / SETTERS / ADDERS) - MONDE (GLOBAL)
-- ==========================================================
function IRISDataManager.getResearch()
    local data = ModData.getOrCreate(GLOBAL_KEY)
    return data.researchProgress or 0
end

function IRISDataManager.setResearch(value)
    local data = ModData.getOrCreate(GLOBAL_KEY)
    -- On s'assure que la valeur reste entre 0 et 100%
    data.researchProgress = math.max(0, math.min(100, value))
end

function IRISDataManager.getAlertLevel()
    local data = ModData.getOrCreate(GLOBAL_KEY)
    return data.alertLevel or 0
end

function IRISDataManager.setAlertLevel(level)
    local data = ModData.getOrCreate(GLOBAL_KEY)
    data.alertLevel = level
end

-- ==========================================================
-- ACCESSEURS (GETTERS / SETTERS / ADDERS) - JOUEUR (LOCAL)
-- ==========================================================
function IRISDataManager.getFunction(playerObj)
    local player = playerObj or getPlayer()
    if not player then return "INCONNU" end
    local data = player:getModData()[PLAYER_KEY]
    return data and data.operatorFunction or "INCONNU"
end

function IRISDataManager.setFunction(funcName, playerObj)
    local player = playerObj or getPlayer()
    if not player then return end
    local data = player:getModData()[PLAYER_KEY]
    if data then data.operatorFunction = funcName end
end

-- Nouvelle méthode pour récupérer les données brutes de sauvegarde
function IRISDataManager.getRawMissions(playerObj)
    local player = playerObj or getPlayer()
    if not player then return {} end
    local data = player:getModData()[PLAYER_KEY]
    return data and data.activeMissions or {}
end

-- Nouvelle méthode pour écraser/sauvegarder la table de missions brutes
function IRISDataManager.setRawMissions(missionsTable, playerObj)
    local player = playerObj or getPlayer()
    if not player then return end
    local data = player:getModData()[PLAYER_KEY]
    if data then data.activeMissions = missionsTable end
end

-- Méthode formatée spécialement pour l'Interface UI (Reconstruit les données)
function IRISDataManager.getMissions(playerObj)
    local rawMissions = IRISDataManager.getRawMissions(playerObj)
    local formattedMissions = {}
    
    -- On s'assure que le MissionManager est bien chargé
    if not IRISMissionManager then return rawMissions end
    
    for _, dynMission in ipairs(rawMissions) do
        local def = IRISMissionManager.getMissionDef(dynMission.id)
        if def then
            local val1 = dynMission.currentValue
            local val2 = def.targetValue
            
            -- Si c'est une mission booléenne, on transforme true/false en texte propre pour l'UI
            if def.isBoolean then
                val1 = dynMission.currentValue and "Sur site, en attente de validation" or "En cours"
                val2 = ""
            end
            
            table.insert(formattedMissions, {
                iconKey = def.iconKey,
                text = def.title,
                statusText = def.statusText,
                values = {val1, val2}
            })
        end
    end
    return formattedMissions
end

function IRISDataManager.addMission(missionData, playerObj)
    local player = playerObj or getPlayer()
    if not player then return end
    local data = player:getModData()[PLAYER_KEY]
    if data and data.activeMissions then
        table.insert(data.activeMissions, missionData)
    end
end

function IRISDataManager.clearMissions(playerObj)
    local player = playerObj or getPlayer()
    if not player then return end
    local data = player:getModData()[PLAYER_KEY]
    if data then
        data.activeMissions = {}
    end
end