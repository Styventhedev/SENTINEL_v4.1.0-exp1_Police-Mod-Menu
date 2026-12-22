# SENTINEL v4.1.0-exp1 — Police Mod Menu

Évolution expérimentale de SENTINEL v4.1.0-exp1. L'interface est organisée comme un mod menu à catégories, pilotable à la manette, avec un thème violet/noir.

## Installation
1. Conserver une copie de SENTINEL v3.2.0 et de v4.0.0-exp2.
2. Copier `A_COPIER_SUR_PS4/SENTINEL.lua` dans l'emplacement de scripts Lua du runtime utilisé.
3. Charger le script avec le runtime. Les chemins et signatures de l'adaptateur doivent correspondre à sa documentation.

## Menu
Ouverture : maintenir L1 puis appuyer sur R1.
- Haut / bas : naviguer.
- Gauche / droite : modifier une option réglable.
- X : valider / ouvrir.
- Rond : retour.

Catégories : Joueur, Police / QG, service, missions, véhicules, renforts, radio, téléportation, monde, profil, statistiques et paramètres.

Au chargement du script dans le runtime Lua, SENTINEL affiche une notification de démarrage et rappelle la combinaison L1 + R1.

## Nouvelles fonctions v4.1
- Page Joueur : état santé/armure, restauration de santé, réglage ou retrait d'armure.
- Page Monde : météo prédéfinie, heure, retour au cycle météo du jeu.
- Page Téléportation : commissariats et lieux prédéfinis du jeu.
- Thème violet/noir et nouvelle organisation du menu principal.

## Compatibilité et limites
Cette version ajoute des appels aux natives GTA documentées par leur nom dans le script, mais leur disponibilité/signature varie selon les runtimes. Les fonctions qui ne trouvent pas leur native affichent un diagnostic ou n'agissent pas. Aucun adaptateur spécifique LSO/XeMoNet n'est certifié ici. Ne pas considérer le build comme validé sur console sans test réel.

Les fonctions ajoutées modifient uniquement l'état local du personnage / monde de jeu. Aucun système de synchronisation réseau n'est ajouté.

## Build natif PS4

Le dépôt contient désormais un socle natif GoldHEN PRX sous `native/` :

- `native/src/core.c` : navigation, pile de pages, paramètres et garde hors ligne.
- `native/src/modules.c` : registre natif des modules PLAYER, POLICE, VEHICLES, NPC, WORLD, MISSIONS et SETTINGS.
- `native/src/config.c` : chargement/sauvegarde des paramètres dans `/data/GoldHEN/plugins/SENTINEL.ini`.
- `native/src/main.c` : point d’entrée `plugin_load/plugin_unload` GoldHEN.
- `native/Makefile` : compilation OpenOrbis + GoldHEN SDK.
- `CMakeLists.txt` : tests du noyau sans console.
- `.github/workflows/build.yml` : tests PC, compilation PRX Linux, vérification du fichier et publication d’artefacts.

Le PRX chargeable n’est pas encore une intégration GTA V : les adresses, signatures natives, hook de rendu et hook de manette GTA doivent être confirmés pour chaque titre/édition/firmware. Cette intégration est volontairement refusée dans le noyau actuel.
