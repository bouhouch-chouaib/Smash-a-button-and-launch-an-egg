# Smash a Button and Launch an Egg!

Le joueur frappe une énorme machine de fête foraine. Un œuf part dans un tube de verre, brise des plafonds et se transforme à chaque biome. À son plus haut, sa rareté se révèle ; il retombe, s'écrase et éclot.

État au 31 décembre 2026 : prototype validé (`prototype/README.md`), lobby et machine construits (`docs/08`, étape 3). Prochaine étape : les fondations (étape 1), puis la frappe branchée sur le lobby (étape 4).

## Travailler dessus

1. `aftman install` : outils du projet.
2. Avant chaque envoi : `stylua src tests`, `selene src`, `lune run tests/run`.
3. Copie d'essai : `rojo build -o .local/Lobby.rbxl`, puis l'ouvrir dans Studio.
4. Le décor est **généré**. Dans la barre de commande de Studio : `print(require(game.ServerStorage.Builders.WorldBuilder:Clone()).build())`. Ne rien retoucher à la main dans `Workspace.Lobby` : ce serait effacé à la prochaine construction. Les mesures sont dans `src/ReplicatedStorage/Config/World.luau`, les couleurs dans `Theme.luau`.
5. Place commune : 95170273280540. On n'y envoie que `main` à jour (voir `CLAUDE.md`).

## Documents

| Fichier | Contenu |
|---|---|
| `CLAUDE.md` | Règles de travail |
| `docs/01-references-et-marche.md` | Jeux proches, chiffres mesurés, risque principal, leçons de Slash |
| `docs/02-gdd.md` | Le jeu complet : boucle, machine, étages, tutoriel, périmètre |
| `docs/03-art-bible.md` | Style, couleurs, machine, étages, œufs, animaux |
| `docs/04-ui-spec.md` | Interface, écran par écran |
| `docs/05-bestiaire-economie.md` | Tous les chiffres, les 96 animaux, sauvegarde, rythme simulé |
| `docs/06-architecture.md` | Code : services, échanges client-serveur, performance |
| `docs/07-cinematique-vfx-sfx.md` | La frappe seconde par seconde, effets et sons |
| `docs/08-plan-de-construction.md` | Étapes avec consigne et critère de fin |
| `docs/09-mesures-et-lancement.md` | Mesures, seuils de décision, page du jeu, publicité |
| `docs/10-pipeline-animaux-oeufs.md` | Fabriquer et valider un animal ou un œuf |
| `outils/simulateur.py` | Joue des parties entières avec les chiffres du doc 05 |

## Ce qui est décidé, ce qui ne l'est pas

**Décidé par Chouaib** : le jeu reste simple ; lobby semblable à celui de Slash ; la machine géante remplace le couloir ; le coup **lance l'œuf lui-même** ; il atteint son altitude maximale, redescend, s'écrase au sol et révèle l'animal en éclosant ; les biomes sont dans le tube ; l'œuf brise les plafonds de verre et se transforme à chaque étage.

**Abandonné** (première version du 29 décembre) : un poids qui monte et tape un œuf suspendu, choisi par un manège.

**Refusé** : un œuf géant commun au serveur ; une cloche ou une pluie de butin partagées ; choisir entre garder l'œuf et le renvoyer en l'air.

**[À VALIDER]** : proposition de Claude, pas encore approuvée. Toutes les valeurs du doc 05 en font partie.

Les choix qui engagent le plus de travail :

| # | Proposition | Où |
|---|---|---|
| 1 | L'œuf révèle sa rareté d'un coup, à son altitude maximale (validé le 29/12/2026) | 02 §6 |
| 2 | La Force décide de l'étage, la jauge de l'altitude dans l'étage, la Chance de la rareté | 02 §5 |
| 3 | L'œuf montre sa rareté, jamais l'animal | 02 §6 |
| 4 | Chaque rebond après le premier agrandit l'œuf d'une taille (validé le 29/12/2026) | 07 §1 |
| 5 | Une machine, un socle partagé, chacun son œuf, aucune attente (décidé le 31/12/2026) | 02 §3 |
| 6 | Style fête foraine, distinct de Slash (validé le 31/12/2026) | 03 §1 |
| 7 | 8 étages à l'ouverture, 12 ensuite | 02 §15 |
| 8 | Nom du jeu : *Hammer and Hatch!* proposé | 09 §4 |
