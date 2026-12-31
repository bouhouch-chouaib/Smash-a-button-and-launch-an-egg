"""Écrit les tableaux de docs/05 à partir des chiffres du simulateur : une seule source, pas de recopie à la main."""
import re, pathlib
import simulateur as s

ANIMAUX = """Poussin*|Lapin*|Mouton*|Cochon*|Renard*|Poney*|Blaireau à lanterne|Taureau de foire
Phacochère*|Zèbre*|Autruche*|Girafe*|Rhinocéros*|Éléphant*|Hyène rieuse|Lion de cuivre
Toucan*|Paresseux*|Singe*|Tapir*|Panthère noire*|Tigre*|Caïman totem|Gorille cogneur
Fennec*|Lézard à collerette*|Tortue du désert*|Dromadaire*|Serpent à sonnette*|Chat momie*|Vautour d'ambre|Sphinx mécanique
Harfang des neiges*|Manchot*|Bébé phoque*|Renne*|Ours polaire*|Mammouth de givre*|Glouton de glace|Dragon-aurore
Castor*|Libellule géante*|Héron cendré*|Alligator*|Hippopotame des marais*|Saule ancien*|Salamandre des brumes|Crapaud-roi
Axolotl*|Hippocampe*|Tortue marine*|Poulpe*|Raie manta*|Requin-marteau*|Narval de cristal|Kraken à l'ancre
Tatou de basalte*|Chauve-souris de cendres*|Bélier d'obsidienne*|Bernard-l'ermite volcan*|Loup des flammes bleues*|Phénix*|Varan de lave|Titan-forge
Golem de mousse*|Basilic*|Griffon*|Chimère*|Lionne-dragon de jade*|Dévoreuse*|Minotaure de marbre|Colosse ailé
Alicanto*|Dahu*|Pégase*|Baleine des nuages*|Tigre-foudre*|Roc des tempêtes*|Cerf d'orage|Hydre du zénith
Fantôme en drap*|Zombie recousu*|Épouvantail-citrouille*|Vampire*|Dame blanche*|Cavalier sans tête*|Araignée-lustre|Ombre couronnée
Chien astronaute*|Méduse nébuleuse*|Chat-planète*|Paon galactique*|Mante des comètes*|Centaure des constellations*|Renard à éclipse|Éléphant-univers""".split("\n")
ENCLUMES = "Souche|Pierre plate|Brique|Fonte|Fer|Fer cerclé|Acier|Acier bleui|Bronze|Laiton|Cuivre|Argent|Or|Platine|Grès d'ambre|Glace éternelle|Bois-fer|Corail dur|Basalte|Obsidienne|Jade|Marbre gravé|Cristal du ciel|Étain de lune|Ombre forgée|Os de titan|Météorite|Cœur d'étoile".split("|")
MARTEAUX = "Maillet de foire|Massette|Maillet cerclé|Masse à ressort|Marteau-piston|Cogneur de grès|Masse de givre|Marteau-lanterne|Masse-corail|Forge-volcan|Pilon antique|Marteau d'orage|Masse d'ombre|Brise-ciel".split("|")
n = s.nombre


def table(tetes, lignes):
    return "\n".join(["| " + " | ".join(tetes) + " |", "|" + "---|" * len(tetes)] + ["| " + " | ".join(map(str, l)) + " |" for l in lignes])


def pc(x): return ("%.2f" % x).rstrip("0").rstrip(".").replace(".", ",") + " %"


rangs = [(o, f) for o in range(5) for _, f in s.ANIMAUX[o]]
parts = [s.ALTITUDES[1][o] * p / 100 for o in range(5) for p, _ in s.ANIMAUX[o]]
moy = lambda t: sum(p * m for _, p, m in t) / 100
T = {
    "etages": table(["#", "Étage", "Force", "Revenu de base"], [(k + 1, e, n(s.SEUILS[k]), n(s.base(k)) + " $/s") for k, e in enumerate(s.ETAGES)]),
    "oeufs": table(["Œuf", "Altitude basse", "Altitude moyenne", "Altitude haute", "Exposant de Chance"], [(o, *[pc(s.ALTITUDES[r][i]) for r in range(3)], str(s.CHANCE_OEUF[i]).replace(".", ",")) for i, o in enumerate(s.OEUFS)]),
    "rangs": table(["Rang", "Œuf", "Part dans l'œuf", "1 sur (cote affichée)", "Revenu"], [(i + 1, s.OEUFS[o], pc([p for p, g in s.ANIMAUX[o] if g == f][0]), n(round(100 / parts[i], 1)), "×" + n(f)) for i, (o, f) in enumerate(rangs)]),
    "animaux": table(["Étage", "Commun", "Commun", "Peu commun", "Peu commun", "Rare", "Rare", "Épique", "Légendaire"], [(s.ETAGES[k], *l.split("|")) for k, l in enumerate(ANIMAUX)]).replace("*", " ♻"),
    "revenus": table(["Étage"] + ["Rang %d" % i for i in range(1, 9)], [(e, *[n(s.base(k) * f) for _, f in rangs]) for k, e in enumerate(s.ETAGES)]),
    "mutations": table(["Mutation", "Chance", "Revenu"], [(a, pc(b), "×" + n(c)) for a, b, c in s.MUTATIONS]) + "\n\nMultiplicateur moyen : ×%s." % n(round(moy(s.MUTATIONS), 2)),
    "tailles": table(["Taille", "Chance", "Revenu", "Échelle du modèle", "Rebonds de l'œuf"], [(a, pc(b), "×" + n(c), "×" + e, 1 + i) for i, ((a, b, c), e) in enumerate(zip(s.TAILLES, ("1", "1,25", "1,5", "1,8", "3", "5", "8")))]) + "\n\nMultiplicateur moyen : ×%s." % n(round(moy(s.TAILLES), 2)),
    "enclumes": table(["#", "Enclume", "Prix", "Force par coup"], [(i + 1, a, n(p) + " $", "+" + n(g)) for i, (a, (p, g)) in enumerate(zip(ENCLUMES, s.E))]),
    "marteaux": table(["#", "Marteau", "Prix", "Chance"], [(i + 1, a, "départ" if not p else n(p) + " $", "×" + n(c)) for i, (a, (p, c)) in enumerate(zip(MARTEAUX, s.M))]),
    "bases": table(["Niveau", "Animaux", "Prix"], [(i + 1, a, "départ" if not p else n(p) + " $") for i, (a, p) in enumerate(s.B)]),
}
assert len(ENCLUMES) == len(s.E) and len(MARTEAUX) == len(s.M) and all(len(l.split("|")) == 8 for l in ANIMAUX) and len(ANIMAUX) == 12
noms = [a.strip("*") for l in ANIMAUX for a in l.split("|")]
assert len(set(noms)) == 96

if __name__ == "__main__":
    f = pathlib.Path(__file__).parent.parent / "docs" / "05-bestiaire-economie.md"
    txt = f.read_text(encoding="utf-8")
    for cle, t in T.items():
        txt, k = re.subn(r"(<!-- %s -->\n).*?(<!-- fin -->)" % cle, lambda m: m[1] + t + "\n" + m[2], txt, flags=re.S)
        assert k == 1, cle
    f.write_text(txt, encoding="utf-8", newline="\n")
    print("doc 05 à jour :", ", ".join(T))
