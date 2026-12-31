# Prochain jeu : instructions pour Claude

Jeu Roblox. Le joueur entraîne sa **Force** sur une enclume, puis frappe le socle d'une **machine géante**. Un œuf part dans un tube de verre, brise les plafonds des étages débloqués et **se transforme à chaque étage**. À son plus haut, sa rareté se révèle. Il retombe, grossit à chaque rebond après le premier, s'écrase devant lui et éclot. L'animal va dans sa base et rapporte de l'argent, qui achète enclumes et marteaux.

La liste des documents est dans `README.md`. Lire ceux qui concernent la tâche avant de commencer.

## Règles non négociables

1. **Serveur autoritaire** : argent, Force, tirages, achats et résultats d'une frappe sont décidés côté serveur, avant que l'œuf parte. Le client envoie des intentions et joue le spectacle.
2. **Aucun chiffre de gameplay en dur** : tout vient de `ReplicatedStorage/Config`. Un chiffre qui change dans Config change aussi dans `docs/05` et dans `outils/simulateur.py`.
3. **Le spectacle ne ment jamais** : pas de fausse rareté qui s'affiche puis disparaît, pas de faux rebond. Ce qui se révèle est ce que le joueur a.
4. **La frappe reste courte** : 6 à 8 s, 10 s au plus. Toute idée qui l'allonge se paie en retirant autre chose.
5. **Chaque action a un retour** : son, mouvement, et particule ou texte.
6. **Respecter l'art bible** : palette, polices, composants UIKit. Aucune interface Roblox par défaut, aucun animal en Parts primitives.
7. **Jamais de rouge ni de forme liquide au moment d'un choc** : Roblox a pris ces effets pour du sang dans Slash.
8. **Téléphone d'abord** : chaque écran et chaque scène se vérifie sur un petit téléphone simulé.
9. **Boucle visuelle** : capture, comparaison avec la doc, liste des écarts, correction. Pas de « terminé » sans capture.
10. **Essai en jeu** après chaque fonctionnalité : zéro erreur, zéro avertissement nouveau.
11. **Petites étapes**, dans l'ordre de `docs/08`. Signaler toute demande hors du périmètre avant de la faire.
12. Luau `--!strict` quand c'est possible, services `:Init()` / `:Start()`, `task.*`, arguments des remotes toujours validés.
13. **Propriété intellectuelle** : s'inspirer d'archétypes, jamais d'un nom, d'une silhouette ou de couleurs signatures. Ne pas reprendre l'interface ni les zones d'un jeu concurrent.
14. Un point marqué **[À VALIDER]** se confirme avec Chouaib avant d'être construit. Une fois tranché, retirer la marque et écrire la date.
15. Si un document et une demande se contredisent, demander.
16. Textes du jeu dans `Shared/Strings`, en anglais par défaut et en français selon la langue du compte. Commentaires de code en français.

## Idées refusées, à ne pas reproposer

- Œuf géant commun à tout le serveur.
- Cloche commune, pluie de butin partagée.
- Garder l'œuf ou le renvoyer en l'air.
- Poids qui tape un œuf suspendu, manège d'œufs (première version, remplacée par l'œuf lancé).
- Objectif affiché en permanence à l'écran (refusé sur Slash).

## Préférences connues de Chouaib

- Briques à tenons, deux tons par couleur, ombres douces.
- Animaux en gros blocs, féroces quand ils sont rares, sans socle. Dans la base, ils se promènent librement à leur vraie taille, même géants.
- Police Fredoka One pour les noms et les gros titres. Menus en verre fumé. Popups de déblocage en haut au milieu, jamais au centre.
- Traînées simples, unies. Effets en formes 3D nettes, sans encre noire.
- Un silence avant le gros choc. Les multiplications (chance, taille, mutation) sont le moment fort.
- Pas de vidéo à lui envoyer : dire quoi essayer, il regarde en jeu. Pour une demande rapide, faire la version minimale d'abord.

## Travail à deux et envoi

Mêmes règles que Slash : une branche par tâche, pull request vers `main`, jamais de push forcé ; prévenir l'autre avant de toucher à un fichier commun. Dépôt : https://github.com/bouhouch-chouaib/Smash-a-button-and-launch-an-egg (public : ni clé, ni donnée personnelle). Place commune : 95170273280540. L'envoi vers Studio reprend `tools/studio_push.py` et `tools/push-to-studio.lua` de Slash (voir `docs/06` §8).
