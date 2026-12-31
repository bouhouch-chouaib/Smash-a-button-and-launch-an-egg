# Prototype en cubes gris (étape 0)

Une tour de 3 étages, un socle, une enclume. Aucune sauvegarde, aucun argent. Tout est jetable, sauf `src/shared` :
les calculs et leurs tests serviront à l'étape 1.

## Lancer

- Construire la place : `rojo build -o Prototype.rbxl`, puis l'ouvrir dans Studio et appuyer sur Jouer.
- Tests des calculs : `lune run tests/run`
- Contrôle du code : `selene src` et `stylua --check src tests`

`Prototype.rbxl` est reconstruit à chaque fois : ne rien modifier à la main dans Studio, ce serait perdu.

## Commandes, dans le tchat (Studio, ou créateur du jeu)

| Commande | Effet |
|---|---|
| `/panel` | Panneau pour choisir étage, rareté, taille et mutation |
| `/strike 3 5 7 6` | Sur le socle : étage 1 à 3, rareté 1 à 5, taille 1 à 7, mutation 1 à 6 |
| `/force 1000` | Change la Force |
| `/auto 60` | 60 frappes d'affilée, puis erreurs et images par seconde. `/auto 60 5` : 5 fois plus vite |
| `/glass` | Enlève ou remet le verre de devant, pour comparer les images par seconde |
| `/stats` | Durée, frappes, PASSER, PARFAIT, première frappe, entraînement |
| `/reset` | Repart de zéro entre deux testeurs |

Les mêmes mesures s'écrivent dans la console du serveur quand un joueur part.

## Choix propres au prototype

- L'enclume se renforce seule à chaque étage ouvert (1, 5 puis 25 de Force par coup), car il n'y a pas d'argent.
- Entraînement : être dans le cercle suffit. Pas de bulle x2.
- La Force ne vient des frappes qu'après un premier passage à l'enclume (`docs/02` §5.6).
- Sons repris de la banque de Slash. Pas de musique.
- Chacun voit seulement ses propres frappes : tester à une personne par serveur.
- Malchance (`docs/05` §3) non programmée.

Réglages : `src/shared/Config.luau`. Durées de la frappe : `Config.Strike`.
