"""Génère les schémas pédagogiques en SVG et PNG, sans accès réseau."""

from html import escape
from pathlib import Path
import math

from PIL import Image, ImageDraw, ImageFont


OUT = Path(__file__).resolve().parent
INK = "#19324a"
MUTED = "#53677b"
TEAL = "#18837e"
BLUE = "#3565bd"
ORANGE = "#ae4e15"
PURPLE = "#7952ad"
LIGHT = "#e1f4ef"


class Figure:
    """Même géométrie pour les fichiers vectoriels et les aperçus raster."""

    def __init__(self, height, title, description):
        self.width, self.height = 1200, height
        self.im = Image.new("RGB", (self.width, height), "#f4f7fb")
        self.draw = ImageDraw.Draw(self.im)
        self.svg = [
            f'<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="{height}" '
            f'viewBox="0 0 1200 {height}" role="img" aria-labelledby="title desc">',
            f'<title id="title">{escape(title)}</title>',
            f'<desc id="desc">{escape(description)}</desc>',
            f'<rect width="1200" height="{height}" fill="#f4f7fb"/>',
        ]
        self.text(40, 28, title, 30, bold=True)
        self.text(40, 75, description, 17, MUTED)

    def text(self, x, y, value, size=20, color=INK, bold=False):
        path = "/usr/share/fonts/truetype/dejavu/DejaVuSans"
        font = ImageFont.truetype(path + ("-Bold.ttf" if bold else ".ttf"), size)
        self.draw.text((x, y), value, font=font, fill=color, anchor="lt")
        # SVG y is a baseline; PIL's lt is the top of the rendered glyph.
        bbox = font.getbbox(value)
        self.svg.append(
            f'<text x="{x}" y="{y + font.getmetrics()[0] - bbox[1]}" '
            f'font-family="DejaVu Sans, sans-serif" font-size="{size}" '
            f'font-weight="{"700" if bold else "400"}" fill="{color}">'
            f'{escape(value)}</text>'
        )

    def rect(self, x, y, w, h, fill="white", stroke="#d7e1eb", radius=14):
        self.draw.rounded_rectangle((x, y, x + w, y + h), radius, fill, stroke, 2)
        self.svg.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" '
            f'fill="{fill}" stroke="{stroke}" stroke-width="2"/>'
        )

    def line(self, x1, y1, x2, y2, color=MUTED, width=3):
        self.draw.line((x1, y1, x2, y2), color, width)
        self.svg.append(
            f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" '
            f'stroke="{color}" stroke-width="{width}"/>'
        )

    def arrow(self, x1, y1, x2, y2, color=MUTED):
        self.line(x1, y1, x2, y2, color)
        a = math.atan2(y2 - y1, x2 - x1)
        for delta in (-0.5, 0.5):
            self.line(x2, y2, x2 - 12 * math.cos(a + delta),
                      y2 - 12 * math.sin(a + delta), color)

    def section(self, x, y, label="", color=TEAL, w=66, h=42):
        bounds = (x - w / 2, y - h / 2, x + w / 2, y + h / 2)
        self.draw.ellipse(bounds, color, INK, 2)
        self.svg.append(
            f'<ellipse cx="{x}" cy="{y}" rx="{w / 2}" ry="{h / 2}" '
            f'fill="{color}" stroke="{INK}" stroke-width="2"/>'
        )
        if label:
            self.text(x - 13, y - 9, label, 16, "white", True)

    def chain(self, x, y, labels, colors=None, widths=None, spacing=72):
        centers = [x + i * spacing for i in range(len(labels))]
        if centers:
            self.line(centers[0], y, centers[-1], y)
        for i, (cx, label) in enumerate(zip(centers, labels)):
            self.section(cx, y, label, colors[i] if colors else TEAL,
                         widths[i] if widths else 66)

    def save(self, name):
        (OUT / f"{name}.svg").write_text("\n".join(self.svg + ["</svg>"]), encoding="utf-8")
        self.im.save(OUT / f"{name}.png")


def genes():
    f = Figure(480, "Du génome aux caractères visibles",
               "Exemple de lecture d'un segment génétique ; valeurs et formes illustratives.")
    f.rect(40, 130, 300, 270)
    f.text(60, 150, "INFORMATION HÉRITÉE", 18, TEAL, True)
    for i, text in enumerate(("Section S1", "Forme : ellipse", "Longueur : 60 unités",
                              "Largeur : 32 unités", "Couleur : turquoise")):
        f.text(60, 196 + i * 36, text, 19)
    f.arrow(355, 265, 415, 265)
    f.rect(430, 130, 300, 270)
    f.text(450, 150, "INTERPRÉTATION", 18, TEAL, True)
    f.section(580, 255, "S1", w=150, h=80)
    f.text(450, 335, "Une section est dessinée.", 18)
    f.arrow(745, 265, 805, 265)
    f.rect(820, 130, 340, 270)
    f.text(840, 150, "MORPHOLOGIE", 18, TEAL, True)
    f.chain(905, 255, ["S1", "S2", "S3"], widths=[80, 66, 54])
    f.text(840, 335, "Les sections sont assemblées.", 17)
    f.text(40, 438, "Le génome décrit le corps. La position et le déplacement restent hors du génome.", 19)
    f.save("genes-et-caracteres")


def branches():
    f = Figure(470, "D'une chenille à un corps ramifié",
               "Une structure arborescente est une piste d'encodage ; le format reste à décider.")
    for x, title in ((40, "UNE CHAÎNE"), (620, "DES RAMIFICATIONS")):
        f.rect(x, 130, 540, 270)
        f.text(x + 24, 152, title, 19, TEAL, True)
    f.chain(145, 265, ["S1", "S2", "S3", "S4"], spacing=100)
    f.text(64, 350, "Chaque section a au plus un enfant.", 19)
    for x1, y1, x2, y2 in ((710, 280, 820, 280), (820, 280, 940, 220),
                             (820, 280, 940, 320), (940, 220, 1060, 220)):
        f.line(x1, y1, x2, y2)
    for x, y, s in ((710, 280, "S1"), (820, 280, "S2"), (940, 220, "S3"),
                     (940, 320, "S4"), (1060, 220, "S5")):
        f.section(x, y, s, PURPLE if s in ("S4",) else TEAL)
    f.text(644, 350, "S2 porte deux sections enfants : S3 et S4.", 18)
    f.text(40, 430, "Les liaisons indiquent les attachements ; elles ne représentent pas des articulations animées.", 18)
    f.save("chaines-et-ramifications")


def mutations():
    f = Figure(790, "Mutations : changer une valeur ou la structure",
               "Chaque ligne part de la même créature. Les opérations sont indépendantes.")
    f.text(385, 125, "AVANT", 18, MUTED, True)
    f.text(835, 125, "APRÈS", 18, MUTED, True)
    rows = [("Valeur", "S2 s'allonge", 225), ("Ajout", "Nouvelle branche S4", 365),
            ("Suppression", "Retrait de S3", 505), ("Duplication", "Copie terminale S3'", 645)]
    for title, subtitle, y in rows:
        f.rect(40, y - 55, 1120, 120)
        f.text(60, y - 22, title, 22, INK, True)
        f.text(60, y + 13, subtitle, 16, MUTED)
        f.chain(350, y, ["S1", "S2", "S3"], spacing=78)
        f.arrow(575, y, 700, y)
        if title == "Valeur":
            f.chain(790, y, ["S1", "S2", "S3"], [TEAL, ORANGE, TEAL],
                    widths=[66, 100, 66], spacing=90)
        elif title == "Ajout":
            f.line(868, y + 12, 945, y - 32)
            f.chain(790, y + 12, ["S1", "S2", "S3"], spacing=78)
            f.section(945, y - 32, "S4", ORANGE)
        elif title == "Suppression":
            f.chain(790, y, ["S1", "S2"], spacing=78)
        else:
            f.chain(790, y, ["S1", "S2", "S3", "S3'"],
                    [TEAL, TEAL, TEAL, ORANGE], spacing=78)
    f.text(40, 744, "Orange : valeur modifiée ou section ajoutée. Les parents ne sont pas modifiés.", 19)
    f.save("mutations")


def crossing():
    f = Figure(620, "Croisement : hériter de deux parents",
               "Exemple sur des chaînes de longueurs différentes ; aucune mutation dans ce schéma.")
    f.rect(40, 130, 1120, 310)
    f.text(65, 183, "Parent A", 22, BLUE, True)
    f.text(65, 303, "Parent B", 22, ORANGE, True)
    for y, labels, color in ((200, ["A1", "A2", "A3", "A4"], BLUE),
                             (320, ["B1", "B2", "B3"], ORANGE)):
        for i, label in enumerate(labels):
            x = 290 + i * 150
            f.rect(x, y - 28, 110, 56, color, color, 10)
            f.text(x + 38, y - 10, label, 23, "white", True)
    # Coupe après A2 et après B1 ; la distance visuelle n'est pas un alignement.
    for x, y in ((570, 200), (420, 320)):
        f.line(x, y - 42, x, y + 42, INK, 3)
        f.text(x - 27, y + 48, "coupe", 16)
    f.text(900, 185, "Conserver A1 et A2", 18, BLUE, True)
    f.text(900, 305, "Conserver B2 et B3", 18, ORANGE, True)
    f.arrow(600, 450, 600, 485)
    f.text(65, 520, "Descendant", 22, INK, True)
    for i, (label, color) in enumerate((("A1", BLUE), ("A2", BLUE),
                                       ("B2", ORANGE), ("B3", ORANGE))):
        x = 290 + i * 150
        f.rect(x, 500, 110, 56, color, color, 10)
        f.text(x + 38, 518, label, 23, "white", True)
    f.text(40, 585, "Pour un corps ramifié, le remplacement d'un sous-arbre est une piste à évaluer.", 19)
    f.save("croisement")


def prototype():
    f = Figure(620, "Prototype : une section, trois caractères",
               "Encodage illustratif TT F RR GG BB ; croisement à un même indice, sans mutation.")
    f.rect(40, 125, 1120, 420)
    for x, label in ((300, "Taille"), (416, "Forme"), (520, "R"), (636, "G"), (752, "B")):
        f.text(x, 145, label, 17, MUTED, True)
    rows = [("Parent A", "3C118837E", 225, BLUE, "#18837e"),
            ("Parent B", "502E07040", 345, ORANGE, "#e07040"),
            ("Descendant", "3C1187040", 465, TEAL, "#187040")]
    for name, genome, y, color, rgb in rows:
        f.text(65, y - 10, name, 23, color, True)
        for i, char in enumerate(genome):
            inherited = BLUE if i < 5 else ORANGE
            cell_color = inherited if name == "Descendant" else color
            f.rect(300 + i * 58, y - 25, 50, 50, cell_color, cell_color, 7)
            f.text(317 + i * 58, y - 10, char, 23, "white", True)
        f.rect(950, y - 24, 45, 45, rgb, rgb, 10)
        f.text(1010, y - 9, rgb.upper(), 19)
        if name != "Descendant":
            f.line(586, y - 37, 586, y + 37, INK)
            f.text(557, y + 43, "coupe", 16)
    f.text(300, 510, "Début de A + fin de B : 3C118 + 7040", 20, INK, True)
    f.text(40, 570, "Le descendant conserve la taille et la forme de A ; sa couleur RGB est recombinée.", 19)
    f.save("prototype-une-section")


def cycle():
    f = Figure(540, "Une évolution guidée par l'utilisateur",
               "La sélection favorise des formes ; croisement et mutations produisent les descendants.")
    steps = [(40, "1. Population", "Observer les différences"),
             (425, "2. Sélection", "Choisir les parents"),
             (810, "3. Croisement", "Combiner leurs génomes")]
    for x, title, sub in steps:
        f.rect(x, 135, 350, 125)
        f.text(x + 20, 158, title, 24, TEAL, True)
        f.text(x + 20, 209, sub, 19)
    f.arrow(395, 198, 420, 198)
    f.arrow(780, 198, 805, 198)
    f.arrow(985, 270, 985, 325)
    f.rect(810, 335, 350, 125)
    f.text(830, 358, "4. Mutations", 24, PURPLE, True)
    f.text(830, 409, "Introduire des variations", 19)
    f.arrow(805, 398, 780, 398)
    f.rect(425, 335, 350, 125)
    f.text(445, 358, "5. Génération suivante", 23, TEAL, True)
    f.text(445, 409, "Afficher les descendants", 19)
    f.arrow(420, 398, 215, 398)
    f.arrow(215, 398, 215, 270)
    f.text(40, 495, "Cycle proposé ; la taille de population et le remplacement des parents restent à préciser.", 19)
    f.save("cycle-evolution")


if __name__ == "__main__":
    for generate in (genes, branches, mutations, crossing, cycle, prototype):
        generate()
    print("6 illustrations générées en SVG et PNG.")
