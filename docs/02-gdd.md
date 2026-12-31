# 02 : Game design

## 1. En une phrase

**Tu frappes une machine gigantesque ; plus tu es fort, plus ton œuf monte, se transforme et devient exceptionnel.**

Public : 8 à 14 ans, surtout sur téléphone. Session visée : 15 min et plus.

## 2. La boucle

```
S'ENTRAÎNER à l'enclume ──► Force
        ▲                     │
        │                     ▼
   ACHETER              FRAPPER la machine ──► l'œuf brise des plafonds
 enclume, marteau             │
        ▲                     ▼
        │              il se révèle, retombe et éclot
        │                     │
     ARGENT ◄── BASE ◄──── ANIMAL (rareté × taille × mutation)
```

- **Boucle courte (15 s)** : jauge, frappe, montée, révélation, chute, animal.
- **Boucle moyenne (3 à 10 min)** : assez de Force pour briser le plafond suivant.
- **Boucle longue (jours)** : remplir l'Index, atteindre le sommet, obtenir un COLOSSAL Diamant.

Trois ressources, pas une de plus :

| Ressource | S'obtient | Sert à |
|---|---|---|
| **Force** | Enclume, et un peu à chaque frappe | Décide de l'étage |
| **Argent** | Animaux dans la base, ventes | Achète enclumes, marteaux, agrandissements |
| **Chance** | Marteau équipé, coup parfait | Œufs plus rares, meilleures tailles et mutations |

## 3. Le lobby et la machine

Lobby semblable à celui de Slash : une cuvette, six bases, quelques stands. **La machine se dresse là où s'ouvrait le couloir**, visible de partout.

- **La machine** : un pied massif, puis un tube de verre large de 44 studs qui se perd dans les nuages. Depuis le lobby, on distingue nettement les trois premiers étages.
- **Un seul socle, partagé** *(décidé par Chouaib le 31/12/2026)* : un gros bouton, une coupelle, et six marques au sol autour. Tout le monde frappe au même endroit, comme sur la bande de lancement de Slash. Personne n'attend : chacun prend une marque libre et voit son propre œuf dans la coupelle.
- **On voit les autres jouer** : leurs œufs filent dans le tube avec une traînée à la couleur de leur marteau, puis retombent devant le socle. Aucun effet ne dépend d'eux.
- De la base au socle : 6 s de marche au plus (4,4 s mesurées pour la base la plus éloignée).
- **Stands** : Forge (marteaux), Vente, Classements. Rien d'autre à l'ouverture.

## 4. Les étages

Chaque biome est un étage du tube, haut de 60 studs : son sol, son décor plaqué contre le verre, sa lumière. Un **plafond de verre** le sépare du suivant.

- **La Force ouvre les étages** : l'œuf brise tous les plafonds jusqu'au dernier étage débloqué.
- **Chaque étage transforme l'œuf** : il prend la matière du biome en y entrant (§6).
- **Le plafond qui bloque se fissure.** Cinq états, à 0, 20, 40, 60 et 80 % de la Force demandée. Le joueur voit de ses yeux qu'il approche, sans panneau à lire.
- **L'étage du dessus se devine** à travers ce verre, avec une coquille vide de cet étage exposée juste derrière : c'est ce que l'œuf deviendra.
- **Première percée** : la frappe qui ouvre un étage est unique. L'œuf ralentit, pousse contre le verre, un silence, il éclate. « PLAFOND BRISÉ ! », puis le nom du biome.
- Le verre se répare tout seul entre deux frappes. Il n'existe que chez le joueur.

| # | Étage | Force | Ce qu'on y voit |
|---|---|---|---|
| 1 | Prairie | 0 | Herbe, fleurs, moulin miniature |
| 2 | Savane | 10 | Acacias, soleil bas |
| 3 | Jungle | 1K | Lianes, cascade |
| 4 | Désert | 8K | Dunes, cactus |
| 5 | Toundra | 40K | Glace, aurore |
| 6 | Marais | 200K | Brume, lanternes |
| 7 | Récif | 1M | Eau claire, coraux |
| 8 | Volcan | 8M | Lave, cendres |
| 9 | Ruines antiques | 60M | Pierres dorées, lierre |
| 10 | Cimes célestes | 600M | Nuages, cristaux |
| 11 | Royaume d'ombre | 5B | Violet, lueurs |
| 12 | Cosmos | 30B | Étoiles, planètes |

L'ordre des biomes est celui de Slash, ce qui permet de reprendre des couleurs, des décors et des animaux déjà faits. S'il faut mieux séparer les deux jeux, seuls les habillages changent : les règles ne dépendent pas des thèmes.

## 5. La frappe

### 5.1 Monter sur le socle
Un œuf tout simple, blanc, attend dans la coupelle. Le joueur entre sur le socle : il lève son marteau, la caméra recule et bascule vers le haut du tube. Un bouton **RETOUR** le libère.

### 5.2 La jauge
Une aiguille monte et descend sur une colonne d'ampoules, 1,2 s par trajet. Un appui (n'importe où, espace, gâchette) arrête l'aiguille.

| Zone | Part | Effet |
|---|---|---|
| Basse | 50 % | L'œuf s'arrête en bas de l'étage |
| Milieu | 38 % | Il s'arrête au milieu |
| **PARFAIT** | 12 %, tout en haut | Il frôle le plafond suivant, Chance x2 pour cette frappe |

- **La jauge ne fait jamais perdre l'étage.** Un mauvais appui donne quand même un œuf de l'étage : pas d'échec, seulement moins bien.
- Le serveur calcule la zone d'après l'heure de l'appui, comme dans Slash.
- Le bouton appartient à la machine : gros, rond, rouge et blanc, au sol. Le marteau le frappe vraiment, et la coupelle d'à côté projette l'œuf.

### 5.3 Qui décide de quoi
Une chose par stat, pour que tout se comprenne en jouant :

- **Force → l'étage.**
- **Jauge → l'altitude** dans l'étage. Plus haut, plus de chances d'œufs rares.
- **Chance → la rareté** que l'œuf révèle au sommet.

### 5.4 Le sommet
L'œuf ralentit, s'arrête en l'air, tout se tait. Puis **sa rareté éclate d'un coup** : il grossit, change de forme, s'illumine. C'est le moment où l'on gagne ou non le gros lot, et il doit valoir à lui seul la frappe.

- La rareté est tirée par le serveur avant le départ.
- Rien ne la trahit pendant la montée : ni couleur, ni son.
- Une seule révélation. Jamais de rareté montrée puis reprise.

### 5.5 La suite
L'œuf retombe, grossit à chaque rebond après le premier, s'écrase et éclot. Détail à la seconde dans `07`.

- Une frappe ordinaire dure **6 à 8 s**.
- **PASSER** est gratuit, gros, visible dès que la rareté est révélée (`07` §4), jamais avant. Il mène droit à l'animal.
- Le joueur est encore sur le socle : un appui relance la jauge. L'animal part dans le sac tout seul.

### 5.6 Ce que donne une frappe
Un animal, et de la **Force** : 6, 11 ou 18 s d'entraînement selon l'altitude. Frapper fait donc toujours avancer ; s'entraîner reste plus rapide. Sans enclume, une frappe ne donne pas de Force : c'est le cas de la toute première.

## 6. L'œuf qui se transforme

L'œuf est le héros de la frappe. Il change trois fois *(validé le 29/12/2026)* :

| Moment | Ce qui change | Ce que ça dit |
|---|---|---|
| **Montée** | Sa matière, à chaque étage : paille, bois doré, lianes, grès, givre… | Ta Force |
| **Sommet** | Sa rareté : taille, lueur, ornements | Ta Chance |
| **Chute** | Sa grosseur, à chaque rebond après le premier | La taille de l'animal |

- Au départ, l'œuf est toujours le même : blanc, simple. Toute la richesse vient de la frappe.
- Il garde la matière du **dernier étage atteint** jusqu'à l'éclosion.
- Il ne montre jamais l'animal ni sa mutation avant de craquer au sol : la dernière surprise reste entière.
- Un joueur fort voit défiler toutes les matières en deux secondes. **Son œuf raconte sa progression**, sans un mot.

Cinq raretés, les mêmes à chaque étage : Commun, Peu commun, Rare, Épique, Légendaire.

## 7. L'animal

`Revenu = revenu de base de l'étage × animal × taille × mutation × bonus`

- **8 animaux par étage** : 2 Communs, 2 Peu communs, 2 Rares, 1 Épique, 1 Légendaire.
- **7 tailles**, de Normal à COLOSSAL (x25).
- **6 mutations**, d'Aucune à Diamant (x30).
- La fiche affiche la **cote** (« 1 sur 4 200 ») : la fierté du joueur.

## 8. La base

- 8 places au départ, 16 au dernier niveau (`05` §7).
- Les animaux s'y promènent librement, à leur vraie taille. Un COLOSSAL dépasse largement de la base : c'est voulu.
- **Pose** : les deux premiers animaux se posent à la main, pour comprendre. Ensuite, bouton **ÉQUIPER LES MEILLEURS** et sac illimité **[À VALIDER]**.
- L'argent arrive directement au compteur, sans ramassage.
- Vente : un animal vaut 60 s de son revenu.
- Hors ligne : 100 % du revenu, 12 h au plus.

## 9. L'entraînement

- Une **enclume** dans la base. Entrer dans son cercle lance l'entraînement : le personnage frappe tout seul, un coup toutes les 0,5 s.
- Chaque coup donne la Force de l'enclume. La meilleure enclume remplace la précédente sur place : 28 niveaux.
- **Bulle x2** : toutes les 8 s, une bulle apparaît 3 s. Un appui double la Force pendant 4 s.
- La barre du haut montre `Force / Force de l'étage suivant`. Elle ne repart jamais de zéro.
- **Aucune pause vide** : le métal sonne et chauffe à chaque coup, l'enclume rougeoie, des étincelles dorées partent.
- Pas de série qui grandit avec le temps (elle existe dans Slash) : une règle de moins à expliquer.

## 10. Les marteaux

14 marteaux, achetés à la Forge. Chacun donne une **Chance** plus forte, un son, et une traînée unie. Le premier est un maillet de bois, le dernier brise le ciel. Le marteau est presque aussi grand que le joueur, et cela dès le début : c'est l'image du jeu.

## 11. L'Index

Une page par étage, 8 silhouettes. Page complète : +5 % d'argent définitif et une traînée pour l'œuf. Total affiché sur 64 à l'ouverture, 96 ensuite.

## 12. Revenir demain (après la V0)

| Système | Principe | Source |
|---|---|---|
| Hors ligne | Gain à encaisser au retour | Slash |
| Flamme du jour | Un œuf par jour, un jour raté coûte 2 jours mais n'efface pas tout | Slash |
| Quêtes du jour | Trois quêtes, un coffre | Slash |
| Classements | Plus grande cote, Force, argent | Slash |

Aucun nouveau système de rétention avant d'avoir mesuré l'effet de ceux-ci.

## 13. Jouer ensemble

Le jeu reste individuel, mais les autres comptent :
- leurs œufs et leurs marteaux sont visibles en permanence ;
- une prise à 1 sur 10 000 ou mieux est annoncée à tout le serveur ;
- leurs géants dépassent de leur base.

Échanges et vol entre joueurs : pas à l'ouverture. *Chop a Tree* a les deux et retient bien plus longtemps ; c'est la première piste à étudier si les sessions restent courtes.

## 14. Tutoriel

But : **première frappe avant 15 s, deuxième animal avant 75 s.** Une seule consigne à la fois, un chemin de flèches, l'écran assombri sauf ce qu'il faut toucher.

| # | Étape | Consigne | Ce qui se passe |
|---|---|---|---|
| 1 | Frapper | VA SUR LE BOUTON ! puis FRAPPE ! | Il apparaît à cinq pas du socle, face à la machine. Au doigt, une main montre le joystick. Jauge ralentie, frappe raccourcie. Prise fixe : **Poussin BIG Or, 4,5 $/s** |
| 2 | Poser | POSE-LE : IL RAPPORTE DE L'ARGENT ! | Il pose l'animal dans sa base |
| 3 | Enclume | ACHÈTE UNE ENCLUME ! | 1 $ |
| 4 | Force | ENTRAÎNE-TOI ! | Jusqu'à 10 de Force, 5 à 8 s. Au-dessus de lui, le plafond de la Prairie se fissure |
| 5 | Deuxième frappe | FRAPPE ENCORE ! | **Le premier plafond éclate.** Prise fixe : **Phacochère Arc-en-ciel**, 300 $/s |
| 6 | Fin | - | Confettis, « BRISE LE PROCHAIN PLAFOND ! » pendant 4 s, puis plus de consigne |

- Le tutoriel montre **les deux plaisirs du jeu** : l'œuf qui éclot et le plafond qui éclate en transformant l'œuf.
- La Forge s'ouvre juste après : avec 300 $/s, il s'offre deux marteaux et quatre enclumes en une minute environ. Premier moment de richesse, voulu.
- Pendant le tutoriel : ni offre, ni annonce, ni menu qui s'ouvre seul.
- Quitter et revenir reprend à la même étape.

## 15. Périmètre

| Version | Contenu | But |
|---|---|---|
| **Prototype** | 3 étages en cubes gris, 1 marteau, 3 coquilles de couleur | Le coup donne-t-il envie de recommencer ? |
| **V0** | 3 étages finis, 24 animaux, 5 marteaux, 8 enclumes, base, Index, tutoriel, sauvegarde, mesures | Le début retient-il ? Environ 10 min de contenu |
| **Ouverture** | 8 étages, 64 animaux, 10 marteaux, 20 enclumes, boutique, hors ligne, flamme du jour | Lancement. Dernier étage ouvert entre 55 min et 1 h 30 selon le joueur ; ensuite, l'Index et les grosses cotes |
| **Suite** | Étages 9 à 12, quêtes, classements, événements | Seulement si les mesures le justifient (`09`) |

**Hors du jeu, sauf nouvelle décision** : mode en visée, couloir, quêtes de saison, échanges, vol, montures.
