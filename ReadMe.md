# Projet Damoclès (PZ_Iris) WIP

**Projet Damoclès** est une extension narrative pour Project Zomboid (conçue pour Project France) en cours de developpement. Accomplissez les tâches dictées par l'IA IRIS pour gagner du mérite, faire avancer la recherche globale et survivre à la menace imminente.

## 🚀 Fonctionnalités Principales

*   **Système de Missions Dynamique :** Un gestionnaire de missions intégré permettant aux joueurs d'accomplir des tâches logistiques (ex: ramener des jerricans d'essence) ou de renseignement.
*   **Interface Utilisateur Personnalisée (UI) :** Une fenêtre dédiée affichant le rôle du joueur, la progression de la recherche globale, les missions actives et l'état d'alerte du QG.
*   **Terminal Interactif IRIS :** Un objet en jeu (custom tile) animé qui sert de point d'interaction principal avec l'IA.
*   **Marqueurs de Carte Intégrés :** Les objectifs de mission apparaissent directement sur la carte du monde et la minimap vanilla.
*   **Persistance des Données :** Sauvegarde des états globaux (recherche, niveau d'alerte) et locaux (titre du joueur, missions) via le système de `ModData` de Zomboid[cite: 2].

## 🛠️ Structure du Code

Le mod est divisé en modules distincts pour faciliter la maintenance :
*   `Managers/` : Cœur logique gérant la base de données (`IRISDataManager.lua`) et le suivi des objectifs (`IRISMissionManager.lua`)[cite: 2, 3].
*   `Map/` : Gestion de l'apparition physique du Terminal (`IRISWorldSpawner.lua`) et de l'affichage des icônes sur la carte (`IRISMapMarkers.lua`)[cite: 4, 5].
*   `UI/` : Scripts gérant l'interface visuelle du joueur et le menu contextuel du Terminal[cite: 6, 7].

## ⚠️ Notes de Développement
*   **Coordonnées du QG :** Le Terminal IRIS apparaît par défaut aux coordonnées `X: 11000, Y: 10000`[cite: 5].
*   **Debug :** Des outils de développement sont inclus dans le menu contextuel (si le mode Debug de PZ est activé) pour forcer l'apparition du terminal ou changer son état d'animation.