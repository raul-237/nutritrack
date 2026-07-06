# -*- coding: utf-8 -*-
"""Génère le rapport NutriTrack au format Word (.docx)."""

from docx import Document
from docx.shared import Pt, Cm, RGBColor, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.section import WD_SECTION
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import copy

GREEN = RGBColor(0x1A, 0x7A, 0x5A)
DARK  = RGBColor(0x1A, 0x3A, 0x4A)
GRAY  = RGBColor(0x55, 0x55, 0x55)

doc = Document()

# ───────────────────────────── Styles globaux ─────────────────────────────
normal = doc.styles['Normal']
normal.font.name = 'Calibri'
normal.font.size = Pt(11)
normal.paragraph_format.space_after = Pt(8)
normal.paragraph_format.line_spacing = 1.3
normal.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY

for lvl, size, color in [(1, 18, DARK), (2, 14, DARK), (3, 12, GREEN)]:
    st = doc.styles[f'Heading {lvl}']
    st.font.name = 'Calibri'
    st.font.size = Pt(size)
    st.font.bold = True
    st.font.color.rgb = color
    st.paragraph_format.space_before = Pt(16 if lvl == 1 else 10)
    st.paragraph_format.space_after = Pt(8)
    st.paragraph_format.keep_with_next = True
    if lvl == 1:
        st.paragraph_format.page_break_before = True

# Section/page setup (A4)
sec = doc.sections[0]
sec.page_height, sec.page_width = Cm(29.7), Cm(21.0)
sec.top_margin = sec.bottom_margin = Cm(2.2)
sec.left_margin = sec.right_margin = Cm(2.3)

# ───────────────────────────── Helpers ─────────────────────────────

def set_cell_shading(cell, hex_color):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), hex_color)
    tcPr.append(shd)

def set_cell_text(cell, text, bold=False, color=None, size=10, align=None):
    cell.text = ''
    p = cell.paragraphs[0]
    if align:
        p.alignment = align
    r = p.add_run(text)
    r.bold = bold
    r.font.size = Pt(size)
    if color:
        r.font.color.rgb = color

def add_table(doc, headers, rows, widths=None, header_fill='1A3A4A'):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = 'Table Grid'
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, h in enumerate(headers):
        cell = t.rows[0].cells[i]
        set_cell_text(cell, h, bold=True, color=RGBColor(0xFF, 0xFF, 0xFF), size=10)
        set_cell_shading(cell, header_fill)
    for row in rows:
        cells = t.add_row().cells
        for i, val in enumerate(row):
            set_cell_text(cells[i], str(val), size=9.5)
    doc.add_paragraph().paragraph_format.space_after = Pt(4)
    return t

def add_caption(doc, num, title, kind='Figure'):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run(f'{kind} {num} — {title}')
    r.italic = True
    r.font.size = Pt(9.5)
    r.font.color.rgb = GRAY
    p.paragraph_format.space_after = Pt(6)

def add_bullets(doc, items, numbered=False):
    style = 'List Number' if numbered else 'List Bullet'
    for it in items:
        p = doc.add_paragraph(it, style=style)
        p.paragraph_format.space_after = Pt(4)
        p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY

def add_code(doc, code_text):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(10)
    p.paragraph_format.space_before = Pt(4)
    pPr = p._p.get_or_add_pPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear'); shd.set(qn('w:color'), 'auto'); shd.set(qn('w:fill'), '0D1B2A')
    pPr.append(shd)
    for i, line in enumerate(code_text.strip('\n').split('\n')):
        if i > 0:
            p.add_run().add_break()
        r = p.add_run(line if line else ' ')
        r.font.name = 'Consolas'
        r.font.size = Pt(8.5)
        r.font.color.rgb = RGBColor(0xA8, 0xD8, 0xB9)

def add_box(doc, title, text, fill='E8FAF4', border='3FD9A0'):
    p = doc.add_paragraph()
    pPr = p._p.get_or_add_pPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear'); shd.set(qn('w:color'), 'auto'); shd.set(qn('w:fill'), fill)
    pPr.append(shd)
    pBdr = OxmlElement('w:pBdr')
    left = OxmlElement('w:left')
    left.set(qn('w:val'), 'single'); left.set(qn('w:sz'), '24'); left.set(qn('w:space'), '4'); left.set(qn('w:color'), border)
    pBdr.append(left)
    pPr.append(pBdr)
    p.paragraph_format.left_indent = Cm(0.3)
    p.paragraph_format.space_after = Pt(10)
    r1 = p.add_run(title + '\n')
    r1.bold = True
    r1.font.size = Pt(10.5)
    r1.font.color.rgb = GREEN
    r2 = p.add_run(text)
    r2.font.size = Pt(10)

def H1(text):
    doc.add_heading(text, level=1)

def H2(text):
    doc.add_heading(text, level=2)

def H3(text):
    doc.add_heading(text, level=3)

def P(text, justify=True):
    p = doc.add_paragraph(text)
    if not justify:
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    return p

def page_break():
    doc.add_page_break()

print("Setup OK — building document...")

# ═══════════════════════════════════════════════ COVER PAGE ═══════════════════════════════════════════════
def add_centered(text, size=11, bold=False, color=None, space_after=4, space_before=0, italic=False):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.space_before = Pt(space_before)
    r = p.add_run(text)
    r.bold = bold
    r.italic = italic
    r.font.size = Pt(size)
    if color:
        r.font.color.rgb = color
    return p

for _ in range(2):
    doc.add_paragraph()
add_centered('ISTC', size=16, bold=True, color=DARK)
add_centered('INSTITUT SUPÉRIEUR DE TECHNOLOGIE ET DU COMMERCE', size=11, bold=True, color=DARK)
add_centered('IFPT — Institut de Formation Professionnelle et Technique', size=10, color=GRAY, space_after=30)

add_centered('🥗', size=36, space_after=6)
add_centered('NutriTrack', size=30, bold=True, color=GREEN, space_after=2)
add_centered('Application mobile de suivi nutritionnel personnalisé', size=12, color=GRAY, space_after=30)

add_centered('RAPPORT DE PROJET DE FIN DE FORMATION', size=14, bold=True, color=DARK, space_after=4)
add_centered("Présenté en vue de l'obtention du Certificat de Formation au Framework Flutter", size=10.5, italic=True, space_after=30)

tbl = doc.add_table(rows=5, cols=2)
tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
tbl.autofit = False
info = [
    ('Étudiant', 'TAKAM PIETANKO RAOUL JUNIOR'),
    ('Formation', 'Développement Mobile — Framework Flutter'),
    ('Encadreur', "[NOM DE L'ENCADREUR]"),
    ('Année académique', '2025 — 2026'),
    ('Niveau', 'Licence 3 — Génie Logiciel'),
]
for i, (k, v) in enumerate(info):
    set_cell_text(tbl.rows[i].cells[0], k, bold=True, color=GREEN, size=10.5)
    set_cell_text(tbl.rows[i].cells[1], v, size=10.5)
    tbl.rows[i].cells[0].width = Cm(4.5)
    tbl.rows[i].cells[1].width = Cm(9)
for row in tbl.rows:
    for cell in row.cells:
        set_cell_shading(cell, 'F8F9FA')
doc.add_paragraph()
add_centered('Année de formation 2025 – 2026', size=12, bold=True, color=DARK, space_before=20)

# ═══════════════════════════════════════════════ FRONT MATTER ═══════════════════════════════════════════════
H1('Dédicace')
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(60)
r = p.add_run("Je dédie ce travail à ma famille, pour son soutien indéfectible durant tout mon parcours "
              "académique, ainsi qu'à toute personne ayant cru en ma capacité à mener ce projet à son terme.")
r.italic = True

H1('Remerciements')
P("Je tiens à exprimer ma profonde gratitude à l'ensemble du corps administratif et pédagogique de l'ISTC et "
  "de l'IFPT pour la qualité de la formation dispensée et l'encadrement apporté tout au long de ce cursus en "
  "développement mobile.")
P("Mes remerciements s'adressent particulièrement à mon encadreur, [NOM DE L'ENCADREUR], pour sa disponibilité, "
  "ses conseils techniques avisés et son accompagnement constant dans la réalisation de ce projet.")
P("Je remercie également l'ensemble des formateurs qui ont contribué à ma maîtrise du framework Flutter et des "
  "technologies associées (Firebase, Dart, gestion d'état réactive), ainsi que mes camarades de promotion pour "
  "les échanges enrichissants tout au long de cette formation.")
P("Enfin, je remercie ma famille et mes proches pour leur soutien moral et matériel sans lequel ce travail "
  "n'aurait pu être mené à bien.")

H1('Résumé')
P("Le présent rapport décrit la conception et la réalisation de NutriTrack, une application mobile de suivi "
  "nutritionnel développée avec le framework Flutter et le backend Firebase (Authentication, Cloud Firestore). "
  "L'application permet à un utilisateur de renseigner son profil biométrique, d'obtenir un objectif calorique "
  "personnalisé calculé selon la formule de Mifflin-St Jeor, d'enregistrer ses repas quotidiens à partir d'une "
  "base d'aliments incluant des produits locaux d'Afrique Centrale, de visualiser son évolution nutritionnelle "
  "sur des graphiques interactifs, de recevoir des rappels intelligents programmés et d'être alerté en cas de "
  "déséquilibre alimentaire détecté par un module d'analyse des risques sanitaires.")
P("Ce document présente successivement le contexte et la problématique ayant motivé le projet, l'étude de "
  "l'existant et la spécification des besoins, la conception architecturale et la modélisation du système, les "
  "choix technologiques opérés, le détail de l'implémentation des modules fonctionnels, les interfaces de "
  "programmation (API) exploitées, la structure de la base de données NoSQL retenue, ainsi que la stratégie de "
  "test mise en œuvre pour valider le bon fonctionnement de l'application.")
p = doc.add_paragraph()
r = p.add_run('Mots-clés : ')
r.bold = True
p.add_run('Flutter, Dart, Firebase, Firestore, nutrition, application mobile, NoSQL, suivi calorique, '
          'notifications programmées, internationalisation.')

# ── Table of Contents (real Word TOC field) ──
H1('Table des Matières')
add_box(doc, 'Note', "Cette table des matières est un champ automatique Word. Pour générer les numéros de "
        "page, faites un clic droit sur la zone ci-dessous puis sélectionnez « Mettre à jour les champs », "
        "ou appuyez sur Ctrl+A puis F9 dans l'ensemble du document.", fill='FFF7E6', border='F09058')

def insert_toc(paragraph):
    run = paragraph.add_run()
    fldChar = OxmlElement('w:fldChar')
    fldChar.set(qn('w:fldCharType'), 'begin')
    instrText = OxmlElement('w:instrText')
    instrText.set(qn('xml:space'), 'preserve')
    instrText.text = 'TOC \\o "1-3" \\h \\z \\u'
    fldChar2 = OxmlElement('w:fldChar')
    fldChar2.set(qn('w:fldCharType'), 'separate')
    fldText = OxmlElement('w:t')
    fldText.text = "Table des matières — appuyez sur F9 pour mettre à jour."
    fldChar3 = OxmlElement('w:fldChar')
    fldChar3.set(qn('w:fldCharType'), 'end')

    r_element = run._r
    r_element.append(fldChar)
    r_element.append(instrText)
    r_element.append(fldChar2)
    r_element.append(fldText)
    r_element.append(fldChar3)

toc_p = doc.add_paragraph()
insert_toc(toc_p)

H1('Liste des Figures')
add_table(doc, ['N°', 'Titre'], [
    ('1.1', 'Diagramme de Gantt prévisionnel du projet'),
    ('2.1', 'Tableau comparatif des solutions existantes'),
    ('2.2', "Diagramme de cas d'utilisation général"),
    ('3.1', "Architecture en couches de l'application"),
    ('3.2', 'Diagramme de classes simplifié (modèles de données)'),
    ('3.3', 'Diagramme de séquence — Authentification'),
    ('3.4', "Diagramme de séquence — Enregistrement d'un repas"),
    ('3.5', 'Diagramme de séquence — Cycle de notifications'),
    ('3.6', 'Schéma de la base de données Firestore'),
    ('4.1', 'Cycle de notifications par créneau repas'),
    ('4.2', 'Schéma des identifiants de notifications'),
])

H1('Liste des Tableaux')
add_table(doc, ['N°', 'Titre'], [
    ('2.1', 'Comparatif fonctionnel des applications existantes'),
    ('2.2', 'Liste des acteurs du système'),
    ('2.3', 'Besoins fonctionnels par module'),
    ('3.1', 'Dépendances techniques principales (pubspec.yaml)'),
    ('3.2', 'Structure de la collection users'),
    ('3.3', 'Structure de la collection meals'),
    ('4.1', 'Pages et niveaux de complexité'),
    ('4.2', 'Services développés'),
    ('4.3', 'Conditions de risques sanitaires détectées'),
    ('5.1', 'Cas de tests fonctionnels et résultats'),
])

H1('Liste des Abréviations')
add_table(doc, ['Abréviation', 'Signification'], [
    ('API', "Application Programming Interface (Interface de Programmation Applicative)"),
    ('BMR', 'Basal Metabolic Rate (Métabolisme de Base)'),
    ('TDEE', 'Total Daily Energy Expenditure (Dépense Énergétique Totale Journalière)'),
    ('UML', 'Unified Modeling Language (Langage de Modélisation Unifié)'),
    ('NoSQL', 'Not Only SQL — base de données non-relationnelle'),
    ('UI/UX', 'User Interface / User Experience'),
    ('JSON', 'JavaScript Object Notation'),
    ('JWT', 'JSON Web Token'),
    ('SDK', 'Software Development Kit'),
    ('CRUD', 'Create, Read, Update, Delete'),
    ('RTL', "Right To Left (sens d'écriture droite-à-gauche)"),
    ('FAB', 'Floating Action Button'),
    ('kcal', 'Kilocalorie'),
    ('i18n', 'Internationalisation'),
])

# ═══════════════════════════════════════════════ INTRODUCTION ═══════════════════════════════════════════════
H1('Introduction Générale')
P("L'alimentation constitue l'un des déterminants majeurs de la santé humaine. Une mauvaise gestion des apports "
  "nutritionnels quotidiens — qu'il s'agisse d'excès calorique, de déséquilibre entre macronutriments ou de "
  "carences spécifiques — figure parmi les principales causes de maladies chroniques telles que l'obésité, le "
  "diabète de type 2, l'hypertension artérielle ou les pathologies cardiovasculaires. Dans un contexte où les "
  "habitudes alimentaires évoluent rapidement, en particulier en milieu urbain africain, disposer d'un outil "
  "numérique accessible permettant de suivre et de comprendre sa consommation alimentaire au quotidien représente "
  "un enjeu de santé publique autant qu'une opportunité technologique.")
P("C'est dans cette optique que s'inscrit le projet NutriTrack, une application mobile de suivi nutritionnel "
  "développée dans le cadre de notre formation au framework Flutter, en vue de l'obtention du certificat de fin "
  "de formation délivré conjointement par l'ISTC et l'IFPT. Le cahier des charges initial du projet, fourni sous "
  "forme de spécification (document Projet2_Suivi_Nutritionnel.pdf), suggérait une réalisation reposant sur les "
  "technologies web classiques (HTML/CSS/Bootstrap). Après analyse des besoins — portabilité, expérience "
  "utilisateur fluide, fonctionnement hors-ligne partiel, notifications natives — le choix s'est porté sur une "
  "application mobile multiplateforme développée avec Flutter, accompagnée d'un backend Cloud (Firebase), jugée "
  "plus adaptée aux contraintes réelles d'usage d'un public mobile.")
P("Le présent rapport a pour objectif de documenter de manière exhaustive l'ensemble du processus ayant conduit "
  "à la réalisation de cette application : de l'analyse du problème et de la définition des besoins, jusqu'à "
  "l'implémentation technique détaillée, en passant par la conception architecturale, la modélisation du système "
  "et la validation par les tests. Il se structure en cinq chapitres :")
add_bullets(doc, [
    "Le Chapitre 1 présente le cadre général du projet : contexte, problématique, objectifs et méthodologie de "
    "travail adoptée ;",
    "Le Chapitre 2 dresse un état de l'art des solutions existantes, en dégage les limites pour notre contexte "
    "d'usage, et formalise le cahier des charges fonctionnel et non-fonctionnel de NutriTrack ;",
    "Le Chapitre 3 détaille la conception du système : choix technologiques justifiés, architecture logicielle, "
    "modélisation UML et conception de la base de données ;",
    "Le Chapitre 4 décrit en détail l'implémentation réalisée, les interfaces de programmation (API) mobilisées, "
    "les algorithmes développés et les difficultés rencontrées ;",
    "Le Chapitre 5 présente la stratégie de validation retenue ainsi que les résultats des tests effectués sur "
    "l'application.",
])
P("Le document se conclut par un bilan global du projet, une ouverture sur les perspectives d'évolution "
  "envisagées, ainsi que les références bibliographiques et techniques ayant servi de support à la réalisation.")

# ═══════════════════════════════════════════════ CHAPITRE 1 ═══════════════════════════════════════════════
H1('Chapitre 1 — Cadre Général du Projet')

H2('1.1 Contexte Général')
P("Dans le cadre de notre cursus de formation en développement mobile, axé principalement sur la maîtrise du "
  "framework Flutter de Google, il nous a été demandé de réaliser un projet applicatif complet, depuis l'analyse "
  "des besoins jusqu'au déploiement, afin de démontrer notre capacité à concevoir et livrer une solution "
  "logicielle fonctionnelle et soutenable techniquement.")
P("Le thème retenu, le suivi nutritionnel, répond à une problématique concrète et universelle : la difficulté "
  "pour un individu de connaître précisément la composition nutritionnelle de son alimentation quotidienne, et "
  "donc d'ajuster ses habitudes alimentaires en fonction de ses objectifs personnels (perte de poids, prise de "
  "masse musculaire, maintien d'un poids stable, gestion d'une pathologie alimentaire). Ce thème présente "
  "l'avantage de mobiliser un grand nombre de compétences techniques transversales : gestion d'état, persistance "
  "de données, authentification, traitement de dates et de notifications programmées, internationalisation, "
  "visualisation de données, et conception d'algorithmes métier (calcul de besoins caloriques, scoring "
  "nutritionnel).")
P("Le projet a été mené en autonomie, avec un accompagnement régulier de l'encadreur pédagogique, sur une "
  "période s'étalant sur plusieurs semaines, incluant des itérations de correction et d'amélioration continue "
  "suite aux retours utilisateurs simulés et à l'auto-évaluation du fonctionnement réel de l'application.")

H2('1.2 Présentation du Problème')
P("Le constat de départ ayant motivé ce projet peut se résumer ainsi : la majorité des individus n'ont qu'une "
  "connaissance approximative, voire erronée, de la composition nutritionnelle réelle de leur alimentation. Ce "
  "manque de visibilité a plusieurs origines :")
add_bullets(doc, [
    "L'absence d'habitude de calcul ou d'estimation des calories et macronutriments consommés au quotidien ;",
    "La difficulté à évaluer la composition nutritionnelle des plats traditionnels et locaux (peu ou pas "
    "référencés dans les bases de données nutritionnelles internationales) ;",
    "Le manque d'outils numériques accessibles, gratuits, et adaptés aux réalités alimentaires locales "
    "(Afrique Centrale) ;",
    "La difficulté à maintenir une discipline de suivi sur la durée, en l'absence de rappels ou "
    "d'accompagnement automatisé ;",
    "L'absence de retour immédiat sur les conséquences sanitaires potentielles d'une alimentation déséquilibrée.",
])
P("Cette absence de suivi nutritionnel structuré contribue, à l'échelle individuelle, à l'apparition ou à "
  "l'aggravation de déséquilibres alimentaires pouvant déboucher, à terme, sur des pathologies telles que le "
  "surpoids, l'obésité, le diabète de type 2 ou les maladies cardiovasculaires — un enjeu de santé publique de "
  "plus en plus prégnant dans les contextes urbains africains où les habitudes alimentaires se transforment "
  "rapidement sous l'effet de l'urbanisation et de l'évolution des modes de vie.")

H2('1.3 Problématique')
P("De ce constat découle la problématique centrale de notre projet, que nous pouvons formuler comme suit :")
add_box(doc, 'Question principale',
        "Comment concevoir et développer une application mobile capable d'aider un utilisateur à suivre, "
        "comprendre et améliorer son comportement alimentaire au quotidien, de manière personnalisée, "
        "accessible et adaptée à son contexte alimentaire local, tout en l'alertant de façon fiable en cas de "
        "déséquilibre nutritionnel ?", fill='E8F5FF', border='4A90D9')
P("Cette problématique générale se décline en plusieurs sous-questions opérationnelles ayant guidé les choix "
  "de conception :")
add_bullets(doc, [
    "Comment déterminer de façon fiable et individualisée le besoin calorique et nutritionnel d'un utilisateur "
    "à partir de ses données biométriques ?",
    "Comment permettre l'enregistrement rapide et intuitif des repas, y compris à partir d'aliments locaux peu "
    "documentés dans les bases internationales ?",
    "Comment détecter automatiquement un déséquilibre nutritionnel sans générer de fausses alertes (notamment "
    "lorsque la journée de saisie est incomplète) ?",
    "Comment maintenir l'engagement de l'utilisateur sur la durée via un système de rappels qui informe sans "
    "être intrusif ?",
    "Comment garantir l'accessibilité de l'application à un public multilingue, dans un contexte international "
    "et multiculturel ?",
])

H2('1.4 Objectifs du Projet')
H3('1.4.1 Objectif Général')
P("L'objectif général du projet est de concevoir, développer et valider une application mobile complète de "
  "suivi nutritionnel, dénommée NutriTrack, exploitant le framework Flutter pour le développement multiplateforme "
  "(Android, Windows) et la plateforme Firebase pour la gestion des données et de l'authentification, dans le "
  "respect des bonnes pratiques de génie logiciel.")
H3('1.4.2 Objectifs Spécifiques')
add_bullets(doc, [
    "Mettre en place un système d'authentification sécurisé et multi-modal (email/mot de passe, Google, "
    "téléphone) ;",
    "Concevoir un module de calcul personnalisé du besoin énergétique journalier basé sur des formules "
    "scientifiquement reconnues (Mifflin-St Jeor) ;",
    "Développer un module d'enregistrement de repas permettant la recherche et la sélection d'aliments, avec "
    "calcul automatique des valeurs nutritionnelles ;",
    "Implémenter un tableau de bord affichant en temps réel l'état nutritionnel journalier de l'utilisateur ;",
    "Développer un module d'analyse des risques sanitaires capable de détecter les déséquilibres alimentaires "
    "significatifs, avec des garde-fous évitant les fausses alertes ;",
    "Concevoir un système de génération de plans alimentaires personnalisés adaptés à l'objectif de "
    "l'utilisateur (perte de poids, prise de masse, maintien) ;",
    "Mettre en place un système de notifications intelligentes et programmées accompagnant l'utilisateur à "
    "chaque créneau de repas ;",
    "Rendre l'application accessible en huit langues afin de répondre à une audience internationale ;",
    "Fournir des outils de visualisation (graphiques, historique) permettant à l'utilisateur de suivre son "
    "évolution sur le moyen terme.",
], numbered=True)

H2('1.5 Méthodologie de Travail')
P("La réalisation du projet a suivi une démarche itérative et incrémentale, inspirée des principes agiles, plus "
  "adaptée à un développement individuel évolutif qu'un cycle en cascade strict. Chaque fonctionnalité a été "
  "développée, testée manuellement, puis affinée sur la base de constats d'usage réels (par exemple, la "
  "détection d'une incohérence entre les recommandations alimentaires et l'analyse des risques sanitaires a "
  "donné lieu à une itération corrective dédiée).")
P("Les grandes étapes méthodologiques suivies sont les suivantes :")
add_bullets(doc, [
    "Analyse — étude du cahier des charges initial, analyse des besoins, étude de l'existant ;",
    "Conception — choix technologiques, modélisation des données, architecture logicielle ;",
    "Implémentation — développement progressif des modules, du socle (authentification, navigation) vers les "
    "fonctionnalités avancées (notifications, analyse de risques) ;",
    "Test et correction — vérification manuelle de chaque fonctionnalité, analyse statique du code "
    "(flutter analyze), corrections itératives ;",
    "Documentation — rédaction du présent rapport en parallèle de la finalisation du projet.",
], numbered=True)

H2('1.6 Planning Prévisionnel')
add_caption(doc, '1.1', 'Diagramme de Gantt prévisionnel du projet (durée totale : 10 semaines)')
add_table(doc, ['Phase', 'Semaine(s)', 'Livrables'], [
    ("Analyse des besoins et étude de l'existant", 'S1 – S2', 'Cahier des charges, spécification fonctionnelle'),
    ('Conception architecturale et modélisation', 'S2 – S3', 'Schéma BD, diagrammes UML, maquettes'),
    ('Mise en place du socle technique', 'S3 – S4', 'Auth, navigation, thème, i18n'),
    ('Développement du module Repas et Dashboard', 'S4 – S6', 'AddMeal, Dashboard, MealSummary'),
    ('Développement Journal et Plan alimentaire', 'S6 – S7', 'Journal, MealPlanService'),
    ('Notifications et analyse des risques', 'S7 – S8', 'NotificationService, HealthRiskService'),
    ('Corrections, tests, optimisation', 'S9', 'Corrections de bugs, cohérence fonctionnelle'),
    ('Rédaction du rapport et préparation de la soutenance', 'S10', 'Rapport final, support de présentation'),
])

# ═══════════════════════════════════════════════ CHAPITRE 2 ═══════════════════════════════════════════════
H1("Chapitre 2 — Étude de l'Existant et Spécification des Besoins")

H2('2.1 Étude des Solutions Existantes')
P("Avant d'entamer la conception de NutriTrack, une étude des applications de suivi nutritionnel existantes sur "
  "le marché a été menée afin d'identifier les fonctionnalités standards du domaine, ainsi que les limites "
  "pouvant constituer des opportunités de différenciation. Quatre applications de référence ont été analysées :")

H3('2.1.1 MyFitnessPal')
P("Application leader du marché, MyFitnessPal propose une base de données alimentaire considérable (plusieurs "
  "millions d'aliments), un scanner de code-barres, ainsi qu'une intégration avec des objets connectés (montres, "
  "balances). Cependant, l'essentiel des fonctionnalités avancées (rapports détaillés, objectifs personnalisés "
  "en macronutriments) est réservé à un abonnement payant (MyFitnessPal Premium), et la base alimentaire reste "
  "largement centrée sur les produits occidentaux et industriels.")

H3('2.1.2 Yazio')
P("Yazio propose une expérience utilisateur soignée et des plans nutritionnels structurés. Elle souffre toutefois "
  "des mêmes limites que MyFitnessPal concernant la représentativité des aliments locaux africains, et la "
  "majorité des fonctionnalités de génération de plan alimentaire sont également payantes.")

H3('2.1.3 Cronometer')
P("Orientée vers un public plus exigeant en matière de précision nutritionnelle (micronutriments, vitamines), "
  "Cronometer dispose d'une interface moins accessible pour un public non-initié et ne propose pas de "
  "fonctionnalités de génération automatique de plan alimentaire personnalisé.")

H3('2.1.4 Lifesum')
P("Lifesum mise sur la gamification et le coaching nutritionnel. Comme les solutions précédentes, elle reste "
  "payante pour la majorité de ses fonctionnalités avancées et ne propose aucune adaptation aux habitudes "
  "alimentaires d'Afrique Centrale.")

add_caption(doc, '2.1', 'Comparatif fonctionnel des solutions existantes', kind='Tableau')
add_table(doc, ['Critère', 'MyFitnessPal', 'Yazio', 'Cronometer', 'Lifesum', 'NutriTrack'], [
    ('Gratuité complète', 'Non', 'Non', 'Partielle', 'Non', 'Oui'),
    ('Aliments locaux Afrique Centrale', 'Non', 'Non', 'Non', 'Non', 'Oui'),
    ('Plan alimentaire personnalisé inclus', 'Payant', 'Payant', 'Non', 'Payant', 'Oui (gratuit)'),
    ('Détection de risques sanitaires', 'Non', 'Non', 'Non', 'Limitée', 'Oui'),
    ('Notifications de rappel par repas', 'Basique', 'Basique', 'Non', 'Basique', 'Cycle intelligent'),
    ('Nombre de langues', '~20', '~15', '~5', '~10', '8'),
    ('Multiplateforme (mobile + desktop)', 'Mobile only', 'Mobile only', 'Mobile only', 'Mobile only', 'Android + Windows'),
])

H2("2.2 Critique de l'Existant")
P("De l'étude précédente se dégagent quatre limites structurelles majeures, communes à l'ensemble des solutions "
  "du marché analysées :")
add_bullets(doc, [
    "Modèle économique payant — les fonctionnalités les plus utiles (plans personnalisés, rapports détaillés) "
    "sont systématiquement verrouillées derrière un abonnement, freinant l'adoption par un public à pouvoir "
    "d'achat limité ;",
    "Absence de représentativité alimentaire locale — aucune des solutions étudiées ne référence de façon "
    "satisfaisante les aliments traditionnels d'Afrique Centrale (ndolé, njama-njama, okok, fufu, plantain, "
    "igname...), rendant le suivi nutritionnel imprécis voire impossible pour ce public ;",
    "Absence de détection active de risques sanitaires — les applications se limitent à afficher des chiffres "
    "bruts (calories, macros) sans interpréter ces données pour alerter activement l'utilisateur sur des "
    "risques de santé identifiables ;",
    "Notifications peu intelligentes — les rappels proposés sont génériques (heure fixe, sans lien avec le "
    "comportement réel de l'utilisateur) et ne s'adaptent pas dynamiquement à l'enregistrement effectif des "
    "repas.",
], numbered=True)

H2('2.3 Solution Proposée')
P("NutriTrack se positionne comme une réponse directe à ces quatre limites. L'application propose l'intégralité "
  "de ses fonctionnalités gratuitement, intègre une base de données d'aliments incluant des produits locaux "
  "d'Afrique Centrale, embarque un moteur d'analyse des risques sanitaires capable de croiser les apports "
  "caloriques et macronutritionnels avec des seuils médicalement documentés, et propose un cycle de "
  "notifications intelligent qui s'adapte au comportement réel de l'utilisateur (annulation et reprogrammation "
  "automatique des rappels dès qu'un repas est enregistré).")
P("Par ailleurs, NutriTrack a été conçue pour être accessible en huit langues (français, anglais, espagnol, "
  "allemand, chinois, arabe, italien, portugais), avec support de l'écriture droite-à-gauche pour l'arabe, afin "
  "de répondre à un public international diversifié, conformément aux exigences d'accessibilité linguistique "
  "modernes.")

H2('2.4 Identification des Acteurs')
add_caption(doc, '2.2', 'Acteurs du système et leurs interactions', kind='Tableau')
add_table(doc, ['Acteur', 'Description', 'Interactions principales'], [
    ('Utilisateur (principal)', 'Personne souhaitant suivre son alimentation',
     "S'inscrit, se connecte, configure son profil, enregistre ses repas, consulte son journal et son plan, "
     "gère ses notifications"),
    ("Système d'authentification (Firebase Auth)", 'Acteur secondaire technique', 'Valide les identifiants, gère les sessions'),
    ('Base de données (Cloud Firestore)', 'Acteur secondaire technique', 'Persiste et restitue les données utilisateur, repas, aliments'),
    ('Système de notifications (OS Android/Windows)', 'Acteur secondaire technique', 'Déclenche les notifications programmées localement'),
])

H2('2.5 Spécification des Besoins Fonctionnels')
add_caption(doc, '2.3', 'Besoins fonctionnels classés par module', kind='Tableau')

H3('2.5.1 Module Authentification et Profil')
add_table(doc, ['Réf.', 'Besoin fonctionnel'], [
    ('BF-01', "L'utilisateur doit pouvoir créer un compte via email/mot de passe, Google, ou numéro de téléphone (OTP)"),
    ('BF-02', "L'utilisateur doit pouvoir se connecter et se déconnecter de son compte"),
    ('BF-03', "L'utilisateur doit renseigner ses données biométriques (âge, sexe, poids, taille, niveau d'activité, objectif)"),
    ('BF-04', 'Le système doit calculer automatiquement le besoin calorique et les cibles de macronutriments'),
    ('BF-05', "L'utilisateur doit pouvoir modifier ses informations de profil à tout moment"),
])

H3('2.5.2 Module Repas')
add_table(doc, ['Réf.', 'Besoin fonctionnel'], [
    ('BF-06', 'Le système doit proposer automatiquement le créneau repas pertinent selon l\'heure courante'),
    ('BF-07', "L'utilisateur doit pouvoir rechercher un aliment et l'ajouter à son repas avec une quantité en grammes"),
    ('BF-08', 'Le système doit calculer automatiquement les calories et macronutriments du repas'),
    ('BF-09', 'Le système doit attribuer un score de santé au repas (équilibré / à surveiller / déséquilibré)'),
    ('BF-10', "L'utilisateur doit pouvoir supprimer un repas déjà enregistré, après confirmation"),
])

H3('2.5.3 Module Dashboard et Journal')
add_table(doc, ['Réf.', 'Besoin fonctionnel'], [
    ('BF-11', 'Le système doit afficher en temps réel le bilan nutritionnel de la journée en cours'),
    ('BF-12', "L'utilisateur doit pouvoir consulter l'historique de ses 7 et 30 derniers jours sous forme de graphiques"),
    ('BF-13', "Le système doit calculer des statistiques d'adhérence à l'objectif sur la période sélectionnée"),
])

H3('2.5.4 Module Plan Alimentaire et Notifications')
add_table(doc, ['Réf.', 'Besoin fonctionnel'], [
    ('BF-14', "Le système doit générer un plan alimentaire journalier personnalisé selon l'objectif de l'utilisateur"),
    ('BF-15', "L'utilisateur doit pouvoir activer/désactiver les notifications de rappel de repas"),
    ('BF-16', 'Le système doit envoyer un rappel 30 minutes avant chaque créneau repas, puis à l\'heure du repas'),
    ('BF-17', "Le système doit envoyer des check-ins répétés jusqu'à l'enregistrement effectif du repas"),
    ('BF-18', 'Le système doit annuler et reprogrammer automatiquement les check-ins dès qu\'un repas est enregistré'),
    ('BF-19', 'Les notifications reçues doivent être consultables dans une boîte de réception in-app'),
])

H3('2.5.5 Module Analyse des Risques Sanitaires')
add_table(doc, ['Réf.', 'Besoin fonctionnel'], [
    ('BF-20', 'Le système doit analyser les apports journaliers et détecter les déséquilibres significatifs'),
    ('BF-21', 'Le système ne doit pas générer de fausses alertes sur une journée de saisie incomplète'),
    ('BF-22', "Chaque risque détecté doit être accompagné d'une recommandation actionnable"),
])

H3('2.5.6 Module Internationalisation')
add_table(doc, ['Réf.', 'Besoin fonctionnel'], [
    ('BF-23', "L'application doit être disponible en 8 langues (fr, en, es, de, zh, ar, it, pt)"),
    ('BF-24', "L'utilisateur doit choisir sa langue dès la première ouverture de l'application"),
    ('BF-25', 'Le sens d\'écriture droite-à-gauche doit être supporté pour l\'arabe'),
])

H2('2.6 Spécification des Besoins Non-Fonctionnels')
add_table(doc, ['Réf.', 'Besoin non-fonctionnel', 'Description'], [
    ('BNF-01', 'Performance', 'Le tableau de bord doit se mettre à jour en temps réel (< 1s) après toute modification de données'),
    ('BNF-02', 'Portabilité', "L'application doit fonctionner sur Android et Windows à partir d'une base de code unique"),
    ('BNF-03', 'Sécurité', "Les mots de passe ne doivent jamais être stockés en clair ; l'accès aux données doit être restreint au propriétaire du compte"),
    ('BNF-04', 'Utilisabilité', "L'interface doit rester intuitive pour un utilisateur non technophile, avec un minimum de 3 clics pour toute action courante"),
    ('BNF-05', 'Fiabilité', 'Toute opération critique (suppression, enregistrement) doit fournir un retour visuel de succès ou d\'échec'),
    ('BNF-06', 'Maintenabilité', 'Le code doit être structuré en couches (UI / État / Services / Données) pour faciliter l\'évolution'),
    ('BNF-07', 'Disponibilité des notifications', "Les notifications programmées doivent persister même après fermeture complète de l'application"),
])

H2("2.7 Diagramme de Cas d'Utilisation")
add_caption(doc, '2.2', "Diagramme de cas d'utilisation général du système NutriTrack")
P("Le diagramme de cas d'utilisation ci-dessous est représenté sous forme tabulaire, l'acteur principal "
  "« Utilisateur » étant associé à l'ensemble des cas d'utilisation du système :")
add_table(doc, ['Acteur', "Cas d'utilisation"], [
    ('Utilisateur', "S'authentifier (email / Google / téléphone)"),
    ('Utilisateur', 'Configurer son profil nutritionnel'),
    ('Utilisateur', 'Enregistrer un repas'),
    ('Utilisateur', 'Supprimer un repas'),
    ('Utilisateur', 'Consulter le tableau de bord'),
    ('Utilisateur', 'Consulter le journal (7 jours / 30 jours)'),
    ('Utilisateur', 'Consulter / régénérer le plan alimentaire'),
    ('Utilisateur', 'Activer / désactiver les notifications'),
    ('Utilisateur', 'Consulter la boîte de réception'),
    ('Utilisateur', "Changer la langue de l'application"),
])
P("Chaque cas d'utilisation est rattaché à l'acteur principal « Utilisateur ». Les cas « Enregistrer un repas » "
  "et « Configurer son profil » étendent implicitement le cas « Consulter le tableau de bord », puisqu'ils "
  "déclenchent un recalcul automatique du bilan nutritionnel affiché. De même, le cas « Enregistrer un repas » "
  "inclut systématiquement le sous-cas technique « Annuler/reprogrammer les notifications du créneau ».")

# ═══════════════════════════════════════════════ CHAPITRE 3 ═══════════════════════════════════════════════
H1('Chapitre 3 — Conception du Système')

H2('3.1 Choix Technologiques')

H3('3.1.1 Flutter comme Framework Frontend')
P("Le choix du framework Flutter (Google) s'est imposé pour plusieurs raisons techniques et pédagogiques. "
  "Contrairement au développement natif séparé (Kotlin/Java pour Android, C#/XAML pour Windows), Flutter permet "
  "de maintenir une base de code unique en Dart compilée nativement pour chaque plateforme cible, réduisant "
  "ainsi drastiquement les efforts de développement et de maintenance. Comparé à React Native, Flutter offre des "
  "performances supérieures grâce à son moteur de rendu propre (Skia/Impeller) qui ne transite pas par un pont "
  "JavaScript, ainsi qu'un système de widgets riche permettant une personnalisation fine de l'interface.")

H3('3.1.2 Firebase comme Backend-as-a-Service')
P("Plutôt que de développer un backend applicatif dédié (API REST avec serveur d'application et base de données "
  "relationnelle), le choix s'est porté sur Firebase, plateforme de Backend-as-a-Service de Google. Cette "
  "décision a été motivée par plusieurs facteurs :")
add_bullets(doc, [
    "Authentification clé en main — Firebase Authentication gère nativement l'authentification par email/mot "
    "de passe, Google Sign-In et vérification par SMS, avec une sécurité éprouvée, sans nécessiter le "
    "développement d'une couche de gestion de mots de passe ou de jetons ;",
    "Synchronisation temps réel — Cloud Firestore propose un système d'écoute en temps réel (snapshots()) qui "
    "élimine la nécessité d'implémenter du polling ou du WebSocket personnalisé pour la mise à jour automatique "
    "du tableau de bord ;",
    "Réduction de la surface d'infrastructure — l'absence de serveur applicatif à héberger, sécuriser et "
    "maintenir représente un gain de temps significatif dans le cadre d'un projet de formation à échéance "
    "contrainte ;",
    "Scalabilité native — Firestore gère nativement la montée en charge sans configuration supplémentaire.",
])
add_box(doc, 'Remarque méthodologique',
        "Une première itération du projet avait été initiée avec un backend Python/Flask et une base de "
        "données SQLite (authentification par jetons JWT), conformément à une approche plus classique. Ce "
        "backend a finalement été abandonné au profit de Firebase, jugé plus robuste et plus rapide à intégrer "
        "pour les fonctionnalités temps réel et d'authentification multi-modale requises par le cahier des "
        "charges final.", fill='F4F4F8', border='AAAAAA')

H3("3.1.3 Provider pour la Gestion d'État")
P("Parmi les solutions de gestion d'état disponibles dans l'écosystème Flutter (Provider, Riverpod, Bloc, GetX), "
  "Provider a été retenu pour sa simplicité conceptuelle (basé sur le mécanisme natif InheritedWidget de "
  "Flutter), sa courbe d'apprentissage réduite et son adéquation avec la taille et la complexité du projet. "
  "Provider permet une séparation claire entre la couche présentation (widgets) et la couche état (classes "
  "ChangeNotifier), sans la verbosité additionnelle qu'imposerait Bloc.")

H3('3.1.4 GoRouter pour la Navigation')
P("GoRouter a été choisi pour la gestion de la navigation, en remplacement du Navigator impératif natif de "
  "Flutter, pour sa capacité à définir des routes déclaratives nommées, à implémenter des gardes de navigation "
  "centralisés (redirect) et à structurer des zones de navigation persistantes via le mécanisme de ShellRoute.")

add_caption(doc, '3.1', 'Dépendances techniques principales du projet (extrait de pubspec.yaml)', kind='Tableau')
add_table(doc, ['Package', 'Rôle'], [
    ('firebase_core', 'Initialisation du SDK Firebase'),
    ('firebase_auth', 'Authentification (email, Google, téléphone)'),
    ('cloud_firestore', 'Base de données NoSQL temps réel'),
    ('google_sign_in', 'Connexion via compte Google'),
    ('provider', 'Gestion d\'état réactive'),
    ('go_router', 'Navigation déclarative et guards'),
    ('flutter_local_notifications', 'Notifications locales programmées'),
    ('timezone', 'Gestion des fuseaux horaires pour les notifications'),
    ('shared_preferences', 'Persistance locale légère (langue, préférences)'),
    ('fl_chart', 'Graphiques (barres, camembert)'),
    ('flutter_animate', "Animations déclaratives d'interface"),
    ('intl', 'Formatage des dates et nombres'),
    ('equatable', 'Comparaison de valeur pour les objets immuables'),
])

H2('3.2 Architecture Générale')
add_caption(doc, '3.1', "Architecture en couches de l'application")
add_table(doc, ['Couche', 'Contenu'], [
    ('Présentation (Features / UI)', 'Pages Flutter — consomme les Providers via context.watch / context.read'),
    ('État (Providers — ChangeNotifier)', 'AuthProvider · NutritionProvider · JournalProvider · LanguageProvider · InboxProvider'),
    ('Services (logique métier pure)', 'NotificationService · MealPlanService · HealthRiskService · NutritionService · SeedService'),
    ('Données (Firebase)', 'Firebase Authentication · Cloud Firestore · SharedPreferences (local)'),
])
P("Cette organisation en couches garantit une séparation stricte des responsabilités : la couche présentation "
  "ne contient aucune logique métier, la couche état orchestre les appels aux services sans connaître les "
  "détails d'implémentation de la persistance, et la couche services encapsule l'ensemble des règles métier de "
  "façon testable indépendamment de l'interface graphique.")

H2('3.3 Architecture Logicielle Détaillée')
P("Le code source est organisé selon une approche Feature-First, où chaque fonctionnalité possède son propre "
  "dossier autonome :")
add_code(doc, """lib/
├── main.dart
├── firebase_options.dart
└── src/
    ├── core/
    │   ├── application.dart / application_view.dart
    │   ├── constants.dart          (routes nommées)
    │   ├── theme.dart               (design system)
    │   ├── l10n/tr.dart             (traductions, 8 langues)
    │   ├── models/                  (UserModel, MealModel, FoodModel, InAppNotif)
    │   ├── providers/                (5 ChangeNotifier)
    │   ├── services/                 (5 services métier statiques)
    │   └── routing/app_router.dart  (GoRouter + guards)
    └── features/
        ├── splash/ . language/ . auth/ . profile/
        ├── dashboard/ . meals/ . journal/ . plan/
        ├── notifications/ . main_scaffold.dart""")

H2('3.4 Diagramme de Classes')
add_caption(doc, '3.2', 'Diagramme de classes simplifié des modèles de données')
add_table(doc, ['Classe', 'Attributs principaux'], [
    ('UserModel', 'id, email, name, age, sex, weight, height, activityLevel, goal, dailyCalories, '
                  'proteinTarget, carbsTarget, fatTarget, profileComplete'),
    ('MealModel', 'id, date, mealType, notes, totalCalories, totalProteins, totalCarbs, totalFats, '
                  'healthScore, items: List<MealItemModel>'),
    ('MealItemModel', 'foodId, foodName, quantityG, calories, proteins, carbs, fats'),
    ('DaySummary', 'date, totalCalories/Proteins/Carbs/Fats, targetCalories, progressPct, mealCount, '
                   'meals: List<MealModel>'),
    ('InAppNotif', 'id, title, body, route, createdAt, type: NotifType, isRead'),
    ('MealSlot / MealOption / DayPlan', 'id, name, emoji, defaultTime, calorieTarget, options, slots: List<MealSlot>'),
])
P("Le modèle MealModel possède une relation de composition « 1 à N » avec MealItemModel (un repas contient "
  "plusieurs aliments), tandis que DaySummary agrège l'ensemble des MealModel d'une journée donnée. UserModel "
  "est référencé par identifiant (UID Firebase) depuis les autres entités sans relation directe en mémoire, "
  "conformément au modèle dénormalisé propre aux bases NoSQL.")

H2('3.5 Diagrammes de Séquence')

H3('3.5.1 Séquence — Authentification')
add_caption(doc, '3.3', 'Diagramme de séquence du processus de connexion')
add_table(doc, ['Étape', 'Émetteur', 'Action', 'Récepteur'], [
    ('1', 'Utilisateur', 'saisit email + mot de passe', 'LoginPage'),
    ('2', 'LoginPage', 'login(email, password)', 'AuthProvider'),
    ('3', 'AuthProvider', 'signInWithEmailAndPassword()', 'Firebase Auth'),
    ('4', 'Firebase Auth', 'authStateChanges() émet l\'utilisateur', 'AuthProvider'),
    ('5', 'AuthProvider', "get('users/{uid}')", 'Firestore'),
    ('6', 'AuthProvider', 'notifyListeners()', 'GoRouter'),
    ('7', 'GoRouter', 'redirect() → Dashboard', 'DashboardPage'),
])

H3("3.5.2 Séquence — Enregistrement d'un Repas")
add_caption(doc, '3.4', "Diagramme de séquence de l'enregistrement d'un repas")
add_table(doc, ['Étape', 'Émetteur', 'Action', 'Récepteur'], [
    ('1', 'Utilisateur', 'ajoute des aliments + valide', 'AddMealPage'),
    ('2', 'AddMealPage', 'saveMeal(mealType, items)', 'NutritionProvider'),
    ('3', 'NutritionProvider', 'calculateMealTotals() + computeHealthScore()', 'NutritionService'),
    ('4', 'NutritionProvider', 'add(mealData)', 'Firestore'),
    ('5', 'Firestore', 'snapshots() émet le nouveau document', 'NutritionProvider'),
    ('6', 'NutritionProvider', 'notifyListeners()', 'DashboardPage'),
    ('7', 'AddMealPage', 'cancelAndRescheduleMealCheckins()', 'NotificationService'),
])

H3('3.5.3 Séquence — Cycle de Notifications')
add_caption(doc, '3.5', 'Diagramme de séquence du cycle de notifications intelligent')
add_table(doc, ['Étape', 'Émetteur', 'Action', 'Récepteur'], [
    ('1', 'MealPlanPage', 'activation du toggle notifications', 'NotificationService'),
    ('2', 'NotificationService', 'zonedSchedule() x N créneaux', 'OS (AlarmManager)'),
    ('3', 'OS', 'déclenche à T-30, T+0, T+30...', 'Tiroir de notifications'),
    ('4', 'Utilisateur', 'tape sur la notification', 'main.dart (onTap)'),
    ('5', 'main.dart', 'décode JSON + add()', 'InboxProvider'),
    ('6', 'main.dart', 'ctx.push(route)', 'AddMealPage / MealPlanPage'),
])

H2('3.6 Conception de la Base de Données')
P("Le choix d'une base de données NoSQL orientée documents (Cloud Firestore) plutôt qu'une base relationnelle "
  "classique a été motivé par la nature fortement hiérarchique des données du domaine (un utilisateur possède "
  "une collection de repas, chaque repas possède une liste d'aliments) et par le besoin de synchronisation "
  "temps réel native, difficile à obtenir avec une base relationnelle sans couche supplémentaire (WebSocket, "
  "polling).")
add_caption(doc, '3.6', 'Schéma de la base de données Firestore')
add_code(doc, """firestore (NoSQL, orientée documents)
│
├── users  (collection racine)
│   └── {uid}  (document)
│       ├── name, email                : string
│       ├── age                        : number
│       ├── sex                        : "male" | "female"
│       ├── weight, height             : number
│       ├── activity_level             : string (enum)
│       ├── goal                       : string (enum)
│       ├── daily_calories             : number
│       ├── protein_target             : number
│       ├── carbs_target               : number
│       ├── fat_target                 : number
│       ├── profile_complete           : boolean
│       ├── restrictions               : array<string>
│       │
│       └── meals  (sous-collection)
│           └── {mealId}  (document)
│               ├── date               : string ("AAAA-MM-JJ")
│               ├── meal_type          : "breakfast"|"lunch"|"dinner"|"snack"
│               ├── total_calories     : number
│               ├── total_proteins     : number
│               ├── total_carbs        : number
│               ├── total_fats         : number
│               ├── health_score       : "green"|"orange"|"red"
│               ├── created_at         : timestamp (serveur)
│               └── items              : array<map>
│                   [{ food_id, food_name, quantity_g,
│                      calories_per_100g, proteins_per_100g,
│                      carbs_per_100g, fats_per_100g }]
│
└── foods  (collection racine, partagée entre tous les utilisateurs)
    └── {foodId}  (document)
        ├── name                       : string
        ├── category                   : string
        ├── calories_per_100g          : number
        ├── proteins_per_100g          : number
        ├── carbs_per_100g             : number
        └── fats_per_100g              : number""")

add_caption(doc, '3.2', 'Structure détaillée de la collection users', kind='Tableau')
add_table(doc, ['Champ', 'Type', 'Obligatoire', 'Description'], [
    ('name, email', 'string', 'Oui', "Identité de l'utilisateur"),
    ('age, weight, height', 'number', 'Après setup', 'Données biométriques'),
    ('activity_level', 'string (enum 5 valeurs)', 'Après setup', 'sedentary, light, moderate, active, very_active'),
    ('goal', 'string (enum 3 valeurs)', 'Après setup', 'weight_loss, muscle_gain, maintenance'),
    ('daily_calories', 'number', 'Calculé', "TDEE ajusté selon l'objectif"),
    ('profile_complete', 'boolean', 'Oui', 'Guard de navigation'),
])

add_caption(doc, '3.3', 'Structure détaillée de la sous-collection meals', kind='Tableau')
add_table(doc, ['Champ', 'Type', 'Description'], [
    ('date', 'string', 'Clé de filtrage pour les requêtes journal/dashboard'),
    ('meal_type', 'string (enum)', 'Type de repas, 4 valeurs possibles'),
    ('health_score', 'string (enum)', "Calculé côté client lors de l'enregistrement"),
    ('created_at', 'timestamp serveur', 'Utilisé pour le tri chronologique (orderBy)'),
    ('items', 'array de maps', "Dénormalisé : les valeurs nutritionnelles par 100g sont copiées au moment de "
                                 "l'ajout pour garantir la stabilité historique"),
])

add_box(doc, 'Choix de dénormalisation',
        "Les valeurs nutritionnelles (calories_per_100g, etc.) sont dupliquées dans chaque item du repas au "
        "moment de l'enregistrement plutôt que référencées dynamiquement depuis la collection foods. Ce choix "
        "garantit que l'historique nutritionnel d'un utilisateur reste stable même si la fiche d'un aliment "
        "est corrigée ultérieurement dans la base partagée — principe courant de conception NoSQL privilégiant "
        "la disponibilité et l'intégrité historique à la normalisation stricte.", fill='E8F5FF', border='4A90D9')

H2('3.7 Maquettes des Interfaces')
P("La conception visuelle de l'application repose sur un thème sombre exclusif (AppTheme.dark), choix "
  "esthétique assumé visant à renforcer l'identité visuelle de l'application et à réduire la consommation "
  "énergétique sur les écrans AMOLED. La palette de couleurs retenue s'articule autour d'un vert émeraude "
  "(#3FD9A0) comme couleur d'accent principale, sur un fond bleu-nuit profond (#0F1923).")
P("Les maquettes basse-fidélité ont été conçues directement par itération dans le code Flutter (approche "
  "code-first), en s'appuyant sur le système de hot-reload du framework permettant de visualiser instantanément "
  "chaque ajustement visuel sans recompilation complète, ce qui a permis un cycle de conception itératif rapide "
  "directement sur dispositif réel.")

# ═══════════════════════════════════════════════ CHAPITRE 4 ═══════════════════════════════════════════════
H1('Chapitre 4 — Réalisation et Implémentation')

H2('4.1 Environnement de Développement')
add_table(doc, ['Outil / Composant', 'Usage'], [
    ('Flutter SDK (^3.10)', 'Compilation, hot-reload, gestion des dépendances'),
    ('Dart (langage)', 'Langage de programmation principal de l\'application'),
    ('Visual Studio Code', 'Éditeur de développement avec extensions Flutter/Dart'),
    ('Android Studio / SDK', 'Émulateur Android et outils de build natifs'),
    ('Firebase Console', 'Configuration des services Auth, Firestore, gestion des projets'),
    ('FlutterFire CLI', 'Génération automatique de firebase_options.dart'),
    ('Git', 'Gestion de versions du code source'),
    ('flutter analyze', 'Analyse statique et détection des erreurs de lint'),
])

H2('4.2 API et Bibliothèques Utilisées')
P("L'application s'appuie sur plusieurs interfaces de programmation (API), natives à Firebase ou fournies par "
  "des bibliothèques tierces de l'écosystème Flutter (pub.dev). Cette section détaille leur rôle précis dans "
  "l'application.")

H3('4.2.1 Firebase Authentication API')
P("Cette API gère l'ensemble du cycle de vie de l'authentification. Trois modes sont implémentés dans "
  "AuthProvider :")
add_bullets(doc, [
    "createUserWithEmailAndPassword() / signInWithEmailAndPassword() — inscription et connexion classiques ;",
    "signInWithCredential() couplé à GoogleAuthProvider.credential() — connexion via compte Google (package "
    "google_sign_in) ;",
    "verifyPhoneNumber() puis PhoneAuthProvider.credential() — connexion par numéro de téléphone avec "
    "vérification par code SMS (OTP), incluant l'auto-détection Android du code reçu.",
])
P("Le flux d'état d'authentification est observé en continu via le stream authStateChanges(), qui notifie "
  "automatiquement l'application de toute connexion, déconnexion ou expiration de session, permettant au "
  "routeur de rediriger l'utilisateur en conséquence sans logique de polling.")

H3('4.2.2 Cloud Firestore API')
P("Cloud Firestore est utilisé à la fois en mode requête ponctuelle (get(), add(), update(), delete()) pour les "
  "opérations CRUD classiques, et en mode écoute temps réel (snapshots()) pour le tableau de bord, qui doit "
  "refléter instantanément tout changement de données. Les requêtes combinent des filtres (where()) et un tri "
  "chronologique (orderBy('created_at')) afin de restituer les repas dans l'ordre d'enregistrement.")

H3('4.2.3 flutter_local_notifications API')
P("Cette bibliothèque permet la planification de notifications locales, indépendamment de toute connexion "
  "réseau. La méthode centrale zonedSchedule() accepte un identifiant numérique unique, un horaire calculé via "
  "le package timezone, et un paramètre matchDateTimeComponents permettant de définir une récurrence "
  "quotidienne (DateTimeComponents.time) ou hebdomadaire (DateTimeComponents.dayOfWeekAndTime). Le mode de "
  "planification (androidScheduleMode) bascule automatiquement entre alarme exacte et alarme inexacte selon les "
  "permissions accordées par l'utilisateur sur Android 12+.")

H3('4.2.4 go_router API')
P("Le routeur déclaratif expose une fonction redirect centralisée, exécutée à chaque tentative de navigation, "
  "ainsi qu'un mécanisme de ShellRoute permettant de conserver une interface persistante (barre de navigation, "
  "bouton flottant) autour des quatre pages principales tout en conservant des routes push indépendantes "
  "(AddMeal, Notifications) pour les écrans modaux.")

H3('4.2.5 fl_chart API')
P("Cette bibliothèque de visualisation graphique est utilisée pour générer le graphique à barres de l'historique "
  "hebdomadaire (BarChart) et le graphique en camembert de répartition des macronutriments (PieChart) dans la "
  "page de résumé de repas. Les couleurs des barres sont calculées dynamiquement selon le ratio calories "
  "consommées / objectif.")

H3('4.2.6 SharedPreferences API')
P("Utilisée pour la persistance locale légère ne nécessitant pas Firestore : code de langue sélectionné "
  "(clé lang) et état d'activation des notifications (clé meal_notifications_enabled), lus dès le démarrage de "
  "l'application sans appel réseau.")

H2('4.3 Modules Fonctionnels Réalisés')
add_caption(doc, '4.1', 'Pages développées et niveaux de complexité relative', kind='Tableau')
add_table(doc, ['Page', 'Fichier', 'Complexité'], [
    ('Splash Screen', 'splash_screen.dart', 'Simple'),
    ('Sélection de Langue', 'language_selection_page.dart', 'Moyenne'),
    ('Connexion / Inscription', 'login_page.dart, register_page.dart', 'Moyenne'),
    ('Setup du Profil', 'profile_setup_page.dart', 'Moyenne'),
    ('Dashboard', 'dashboard_page.dart', 'Élevée'),
    ('Ajout de Repas', 'add_meal_page.dart', 'Élevée'),
    ('Résumé de Repas', 'meal_summary_page.dart', 'Moyenne'),
    ('Journal Alimentaire', 'journal_page.dart', 'Élevée'),
    ('Plan Alimentaire', 'meal_plan_page.dart', 'Élevée'),
    ('Profil', 'profile_page.dart', 'Moyenne'),
    ('Notifications (inbox)', 'notifications_page.dart', 'Moyenne'),
])

add_caption(doc, '4.2', 'Services métier développés', kind='Tableau')
add_table(doc, ['Service', 'Responsabilité'], [
    ('NotificationService', 'Cycle intelligent de notifications, 3 canaux Android, 8 langues, encodage JSON du payload'),
    ('MealPlanService', 'Génération de plan alimentaire, 5 créneaux, 3 objectifs, options localisées'),
    ('HealthRiskService', 'Analyse nutritionnelle, 10 conditions de risque, garde-fous anti-faux-positifs'),
    ('NutritionService', 'Calcul des totaux nutritionnels et du score de santé du repas'),
    ('SeedService', "Initialisation de la base de données d'aliments au premier démarrage"),
])

H3('4.3.1 Module Authentification et Profil')
P("Le module d'authentification permet trois parcours d'inscription/connexion (email, Google, téléphone), "
  "implémentés dans AuthProvider. Lors de l'inscription, un document Firestore est automatiquement créé dans la "
  "collection users avec le champ profile_complete initialisé à false, ce qui déclenche la redirection "
  "automatique vers le formulaire de configuration du profil (ProfileSetupPage) tant que les données "
  "biométriques n'ont pas été renseignées.")

H3('4.3.2 Module Dashboard')
P("Le tableau de bord (DashboardPage) constitue la page d'accueil de l'application. Il s'appuie sur un flux "
  "Firestore temps réel maintenu dans NutritionProvider.loadToday(), qui recalcule automatiquement le résumé "
  "journalier (DaySummary) à chaque ajout ou suppression de repas, sans nécessiter d'action manuelle de "
  "rafraîchissement de la part de l'utilisateur. Chaque repas est représenté par une MealCard affichant son "
  "score de santé, ses macronutriments et un bouton de suppression.")

H3("4.3.3 Module d'Ajout de Repas")
P("La page AddMealPage détermine automatiquement le créneau de repas pertinent en fonction de l'heure système "
  "courante, et restreint l'interaction aux seuls créneaux non encore atteints dans la journée, le créneau "
  "actif étant mis en évidence visuellement par un badge « Prochain ». La recherche d'aliments interroge la "
  "collection foods, et chaque ajout d'aliment déclenche un recalcul immédiat des valeurs nutritionnelles "
  "partielles affichées à l'écran.")

H3('4.3.4 Module Journal')
P("La page JournalPage propose deux vues complémentaires : un graphique à barres des sept derniers jours avec "
  "code couleur selon l'écart à l'objectif, et une liste historique des trente derniers jours avec statistiques "
  "agrégées (jours actifs, moyenne calorique, taux d'adhérence à l'objectif).")

H3('4.3.5 Module Plan Alimentaire')
P("Le MealPlanService génère un plan alimentaire journalier composé de cinq créneaux (petit-déjeuner, collation "
  "matin, déjeuner, collation après-midi, dîner), chacun proposant plusieurs options alimentaires adaptées à "
  "l'objectif nutritionnel de l'utilisateur, avec un total calorique calculé par option.")

H3('4.3.6 Module Notifications')
P("Le NotificationService implémente un cycle de rappels en trois temps pour chaque créneau repas : un rappel "
  "30 minutes avant l'heure prévue, une notification au moment exact du repas, puis des vérifications répétées "
  "toutes les 30 minutes jusqu'à l'enregistrement effectif du repas ou jusqu'au créneau suivant.")

H3('4.3.7 Module Analyse des Risques Sanitaires')
add_caption(doc, '4.3', 'Conditions de risques sanitaires détectées par HealthRiskService', kind='Tableau')
add_table(doc, ['Condition', 'Pathologie associée', 'Niveau'], [
    ('Ratio calorique > 150% de l\'objectif', 'Obésité et syndrome métabolique', 'Élevé'),
    ('Ratio calorique > 150%', 'Maladies cardiovasculaires', 'Élevé'),
    ('Ratio calorique > 125%', 'Surpoids et diabète de type 2', 'Modéré'),
    ('Ratio calorique < 60% (en fin de journée)', 'Malnutrition et anémie', 'Modéré'),
    ('Lipides > 40% des calories totales', 'Hypercholestérolémie et athérosclérose', 'Modéré à Élevé'),
    ('Lipides > 45% des calories totales', 'Pancréatite', 'Modéré'),
    ('Glucides > 65% des calories totales', "Diabète de type 2 et résistance à l'insuline", 'Modéré'),
    ('Protéines < 10% et calories > 500', 'Dénutrition protéique', 'Faible'),
    ('Lipides élevés et protéines basses', 'Stéatose hépatique', 'Modéré'),
    ('Calories > 3500 et lipides > 35%', 'Hypertension artérielle', 'Modéré'),
])

H2('4.4 Algorithmes Clés')

H3('4.4.1 Calcul du Besoin Calorique (Mifflin-St Jeor)')
P("Le besoin énergétique journalier est calculé à partir du métabolisme de base (BMR), puis ajusté selon le "
  "niveau d'activité physique (TDEE) et l'objectif de l'utilisateur :")
add_code(doc, """// Métabolisme de base (BMR)
if (gender == 'male') {
  bmr = 10 * weight + 6.25 * height - 5 * age + 5;
} else {
  bmr = 10 * weight + 6.25 * height - 5 * age - 161;
}

// Facteur d'activité (TDEE)
const activityFactors = {
  'sedentary': 1.2, 'light': 1.375, 'moderate': 1.55,
  'active': 1.725, 'very_active': 1.9,
};
tdee = bmr * activityFactors[activityLevel];

// Ajustement selon l'objectif
if (goal == 'weight_loss') tdee -= 400;
if (goal == 'muscle_gain') tdee += 300;""")

H3('4.4.2 Détermination du Créneau Repas Actif')
P("L'algorithme de sélection du créneau actif compare l'heure courante à une liste ordonnée de créneaux et "
  "retourne le premier créneau non encore atteint dans la journée :")
add_code(doc, """static String _computeNextSlotId() {
  const slots = [
    ('breakfast', 7, 0), ('morning_snack', 10, 0), ('lunch', 13, 0),
    ('afternoon_snack', 16, 30), ('dinner', 19, 30),
  ];
  final nowMin = TimeOfDay.now().hour * 60 + TimeOfDay.now().minute;
  for (final (id, h, m) in slots) {
    if (nowMin < h * 60 + m) return id;
  }
  return 'breakfast'; // après 19h30 -> prépare le petit-déjeuner du lendemain
}""")

H3('4.4.3 Garde-fous Anti-Faux-Positifs (Analyse des Risques)')
P("Une difficulté technique majeure rencontrée concerne le déclenchement de fausses alertes lorsque la journée "
  "de saisie est incomplète. Une collation de 170 kcal composée uniquement de fruits représente 100% de "
  "glucides, ce qui déclencherait à tort une alerte de type « diabète » alors que la journée n'est pas "
  "terminée. Deux garde-fous ont été introduits :")
add_code(doc, """// Garde 1 : les ratios macros ne sont fiables qu'à partir de 400 kcal
final hasRatioData = cal >= 400;

// Garde 2 : l'alerte de déficit n'a de sens qu'en fin de journée
final hasDayData = target > 0 && cal >= target * 0.50;""")

H3("4.4.4 Identifiants de Notifications et Cycle d'Annulation")
add_caption(doc, '4.1', 'Cycle de notifications par créneau repas')
add_table(doc, ['Créneau', 'Base ID', 'T-30 min', 'T+0', 'Check-ins'], [
    ('Petit-déjeuner', '100', '100', '101', '102–109'),
    ('Collation matin', '110', '110', '111', '112–119'),
    ('Déjeuner', '120', '120', '121', '122–129'),
    ('Collation après-midi', '130', '130', '131', '132–139'),
    ('Dîner', '140', '140', '141', '142–149'),
])
P("Dès qu'un repas est enregistré, la méthode cancelAndRescheduleMealCheckins() annule les check-ins restants "
  "du créneau correspondant et les reprogramme pour le lendemain, en utilisant une date de demain garantie "
  "(_tomorrowAt()) afin que la notification quotidienne récurrente reprenne normalement le jour suivant, sans "
  "harceler l'utilisateur le jour même.")

H2('4.5 Sécurité')
P("La sécurité de l'application repose sur deux piliers : la gestion des identifiants par Firebase "
  "Authentication, qui ne stocke jamais de mot de passe en clair côté client ni serveur (hachage géré "
  "nativement par Google), et les règles de sécurité Firestore, qui restreignent l'accès aux documents de la "
  "collection users/{uid} au seul utilisateur authentifié dont l'UID correspond au document consulté. Aucune "
  "donnée personnelle n'est accessible à un utilisateur tiers.")

H2('4.6 Internationalisation')
P("L'internationalisation a été implémentée via une classe Tr personnalisée (lib/src/core/l10n/tr.dart) plutôt "
  "que le système standard flutter_localizations basé sur des fichiers ARB générés. Chaque chaîne de "
  "l'application est exposée comme un getter Dart, sélectionnant dynamiquement la traduction correspondant au "
  "code de langue actif parmi huit langues supportées (français, anglais, espagnol, allemand, chinois, arabe, "
  "italien, portugais). Cette approche évite toute étape de génération de code et permet une modification "
  "immédiate des traductions. Le support du sens d'écriture droite-à-gauche pour l'arabe est assuré nativement "
  "par les délégués de localisation standards de Flutter.")

H2('4.7 Difficultés Rencontrées')
P("Plusieurs difficultés techniques ont été rencontrées et résolues au cours du développement, dont les plus "
  "significatives sont résumées ci-dessous :")
add_table(doc, ['Problème', 'Cause identifiée', 'Correction apportée'], [
    ('Logo générique affiché sur les pages d\'authentification', 'Logo dessiné manuellement (ShaderMask) au lieu du logo réel', "Remplacement par Image.asset('logo.png')"),
    ('Collation recommandée puis signalée comme déséquilibrée', "Options de collation 100% glucides + analyse sans seuil minimum de calories", "Options nutritionnellement équilibrées + garde de calories minimales (≥ 400 kcal)"),
    ('Bouton de suppression de repas inopérant', 'Zone de détection tactile (HitTestBehavior.deferToChild) trop restreinte, conflit avec le widget parent', 'Passage à HitTestBehavior.opaque + élargissement de la zone tactile'),
    ('Suppression de repas échouant silencieusement', "Exceptions Firestore capturées sans retour visuel à l'utilisateur", 'Retour booléen de succès/échec + notification SnackBar en cas d\'erreur'),
    ('Fausse alerte de malnutrition en début de journée', 'Alerte de déficit calculée dès la première saisie', "Garde conditionnant l'alerte à au moins 50% de l'objectif calorique atteint"),
])

# ═══════════════════════════════════════════════ CHAPITRE 5 ═══════════════════════════════════════════════
H1('Chapitre 5 — Tests et Validation')

H2('5.1 Stratégie de Test')
P("La validation de l'application a été conduite selon une approche de test manuel fonctionnel, exécuté à "
  "chaque itération de développement, complétée par une analyse statique systématique du code source via la "
  "commande flutter analyze, garantissant l'absence d'erreurs de compilation, d'avertissements de lint et "
  "d'imports inutilisés avant chaque intégration de fonctionnalité.")
P("Trois niveaux de test ont été appliqués :")
add_bullets(doc, [
    "Tests unitaires informels des algorithmes métier (calcul BMR/TDEE, score de santé, détection du créneau "
    "actif) par exécution manuelle avec des jeux de données représentatifs ;",
    "Tests fonctionnels de bout en bout sur émulateur Android et application Windows, couvrant l'ensemble des "
    "parcours utilisateur critiques ;",
    "Tests de non-régression après chaque correction majeure, afin de vérifier qu'une correction n'introduit "
    "pas de régression sur une fonctionnalité déjà validée.",
])

H2('5.2 Cas de Tests Fonctionnels')
add_caption(doc, '5.1', 'Cas de tests fonctionnels et résultats obtenus', kind='Tableau')
add_table(doc, ['Réf.', 'Scénario testé', 'Résultat attendu', 'Résultat obtenu'], [
    ('T-01', 'Inscription avec email valide', 'Compte créé, profil Firestore initialisé', 'Conforme'),
    ('T-02', 'Connexion avec mot de passe erroné', "Message d'erreur explicite affiché", 'Conforme'),
    ('T-03', 'Connexion via Google Sign-In', 'Authentification réussie, profil créé si premier accès', 'Conforme'),
    ('T-04', 'Saisie du profil biométrique complet', 'Calcul automatique des cibles caloriques et macros', 'Conforme'),
    ('T-05', "Sélection automatique du créneau repas selon l'heure", "Créneau correct mis en évidence", 'Conforme'),
    ('T-06', "Ajout d'un repas avec plusieurs aliments", 'Calcul correct des totaux et du score de santé', 'Conforme'),
    ('T-07', "Mise à jour du dashboard après l'ajout d'un repas", 'Mise à jour automatique sans rafraîchissement manuel', 'Conforme'),
    ('T-08', "Suppression d'un repas via le bouton corbeille", 'Confirmation affichée puis suppression effective', 'Conforme après correction (cf. §4.7)'),
    ('T-09', 'Collation seule enregistrée (faible calorie)', 'Aucune fausse alerte de risque sanitaire', 'Conforme après correction (cf. §4.7)'),
    ('T-10', 'Activation des notifications de repas', "Rappels programmés et reçus aux horaires attendus", 'Conforme'),
    ('T-11', "Enregistrement d'un repas après réception d'un rappel", 'Check-ins restants annulés et reprogrammés au lendemain', 'Conforme'),
    ('T-12', 'Changement de langue de l\'application', 'Interface entièrement traduite, sans redémarrage requis', 'Conforme'),
    ('T-13', 'Consultation du journal 7 jours / 30 jours', 'Graphiques et statistiques cohérents avec les données saisies', 'Conforme'),
    ('T-14', "Déconnexion de l'application", 'Notifications programmées annulées, session terminée', 'Conforme'),
])

H2('5.3 Résultats et Bilan')
P("L'ensemble des cas de tests fonctionnels exécutés ont abouti à un résultat conforme aux attentes, après "
  "correction des anomalies identifiées en cours de développement (voir tableau du §4.7). L'exécution répétée "
  "de la commande flutter analyze sur l'intégralité du projet n'a révélé aucune erreur ni avertissement à "
  "l'issue de la phase de correction finale, garantissant la conformité du code aux règles de lint standard de "
  "Flutter (flutter_lints).")
P("Les tests ont par ailleurs permis de mettre en évidence deux catégories de défauts récurrents dans le "
  "développement d'interfaces Flutter, qui ont fait l'objet d'une attention particulière : les conflits de "
  "détection tactile entre widgets gestuels imbriqués (InkWell / GestureDetector), et le risque de masquage "
  "silencieux des erreurs asynchrones lors des appels à des services distants (Firestore). Ces deux constats "
  "ont été documentés et corrigés de façon systématique sur l'ensemble du code source concerné.")

# ═══════════════════════════════════════════════ CONCLUSION ═══════════════════════════════════════════════
H1('Conclusion Générale et Perspectives')
P("Le projet NutriTrack a permis de concevoir et de réaliser une application mobile complète de suivi "
  "nutritionnel, répondant à une problématique de santé publique réelle tout en intégrant les spécificités "
  "alimentaires d'Afrique Centrale, insuffisamment prises en compte par les solutions commerciales existantes. "
  "Le développement de ce projet a constitué une mise en pratique exhaustive des compétences acquises durant la "
  "formation au framework Flutter : gestion d'état réactive, navigation déclarative, persistance de données "
  "Cloud, notifications programmées, internationalisation, et conception d'algorithmes métier.")
P("Au-delà de l'aspect technique, ce projet a été l'occasion de mettre en œuvre une véritable démarche de génie "
  "logiciel : analyse du besoin, étude critique de l'existant, conception architecturale documentée, "
  "implémentation rigoureuse, et validation par les tests — démarche dont l'aboutissement est synthétisé dans "
  "le présent rapport. La phase de correction itérative, en particulier la détection et la résolution d'une "
  "incohérence fonctionnelle entre le module de recommandation alimentaire et le module d'analyse des risques "
  "sanitaires, a constitué un exercice particulièrement formateur de débogage et de raisonnement sur la "
  "cohérence globale d'un système logiciel.")
P("Plusieurs perspectives d'évolution peuvent être envisagées pour les développements futurs de l'application :")
add_bullets(doc, [
    "L'enrichissement de la base de données d'aliments locaux, par exemple via un partenariat avec des "
    "organismes de nutrition régionaux ;",
    "L'ajout d'un mode de fonctionnement hors-ligne complet avec synchronisation différée vers Firestore ;",
    "L'intégration d'un scanner de code-barres pour accélérer la saisie des produits industriels ;",
    "Le développement d'un module social permettant le partage de progrès entre utilisateurs ;",
    "L'exploitation de modèles d'apprentissage automatique pour affiner la détection des risques sanitaires sur "
    "la base de l'historique complet de l'utilisateur plutôt que sur la seule journée courante ;",
    "Le portage de l'application sur iOS, actuellement non ciblé par le projet.",
])
P("En définitive, NutriTrack constitue une réalisation aboutie et fonctionnelle, démontrant la maîtrise des "
  "compétences visées par la formation au framework Flutter, tout en répondant à un besoin concret identifié "
  "lors de la phase d'analyse initiale du projet.")

# ═══════════════════════════════════════════════ BIBLIOGRAPHIE ═══════════════════════════════════════════════
H1('Bibliographie et Webographie')
add_bullets(doc, [
    "Flutter Team (Google) — Documentation officielle Flutter, https://docs.flutter.dev",
    "Firebase Team (Google) — Documentation officielle Firebase, https://firebase.google.com/docs",
    "Mifflin, M. D., St Jeor, S. T. et al. (1990) — « A new predictive equation for resting energy expenditure "
    "in healthy individuals », American Journal of Clinical Nutrition.",
    "pub.dev — Répertoire officiel des packages Dart/Flutter, https://pub.dev",
    "Documentation du package go_router, https://pub.dev/packages/go_router",
    "Documentation du package provider, https://pub.dev/packages/provider",
    "Documentation du package flutter_local_notifications, https://pub.dev/packages/flutter_local_notifications",
    "Documentation du package fl_chart, https://pub.dev/packages/fl_chart",
    "Organisation Mondiale de la Santé (OMS) — Recommandations nutritionnelles et facteurs de risque liés à "
    "l'alimentation, https://www.who.int",
    "Cahier des charges initial du projet — Projet2_Suivi_Nutritionnel.pdf (document fourni par l'établissement "
    "de formation).",
])

# ═══════════════════════════════════════════════ ANNEXES ═══════════════════════════════════════════════
H1('Annexes')

H2('Annexe A — Extraits de Code Significatifs')
H3("A.1 Calcul du Score de Santé d'un Repas")
add_code(doc, """String computeHealthScore({
  required double calories, required double dailyTarget,
  required double proteins, required double carbs, required double fats,
}) {
  final fatPct = fats * 9 / calories;
  final carbPct = carbs * 4 / calories;
  if (carbPct > 0.70 || fatPct > 0.45) return 'red';
  if (carbPct > 0.60 || fatPct > 0.35) return 'orange';
  return 'green';
}""")

H3('A.2 Encodage du Payload JSON des Notifications')
add_code(doc, """static String _encodePayload({
  required String route, required String title,
  required String body, required String kind, String? slotId,
}) {
  final map = <String, dynamic>{'r': route, 't': title, 'b': body, 'k': kind};
  if (slotId != null) map['s'] = slotId;
  return jsonEncode(map);
}""")

H3('A.3 Guard de Navigation (GoRouter redirect)')
add_code(doc, """redirect: (context, state) {
  if (!lang.isSelected) return kRouteLanguage;
  if (!auth.isAuthenticated) return kRouteLogin;
  if (!auth.isProfileComplete) return kRouteProfileSetup;
  return null;
}""")

H2('Annexe B — Glossaire')
add_table(doc, ['Terme', 'Définition'], [
    ('ChangeNotifier', 'Classe Flutter permettant de notifier les widgets abonnés lors d\'un changement d\'état'),
    ('Widget', "Élément constitutif de base de l'interface utilisateur Flutter"),
    ('Hot-reload', 'Mécanisme Flutter permettant de visualiser les modifications de code sans recompilation complète'),
    ('Stream', 'Flux asynchrone de données émises au fil du temps (utilisé pour les écoutes Firestore temps réel)'),
    ('Document (Firestore)', 'Unité élémentaire de stockage dans une base NoSQL orientée documents, équivalent conceptuel d\'un enregistrement'),
    ('Collection (Firestore)', 'Regroupement logique de documents, équivalent conceptuel d\'une table'),
    ('Macronutriment', "Catégorie de nutriment fourni en grande quantité par l'alimentation : protéines, glucides, lipides"),
    ('Score de santé', "Indicateur calculé (vert/orange/rouge) reflétant l'équilibre nutritionnel d'un repas"),
])

doc.save(r'd:\nutritrackk\nutritrack\RAPPORT_PROJET_NUTRITRACK.docx')
print("FULL REPORT written OK")
print("Paragraph count:", len(doc.paragraphs))
