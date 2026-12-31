# 04 : Interface

Couleurs : `03`. Les composants viennent de Slash (`UIKit`, `Theme`), avec les nouvelles couleurs.

## 1. Fondations

- Maquette en 1920 × 1080, réduite par `UIScale` selon l'écran. Jeu toujours à l'horizontale.
- **Tout bouton fait au moins 44 px sur un petit téléphone**, 60 px pour PASSER.
- **Polices** : Fredoka One pour les titres, noms et nombres ; Builder Sans ExtraBold pour les phrases.
- Texte blanc, contour encre. Un nom d'animal n'est jamais coupé : il rétrécit, puis passe sur deux lignes.
- Menus en **verre fumé** : le jeu flouté se devine derrière.
- Nombres : 1,23K, 4,5M, puis B, T, Qa, Qi.
- Textes en anglais et en français : vérifier les deux longueurs.
- Consignes entre les boutons de Roblox en haut, jamais dessous.
- Textes d'aide selon l'appareil utilisé (`PreferredInput`) : TOUCHE, CLIQUE, APPUIE SUR A.

## 2. Composants repris de Slash

`Button`, `Panel`, `Card`, `Well`, `GlossBar`, `ProgressBar`, `Toast`, `UnlockPopup`, `CatchBanner`, `FloatingText`, `RarityTag`, aperçu 3D (`Preview`).

Nouveaux :

| Composant | Rôle |
|---|---|
| `BulbGauge` | Colonne d'ampoules de la jauge |
| `FloorLadder` | Échelle des étages avec la position de l'œuf |
| `SkipButton` | PASSER, gros, au même endroit partout |

## 3. Écran de jeu

| Zone | Contenu |
|---|---|
| Bas gauche | **Force** et **Argent**, grands. Ils grossissent un instant à chaque gain |
| Gauche | Boutique, Index |
| Droite | Mes animaux. Plus tard : Flamme du jour |
| Haut milieu | Consignes du tutoriel, messages courts, popups de déblocage |
| Bas droite | Paramètres |

**Pas d'objectif permanent.** Le plafond fissuré joue ce rôle, dans le monde.

Pendant une frappe, tous les menus disparaissent et un menu ouvert se ferme.

## 4. La frappe

### 4.1 Sur le socle
- **Jauge** à droite du personnage : colonne de 20 ampoules, zones basse (10), milieu (7 ou 8) et PARFAIT (2 ou 3, jaune vif, qui battent). La proportion exacte suit `Config` ; la zone affichée est celle que calcule le serveur.
- Grand texte bas : FRAPPE !
- À gauche : **FloorLadder**, une pastille par étage débloqué et la suivante, avec sa fissure en %.
- RETOUR en bas à gauche.

### 4.2 Pendant la montée
Bandes noires fines. Le nom de l'étage passe en grand à chaque plafond, 0,3 s. Le FloorLadder suit l'œuf. Aucun autre texte.

### 4.3 Résultat
Dans l'ordre :
1. au sommet, la rareté en grand dans sa couleur ;
2. à chaque rebond, la taille en énorme : BIG! LARGE! HUGE! ;
3. la mutation, si elle existe, dans ses couleurs ;
4. la fiche : nom, rareté, « +X $/s », « 1 sur X », et « +X Force ».

La fiche se retire seule après 2 s, ou au premier appui. Le même appui relance la jauge.

**Nouvelle espèce** : ruban NOUVEAU ! sur la fiche. **Meilleure que la base** : flèche verte.

## 5. Entraînement
- Haut milieu : FORCE et son nombre, barre `Force / étage suivant`, nom de l'étage suivant dans sa couleur.
- « +X » qui sort de l'enclume à chaque coup.
- Bulle x2 : ronde, jaune, anneau qui se vide en 3 s.
- QUITTER, en bas.

## 6. Fenêtres

| Fenêtre | Contenu |
|---|---|
| **Forge** | Carrousel de cartes : marteau en 3D, Chance ×N, prix vert si on peut payer. Équiper d'un appui |
| **Mes animaux** | Panneau à droite. DANS TA BASE 6/8, SAC 12. Lignes : vignette, nom, taille, revenu, POSER, VENDRE. En bas : ÉQUIPER LES MEILLEURS |
| **Index** | Une rangée par étage, 8 silhouettes, récompense de la page |
| **Vente** | Valeur du sac, TOUT VENDRE. Un animal Épique ou mieux, ou muté Rubis ou mieux, demande confirmation |
| **Boutique** | Passes, produits, bouton CHANCES à côté de tout hasard |
| **Paramètres** | Musique, sons, secousses, petits animaux |
| **De retour** | Gain hors ligne, ENCAISSER |

Une seule fenêtre à la fois. Elle se ferme avec sa croix, en touchant à côté, ou en entrant sur le socle.

## 7. Dans le monde
- Panneau de l'enclume : nom de la suivante, prix, Force par coup. Vert ou gris.
- Étiquette d'animal : nom, taille, mutation, revenu. Visible de près seulement.
- Étage : son nom sur le cerclage de laiton, lisible depuis le parvis pour les trois premiers.

## 8. Mouvement

| Quoi | Durée |
|---|---|
| Survol, appui | 0,08 s |
| Ouverture d'une fenêtre | 0,2 s, léger dépassement |
| Fermeture | 0,12 s |
| Taille annoncée | 0,12 s, de 1,6 à 1 |
| Message court | Reste 2,5 s |

Réglage **Secousses** coupé : ni secousse, ni zoom brusque, ni éclair plein écran.

## 9. À vérifier avant chaque envoi
- Tous les menus ouverts une fois, par un vrai appui.
- Petit téléphone, grand téléphone à encoche, tablette, 1080p.
- Anglais et français.
- Nom le plus long : « Centaure des constellations » COLOSSAL Arc-en-ciel.
- Nombre le plus long de chaque compteur.
