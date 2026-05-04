-- ==========================================================
-- GESTION DES INTERACTIONS AVEC LE TERMINAL IRIS
-- ==========================================================

-- Configuration des vitesses d'animation (plus le chiffre est haut, plus c'est lent)
local ANIM_SPEED = 6 

-- Fonction pour changer l'état (la ligne) du terminal
local function setTerminalState(terminalObj, stateLine)
    if not terminalObj then return end
    
    -- On initialise le ModData s'il n'existe pas
    local data = terminalObj:getModData()
    data.irisState = stateLine
    data.irisFrame = 0 -- On recommence l'anim à la première frame de la ligne
    data.lastUpdate = 0
    
    -- Mise à jour immédiate de la première frame
    local baseSpriteIndex = (stateLine - 1) * 8
    local spriteName = "iris_terminal_" .. tostring(baseSpriteIndex)
    
    terminalObj:setSprite(spriteName)
    terminalObj:transmitUpdatedSpriteToClients()
end

-- Gestion de l'animation en temps réel
local function updateIrisAnimations()
    -- On récupère les objets dans l'environnement du joueur
    -- Note : En multijoueur, cela tourne localement sur chaque client
    local player = getSpecificPlayer(0)
    if not player then return end
    
    local cell = player:getCell()
    local chunkList = cell:getObjectList()
    
    for i=0, chunkList:size()-1 do
        local obj = chunkList:get(i)
        local sprite = obj:getSprite()
        
        if sprite and sprite:getName() and string.find(sprite:getName(), "iris_terminal") then
            local data = obj:getModData()
            
            -- Si l'objet a un état défini (il a été initialisé)
            if data.irisState then
                data.lastUpdate = (data.lastUpdate or 0) + 1
                
                if data.lastUpdate >= ANIM_SPEED then
                    data.irisFrame = (data.irisFrame + 1) % 8 -- Boucle de 0 à 7
                    data.lastUpdate = 0
                    
                    local newFrameIndex = ((data.irisState - 1) * 8) + data.irisFrame
                    obj:setSprite("iris_terminal_" .. tostring(newFrameIndex))
                    -- On ne transmet pas l'animation au serveur à chaque frame pour éviter le lag, 
                    -- le client gère l'affichage visuel tout seul.
                end
            end
        end
    end
end

local function OnIRISContextMenu(playerNum, context, worldobjects, test)
    if test and ISWorldObjectContextMenu.Test then return true end
    
    local playerObj = getSpecificPlayer(playerNum)
    
    -- Option de debug global pour faire apparaître le terminal n'importe où
    if getDebug() or isDebugEnabled() then
        context:addOption("Dev: Faire apparaitre le Terminal IRIS", worldobjects, function()
            local sq = worldobjects[1] and worldobjects[1]:getSquare() or playerObj:getCurrentSquare()
            if sq and IRIS and IRIS.Map and IRIS.Map.SpawnIRISTerminal then
                IRIS.Map.SpawnIRISTerminal(sq:getX(), sq:getY(), sq:getZ())
            end
        end)
    end

    local clickedTerminal = nil
    
    -- Recherche sécurisée de l'objet
    for _, obj in ipairs(worldobjects) do
        local sprite = obj:getSprite()
        if sprite and sprite:getName() and string.find(sprite:getName(), "iris_terminal") then
            clickedTerminal = obj
            break
        end
    end

    if clickedTerminal then
        context:addOption("Accéder au Terminal IRIS", worldobjects, function()
            if luautils.walkAdj(playerObj, clickedTerminal:getSquare()) then
                -- TODO: IRISTabUI:openPanel()
                print("Ouverture de l'interface IRIS !")
                setTerminalState(clickedTerminal, 2) -- Passage en mode Veille
            end
        end)
        
        -- Menu de Debug
        if getDebug() then
            local devOption = context:addOption("Dev: États IRIS", worldobjects, nil)
            local subMenu = ISContextMenu:getNew(context)
            context:addSubMenu(devOption, subMenu)
            
            local states = {"Éteint", "Veille", "Données", "Géo", "Stockage", "Alerte", "Cassé", "Succès"}
            for i, name in ipairs(states) do
                subMenu:addOption(name .. " (L" .. i .. ")", clickedTerminal, setTerminalState, i)
            end
        end
    end
end

-- Events
Events.OnFillWorldObjectContextMenu.Add(OnIRISContextMenu)
Events.OnTick.Add(updateIrisAnimations)