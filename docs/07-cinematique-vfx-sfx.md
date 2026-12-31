# 07 : La frappe, seconde par seconde

C'est le jeu. Si ces huit secondes ne donnent pas envie de recommencer, rien d'autre ne compte. Durées dans `Config/Strike`, validées comme point de départ le 29/12/2026, à régler au prototype.

## 1. Découpage

| # | Moment | Durée |
|---|---|---|
| 1 | Frappe | 1,0 s |
| 2 | Montée | 1,2 s + 0,15 s par étage au-dessus du premier |
| 3 | Sommet | 0,9 s |
| 4 | Révélation | 0,5 s |
| 5 | Chute | 1,0 s + 0,3 s par taille au-dessus de Normal |
| 6 | Éclosion | 1,5 s, + 0,4 s avec une mutation |

| Exemple | Total |
|---|---|
| Étage 1, Normal | 6,1 s |
| Étage 8, Normal | 7,2 s |
| Étage 12, Normal | 7,8 s |
| Étage 12, COLOSSAL avec mutation (le plus long) | 10,0 s |

### 1. Frappe
| t | Image | Son |
|---|---|---|
| 0 | L'aiguille s'arrête, la zone flashe. Le marteau part en arrière | `gauge_stop` (3 variantes selon la zone) |
| 0,25 | **Arrêt en haut.** Les ampoules s'éteignent. Caméra au ras du sol, le bouton au premier plan | **Silence**, 0,12 s |
| 0,37 | Le marteau tombe | `hammer_whoosh` |
| 0,50 | **IMPACT.** Image figée 0,07 s, le bouton s'écrase, anneau de poussière en blocs, étincelles jaunes, secousse, toutes les ampoules s'allument d'un coup | `strike_hit` : choc grave, métal, bois |
| 0,57 | Les ampoules courent vers le haut, la coupelle bondit, l'œuf part | `egg_launch` |

PARFAIT : image figée plus longue (0,12 s), étoile jaune, colonne de lumière, note en plus.

### 2. Montée
- La caméra suit l'œuf par-dessous, légèrement de côté : **on voit chaque plafond arriver**.
- À chaque plafond : le verre éclate, la lumière passe à celle de l'étage, son nom claque à l'écran, la caméra tremble très peu.
- **Chaque plafond joue la note suivante d'une gamme.** Au 12e étage, une mélodie entière. C'est la récompense sonore de la progression.
- **Au même instant, l'œuf change de matière** : paille, bois doré, lianes, grès, givre… Le verre éclate, la nouvelle coquille est déjà là. Verre, note et transformation forment un seul coup.
- L'œuf ne ralentit pas aux plafonds : il doit paraître irrésistible.
- À l'étage 1, aucun plafond ne casse : l'œuf blanc prend sa paille en entrant dans le tube, pour que même la première frappe transforme quelque chose.

### 3. Sommet
- L'œuf ralentit comme une balle lancée en l'air, jusqu'à s'arrêter. La musique se retire, il ne reste qu'un souffle.
- Il se redresse, de face, au centre de l'image. Il tremble de plus en plus.
- Au-dessus, dans le flou, le plafond fissuré de l'étage suivant. Avec un PARFAIT, l'œuf vient le toucher : un petit « tic » et un éclat de verre.
- **Même durée et mêmes signes pour toutes les raretés.** Rien ne permet de deviner.

### 4. Révélation *(validé le 29/12/2026)*
| t | Image | Son |
|---|---|---|
| 0 | Tout se fige, les couleurs de l'étage s'assombrissent | **Silence**, 0,1 s |
| 0,1 | **La rareté éclate.** L'œuf gonfle à sa taille de rareté, ses ornements jaillissent, anneau à sa couleur, nom de la rareté en grand | `rarity_<rareté>`, un timbre par rareté, de plus en plus riche |
| 0,35 | L'œuf bascule vers nous, puis plonge. PASSER apparaît | `egg_drop` |

Un Commun a droit à un « pop » bref et joyeux, jamais à un son de défaite. Un Légendaire éteint tout le tube avant de s'illuminer.

### 5. Chute *(validé le 29/12/2026)*
- L'œuf retombe par les plafonds déjà brisés. La caméra plonge avec lui et retraverse les étages à toute vitesse, en traits de couleur.
- **Le premier rebond ne change pas la taille ; chaque rebond suivant contre un cerclage agrandit l'œuf d'une taille** et lui fait une fissure : BIG! LARGE! HUGE! Le son monte à chaque fois.
- Un œuf Normal ne rebondit qu'une fois. Le joueur apprend vite à espérer un rebond de plus.
- Le nombre de rebonds est exactement celui de la taille tirée. Pas de faux rebond.
- Dernière image : l'œuf arrive sur le joueur, de face.

### 6. Éclosion
| t | Image | Son |
|---|---|---|
| 0 | L'œuf s'écrase devant le socle, sol fissuré, poussière en blocs. Un géant fait reculer la caméra | `egg_land`, selon la taille |
| 0,2 | Il tremble, la lumière sort par les fissures à la couleur de la mutation | `egg_tense` |
| 0,5 | **Silence** 0,12 s, puis l'œuf explose en neuf éclats | `hatch_blast` |
| 0,65 | L'animal jaillit, retombe, prend la pose. Mutation annoncée dans ses couleurs | `reveal_<rareté>`, `mutation_<nom>` |
| 1,1 | Fiche. Contrôles rendus à 1,5 s | `card_in` |

## 2. Plus c'est rare, plus c'est grand

| Prise | En plus |
|---|---|
| Commune à Rare | La séquence de base |
| Épique | Œuf qui éclaire toute la chute, rugissement |
| Légendaire | Nuit sur le lobby, colonne de lumière vue de tous, animal de face en gros plan |
| MASSIVE et plus | Tremblement du parvis, la caméra recule jusqu'à tout montrer |
| Diamant | Tout devient blanc et muet un instant, puis cristaux |
| 1 sur 10 000 et mieux | Annonce à tout le serveur |

Ces ajouts remplacent des images, ils n'allongent pas la séquence.

## 3. Moments uniques

- **Première percée d'un étage** (une fois par étage, 2 s de plus) : l'œuf bute contre le verre, pousse, les fissures courent, silence, il éclate. PLAFOND BRISÉ ! puis le nom, et la nouvelle coquille se pose lentement, en gros plan.
- **Toute première frappe** : chute plus rapide mais avec ses vrais rebonds (2 pour le Poussin BIG), fiche qui part seule. Environ 5 s.
- **Frappe après PASSER** : on arrive directement sur l'animal et sa fiche.

## 4. Pour les autres joueurs

Animation du marteau, choc réduit, œuf qui monte avec sa traînée, œuf qui tombe et animal qui sort en version simple. Ni caméra, ni texte, ni secousse. Volume divisé par quatre au-delà de 60 studs.

## 5. Entre deux frappes

- **Attente sur le socle** : le personnage tape le manche dans sa paume, l'œuf blanc frémit dans la coupelle, les ampoules respirent.
- **Entraînement** : trois coups différents en boucle. L'enclume rougit pendant la bulle x2.
- **Plafond qui se fissure un peu plus** : si un gain fait franchir 20, 40, 60 ou 80 %, un craquement et un éclat de lumière en haut du tube, visibles depuis la base.

## 6. Listes

**Effets**

| Id | Quoi |
|---|---|
| `StrikeRing`, `StrikeSparks`, `StrikeDust` | Impact au sol |
| `PerfectStar`, `PerfectBeam` | Coup parfait |
| `BulbRun` | Ampoules qui courent |
| `EggTrail` | Traînée unie de l'œuf |
| `GlassBurst`, `GlassCrack1` à `5` | Plafonds |
| `ShellSwap_<étage>` | Nouvelle matière de l'œuf |
| `EggGlow_<rareté>`, `EggRing_<rareté>` | Révélation au sommet |
| `FallLines` | Chute |
| `EggCrack`, `EggShards`, `HatchBurst` | Éclosion |
| `Mutation_<nom>` | Mutations, repris de Slash |
| `AnvilSparks`, `AnvilHeat` | Entraînement |

**Sons** : `gauge_loop`, `gauge_stop_low/mid/perfect`, `hammer_whoosh`, `strike_hit`, `strike_perfect`, `egg_launch`, `egg_rise`, `glass_01` à `glass_11`, `shell_swap`, `apex_hush`, `rarity_<rareté>`, `egg_drop`, `egg_bounce_1` à `7`, `egg_land_small/big/giant`, `egg_tense`, `hatch_blast`, `reveal_<rareté>`, `mutation_<nom>`, `card_in`, `ceiling_crack`, `ceiling_break`, `anvil_hit_1` à `3`, `bubble_pop`, `buy`, `refuse`, `place_animal`, `cash_tick`.

**Musique** : fête foraine douce au lobby ; plus vive dès le socle ; coupée aux silences.

## 7. Règles de réalisation

1. Le résultat complet arrive du serveur **avant** l'impact. Si le réseau tarde, le marteau reste en haut un peu plus longtemps.
2. Toutes les durées viennent d'une fonction pure (`Shared/StrikeMath.timeline`), testée hors de Studio.
3. PASSER, une erreur ou une déconnexion rendent toujours la caméra et les contrôles.
4. Au plus trois sons forts à la fois.
5. Images des effets affichées presque invisibles avant d'être utiles, sinon elles apparaissent en rectangles blancs.
6. Juger une séquence en captures, plan par plan, puis en jeu à 30 images par seconde.
