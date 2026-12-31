# 06 : Architecture

## 1. Principes

- Le serveur décide, le client montre.
- Un service par responsabilité, `:Init()` puis `:Start()`.
- Chiffres dans `Config`, calculs dans des modules purs de `Shared`, testés avec `lune`.
- La machine est la même pour tous ; **ce qui est dans le tube est dessiné par chaque client**.

## 2. À vérifier avant de coder

Roblox a ajouté des systèmes récents. Appeler `get_best_practices` au début de l'étape concernée, puis décider :

| Sujet | Système à étudier | Remplace |
|---|---|---|
| Commandes | Input Action System | `ContextActionService`, `UserInputService` pour le jeu |
| Textes selon l'appareil | `UserInputService.PreferredInput` | `TouchEnabled` |
| Sons | `AudioPlayer`, `AudioEmitter`, `Wire` | `Sound`, `SoundGroup` |
| Départ du tutoriel et mesures | `Player.Presence` | `PlayerAdded`, `game:IsLoaded()` |
| Étages lointains | SLIM | Modèles simplifiés faits à la main |
| Achats au hasard | `PolicyService` | - |

Server Authority ne semble pas nécessaire : le seul geste rapide est la jauge, calculée d'après l'heure de l'appui.

## 3. Arborescence

```
ReplicatedStorage
├─ Config/     Floors, Eggs, Animals, Mutations, Sizes, Anvils, Hammers, Strike, Gauge,
│              Base, Training, Tutorial, World, FloorLooks, Theme, SoundCues, Music, Products, Metrics
├─ Shared/     Net, Strings (En, Fr), NumberFormat, Signal, Types, Preloader,
│              FloorMath      étage atteint, fissure du plafond
│              RollMath       rareté, animal, taille, mutation, cote, malchance
│              GaugeMath      position de l'aiguille, zone
│              StrikeMath     durées de la séquence
│              EconomyMath    revenu, vente, prix
│              TrainingMath, TutorialMath, Odds
└─ Assets/     Animals, Eggs, Hammers, Anvils, Floors, VFX

ServerScriptService
├─ Services/   DataService        profil, attributs publiés
│              PlotService        bases, animaux posés, revenu, vente
│              StrikeService      socle, jauge, tirage, résultat
│              TrainingService    enclume, coups, bulles
│              ShopService        enclumes, marteaux, niveaux de base
│              IndexService, OfflineService, TutorialService,
│              MetricsService, MonetizationService, DebugService
└─ Tests/

StarterPlayerScripts/Controllers
   DataController, HudController, UIController, TutorialController, SoundController, MusicController
   StrikeController    socle, jauge, envoi de l'appui
   StrikeScene/        Impact, Climb, Apex, Fall, Hatch : un module par moment
   TubeController      étages proches, plafonds, fissures, lumière
   OthersController    frappes des autres, version simple
   TrainingController, PlotController, CameraController

ServerStorage/Builders/WorldBuilder   construit lobby, machine et étages depuis Config
```

## 4. Échanges client et serveur

| Remote | Sens | Contenu |
|---|---|---|
| `EnterPad` | C → S | - → `{ok, startAt, period}` ou `{ok = false, reason}` |
| `LeavePad` | C → S | - |
| `Strike` | C → S | `shownAt`, heure de l'image vue en appuyant → `StrikeResult` |
| `StrikeSeen` | S → autres | `{player, floor, rarity, size, mutation, hammer}` |
| `StrikeDone` | C → S | Fin ou PASSER. Libère le joueur ; ne donne rien |
| `StartTraining` / `StopTraining` | C → S | - |
| `TrainTick` | S → C | `{gain, mult}` |
| `BubbleShow` / `BubblePop` | S → C / C → S | `id`, position, durée / `id` |
| `Purchase` | C → S | `{kind, id}` |
| `EquipHammer`, `PlaceAnimal`, `StoreAnimal`, `SellAnimal`, `SellAll`, `PlaceBest` | C → S | Identifiant ; `SellAll` et `PlaceBest` n'en ont pas |
| `ClaimOffline`, `SetSetting`, `TutorialReady` | C → S | - |
| `DataChanged` | S → C | Champs modifiés |

`StrikeResult` :

```lua
{
	ok = true,
	zone = 2, -- 1 basse, 2 milieu, 3 parfait
	floor = 3,
	rarity = 1, -- 1 Commun à 5 Légendaire, montrée au sommet
	animal = { uid = "a12", id = "Toucan", size = "Large", mutation = "Gold", oneIn = 240 },
	force = 110, -- Force gagnée : 11 s à l'enclume 4
	breaks = false, -- vrai si c'est la première percée de cet étage
}
```

## 5. Déroulé d'une frappe, côté serveur

1. `EnterPad` : le joueur est près du socle, le serveur lui donne une marque libre, il ne s'entraîne pas, rien n'est en cours. Note l'heure de départ de l'aiguille.
2. `Strike` : heure bornée (au plus 0,5 s de retard), zone calculée.
3. Étage d'après la Force **avant** la frappe.
4. Tirage de la rareté, de l'animal, de la taille, de la mutation.
5. **L'animal entre dans le sac et la Force est ajoutée tout de suite.** Partir en pleine séquence ne perd rien.
6. Réponse au joueur, version courte aux autres.
7. Nouvelle frappe refusée avant 3 s, même après PASSER.

L'argent et l'Index sont à jour côté serveur, mais **l'affichage attend la fin de la scène**, pour ne pas dévoiler l'animal.

## 6. Le tube

- **Coordonnées** : étage `n` entre `60 × (n − 1)` et `60 × n` studs au-dessus du pied.
- **Deux versions de chaque étage** : lointaine (quelques blocs, toujours là) et complète (chargée quand elle sert).
- Complets en même temps : l'étage visé et celui du dessus. Pendant la montée, les étages traversés passent trop vite pour montrer plus que la version lointaine et un premier plan.
- Œuf : une seule instance par joueur. Les coquilles des étages débloqués sont chargées d'avance ; changer d'étage montre l'une et cache l'autre, sans rien créer pendant la montée. Les habillages de rareté sont des pièces ajoutées, communes à toutes les coquilles.
- Plafonds : 6 parts et 12 éclats réutilisés, simples `CFrame` calculés, sans physique.
- Œuf et éclats : jamais de physique Roblox. Tout suit `StrikeMath`.
- Mise au point de l'image (`Camera.Focus`) sur l'œuf, sinon le haut du tube se charge mal.

## 7. Performance

| Budget | Valeur |
|---|---|
| Téléchargé avant de jouer | 4 Mo au plus |
| Image, téléphone Android moyen | 30 par seconde au pire moment, 6 joueurs |
| Triangles visibles | 300 000 au plus |
| Particules à la fois | 150 au plus |
| Animaux animés | Les 20 plus proches |

- Tous les MeshPart : `CollisionFidelity = Box`, sauf besoin prouvé.
- Verre : très peu de couches transparentes l'une derrière l'autre, c'est ce qui coûte le plus sur téléphone. **À mesurer dès le prototype.** Repli prévu : un tube ouvert à l'avant, sans verre devant.
- Rien de lourd avant la première consigne. Le reste se charge pendant le tutoriel.

## 8. Reprendre de Slash

| À copier | À adapter | À laisser |
|---|---|---|
| `NumberFormat`, `Signal`, `Net`, `Preloader`, `Strings` | `UIKit`, `Theme` (couleurs), `PlotService`, `DataService` | Couloir, Sniper, lancer |
| ProfileStore (Wally) | `TrainingService` (sans série), `GaugeMath` | Attaques et leurs scènes |
| `tools/studio_push.py`, `tools/push-to-studio.lua` | `RollMath`, `MetricsService`, `TutorialController` | Météo, mystère, Noël |
| Kits Blender de `tools/stud` et `tools/animals` | `OfflineService`, `DailyService`, `MonetizationService` | Rouleaux de machine à sous |

Copier fichier par fichier, au moment où l'étape en a besoin. Jamais tout le dépôt d'un coup.

## 9. Conventions

- Luau strict, noms de code en anglais, commentaires en français.
- Avant chaque commit : `stylua src tests`, `selene src tests`, `lune run tests/run-tests`.
- Tests obligatoires : chances (un million de tirages contre les tableaux), étage d'après la Force, durées, revenus, tutoriel.
- `python outils/simulateur.py` après chaque changement de prix, puis `python outils/tableaux.py`.
- Commandes d'essai, dans Studio ou pour les créateurs : `/force`, `/cash`, `/strike <étage> <rareté> <taille> <mutation>`, `/tutorial`, `/break`.
