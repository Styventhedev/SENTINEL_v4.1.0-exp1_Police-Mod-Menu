# Compatibilité — SENTINEL v4.0.0-exp2

## Changements
- Contrat `SENTINEL_HOST` documenté et modèle d'adaptateur ajouté.
- Identification du runtime dans le journal de démarrage.
- La prise en charge réseau est désactivée par défaut. Elle exige une déclaration explicite `SENTINEL_HOST.capabilities.networkSessions = true` issue d'une API confirmée.
- Les anciens points d'entrée Velora restent disponibles.

## Matrice honnête
| Environnement | État |
|---|---|
| Velora | Compatibilité historique conservée ; tests console requis. |
| LSO | Non raccordé : API Lua client non documentée dans les sources publiques consultées. |
| XeMoNet | Non raccordé : API Lua client non documentée dans les sources publiques consultées. |
| Autres menus | Adaptateur à écrire à partir de leur API exacte. |

## Limites
Cette version ne rend pas automatiquement un script compatible avec tous les menus. Le contrat d'adaptateur sépare les fonctions communes des appels propres au runtime. Elle n'ajoute pas de synchronisation réseau des PNJ, véhicules ou missions.
