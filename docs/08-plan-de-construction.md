# 08 : Plan de construction

Une étape à la fois. Chacune a une consigne à donner à Claude et un critère de fin. **Les étapes 0 et 9 sont des portes** : on ne passe pas si le résultat est mauvais.

## Étape 0 : prototype en cubes gris (porte)

> **Consigne** : Dans une place vide, sans sauvegarde ni argent, construis une tour de 3 étages en blocs unis. Un socle, une jauge, un marteau en cubes. Le coup lance un œuf blanc ; il brise les plafonds, change de forme et de couleur à chaque étage, s'arrête au sommet, révèle sa rareté, retombe en grossissant à chaque rebond après le premier et éclot en un cube de couleur. Une enclume en cube donne de la Force ; les plafonds se fissurent à mesure qu'on s'en approche. Suis `docs/07` §1 pour les durées, avec sons provisoires. Commandes pour choisir étage, rareté et taille.

**Fini quand**
- 60 frappes d'affilée sans erreur, sur ordinateur et sur téléphone simulé ;
- le tube tient 30 images par seconde sur un vrai téléphone Android moyen ;
- 5 personnes qui ne connaissent pas le projet ont joué 5 min, sans aide.

**Porte**

| Question | On continue si |
|---|---|
| Refrappent-elles sans qu'on le demande ? | 4 sur 5 dépassent 10 frappes |
| Comprennent-elles seules que la force fait monter ? | 4 sur 5 |
| Disent-elles que c'est comme *Throw An Egg Into Space* ? | 2 sur 5 au plus, parmi celles qui le connaissent |
| Le verre qui éclate ou l'œuf qui se transforme est-il cité parmi les bons moments ? | 3 sur 5 |
| Réagissent-elles au sommet, quand la rareté se révèle ? | 3 sur 5 |

Sinon, retravailler la frappe deux fois au plus, puis reconsidérer l'idée. Seuils validés le 29/12/2026.

**Porte franchie le 31/12/2026** sur décision de Chouaib, après avoir joué au prototype. Ni la mesure sur un vrai Android ni les essais avec 5 personnes n'ont été faits : les 30 images par seconde restent à vérifier dès qu'un téléphone est disponible, au plus tard à l'étape 4.

## Étape 1 : fondations
> **Consigne** : Crée le dépôt et l'arborescence de `docs/06` §3. Reprends de Slash les fichiers de la colonne « À copier ». Écris `Config` depuis `docs/05`, puis `FloorMath`, `RollMath`, `GaugeMath`, `StrikeMath`, `EconomyMath` avec leurs tests.

**Fini quand** : tests verts, chances mesurées à moins de 0,2 point des tableaux, sauvegarde qui survit à un départ.

## Étape 2 : mesures
> **Consigne** : Mets en place `MetricsService` et les entonnoirs de `docs/09` §1, avant toute autre fonction.

**Fini quand** : chaque étape de l'entonnoir s'affiche une seule fois, dans l'ordre, dans la console.

## Étape 3 : lobby et machine en volumes simples
> **Consigne** : Construis avec `WorldBuilder` le lobby, six bases, le socle partagé et la machine de trois étages. Échelles de `docs/03` §3.

**Fini quand** : on voit les trois étages depuis toutes les bases ; de la base au socle en 6 s.

**Faite le 31/12/2026**, avant les étapes 1 et 2, à la demande de Chouaib. Reste à faire dedans : les classements affichent « BIENTÔT », les stands n'ouvrent pas encore de menu, le verre des plafonds arrive avec l'étape 4.

## Étape 4 : frappe complète
> **Consigne** : Branche la frappe du prototype sur `StrikeService`. Résultat avant l'impact, animal donné tout de suite, PASSER, vue simple pour les autres.

**Fini quand** : deux joueurs frappent en même temps sans se gêner ; couper le réseau en pleine montée ne bloque ni ne perd rien.

## Étape 5 : base, argent, entraînement
> **Consigne** : Pose, sac, revenu, vente, enclume et bulle x2, huit enclumes, cinq marteaux, niveau 2 de la base.

**Fini quand** : une partie neuve atteint le 3e étage avec les seuls gains du jeu, à moins de 30 % du temps simulé.

## Étape 6 : interface
> **Consigne** : Écran de jeu, jauge, fiche, Forge, Mes animaux, Index, Vente, Paramètres, selon `docs/04`.

**Fini quand** : la liste de `docs/04` §9 est passée.

## Étape 7 : tutoriel
> **Consigne** : Les six étapes de `docs/02` §14. Consigne avant tout chargement lourd.

**Fini quand** : première frappe avant 15 s et deuxième animal avant 75 s, chronométrés sur téléphone.

## Étape 8 : une tranche finie
> **Consigne** : Amène au niveau final **un seul étage** (Prairie) : décor, œufs, 8 animaux, un marteau, effets, sons, lumière, pied de la machine.

**Fini quand** : Chouaib valide l'étage en jeu. Ensuite seulement, Savane et Jungle avec la même méthode.

## Étape 9 : essai avec de vrais joueurs (porte)
> **Consigne** : Vérifications avant envoi, questionnaire de classification, publication discrète, petite campagne de publicité décidée par Chouaib.

**Fini quand** : au moins 300 nouveaux joueurs. Décision avec le tableau de `docs/09` §2.

## Étape 10 : contenu de l'ouverture
Étages 4 à 8, 40 animaux dont 10 nouveaux, marteaux 6 à 10, enclumes 9 à 20. Un étage par lot.

**Fini quand** : une partie simulée puis une vraie partie atteignent le 8e étage.

## Étape 11 : revenir et acheter
Hors ligne, flamme du jour, puis boutique (`docs/05` §10), dans cet ordre.

**Fini quand** : chaque achat est livré une seule fois, même après une coupure ; CHANCES affiche les mêmes chiffres que le tirage.

## Étape 12 : ouverture
Page du jeu, images, traductions, publication (`docs/09` §4).

## Ensuite, selon les mesures
Quêtes du jour, classements, étages 9 à 12, événements. Ou échanges entre joueurs, si les sessions sont trop courtes.

## Règle d'arrêt
Une fonction qui n'est pas dans l'étape en cours se note en bas de ce document. On ne la commence pas.
