# Tests v4.1.0-exp1

- `tests/test_adapter_contract.py` : test Python de contrat adaptateur (exécuter avec pytest).
- `tests/test_simule.py` : simulation Lua via `lupa`; nécessite le module `lupa`.
- La simulation vérifie la notification de démarrage SENTINEL et l'ouverture du menu avec L1 + R1.
- Vérification statique des pages Joueur, Monde et Téléportation et des entrées de menu : effectuée lors de la préparation de l'archive.

Non effectués : exécution du script Lua, tests PS4, tests Velora, LSO ou XeMoNet, vérification native par native dans chaque runtime.

## Validation native

- `CMakeLists.txt` + `tests/test_native_core.c` : testent sur PC la navigation, la pile de menus et le garde hors ligne.
- Le test C vérifie également que les sept modules métier sont enregistrés et nommés.
- `native/src/main.c` : compile comme plugin GoldHEN dans le workflow GitHub Actions.
- `.github/workflows/build.yml` : vérifie avec `file` que `native/build/SENTINEL.prx` existe et n’est pas vide avant création du ZIP.

À valider sur PS4 :
- chargement/déchargement du PRX ;
- notification GoldHEN au lancement du processus correspondant au Title ID configuré ;
- chargement ciblé via `/data/GoldHEN/plugins.ini` (ne pas utiliser `[default]`) ;
- `scePadRead` et ouverture du menu ;
- rendu violet/noir ;
- sauvegarde `/data/GoldHEN/plugins/SENTINEL.ini` ;
- intégration GTA uniquement après identification de l’édition et des offsets/native bindings confirmés ;
- absence d’effet réseau ou d’interaction multijoueur.
