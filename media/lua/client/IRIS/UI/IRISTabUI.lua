require "ISUI/ISCollapsableWindow"
require "ISUI/ISEquippedItem"

-- ==========================================================
-- FENETRE D'INTERFACE IRIS
-- ==========================================================
ISDamoclesTab = ISCollapsableWindow:derive("ISDamoclesTab");

function ISDamoclesTab:new(x, y, width, height)
    local o = ISCollapsableWindow:new(x, y, width, height);
    setmetatable(o, self);
    self.__index = self;
    
    -- Configuration de la fenêtre indépendante
    o.title = "Projet Damocles";
    o.pin = true; -- Empêche la fenêtre de se replier quand la souris sort
    o:setResizable(false);
    
    return o;
end

-- Chargement des textures (Assure-toi que les fichiers existent dans media/textures/)
function ISDamoclesTab:loadTextures()
    self.texIrisLogo = getTexture("media/textures/IrisLogo.png");
    self.texCog      = getTexture("media/textures/IconCog.png");
    self.texJerrycan = getTexture("media/textures/IconJerrycan.png");
    self.texMic      = getTexture("media/textures/IconMic.png");
    self.texVial     = getTexture("media/textures/IconVial.png");
    self.texWarning  = getTexture("media/textures/IconWarning.png");
    self.texNuclear  = getTexture("media/textures/IconNuclear.png");
    self.texMarker   = getTexture("media/textures/Marker.png");
end

function ISDamoclesTab:initialise()
    ISCollapsableWindow.initialise(self);
    self:loadTextures();
end

-- ==========================================================
-- RECUPERATION DES DONNEES (DATA FETCHING)
-- ==========================================================

function ISDamoclesTab:getFunctionData()
    -- Appelle le DataManager fraîchement créé
    return IRISDataManager.getFunction() or "OPERATEUR LOGISTIQUE";
end

function ISDamoclesTab:getDataResearch()
    return IRISDataManager.getResearch() or 0;
end

function ISDamoclesTab:getDataMissions()
    return IRISDataManager.getMissions() or {};
end

function ISDamoclesTab:getDataAlert()
    return IRISDataManager.getAlertLevel() or 0;
end

function ISDamoclesTab:getDamoclesTargetTime()
    -- Valeur cible demandée (10/10/1991). 
    -- Le jeu commence par défaut en 1993, mais on laisse le rendu statique 
    -- en attendant d'y intégrer la vraie logique temporelle du jeu (GameTime)
    return "142h 24m 05s"; 
end

-- Utilitaire de formatage (Remplace %1, %2 par les valeurs du tableau)
function ISDamoclesTab:formatText(str, values)
    if not values then return str end
    local result = str;
    for i, v in ipairs(values) do
        result = string.gsub(result, "%%" .. tostring(i), tostring(v));
    end
    return result;
end

-- ==========================================================
-- CALCULS DES DIMENSIONS ET POSITIONS (LAYOUT)
-- ==========================================================
function ISDamoclesTab:getHeaderRect()
    return { x = 15, y = 25, w = 340, h = 72 };
end

function ISDamoclesTab:getFunctionRect()
    local prev = self:getHeaderRect();
    -- Se place juste en dessous du Header
    return { x = 15, y = prev.y + prev.h, w = prev.w, h = 65 };
end

function ISDamoclesTab:getResearchRect()
    local prev = self:getFunctionRect();
    -- Se place juste en dessous de l'Encadré Fonction
    return { x = 15, y = prev.y + prev.h + 20, w = prev.w, h = 85 };
end

function ISDamoclesTab:getMissionsRect()
    local prev = self:getResearchRect();
    -- On a 3 missions de 55px de haut + 35px pour le titre
    return { x = 15, y = prev.y + prev.h + 20, w = prev.w, h = 200 };
end

function ISDamoclesTab:getFooterRect()
    local prev = self:getMissionsRect();
    -- S'ancre en bas de fenêtre (self.height - 80) OU en dessous des missions s'il manque de place
    local yPos = prev.y + prev.h;
    return { x = 15, y = yPos, w = prev.w, h = 80 };
end

-- ==========================================================
-- METHODES D'AFFICHAGE PAR BLOC
-- ==========================================================
function ISDamoclesTab:renderHeader()
    local rect = self:getHeaderRect();
    if self.texIrisLogo then
        self:drawTexture(self.texIrisLogo, rect.x, rect.y, 1, 1, 1, 1);
    end
    self:drawText("IRIS - PROJET DAMOCLES", rect.x + 54, rect.y + 8, 0, 0.8, 1, 1, UIFont.Large);
end

function ISDamoclesTab:renderFunction()
    local rect = self:getFunctionRect();
    self:drawRect(rect.x, rect.y, rect.w, 45, 0.15, 0, 0.5, 0.2);
    self:drawRectBorder(rect.x, rect.y, rect.w, 45, 0.4, 0.4, 1, 0.4);
    if self.texCog then
        self:drawTexture(self.texCog, rect.x + 10, rect.y + 7, 1, 0.4, 1, 0.4, 1);
    end
    
    local functionTitle = self:getFunctionData();
    self:drawText("FONCTION : " .. functionTitle, rect.x + 50, rect.y + 14, 0.4, 1, 0.4, 1, UIFont.Small);
end

function ISDamoclesTab:renderResearch()
    local rect = self:getResearchRect();
    local currentY = rect.y;
    
    local pct = self:getDataResearch();
    self:drawText("RECHERCHE GLOBALE : [ " .. tostring(pct) .. "% ]", rect.x, currentY, 1, 1, 1, 1, UIFont.Small);
    currentY = currentY + 25;
    
    -- On a 20 cases, donc chaque case représente 5%. On calcule le nombre de cases pleines.
    local filledBoxes = math.floor((pct / 100) * 20);
    
    for i=0, 19 do
        local color = {r=0.15, g=0.15, b=0.15};
        if i < filledBoxes then color = {r=0, g=0.5, b=1} end
        
        self:drawRect(rect.x + (i*15), currentY, 12, 18, 1, color.r, color.g, color.b);
        
        if i % 5 == 0 and self.texMarker then
            self:drawTexture(self.texMarker, rect.x + (i*15) + 3, currentY + 22, 0.6, 1, 1, 1, 1);
        end
    end
end

function ISDamoclesTab:renderMissions()
    local rect = self:getMissionsRect();
    local currentY = rect.y;
    self:drawText("MISSIONS EN COURS :", rect.x, currentY, 0.5, 0.8, 1, 1, UIFont.Medium);
    currentY = currentY + 35;
    
    local missions = self:getDataMissions();
    
    -- On itère exactement 3 fois pour s'assurer qu'on affiche toujours la grille
    for i=1, 3 do
        local mission = missions[i];
        if mission then
            local icon = self["tex" .. mission.iconKey]; -- C'est l'équivalent du this[`tex${key}`] de JS !
            if icon then
                self:drawTexture(icon, rect.x + 5, currentY, 1, 1, 1, 1);
            end
            self:drawText(mission.text, rect.x + 45, currentY, 1, 1, 1, 1, UIFont.Small);
            
            local finalStatus = self:formatText(mission.statusText, mission.values);
            self:drawText(finalStatus, rect.x + 45, currentY + 18, 0.6, 0.6, 0.6, 1, UIFont.Small);
        else
            -- Rendu immersif quand il n'y a pas de mission
            local safeWidth = rect.w or (self:getWidth() - 30);
            self:drawRectBorder(rect.x + 40, currentY - 2, safeWidth - 50, 36, 0.3, 0.3, 0.3, 0.2);
            self:drawText("[ AUCUN ORDRE D'AFFECTATION ]", rect.x + 50, currentY + 8, 0.3, 0.3, 0.3, 1, UIFont.Small);
        end
        currentY = currentY + 55;
    end
end

function ISDamoclesTab:renderFooter()
    local rect = self:getFooterRect();
    
    local alertLevel = self:getDataAlert();
    local alertData = {
        [0] = { text = "SECURITE OPTIMALE", r=0.2, g=1, b=0.2, blink=false },
        [1] = { text = "VIGILANCE REQUISE", r=1, g=1, b=0, blink=false },
        [2] = { text = "ATTENTION : ATTAQUE IMMINENTE", r=1, g=0.5, b=0, blink=true },
        [3] = { text = "ALERTE : QG ATTAQUE", r=1, g=0, b=0, blink=true },
        [4] = { text = "CRITIQUE : QG COMPROMIS", r=0.8, g=0, b=1, blink=true }
    };
    local al = alertData[alertLevel] or alertData[0];
    local alpha = al.blink and math.abs(math.sin(getTimestampMs() / 500)) or 1;

    self:drawText("ETAT QG IRIS :", rect.x, rect.y,  0.5, 0.8, 1, 1, UIFont.Medium);
    if self.texWarning then
        self:drawTexture(self.texWarning, rect.x, rect.y + 22, alpha, al.r, al.g, al.b);
    end
    self:drawText(al.text, rect.x + 64, rect.y + 32, al.r, al.g, al.b, alpha, UIFont.Medium);

    -- Alerte Damoclès (Timer)
    local timerX = rect.x;
    self:drawText("ALERTE DAMOCLES :", timerX + 72, rect.y + 72, 1, 0, 0, 1, UIFont.Small);
    if self.texNuclear then
        self:drawTexture(self.texNuclear, timerX, rect.y + 64, 1, 1, 0, 0, 1);
    end
    
    local timeStr = self:getDamoclesTargetTime();
    self:drawText(timeStr, timerX + 72, rect.y + 96, 1, 0, 0, 1, UIFont.Medium);
end

-- ==========================================================
-- GESTION DE LA TAILLE DE LA FENETRE
-- ==========================================================
function ISDamoclesTab:prerender()
    ISCollapsableWindow.prerender(self);
end

-- ==========================================================
-- RENDU PRINCIPAL
-- ==========================================================
function ISDamoclesTab:render()
    ISCollapsableWindow.render(self);
    self:renderHeader();
    self:renderFunction();
    self:renderResearch();
    self:renderMissions();
    self:renderFooter();
end

-- ==========================================================
-- LOGIQUE D'INJECTION (CREATION DE LA FENETRE ET DU BOUTON)
-- ==========================================================
local function createDamoclesWindow()
    if ISDamoclesTab.instance then return end
    
    -- Crée la fenêtre au centre de l'écran par défaut
    local x = getCore():getScreenWidth() / 2 - 180;
    local y = getCore():getScreenHeight() / 2 - 300;
    
    ISDamoclesTab.instance = ISDamoclesTab:new(x, y, 360, 640);
    ISDamoclesTab.instance:initialise();
    ISDamoclesTab.instance:addToUIManager();
    ISDamoclesTab.instance:setVisible(false);

    -- Création du bouton indépendant en bas à gauche
    local btnTex = getTexture("media/textures/IrisLogo.png");
    IRISDamoclesButton = ISButton:new(getCore():getScreenWidth() - 80, getCore():getScreenHeight() - 80, 40, 40, "", nil, function()
        if ISDamoclesTab.instance then
            ISDamoclesTab.instance:setVisible(not ISDamoclesTab.instance:getIsVisible());
            ISDamoclesTab.instance:bringToTop();
        end
    end);
    
    IRISDamoclesButton:initialise();
    IRISDamoclesButton:instantiate();
    IRISDamoclesButton:setImage(btnTex);
    IRISDamoclesButton:setDisplayBackground(false);
    IRISDamoclesButton.borderColor = {r=0, g=0, b=0, a=0};
    IRISDamoclesButton.tooltip = "Projet Damocles";
    
    -- Hook prerender pour que le bouton suive si on change de résolution
    IRISDamoclesButton.prerender = function(self)
        ISButton.prerender(self);
        self:setX(getCore():getScreenWidth() - 80);
        self:setY(getCore():getScreenHeight() - 80);
    end
    
    IRISDamoclesButton:addToUIManager();
end

Events.OnGameStart.Add(createDamoclesWindow);