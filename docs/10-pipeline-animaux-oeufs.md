# 10 : Fabriquer un animal, un œuf, un marteau

## 1. Un animal est fini quand il a

- [ ] son modèle en blocs, moins de 1 500 triangles, collision en boîte ;
- [ ] sa marche et sa vie sur place dans la base ;
- [ ] son apparition (il jaillit de l'œuf) ;
- [ ] ses mutations Argent, Or, Rubis, Arc-en-ciel, Diamant ;
- [ ] sa silhouette noire, reconnaissable dans l'Index ;
- [ ] son nom en anglais et en français ;
- [ ] une capture en jeu à taille Normale et une à COLOSSAL.

On ne commence pas le suivant avant.

## 2. Étapes

| # | Étape | Accord de Chouaib |
|---|---|---|
| 1 | Fiche : idée, couleurs, signe distinctif, humeur | - |
| 2 | Modèle dans Blender (kit de Slash : `tools/stud/animal_kit.py`) | **Aperçu avant import** |
| 3 | Animations | - |
| 4 | Textures de mutation | - |
| 5 | Import, essai en jeu, captures | - |
| 6 | Envoi | Automatique si l'aperçu est validé |

**Par lots** : les 8 animaux d'un étage se font dans une même session neuve, avec un seul aperçu de groupe.

## 3. Reprendre un animal de Slash

1. Vérifier l'accord d'Alexandre.
2. Copier modèle, animations et textures. Republier les animations sur le compte ou le groupe du nouveau jeu, sinon elles ne jouent pas.
3. Vérifier la collision (`Box`) et le poids.
4. Changer rang et rareté dans `Config/Animals`, pas dans le modèle.

## 4. Fiches des nouveaux animaux

| Étage | Animal | Rareté | Silhouette |
|---|---|---|---|
| Prairie | Blaireau à lanterne | Épique | Trapu, lanterne de foire allumée au bout de la queue |
| Prairie | Taureau de foire | Légendaire | Très large, cornes de laiton avec ampoules, naseaux fumants |
| Savane | Hyène rieuse | Épique | Dos en pente, mâchoire énorme, collier de grelots |
| Savane | Lion de cuivre | Légendaire | Crinière en plaques de cuivre qui s'ouvrent en soleil |
| Jungle | Caïman totem | Épique | Bas et long, visages sculptés sur le dos |
| Jungle | Gorille cogneur | Légendaire | Poings de pierre plus gros que sa tête |
| Désert | Vautour d'ambre | Épique | Cou nu, ailes aux plumes d'ambre |
| Désert | Sphinx mécanique | Légendaire | Lion de laiton à rouages, visage fermé |
| Toundra | Glouton de glace | Épique | Griffes longues, dos hérissé de glaçons |
| Toundra | Dragon-aurore | Légendaire | Long corps sinueux, crête aux couleurs d'aurore |
| Marais | Salamandre des brumes | Épique | Pâle, branchies en plumes, brume au sol |
| Marais | Crapaud-roi | Légendaire | Énorme, couronne de roseaux, gorge lumineuse |
| Récif | Narval de cristal | Épique | Corne torsadée transparente |
| Récif | Kraken à l'ancre | Légendaire | Huit bras, une ancre rouillée brandie comme un marteau |
| Volcan | Varan de lave | Épique | Écailles noires, lave entre elles |
| Volcan | Titan-forge | Légendaire | Colosse à tête d'enclume, ventre en fourneau |
| Ruines | Minotaure de marbre | Épique | Marbre fissuré réparé à l'or |
| Ruines | Colosse ailé | Légendaire | Taureau de pierre ailé, barbe en gradins |
| Cimes | Cerf d'orage | Épique | Bois en éclairs |
| Cimes | Hydre du zénith | Légendaire | Trois cous, un anneau de soleil derrière |
| Ombre | Araignée-lustre | Épique | Corps en lustre, bougies au bout des pattes |
| Ombre | Ombre couronnée | Légendaire | Masse violette, couronne flottante, deux yeux |
| Cosmos | Renard à éclipse | Épique | Un disque noir cerclé d'or dans la queue |
| Cosmos | Éléphant-univers | Légendaire | Peau de nuit étoilée, planètes autour des défenses |

Créatures d'archétype : vérifier avant modélisation qu'aucune ne ressemble à un personnage connu.

## 5. Un œuf d'étage

1. Une coquille et neuf éclats, matière de l'étage. Même taille et même pivot pour toutes : elles se remplacent en pleine montée.
2. Cinq habillages : nu, cerclage, petites cornes ou feuilles, couronne de cristaux, anneau et faisceau.
3. Aperçu : les cinq côte à côte, **en couleur puis en gris**. On doit reconnaître chaque rareté en gris. Puis la coquille à côté de celles des étages voisins : trois silhouettes différentes.
4. Essai : fissures, éclats, explosion.

## 6. Un marteau

Modèle low-poly lisse dans Blender (méthode `tools/blades` de Slash) ; tenue sur l'épaule ; traînée unie ; son de choc ; image de carte. Aperçu de la tenue validé avant import.
