require "ISUI/Maps/ISWorldMap"
require "ISUI/Maps/ISMiniMap"

-- ==========================================================
-- GESTIONNAIRE DES MARQUEURS DE CARTE IRIS
-- ==========================================================
IRISMapMarkers = {};

-- 1. Récupération des données
function IRISMapMarkers.getData()
    -- On renvoie un tableau avec les coordonnées en jeu (World Coordinates)
    -- (10638, 9746 correspond environ à la station-service au sud de Muldraugh)
    return {
        { iconKey = "Jerrycan", x = 10638, y = 9746 },
        { iconKey = "Mic",      x = 10600, y = 9800 }
    };
end

-- 2. Logique d'affichage (Fonctionne pour la Grande carte ET la Minimap)
function IRISMapMarkers.drawMarkers(mapUI)
    -- On sécurise en vérifiant que l'API de carte est bien disponible
    if not mapUI.javaObject or not mapUI.javaObject.getAPIv1 then return end
    
    -- mapAPI est le moteur interne qui gère la grille 3D et les conversions
    local mapAPI = mapUI.javaObject:getAPIv1();
    local markers = IRISMapMarkers.getData();
    
    for _, marker in ipairs(markers) do
        local tex = getTexture("media/textures/Icon" .. marker.iconKey .. ".png");
        
        if tex then
            -- MAGIE ICI : On demande au jeu de convertir la position du monde (x, y) 
            -- en position sur l'écran du joueur (pixels)
            local uiX = mapAPI:worldToUIX(marker.x, marker.y);
            local uiY = mapAPI:worldToUIY(marker.x, marker.y);
            
            -- On centre l'icône sur le point précis de la carte
            local drawX = uiX - (tex:getWidth() / 2);
            local drawY = uiY - (tex:getHeight() / 2);
            
            -- On dessine l'icône par-dessus la carte
            mapUI:drawTexture(tex, drawX, drawY, 1, 1, 1, 1);
            
            -- Optionnel : Ajout du texte de la mission juste en dessous de l'icône
            -- mapUI:drawText("Objectif", drawX - 10, drawY + tex:getHeight() + 2, 0, 0.8, 1, 1, UIFont.Small);
        end
    end
end

-- ==========================================================
-- HOOKS : INJECTION DANS LE RENDU DES CARTES VANILLA
-- ==========================================================

-- Hook pour la carte principale (Touche M)
local original_worldMap_render = ISWorldMap.render;
function ISWorldMap:render()
    original_worldMap_render(self);
    IRISMapMarkers.drawMarkers(self);
end

-- Hook pour la Minimap (En haut à droite de l'écran)
local original_miniMap_createChildren = ISMiniMap.createChildren;
function ISMiniMap:createChildren()
    original_miniMap_createChildren(self);
    
    local original_inner_render = self.inner.render;
    self.inner.render = function(innerSelf)
        original_inner_render(innerSelf);
        IRISMapMarkers.drawMarkers(innerSelf);
    end
end