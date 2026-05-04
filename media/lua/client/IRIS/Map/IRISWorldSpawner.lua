IRIS = IRIS or {}
IRIS.Map = IRIS.Map or {}

-- Coordonnées par défaut du QG IRIS
IRIS.Map.TerminalHQ_X = 11000
IRIS.Map.TerminalHQ_Y = 10000
IRIS.Map.TerminalHQ_Z = 0

function IRIS.Map.SpawnIRISTerminal(x, y, z)
    local cell = getCell()
    local sq = cell:getGridSquare(x, y, z)
    
    -- On vérifie si la case est chargée en mémoire
    if sq then
        -- On vérifie qu'on n'a pas DÉJÀ fait apparaître le terminal
        local alreadyExists = false
        for i=0, sq:getObjects():size()-1 do
            local obj = sq:getObjects():get(i)
            if obj:getSprite() and obj:getSprite():getName() and string.match(obj:getSprite():getName(), "iris_terminal") then
                alreadyExists = true
                break
            end
        end
        
        -- S'il n'existe pas, on le crée
        if not alreadyExists then
            -- "iris_terminal_0" correspond à l'état éteint (Ligne 1)
            local terminal = IsoObject.new(sq, "iris_terminal_0", "Terminal_IRIS")
            sq:AddTileObject(terminal)
        end
    end
end

-- On vérifie à chaque fois qu'une case de la carte se charge
Events.OnLoadGridsquare.Add(function(sq)
    if sq:getX() == IRIS.Map.TerminalHQ_X and sq:getY() == IRIS.Map.TerminalHQ_Y and sq:getZ() == IRIS.Map.TerminalHQ_Z then
        IRIS.Map.SpawnIRISTerminal(sq:getX(), sq:getY(), sq:getZ())
    end
end)

-- Fonction de Debug pour faire apparaître le terminal à côté du joueur
function IRIS.Map.DebugSpawnTerminalNearPlayer()
    if not isDebugEnabled() then 
        print("IRIS: Le mode debug n'est pas activé.")
        return 
    end
    
    local player = getPlayer()
    if player then
        -- On décale d'une case sur X pour qu'il n'apparaisse pas directement SUR le joueur
        local x = math.floor(player:getX()) + 1
        local y = math.floor(player:getY())
        local z = math.floor(player:getZ())
        
        IRIS.Map.SpawnIRISTerminal(x, y, z)
        print("IRIS: Terminal de Debug créé aux coordonnées : " .. x .. ", " .. y .. ", " .. z)
    end
end
