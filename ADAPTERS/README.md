# SENTINEL Adapter SDK

Ce dossier contient le contrat d'intégration. Un adaptateur réel doit être écrit uniquement à partir de l'API publiée/documentée du runtime cible.

## Contrat attendu

Définir globalement `SENTINEL_HOST` avant de charger `SENTINEL.lua` :

- `id`, `version` : identification du runtime.
- `native(name)` : retourne une fonction native GTA, ou `nil`.
- `print(text)` : journalisation/notification.
- `deleteEntity(id)` : nettoyage d'une entité créée par SENTINEL.
- `capabilities.networkSessions` : `true` uniquement si le runtime et le serveur autorisent explicitement les scripts de gameplay en session.
- `now()` : horloge monotone en millisecondes (optionnelle).
- `registerFrame(fn)` / `registerShutdown(fn)` : hooks du cycle de vie (optionnels).

Les signatures de `native`, `deleteEntity` et des hooks doivent correspondre exactement à l'API hôte. Ne pas deviner les arguments ou les types.

## État des cibles

- **Velora** : compatibilité historique conservée via `Native`, `Velora.Print`, `Velora.DeleteEntity`, `onFrame` et `onShutdown`.
- **Los Santos Online (LSO)** : aucun adaptateur spécifique inclus. Les sources publiques consultées décrivent le backend serveur et son déploiement, pas une API Lua embarquée côté PS4.
- **XeMoNet** : aucun adaptateur spécifique inclus. Les informations publiques consultées identifient les versions de GTA V prises en charge, mais ne documentent pas de contrat Lua côté client.

## Créer un adaptateur

1. Lire la documentation officielle du runtime/menu.
2. Implémenter les fonctions documentées dans `SENTINEL_HOST`.
3. Déclarer seulement les capacités réellement garanties.
4. Tester d'abord le diagnostic, l'input, les natives inoffensives et les sauvegardes.
5. Tester le nettoyage des entités créées par SENTINEL avant d'activer les systèmes de patrouille.
