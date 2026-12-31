# 01 : Références, marché et leçons

Mesures du 29 décembre 2026, par les API publiques de Roblox.

**À lire avec prudence** : « en ligne » est un instantané. La durée d'une session est estimée en divisant les joueurs en ligne par le nombre de nouvelles parties par minute, relevé pendant 45 s environ. C'est un ordre de grandeur. Les jeux n'ont pas été rejoués pour ce document : leurs règles viennent de leur description publique et de leurs badges.

## 1. Les jeux les plus proches

| Jeu | En ligne | Visites | Session estimée | Avis positifs | Ce qu'on y fait |
|---|---|---|---|---|---|
| Steal An Egg | 748 000 | 14,3 Md | 12 min | 91 % | Voler des œufs, élever, gagner |
| Chop a Tree and Grow an Egg | 186 000 | 167 M | 48 min | 98 % | Couper des arbres fruitiers, nourrir son œuf, le faire éclore |
| **Throw An Egg Into Space** | 61 000 | 177 M | 14 min | 96 % | Lancer un œuf très haut, il retombe et éclot |
| Race An Egg | 8 600 | 4,9 M | 17 min | 97 % | Courir plus vite que l'œuf |
| Hammer Million Nails | 6 100 | 16 M | 18 min | 75 % | Taper des clous au marteau |
| Drop An Egg To The Core | 2 400 | 3,8 M | 12 min | 90 % | Lâcher un œuf vers le centre de la Terre |
| Kick an Egg to Space | 770 | 1 M | 7 min | 98 % | Tirer dans un œuf vers l'espace |
| High Striker Simulator | 0 | 0,7 M | - | - | Le jeu de force de la fête foraine, seul |
| Hit The High Striker! | 0 | 0,02 M | - | - | Idem |

## 2. Ce que ces chiffres disent

1. **La niche « œuf + force » est pleine de joueurs**, mais les copies de *Throw An Egg Into Space* en captent peu : *Drop* et *Kick* ont 25 à 80 fois moins de joueurs que lui.
2. **Le geste de la fête foraine est libre.** Les deux jeux qui l'utilisent sont vides. Il est donc disponible, mais pas prouvé : sans boucle autour, il n'a retenu personne.
3. ***Chop a Tree* retient trois fois plus longtemps** que les jeux de lancer. Il a en plus un œuf qui grandit, du vol, des échanges et des montures. On ne sait pas lequel de ces éléments fait la différence.
4. **Dans *Chop a Tree*, le début se passe bien** : 14,98 M de joueurs ont coupé un arbre, 13,96 M ont fait éclore un animal, soit 93 %.

## 3. Le risque principal

La boucle est **presque la même** que *Throw An Egg Into Space* : force, jauge, un œuf qui monte, retombe et éclot, enclos qui rapporte. Lancer l'œuf lui-même, au lieu d'un poids, simplifie le jeu mais rapproche encore les deux. Un joueur peut penser « c'est le même », et Roblox peut moins montrer un jeu jugé trop semblable. Ce qui doit nous séparer, au premier coup d'œil :

| Eux | Nous |
|---|---|
| Un personnage lance un œuf dans le ciel | Un marteau énorme frappe une machine gigantesque |
| L'œuf part de la main | Le marteau l'envoie en écrasant un bouton |
| À vérifier : l'œuf garde-t-il la même allure en montant ? | **L'œuf se transforme à chaque biome** : paille, givre, lave… |
| Le ciel est vide entre deux arènes | On traverse des biomes en brisant leurs plafonds de verre |
| La hauteur est un chiffre | L'étage qui bloque se fissure sous nos yeux |
| À vérifier : quand la rareté apparaît-elle ? | Elle explose au sommet, avant la chute |

Avant l'étape 0, jouer 20 min à *Throw An Egg Into Space* et remplir les deux lignes « À vérifier ». La transformation de l'œuf est ce qui nous distingue le plus : **elle ne se retire pas pour gagner du temps.**

**Si le prototype ne rend pas cette différence évidente en trois secondes d'image, il faut changer l'idée avant de construire la suite.** C'est le but de l'étape 0 (`08`).

À ne pas reprendre : les noms et l'ordre de leurs arènes (Lune, Soleil, Univers), la jauge en haut avec « PERFECT », les barres de musculation.

## 4. Les fondamentaux qu'on garde

| Principe | Vu chez | Chez nous |
|---|---|---|
| Une stat qui ouvre des zones | Tous | Force → étages |
| Un revenu qui tombe tout seul | Tous | Animaux dans la base, même hors ligne |
| Du hasard à plusieurs couches | Tous | Œuf, animal, taille, mutation |
| Un spectacle plus long quand c'est rare | Chop a Tree | Révélation au sommet et éclosion par rareté |
| Un but toujours visible | - | L'étage suivant, derrière le verre fissuré |
| Des prises qu'on montre aux autres | Tous | Géants dans la base, œufs des autres dans le tube |

## 5. Prix relevés (Robux)

| Pass | Throw An Egg | Drop An Egg | Kick an Egg | Chop a Tree |
|---|---|---|---|---|
| Double argent | 149 | 149 | 99 | 399 |
| Chance | 199 (x5), 499 (x20) | 199 (x3) | 199 (x2), 499 (x5) | - |
| Triple tir | 199 | 199 | 199 | - |
| Tir automatique | 199 | 149 | 199 | - |
| Place dans l'enclos | - | 99 | - | 299 |

## 6. Leçons de Slash For Animals

Chiffres de Slash, mesurés en décembre 2026.

| Constat | Conséquence ici |
|---|---|
| 44 % des nouveaux joueurs partaient avant 3 min ; J1 entre 5 et 6 % | Première frappe avant 15 s, premier œuf éclos avant 30 s |
| Sur Android, 24 des 30 perdus partaient avant de voir la consigne | La consigne s'affiche avant tout le reste, entre les boutons de Roblox |
| Arriver demandait 10,5 Mo, puis 3,9 Mo une fois les collisions simplifiées | Collisions en boîte dès le premier modèle, budget de 4 Mo |
| Entraîner sa stat sans capturer lassait | Chaque frappe donne aussi de la Force |
| La première capture durait 20 s | Première frappe raccourcie, PASSER toujours visible |
| Trop d'offres payantes au début | Aucune offre avant le 3e étage |
| Classification rejetée deux fois pour du « sang » | Pas de rouge ni de liquide aux chocs, dès le départ |
| Les mesures sont arrivées après la sortie | Entonnoir en place avant le premier joueur |
| Des écrans cassés découverts en ligne | Ouvrir tous les menus avant chaque envoi |
| Beaucoup de contenu construit avant de savoir si le début retenait | Prototype, puis début du jeu testé par de vrais joueurs, puis contenu |
