"""Simulateur de progression : joue des parties entières avec les chiffres de docs/05-bestiaire-economie.md.

python outils/simulateur.py            heures d'arrivée, achats, prises (40 parties par profil)
python outils/simulateur.py --caler    recalcule les seuils de Force pour viser les heures de CIBLES
python outils/simulateur.py --chances  tableaux de chances

Ne compte ni les Robux, ni le hors ligne, ni les cadeaux. Les profils sont des hypothèses, pas des joueurs observés.
"""
import random, statistics, sys

# ---- Chiffres du jeu (à recopier dans Config) ----
ETAGES = ["Prairie", "Savane", "Jungle", "Désert", "Toundra", "Marais", "Récif", "Volcan",
          "Ruines antiques", "Cimes célestes", "Royaume d'ombre", "Cosmos"]
SEUILS = [0, 10, 1e3, 8e3, 4e4, 2e5, 1e6, 8e6, 6e7, 6e8, 5e9, 3e10]
REVENU_FOIS = 25                                   # revenu de base : ×25 par étage
OEUFS = ["Commun", "Peu commun", "Rare", "Épique", "Légendaire"]
ALTITUDES = [[62, 27, 9, 2, 0], [55, 27, 12.5, 4.5, 1], [40, 32, 19, 7, 2]]   # % selon l'altitude dans l'étage, à Chance 1
CHANCE_OEUF = [0, .15, .30, .45, .60]              # poids × Chance ^ exposant
ANIMAUX = [[(60, 1), (40, 1.5)], [(60, 2.2), (40, 3)], [(55, 5), (45, 7)], [(100, 12)], [(100, 40)]]  # (%, revenu)
MUTATIONS = [("Aucune", 71.5, 1), ("Argent", 17, 1.5), ("Or", 8, 3), ("Rubis", 2.4, 6), ("Arc-en-ciel", .9, 12), ("Diamant", .2, 30)]
TAILLES = [("Normal", 44.65, 1), ("BIG", 27, 1.5), ("LARGE", 16, 2), ("HUGE", 8, 3), ("MASSIVE", 3, 6), ("GIGANTIC", 1.1, 12), ("COLOSSAL", .25, 25)]
CHANCE_MUT = .25
# Enclumes : prix en multiples du revenu de base de l'étage. Trois par étage jusqu'au 5e, puis deux
PRIX_E = {1: (12, 90, 500), 2: (60, 300, 1500), 3: (400, 1500, 5000), 4: (800, 3000, 9000)}
PRIX_E_SUITE = (1500, 9000)
GAINS = [1, 2, 3, 5, 7, 10, 14, 20, 28, 40, 55, 75, 100, 140, 250, 500, 1e3, 2e3, 4e3, 8e3, 15e3, 3e4, 6e4, 12e4, 25e4, 5e5, 1e6, 2e6]
PRIX_M = 4000
CHANCES = [1, 1.5, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 21, 25]
COUP = 0.5                                         # secondes entre deux coups d'entraînement
FORCE_PAR_FRAPPE = (6, 11, 18)                     # secondes d'entraînement, selon l'altitude
PLACES = [(8, 0), (10, 3), (12, 6), (14, 9), (16, 11)]   # (animaux, étage de référence du prix)
PRIX_BASE = 15000
DEPART = 15


def joli(x):
    """Arrondi lisible : 1, 1,5, 2, 3, 4, 5, 6, 8 × 10^n."""
    if x < 1: return x
    p = 10 ** (len(str(int(x))) - 1)
    return min((abs(x - m * p), m * p) for m in (1, 1.2, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10))[1]


def base(k): return REVENU_FOIS ** k


def enclumes():
    prix = [1, 60] + [joli(m * base(k)) for k in range(1, 12) for m in PRIX_E.get(k, PRIX_E_SUITE)]
    return list(zip(prix, GAINS))


def marteaux():
    prix = [0, 50, 600] + [joli(PRIX_M * base(k) / (2 if k == 1 else 1)) for k in range(1, 12)]
    return list(zip(prix, CHANCES))


def places(): return [(n, 0 if k == 0 else joli(PRIX_BASE * base(k - 1))) for n, k in PLACES]


def norme(p):
    s = sum(p); return [x / s for x in p]


def p_oeufs(altitude, chance): return norme([w * chance ** e for w, e in zip(ALTITUDES[altitude], CHANCE_OEUF)])


def p_table(table, chance): return norme([p * (1 if i == 0 else chance ** CHANCE_MUT) for i, (_, p, _) in enumerate(table)])


def prise(rng, etage, altitude, chance):
    o = rng.choices(range(5), p_oeufs(altitude, chance))[0]
    a = rng.choices(ANIMAUX[o], [w for w, _ in ANIMAUX[o]])[0][1]
    m = rng.choices(MUTATIONS, p_table(MUTATIONS, chance))[0][2]
    t = rng.choices(TAILLES, p_table(TAILLES, chance))[0][2]
    return base(etage) * a * m * t, o


PROFILS = {  # frappe : secondes entre deux frappes ; rangs : part de chaque altitude ; séance d'entraînement ; frappes à la suite
    "Débutant sur téléphone": dict(frappe=24, rangs=(45, 47, 8), seance=45, suite=3, bulles=.2, marche=16),
    "Normal": dict(frappe=17, rangs=(20, 62, 18), seance=60, suite=3, bulles=.55, marche=10),
    "Pressé": dict(frappe=13, rangs=(5, 55, 40), seance=90, suite=3, bulles=.95, marche=6),
}
E, M, B = enclumes(), marteaux(), places()


def partie(profil, seuils, rng, limite=12 * 3600, stop=None):
    """Rend (arrivées, journal). stop : s'arrête à cette heure et rend la Force."""
    p = PROFILS[profil]
    t, argent, force = 75.0, 40.0, 12.0            # sortie du tutoriel : étage 2 ouvert, deux prises posées
    animaux, ne, nm, nb = [4.5, 25 * 12], 1, 1, 0
    arrivees, prises, oeufs, achats, trou, dernier, faibles = {0: 0, 1: 60}, 2, [0] * 5, {}, [0, 0], t, 0

    def revenu(): return sum(animaux)

    def passe(s):
        nonlocal t, argent
        t += s; argent += revenu() * s

    def arrive():
        nonlocal dernier
        for k in range(len(seuils)):
            if k not in arrivees and force >= seuils[k]: arrivees[k] = t; noter()

    def noter():
        nonlocal dernier
        if t < 1800: trou[t > 600] = max(trou[t > 600], t - dernier)
        dernier = t

    def acheter():
        nonlocal argent, ne, nm, nb
        change = True
        while change:
            change = False
            if ne < len(E) and argent >= E[ne][0]: argent -= E[ne][0]; ne += 1; achats["E%d" % ne] = t; change = True
            if nm < len(M) and argent >= M[nm][0]: argent -= M[nm][0]; nm += 1; achats["M%d" % nm] = t; change = True
            if nb + 1 < len(B) and argent >= B[nb + 1][1]: argent -= B[nb + 1][1]; nb += 1; achats["B%d" % (nb + 1)] = t; change = True
            if change: noter()

    while t < limite and len(arrivees) < len(seuils):
        if stop and t >= stop: return force
        gain = E[ne - 1][1]
        for _ in range(p["suite"]):
            etage = max(k for k in range(len(seuils)) if force >= seuils[k])
            r = rng.choices((0, 1, 2), p["rangs"])[0]
            passe(p["frappe"])
            v, o = prise(rng, etage, r, M[nm - 1][1] * (2 if r == 2 else 1))
            if len(animaux) >= B[nb][0] and v <= animaux[-1]: faibles += 1
            oeufs[o] += 1; prises += 1; animaux.append(v); animaux.sort(reverse=True)
            while len(animaux) > B[nb][0]: argent += animaux.pop() * 60
            force += FORCE_PAR_FRAPPE[r] / COUP * gain; arrive()
        acheter(); passe(p["marche"]); gain = E[ne - 1][1]
        for _ in range(int(p["seance"] / 10)):
            passe(10); force += 10 / COUP * gain * (1 + p["bulles"] * .5); arrive()
        acheter()
    if stop: return force
    return arrivees, dict(prises=prises, oeufs=oeufs, achats=achats, trou=trou, faibles=faibles / max(1, prises))


CIBLES = [0, 1, 4, 9, 16, 26, 41, 65, 100, 150, 230, 340]    # minutes, joueur Normal


def caler():
    s = [0, 10]
    for k in range(2, 12):
        f = statistics.median(partie("Normal", s + [float("inf")], random.Random(i), stop=CIBLES[k] * 60) for i in range(25))
        s.append(joli(f))
    print("SEUILS =", s)


def heure(s): return "%d h %02d" % (s // 3600, s % 3600 // 60) if s >= 3600 else "%d min" % round(s / 60)


def nombre(x):
    for u, d in (("Qi", 1e18), ("Qa", 1e15), ("T", 1e12), ("B", 1e9), ("M", 1e6), ("K", 1e3)):
        if x >= d: return ("%.3g" % (x / d)).replace(".", ",") + u
    return ("%.4g" % x).replace(".", ",")


def main():
    if "--caler" in sys.argv: return caler()
    if "--chances" in sys.argv:
        for r in range(3):
            for c in (1, 5, 25): print("altitude", r + 1, "chance", c, ["%.2f" % (100 * x) for x in p_oeufs(r, c)])
        for tab in (MUTATIONS, TAILLES):
            for c in (1, 5, 25): print("chance", c, [(n, "%.2f" % (100 * x)) for (n, _, _), x in zip(tab, p_table(tab, c))])
        return
    print("Enclumes :", [(i + 1, nombre(p), nombre(g)) for i, (p, g) in enumerate(E)])
    print("Marteaux :", [(i + 1, nombre(p), c) for i, (p, c) in enumerate(M)])
    print("Bases :", [(n, nombre(p)) for n, p in B]); print("Seuils :", [nombre(x) for x in SEUILS])
    for nom in PROFILS:
        res = [partie(nom, SEUILS, random.Random(i)) for i in range(40)]
        print("\n==", nom)
        print("  arrivées :", ", ".join("%s %s" % (ETAGES[k], heure(statistics.median(a.get(k, 43200) for a, _ in res))) for k in range(12)))
        j = [x for _, x in res]
        print("  plus long trou sans achat ni étage : %.1f min avant 10 min, %.1f min de 10 à 30 min" % tuple(statistics.median(x["trou"][i] for x in j) / 60 for i in (0, 1)))
        print("  prises : %d, dont vendues tout de suite (moins bonnes que la base) : %d %%" % (statistics.median(x["prises"] for x in j), 100 * statistics.median(x["faibles"] for x in j)))
        for pre, t in (("E", len(E)), ("M", len(M)), ("B", len(B))):
            print("  ", pre, ", ".join("%d: %s" % (n, heure(statistics.median(x["achats"].get(pre + str(n), 43200) for x in j))) for n in range(2, t + 1)))


if __name__ == "__main__": main()
