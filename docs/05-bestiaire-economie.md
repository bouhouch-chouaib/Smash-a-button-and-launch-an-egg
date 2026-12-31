# 05 : Bestiaire et économie

Toutes les valeurs sont **[À VALIDER]** et réglées avec `outils/simulateur.py`. Les tableaux marqués par des commentaires sont écrits par `outils/tableaux.py` : changer un chiffre dans le simulateur, puis relancer les deux. Ne pas les modifier à la main.

## 1. Formules

| Quoi | Formule |
|---|---|
| Revenu d'un animal | base de l'étage × rang × mutation × taille × bonus |
| Vente | 60 s de revenu, sans les bonus |
| Étage atteint | le plus haut dont la Force demandée est atteinte |
| Fissure du plafond | Force ÷ Force de l'étage suivant, arrondie aux 20 % du dessous |
| Chance de la frappe | Chance du marteau × 2 si PARFAIT |
| Poids d'un œuf | poids de l'altitude × Chance ^ exposant, puis tout ramené à 100 % |
| Mutation et taille | poids × Chance ^ 0,25 (sauf « Aucune » et « Normal »), puis ramené à 100 % |
| Force d'une frappe | 6, 11 ou 18 s d'entraînement (altitude basse, milieu, haute) |
| Cote affichée | 1 ÷ (animal × mutation × taille), toujours à l'altitude du milieu et Chance 1 |

La cote garde la même référence pour tous : deux joueurs peuvent comparer leurs prises.

## 2. Étages

Chaque étage rapporte 25 fois plus que le précédent (30 dans Slash).

<!-- etages -->
| # | Étage | Force | Revenu de base |
|---|---|---|---|
| 1 | Prairie | 0 | 1 $/s |
| 2 | Savane | 10 | 25 $/s |
| 3 | Jungle | 1K | 625 $/s |
| 4 | Désert | 8K | 15,6K $/s |
| 5 | Toundra | 40K | 391K $/s |
| 6 | Marais | 200K | 9,77M $/s |
| 7 | Récif | 1M | 244M $/s |
| 8 | Volcan | 8M | 6,1B $/s |
| 9 | Ruines antiques | 60M | 153B $/s |
| 10 | Cimes célestes | 600M | 3,81T $/s |
| 11 | Royaume d'ombre | 5B | 95,4T $/s |
| 12 | Cosmos | 30B | 2,38Qa $/s |
<!-- fin -->

## 3. Tirage

Ordre : rareté de l'œuf → animal → taille → mutation. Tout est tiré par le serveur avant le départ de l'œuf.

### Œufs, à Chance 1

<!-- oeufs -->
| Œuf | Altitude basse | Altitude moyenne | Altitude haute | Exposant de Chance |
|---|---|---|---|---|
| Commun | 62 % | 55 % | 40 % | 0 |
| Peu commun | 27 % | 27 % | 32 % | 0,15 |
| Rare | 9 % | 12,5 % | 19 % | 0,3 |
| Épique | 2 % | 4,5 % | 7 % | 0,45 |
| Légendaire | 0 % | 1 % | 2 % | 0,6 |
<!-- fin -->

L'altitude basse n'a pas de Légendaire : la jauge a donc un vrai enjeu. Un PARFAIT double la Chance : un Légendaire y sort à 2,7 % avec le premier marteau et à 9,5 % avec le dernier. Au milieu : 1 % puis 4,4 %.

### Rangs, les mêmes à chaque étage

<!-- rangs -->
| Rang | Œuf | Part dans l'œuf | 1 sur (cote affichée) | Revenu |
|---|---|---|---|---|
| 1 | Commun | 60 % | 3 | ×1 |
| 2 | Commun | 40 % | 4,5 | ×1,5 |
| 3 | Peu commun | 60 % | 6,2 | ×2,2 |
| 4 | Peu commun | 40 % | 9,3 | ×3 |
| 5 | Rare | 55 % | 14,5 | ×5 |
| 6 | Rare | 45 % | 17,8 | ×7 |
| 7 | Épique | 100 % | 22,2 | ×12 |
| 8 | Légendaire | 100 % | 100 | ×40 |
<!-- fin -->

### Mutations, à Chance 1

<!-- mutations -->
| Mutation | Chance | Revenu |
|---|---|---|
| Aucune | 71,5 % | ×1 |
| Argent | 17 % | ×1,5 |
| Or | 8 % | ×3 |
| Rubis | 2,4 % | ×6 |
| Arc-en-ciel | 0,9 % | ×12 |
| Diamant | 0,2 % | ×30 |

Multiplicateur moyen : ×1,52.
<!-- fin -->

### Tailles, à Chance 1

<!-- tailles -->
| Taille | Chance | Revenu | Échelle du modèle | Rebonds de l'œuf |
|---|---|---|---|---|
| Normal | 44,65 % | ×1 | ×1 | 1 |
| BIG | 27 % | ×1,5 | ×1,25 | 2 |
| LARGE | 16 % | ×2 | ×1,5 | 3 |
| HUGE | 8 % | ×3 | ×1,8 | 4 |
| MASSIVE | 3 % | ×6 | ×3 | 5 |
| GIGANTIC | 1,1 % | ×12 | ×5 | 6 |
| COLOSSAL | 0,25 % | ×25 | ×8 | 7 |

Multiplicateur moyen : ×1,79.
<!-- fin -->

La prise la plus rare, un Légendaire COLOSSAL Diamant, a une cote de 1 sur 20 millions.

### Garde-fous
- **Malchance** : après 25 frappes sans Épique ni mieux, le poids de l'Épique et du Légendaire augmente de 10 % par frappe jusqu'à la prochaine. Non compté dans le simulateur.
- **Prises fixes** : seulement les deux du tutoriel.

## 4. Les 96 animaux

♻ : le modèle existe déjà dans Slash. **72 repris, 24 nouveaux.** Les Épiques et les Légendaires sont tous nouveaux, car ce sont eux qu'on montre sur les images du jeu.

<!-- animaux -->
| Étage | Commun | Commun | Peu commun | Peu commun | Rare | Rare | Épique | Légendaire |
|---|---|---|---|---|---|---|---|---|
| Prairie | Poussin ♻ | Lapin ♻ | Mouton ♻ | Cochon ♻ | Renard ♻ | Poney ♻ | Blaireau à lanterne | Taureau de foire |
| Savane | Phacochère ♻ | Zèbre ♻ | Autruche ♻ | Girafe ♻ | Rhinocéros ♻ | Éléphant ♻ | Hyène rieuse | Lion de cuivre |
| Jungle | Toucan ♻ | Paresseux ♻ | Singe ♻ | Tapir ♻ | Panthère noire ♻ | Tigre ♻ | Caïman totem | Gorille cogneur |
| Désert | Fennec ♻ | Lézard à collerette ♻ | Tortue du désert ♻ | Dromadaire ♻ | Serpent à sonnette ♻ | Chat momie ♻ | Vautour d'ambre | Sphinx mécanique |
| Toundra | Harfang des neiges ♻ | Manchot ♻ | Bébé phoque ♻ | Renne ♻ | Ours polaire ♻ | Mammouth de givre ♻ | Glouton de glace | Dragon-aurore |
| Marais | Castor ♻ | Libellule géante ♻ | Héron cendré ♻ | Alligator ♻ | Hippopotame des marais ♻ | Saule ancien ♻ | Salamandre des brumes | Crapaud-roi |
| Récif | Axolotl ♻ | Hippocampe ♻ | Tortue marine ♻ | Poulpe ♻ | Raie manta ♻ | Requin-marteau ♻ | Narval de cristal | Kraken à l'ancre |
| Volcan | Tatou de basalte ♻ | Chauve-souris de cendres ♻ | Bélier d'obsidienne ♻ | Bernard-l'ermite volcan ♻ | Loup des flammes bleues ♻ | Phénix ♻ | Varan de lave | Titan-forge |
| Ruines antiques | Golem de mousse ♻ | Basilic ♻ | Griffon ♻ | Chimère ♻ | Lionne-dragon de jade ♻ | Dévoreuse ♻ | Minotaure de marbre | Colosse ailé |
| Cimes célestes | Alicanto ♻ | Dahu ♻ | Pégase ♻ | Baleine des nuages ♻ | Tigre-foudre ♻ | Roc des tempêtes ♻ | Cerf d'orage | Hydre du zénith |
| Royaume d'ombre | Fantôme en drap ♻ | Zombie recousu ♻ | Épouvantail-citrouille ♻ | Vampire ♻ | Dame blanche ♻ | Cavalier sans tête ♻ | Araignée-lustre | Ombre couronnée |
| Cosmos | Chien astronaute ♻ | Méduse nébuleuse ♻ | Chat-planète ♻ | Paon galactique ♻ | Mante des comètes ♻ | Centaure des constellations ♻ | Renard à éclipse | Éléphant-univers |
<!-- fin -->

- V0 : 3 premiers étages, donc 6 animaux à créer. Ouverture : 8 étages, 16 à créer.
- Reprendre un modèle demande l'accord d'Alexandre, qui a travaillé sur Slash. Trop de modèles communs rapproche aussi les deux jeux : à décider étage par étage.
- Silhouettes des nouveaux animaux : `10` §4.

### Revenus, en $/s, taille Normale sans mutation

<!-- revenus -->
| Étage | Rang 1 | Rang 2 | Rang 3 | Rang 4 | Rang 5 | Rang 6 | Rang 7 | Rang 8 |
|---|---|---|---|---|---|---|---|---|
| Prairie | 1 | 1,5 | 2,2 | 3 | 5 | 7 | 12 | 40 |
| Savane | 25 | 37,5 | 55 | 75 | 125 | 175 | 300 | 1K |
| Jungle | 625 | 937,5 | 1,38K | 1,88K | 3,12K | 4,38K | 7,5K | 25K |
| Désert | 15,6K | 23,4K | 34,4K | 46,9K | 78,1K | 109K | 188K | 625K |
| Toundra | 391K | 586K | 859K | 1,17M | 1,95M | 2,73M | 4,69M | 15,6M |
| Marais | 9,77M | 14,6M | 21,5M | 29,3M | 48,8M | 68,4M | 117M | 391M |
| Récif | 244M | 366M | 537M | 732M | 1,22B | 1,71B | 2,93B | 9,77B |
| Volcan | 6,1B | 9,16B | 13,4B | 18,3B | 30,5B | 42,7B | 73,2B | 244B |
| Ruines antiques | 153B | 229B | 336B | 458B | 763B | 1,07T | 1,83T | 6,1T |
| Cimes célestes | 3,81T | 5,72T | 8,39T | 11,4T | 19,1T | 26,7T | 45,8T | 153T |
| Royaume d'ombre | 95,4T | 143T | 210T | 286T | 477T | 668T | 1,14Qa | 3,81Qa |
| Cosmos | 2,38Qa | 3,58Qa | 5,25Qa | 7,15Qa | 11,9Qa | 16,7Qa | 28,6Qa | 95,4Qa |
<!-- fin -->

## 5. Enclumes

Un coup toutes les 0,5 s. Bulle x2 : toutes les 8 s, visible 3 s, double la Force pendant 4 s, soit +50 % si le joueur les prend toutes.

<!-- enclumes -->
| # | Enclume | Prix | Force par coup |
|---|---|---|---|
| 1 | Souche | 1 $ | +1 |
| 2 | Pierre plate | 60 $ | +2 |
| 3 | Brique | 300 $ | +3 |
| 4 | Fonte | 2K $ | +5 |
| 5 | Fer | 12K $ | +7 |
| 6 | Fer cerclé | 40K $ | +10 |
| 7 | Acier | 200K $ | +14 |
| 8 | Acier bleui | 1M $ | +20 |
| 9 | Bronze | 6M $ | +28 |
| 10 | Laiton | 25M $ | +40 |
| 11 | Cuivre | 80M $ | +55 |
| 12 | Argent | 300M $ | +75 |
| 13 | Or | 1,2B $ | +100 |
| 14 | Platine | 4B $ | +140 |
| 15 | Grès d'ambre | 15B $ | +250 |
| 16 | Glace éternelle | 80B $ | +500 |
| 17 | Bois-fer | 400B $ | +1K |
| 18 | Corail dur | 2T $ | +2K |
| 19 | Basalte | 10T $ | +4K |
| 20 | Obsidienne | 50T $ | +8K |
| 21 | Jade | 250T $ | +15K |
| 22 | Marbre gravé | 1,5Qa $ | +30K |
| 23 | Cristal du ciel | 6Qa $ | +60K |
| 24 | Étain de lune | 30Qa $ | +120K |
| 25 | Ombre forgée | 150Qa $ | +250K |
| 26 | Os de titan | 800Qa $ | +500K |
| 27 | Météorite | 4Qi $ | +1M |
| 28 | Cœur d'étoile | 20Qi $ | +2M |
<!-- fin -->

## 6. Marteaux

<!-- marteaux -->
| # | Marteau | Prix | Chance |
|---|---|---|---|
| 1 | Maillet de foire | départ | ×1 |
| 2 | Massette | 50 $ | ×1,5 |
| 3 | Maillet cerclé | 600 $ | ×2 |
| 4 | Masse à ressort | 50K $ | ×3 |
| 5 | Marteau-piston | 2,5M $ | ×4 |
| 6 | Cogneur de grès | 60M $ | ×5 |
| 7 | Masse de givre | 1,5B $ | ×6 |
| 8 | Marteau-lanterne | 40B $ | ×8 |
| 9 | Masse-corail | 1T $ | ×10 |
| 10 | Forge-volcan | 25T $ | ×12 |
| 11 | Pilon antique | 600T $ | ×15 |
| 12 | Marteau d'orage | 15Qa $ | ×18 |
| 13 | Masse d'ombre | 400Qa $ | ×21 |
| 14 | Brise-ciel | 10Qi $ | ×25 |
<!-- fin -->

## 7. Base

<!-- bases -->
| Niveau | Animaux | Prix |
|---|---|---|
| 1 | 8 | départ |
| 2 | 10 | 10M $ |
| 3 | 12 | 150B $ |
| 4 | 14 | 2,5Qa $ |
| 5 | 16 | 1,5Qi $ |
<!-- fin -->

6 joueurs par serveur, autant que de bases et de marques autour du socle.

## 8. Rythme simulé

40 parties par profil. Le simulateur ne compte ni Robux, ni hors ligne, ni bonus d'Index, ni garde-fou de malchance. **Les profils sont des hypothèses** : seuls de vrais joueurs diront si le rythme est bon.

| Profil | Entre deux frappes | Jauge (basse / milieu / PARFAIT) | Entraînement | Bulles prises |
|---|---|---|---|---|
| Débutant sur téléphone | 24 s | 45 / 47 / 8 % | 45 s | 20 % |
| Normal | 17 s | 20 / 62 / 18 % | 60 s | 55 % |
| Pressé | 13 s | 5 / 55 / 40 % | 90 s | 95 % |

Chacun alterne 3 frappes et une séance d'entraînement.

| Arrivée | Débutant sur téléphone | Normal | Pressé |
|---|---|---|---|
| Savane | 1 min | 1 min | 1 min |
| Jungle | 4 min | 3 min | 3 min |
| Désert | 11 min | 7 min | 7 min |
| Toundra | 22 min | 15 min | 13 min |
| Marais | 38 min | 27 min | 24 min |
| Récif | 57 min | 41 min | 35 min |
| Volcan | 1 h 26 | 1 h 03 | 53 min |
| Ruines antiques | 2 h 09 | 1 h 33 | 1 h 19 |
| Cimes célestes | 3 h 16 | 2 h 23 | 2 h 00 |
| Royaume d'ombre | 4 h 54 | 3 h 34 | 2 h 58 |
| Cosmos | 8 h 08 | 5 h 37 | 4 h 29 |
| Plus long vide avant 10 min | 2,1 min | 2,0 min | 1,6 min |
| Plus long vide de 10 à 30 min | 3,7 min | 4,0 min | 3,8 min |
| Frappes jusqu'au dernier étage | 687 | 503 | 362 |
| Prises vendues tout de suite | 61 % | 54 % | 43 % |

**Ce qu'on en retient**
- Un plafond éclate trois fois dans les sept premières minutes d'un joueur normal.
- Jusqu'à 10 min, jamais plus de 2 min environ sans achat ni étage. **De 10 à 30 min, le plus long vide atteint 4 min** : c'est la zone à surveiller, les quêtes du jour pourront la remplir.
- Environ une prise sur deux est moins bonne que la base et se vend tout de suite. Elle garde un intérêt grâce à la Force gagnée, à la vente et à l'Index.

Trop rapide ou trop lent ? Changer d'abord `SEUILS` (`--caler` propose des valeurs pour des heures visées), pas les prix.

## 9. Bonus définitifs

- Page d'Index complète : +5 % d'argent, soit +60 % avec les 12 étages.
- Rien d'autre à l'ouverture.

## 10. Vente en Robux **[À VALIDER]**

Aucune offre avant le 3e étage. La boutique reste ouverte à qui la cherche.

| Pass | Prix | Effet |
|---|---|---|
| Double argent | 149 | ×2 sur le revenu |
| Double Force | 149 | ×2 à l'enclume et aux frappes |
| Chance ×2 | 199 | ×2 sur la Chance |
| Frappe automatique | 149 | Relance la jauge seule, zone tirée au hasard, jamais PARFAIT |
| Grande base | 99 | +2 places |

| Produit | Prix | Effet |
|---|---|---|
| Frappe dorée | 49 | Prochaine frappe : œuf Rare ou mieux |
| Frappe diamant | 199 | Prochaine frappe : œuf Légendaire garanti |
| Double Force, 15 min | 29 | S'ajoute au temps restant |
| Double hors ligne | 39 | Au retour, sur le panneau du gain |

- *Drop*, *Kick* et *Throw* vendent tous un tir automatique. **Il peut vider le jeu de son geste** : ne le sortir qu'une fois le geste jugé bon.
- Un achat payé trop tard devient un crédit. Un reçu n'est livré qu'une fois.
- Tout ce qui touche au hasard a un bouton **CHANCES** qui affiche les vrais pourcentages, et se cache dans les pays où Roblox l'interdit.
- La Force payée fait avancer plus vite, jamais plus haut que ce que le jeu gratuit permet.

## 11. Sauvegarde

Un profil par joueur (ProfileStore), clé bâtie sur l'identifiant du compte.

```lua
{
	Version = 1,
	Cash = 0,
	Force = 0,
	Anvil = 0, -- 0 : pas encore d'enclume
	Hammers = { "FairMallet" },
	HammerEquipped = "FairMallet",
	BaseLevel = 1,
	Animals = {}, -- uid -> { Id, Mutation, Size, Placed, CaughtAt, OneIn }
	NextAnimalUid = 1,
	Index = {}, -- { Chick = true }
	Floors = 1, -- dernier étage dont la première percée a été vue
	Pity = 0, -- frappes sans Épique ni mieux
	Tutorial = 1,
	Offline = { SeenAt = 0, Cash = 0 },
	Receipts = {}, Credits = {}, Passes = {},
	Onboarding = 0, -- dernière étape mesurée
	Stats = { Strikes = 0, Perfect = 0, BestOneIn = 0, TotalEarned = 0 },
	Settings = { Music = true, Sfx = true, Shake = true, SmallAnimals = false },
}
```

Identifiants stables, en anglais. `Silver`, `Gold`, `Ruby`, `Rainbow`, `Diamond` pour les mutations ; `Big` à `Colossal` pour les tailles. Un joueur dont la Force dépasse un étage pas encore construit le verra s'ouvrir à la mise à jour.
