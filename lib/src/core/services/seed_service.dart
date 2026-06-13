import 'package:cloud_firestore/cloud_firestore.dart';

/// Peuple la collection Firestore 'foods' avec le catalogue camerounais.
/// Ne ré-insère jamais un aliment déjà présent (comparaison par nom).
class SeedService {
  static final _db = FirebaseFirestore.instance;

  // ── Catalogue complet ──────────────────────────────────────────────────────
  static const _foods = [

    // ══════════════════════════════════════════════════════════════════════════
    // PLATS CAMEROUNAIS
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Ndolé',
     'category': 'Plats camerounais',
     'calories_per_100g': 185, 'proteins_per_100g': 14.0,
     'carbs_per_100g': 8.5,  'fats_per_100g': 11.5, 'fiber_per_100g': 3.2,
     'is_local': true, 'typical_serving_g': 350,
     'description': 'Plat national : feuilles amères, arachides, crevettes et viande'},

    {'name': 'Poulet DG',
     'category': 'Plats camerounais',
     'calories_per_100g': 175, 'proteins_per_100g': 16.0,
     'carbs_per_100g': 12.0, 'fats_per_100g': 7.0,  'fiber_per_100g': 1.5,
     'is_local': true, 'typical_serving_g': 400,
     'description': 'Poulet sauté au plantain mûr, poivrons et épices'},

    {'name': 'Eru (okok au waterleaf)',
     'category': 'Plats camerounais',
     'calories_per_100g': 130, 'proteins_per_100g': 8.0,
     'carbs_per_100g': 5.0,  'fats_per_100g': 8.5,  'fiber_per_100g': 3.0,
     'is_local': true, 'typical_serving_g': 300,
     'description': "Feuilles d'okok mijotées à l'huile de palme et waterleaf"},

    {'name': 'Koki (gâteau de haricots)',
     'category': 'Plats camerounais',
     'calories_per_100g': 265, 'proteins_per_100g': 11.0,
     'carbs_per_100g': 22.0, 'fats_per_100g': 15.0, 'fiber_per_100g': 5.0,
     'is_local': true, 'typical_serving_g': 250,
     'description': "Gâteau cuit à la vapeur : haricots et huile de palme"},

    {'name': 'Mbongo Tchobi',
     'category': 'Plats camerounais',
     'calories_per_100g': 155, 'proteins_per_100g': 16.0,
     'carbs_per_100g': 4.0,  'fats_per_100g': 9.0,  'fiber_per_100g': 1.0,
     'is_local': true, 'typical_serving_g': 300,
     'description': 'Poisson ou viande en sauce noire épicée (écorce mbongo)'},

    {'name': 'Sauce arachides au poulet',
     'category': 'Plats camerounais',
     'calories_per_100g': 215, 'proteins_per_100g': 15.0,
     'carbs_per_100g': 8.0,  'fats_per_100g': 14.0, 'fiber_per_100g': 2.0,
     'is_local': true, 'typical_serving_g': 300,
     'description': 'Sauce à base de pâte de cacahuètes avec poulet'},

    {'name': 'Kondré (mouton-plantain)',
     'category': 'Plats camerounais',
     'calories_per_100g': 195, 'proteins_per_100g': 12.0,
     'carbs_per_100g': 18.0, 'fats_per_100g': 8.0,  'fiber_per_100g': 2.0,
     'is_local': true, 'typical_serving_g': 400,
     'description': 'Ragoût de mouton au plantain vert et épices locales'},

    {'name': 'Achu soup',
     'category': 'Plats camerounais',
     'calories_per_100g': 220, 'proteins_per_100g': 6.0,
     'carbs_per_100g': 28.0, 'fats_per_100g': 10.0, 'fiber_per_100g': 3.0,
     'is_local': true, 'typical_serving_g': 350,
     'description': 'Macabo pilé avec sauce jaune (huile de palme et épices)'},

    {'name': 'Sanga (haricots-maïs)',
     'category': 'Plats camerounais',
     'calories_per_100g': 145, 'proteins_per_100g': 8.0,
     'carbs_per_100g': 22.0, 'fats_per_100g': 3.0,  'fiber_per_100g': 5.0,
     'is_local': true, 'typical_serving_g': 350,
     'description': 'Mélange haricots rouges et maïs frais pilés'},

    {'name': 'Nkui',
     'category': 'Plats camerounais',
     'calories_per_100g': 140, 'proteins_per_100g': 7.0,
     'carbs_per_100g': 12.0, 'fats_per_100g': 7.0,  'fiber_per_100g': 2.0,
     'is_local': true, 'typical_serving_g': 300,
     'description': 'Plat gélatineux à base de gombo séché et épices'},

    {'name': 'Mbanga soup (soupe de palme)',
     'category': 'Plats camerounais',
     'calories_per_100g': 175, 'proteins_per_100g': 10.0,
     'carbs_per_100g': 6.0,  'fats_per_100g': 13.0, 'fiber_per_100g': 1.5,
     'is_local': true, 'typical_serving_g': 300,
     'description': 'Soupe à la pulpe de noix de palme avec crevettes ou poisson'},

    {'name': 'Ekwang',
     'category': 'Plats camerounais',
     'calories_per_100g': 230, 'proteins_per_100g': 5.0,
     'carbs_per_100g': 25.0, 'fats_per_100g': 12.0, 'fiber_per_100g': 4.0,
     'is_local': true, 'typical_serving_g': 350,
     'description': "Macabo râpé enroulé en feuilles, cuit à l'huile de palme"},

    {'name': 'Bouillon de bœuf local',
     'category': 'Plats camerounais',
     'calories_per_100g': 90,  'proteins_per_100g': 10.0,
     'carbs_per_100g': 4.0,  'fats_per_100g': 4.0,  'fiber_per_100g': 0.5,
     'is_local': true, 'typical_serving_g': 400,
     'description': 'Soupe de viande de bœuf aux légumes locaux'},

    {'name': 'Sauce gombo au poisson',
     'category': 'Plats camerounais',
     'calories_per_100g': 85,  'proteins_per_100g': 7.0,
     'carbs_per_100g': 8.0,  'fats_per_100g': 2.5,  'fiber_per_100g': 3.0,
     'is_local': true, 'typical_serving_g': 300,
     'description': 'Sauce au gombo avec poisson fumé ou frais'},

    {'name': 'Haricots en sauce piment',
     'category': 'Plats camerounais',
     'calories_per_100g': 135, 'proteins_per_100g': 8.0,
     'carbs_per_100g': 20.0, 'fats_per_100g': 2.5,  'fiber_per_100g': 5.0,
     'is_local': true, 'typical_serving_g': 300,
     'description': 'Haricots rouges mijotés en sauce tomate-piment'},

    {'name': 'Nnam Ngon (ragoût viande)',
     'category': 'Plats camerounais',
     'calories_per_100g': 165, 'proteins_per_100g': 14.0,
     'carbs_per_100g': 6.0,  'fats_per_100g': 9.5,  'fiber_per_100g': 1.0,
     'is_local': true, 'typical_serving_g': 350,
     'description': 'Ragoût de viande en sauce tomate avec épices'},

    {'name': 'Okok cuit (feuilles de manioc)',
     'category': 'Plats camerounais',
     'calories_per_100g': 97,  'proteins_per_100g': 7.0,
     'carbs_per_100g': 13.0, 'fats_per_100g': 2.0,  'fiber_per_100g': 4.0,
     'is_local': true, 'typical_serving_g': 200,
     'description': 'Feuilles de manioc pilées et cuites'},

    {'name': 'Riz sauté au poulet (local)',
     'category': 'Plats camerounais',
     'calories_per_100g': 155, 'proteins_per_100g': 10.0,
     'carbs_per_100g': 20.0, 'fats_per_100g': 4.5,  'fiber_per_100g': 0.8,
     'is_local': true, 'typical_serving_g': 400,
     'description': 'Riz sauté avec morceaux de poulet et légumes'},

    {'name': 'Poisson braisé (tilapia entier)',
     'category': 'Plats camerounais',
     'calories_per_100g': 140, 'proteins_per_100g': 22.0,
     'carbs_per_100g': 2.0,  'fats_per_100g': 5.0,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 350,
     'description': 'Tilapia entier braisé au charbon avec épices'},

    // ══════════════════════════════════════════════════════════════════════════
    // FÉCULENTS LOCAUX
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Plantain bouilli (vert)',
     'category': 'Féculents locaux',
     'calories_per_100g': 122, 'proteins_per_100g': 1.3,
     'carbs_per_100g': 32.0, 'fats_per_100g': 0.4,  'fiber_per_100g': 2.3,
     'is_local': true, 'typical_serving_g': 250,
     'description': "Plantain vert entier cuit à l'eau"},

    {'name': 'Plantain frit (aloco)',
     'category': 'Féculents locaux',
     'calories_per_100g': 240, 'proteins_per_100g': 1.5,
     'carbs_per_100g': 38.0, 'fats_per_100g': 10.0, 'fiber_per_100g': 2.3,
     'is_local': true, 'typical_serving_g': 200,
     'description': 'Tranches de plantain mûr frites'},

    {'name': 'Plantain mûr cuit',
     'category': 'Féculents locaux',
     'calories_per_100g': 140, 'proteins_per_100g': 1.3,
     'carbs_per_100g': 36.0, 'fats_per_100g': 0.4,  'fiber_per_100g': 2.6,
     'is_local': true, 'typical_serving_g': 250,
     'description': 'Plantain mûr bouilli ou cuit à la vapeur'},

    {'name': 'Fufu de maïs',
     'category': 'Féculents locaux',
     'calories_per_100g': 360, 'proteins_per_100g': 8.0,
     'carbs_per_100g': 75.0, 'fats_per_100g': 4.0,  'fiber_per_100g': 2.5,
     'is_local': true, 'typical_serving_g': 300,
     'description': "Pâte ferme de farine de maïs cuite à l'eau"},

    {'name': 'Fufu de manioc',
     'category': 'Féculents locaux',
     'calories_per_100g': 335, 'proteins_per_100g': 3.0,
     'carbs_per_100g': 80.0, 'fats_per_100g': 0.3,  'fiber_per_100g': 2.0,
     'is_local': true, 'typical_serving_g': 300,
     'description': 'Pâte de manioc séché (cassava flour)'},

    {'name': 'Bâton de manioc (miondo/bobolo)',
     'category': 'Féculents locaux',
     'calories_per_100g': 180, 'proteins_per_100g': 1.0,
     'carbs_per_100g': 43.0, 'fats_per_100g': 0.3,  'fiber_per_100g': 2.0,
     'is_local': true, 'typical_serving_g': 200,
     'description': 'Manioc fermenté, cuit dans des feuilles de bananier'},

    {'name': 'Manioc bouilli',
     'category': 'Féculents locaux',
     'calories_per_100g': 160, 'proteins_per_100g': 1.4,
     'carbs_per_100g': 38.0, 'fats_per_100g': 0.3,  'fiber_per_100g': 1.8,
     'is_local': true, 'typical_serving_g': 200},

    {'name': 'Macabo bouilli',
     'category': 'Féculents locaux',
     'calories_per_100g': 105, 'proteins_per_100g': 1.7,
     'carbs_per_100g': 24.0, 'fats_per_100g': 0.3,  'fiber_per_100g': 1.5,
     'is_local': true, 'typical_serving_g': 250},

    {'name': 'Taro bouilli',
     'category': 'Féculents locaux',
     'calories_per_100g': 112, 'proteins_per_100g': 1.5,
     'carbs_per_100g': 26.0, 'fats_per_100g': 0.2,  'fiber_per_100g': 4.1,
     'is_local': true, 'typical_serving_g': 250},

    {'name': 'Igname bouillie',
     'category': 'Féculents locaux',
     'calories_per_100g': 118, 'proteins_per_100g': 1.5,
     'carbs_per_100g': 28.0, 'fats_per_100g': 0.2,  'fiber_per_100g': 4.1,
     'is_local': true, 'typical_serving_g': 250},

    {'name': 'Couscous de maïs',
     'category': 'Féculents locaux',
     'calories_per_100g': 370, 'proteins_per_100g': 8.0,
     'carbs_per_100g': 79.0, 'fats_per_100g': 3.0,  'fiber_per_100g': 2.5,
     'is_local': true, 'typical_serving_g': 250,
     'description': 'Semoule de maïs cuite'},

    {'name': 'Patate douce cuite',
     'category': 'Féculents locaux',
     'calories_per_100g': 90,  'proteins_per_100g': 2.0,
     'carbs_per_100g': 20.7, 'fats_per_100g': 0.1,  'fiber_per_100g': 3.3,
     'is_local': true, 'typical_serving_g': 200},

    // ══════════════════════════════════════════════════════════════════════════
    // PROTÉINES LOCALES
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Tilapia grillé',
     'category': 'Protéines locales',
     'calories_per_100g': 128, 'proteins_per_100g': 26.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 2.7,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 200,
     'description': 'Tilapia grillé ou braisé'},

    {'name': 'Poisson fumé',
     'category': 'Protéines locales',
     'calories_per_100g': 280, 'proteins_per_100g': 40.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 14.0, 'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 80,
     'description': 'Poisson séché fumé, utilisé pour aromatiser les sauces'},

    {'name': 'Machoiron grillé',
     'category': 'Protéines locales',
     'calories_per_100g': 130, 'proteins_per_100g': 25.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 3.0,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 200,
     'description': 'Silure (catfish) grillé au charbon'},

    {'name': 'Capitaine (kongolo) grillé',
     'category': 'Protéines locales',
     'calories_per_100g': 125, 'proteins_per_100g': 24.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 2.5,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 200},

    {'name': 'Crevettes fraîches cuites',
     'category': 'Protéines locales',
     'calories_per_100g': 99,  'proteins_per_100g': 21.0,
     'carbs_per_100g': 0.2,  'fats_per_100g': 1.1,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 150},

    {'name': 'Bœuf bouilli (viande locale)',
     'category': 'Protéines locales',
     'calories_per_100g': 215, 'proteins_per_100g': 26.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 12.0, 'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 150},

    {'name': 'Viande de chèvre grillée',
     'category': 'Protéines locales',
     'calories_per_100g': 143, 'proteins_per_100g': 27.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 3.5,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 150},

    {'name': 'Poulet grillé (local)',
     'category': 'Protéines locales',
     'calories_per_100g': 170, 'proteins_per_100g': 28.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 6.5,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 200},

    {'name': 'Arachides grillées (cacahuètes)',
     'category': 'Protéines locales',
     'calories_per_100g': 567, 'proteins_per_100g': 26.0,
     'carbs_per_100g': 16.0, 'fats_per_100g': 49.0, 'fiber_per_100g': 8.5,
     'is_local': true, 'typical_serving_g': 50},

    {'name': 'Graines de courge (njanssang)',
     'category': 'Protéines locales',
     'calories_per_100g': 446, 'proteins_per_100g': 25.0,
     'carbs_per_100g': 18.0, 'fats_per_100g': 36.0, 'fiber_per_100g': 6.0,
     'is_local': true, 'typical_serving_g': 30,
     'description': 'Graines séchées utilisées comme condiment dans les sauces'},

    // ══════════════════════════════════════════════════════════════════════════
    // LÉGUMES LOCAUX
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Gombo cuit',
     'category': 'Légumes locaux',
     'calories_per_100g': 33,  'proteins_per_100g': 2.0,
     'carbs_per_100g': 7.0,  'fats_per_100g': 0.2,  'fiber_per_100g': 3.2,
     'is_local': true, 'typical_serving_g': 100},

    {'name': 'Feuilles de bitter leaf (ndolé brut)',
     'category': 'Légumes locaux',
     'calories_per_100g': 50,  'proteins_per_100g': 5.0,
     'carbs_per_100g': 7.0,  'fats_per_100g': 0.8,  'fiber_per_100g': 4.0,
     'is_local': true, 'typical_serving_g': 80},

    {'name': 'Waterleaf cuit',
     'category': 'Légumes locaux',
     'calories_per_100g': 20,  'proteins_per_100g': 2.0,
     'carbs_per_100g': 3.5,  'fats_per_100g': 0.2,  'fiber_per_100g': 1.5,
     'is_local': true, 'typical_serving_g': 100},

    {'name': 'Njama-njama (haricots verts africains)',
     'category': 'Légumes locaux',
     'calories_per_100g': 55,  'proteins_per_100g': 3.0,
     'carbs_per_100g': 9.0,  'fats_per_100g': 0.5,  'fiber_per_100g': 3.5,
     'is_local': true, 'typical_serving_g': 150,
     'description': 'Légume vert sauté typique du Nord-Ouest Cameroun'},

    {'name': 'Tomates locales',
     'category': 'Légumes locaux',
     'calories_per_100g': 18,  'proteins_per_100g': 0.9,
     'carbs_per_100g': 3.9,  'fats_per_100g': 0.2,  'fiber_per_100g': 1.2,
     'is_local': true, 'typical_serving_g': 100},

    {'name': 'Oignons',
     'category': 'Légumes locaux',
     'calories_per_100g': 40,  'proteins_per_100g': 1.1,
     'carbs_per_100g': 9.3,  'fats_per_100g': 0.1,  'fiber_per_100g': 1.7,
     'is_local': true, 'typical_serving_g': 60},

    {'name': 'Chou cuit',
     'category': 'Légumes locaux',
     'calories_per_100g': 25,  'proteins_per_100g': 1.5,
     'carbs_per_100g': 5.0,  'fats_per_100g': 0.1,  'fiber_per_100g': 2.5,
     'is_local': true, 'typical_serving_g': 150},

    {'name': 'Huile de palme',
     'category': 'Légumes locaux',
     'calories_per_100g': 884, 'proteins_per_100g': 0.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 100.0, 'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 15,
     'description': 'Huile extraite du fruit du palmier à huile'},

    // ══════════════════════════════════════════════════════════════════════════
    // FRUITS LOCAUX
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Safou (prune africaine)',
     'category': 'Fruits locaux',
     'calories_per_100g': 200, 'proteins_per_100g': 3.0,
     'carbs_per_100g': 7.0,  'fats_per_100g': 18.0, 'fiber_per_100g': 6.0,
     'is_local': true, 'typical_serving_g': 150,
     'description': 'Fruit de palmier africain riche en acides gras'},

    {'name': 'Mangue',
     'category': 'Fruits locaux',
     'calories_per_100g': 60,  'proteins_per_100g': 0.8,
     'carbs_per_100g': 15.0, 'fats_per_100g': 0.4,  'fiber_per_100g': 1.6,
     'is_local': true, 'typical_serving_g': 200},

    {'name': 'Papaye',
     'category': 'Fruits locaux',
     'calories_per_100g': 43,  'proteins_per_100g': 0.5,
     'carbs_per_100g': 11.0, 'fats_per_100g': 0.3,  'fiber_per_100g': 1.7,
     'is_local': true, 'typical_serving_g': 200},

    {'name': 'Ananas',
     'category': 'Fruits locaux',
     'calories_per_100g': 50,  'proteins_per_100g': 0.5,
     'carbs_per_100g': 13.0, 'fats_per_100g': 0.1,  'fiber_per_100g': 1.4,
     'is_local': true, 'typical_serving_g': 200},

    {'name': 'Banane (locale)',
     'category': 'Fruits locaux',
     'calories_per_100g': 89,  'proteins_per_100g': 1.1,
     'carbs_per_100g': 23.0, 'fats_per_100g': 0.3,  'fiber_per_100g': 2.6,
     'is_local': true, 'typical_serving_g': 120},

    {'name': 'Goyave',
     'category': 'Fruits locaux',
     'calories_per_100g': 68,  'proteins_per_100g': 2.5,
     'carbs_per_100g': 14.0, 'fats_per_100g': 1.0,  'fiber_per_100g': 5.0,
     'is_local': true, 'typical_serving_g': 150},

    {'name': 'Noix de coco (chair fraîche)',
     'category': 'Fruits locaux',
     'calories_per_100g': 354, 'proteins_per_100g': 3.3,
     'carbs_per_100g': 15.0, 'fats_per_100g': 33.0, 'fiber_per_100g': 9.0,
     'is_local': true, 'typical_serving_g': 80},

    {'name': 'Avocat',
     'category': 'Fruits locaux',
     'calories_per_100g': 160, 'proteins_per_100g': 2.0,
     'carbs_per_100g': 8.5,  'fats_per_100g': 14.7, 'fiber_per_100g': 6.7,
     'is_local': true, 'typical_serving_g': 150},

    // ══════════════════════════════════════════════════════════════════════════
    // PETIT-DÉJEUNER CAMEROUNAIS
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Bouillie de maïs',
     'category': 'Petit-déjeuner',
     'calories_per_100g': 95,  'proteins_per_100g': 2.0,
     'carbs_per_100g': 20.0, 'fats_per_100g': 0.8,  'fiber_per_100g': 1.5,
     'is_local': true, 'typical_serving_g': 350,
     'description': 'Bouillie onctueuse de farine de maïs, sucrée ou salée'},

    {'name': 'Bouillie de mil / sorgho',
     'category': 'Petit-déjeuner',
     'calories_per_100g': 98,  'proteins_per_100g': 3.0,
     'carbs_per_100g': 21.0, 'fats_per_100g': 0.8,  'fiber_per_100g': 2.0,
     'is_local': true, 'typical_serving_g': 350},

    {'name': 'Beignets de haricots (accra)',
     'category': 'Petit-déjeuner',
     'calories_per_100g': 290, 'proteins_per_100g': 12.0,
     'carbs_per_100g': 35.0, 'fats_per_100g': 12.0, 'fiber_per_100g': 4.0,
     'is_local': true, 'typical_serving_g': 150,
     'description': 'Beignets frits à base de pâte de haricots'},

    {'name': 'Beignets de plantain',
     'category': 'Petit-déjeuner',
     'calories_per_100g': 260, 'proteins_per_100g': 2.0,
     'carbs_per_100g': 38.0, 'fats_per_100g': 12.0, 'fiber_per_100g': 2.5,
     'is_local': true, 'typical_serving_g': 150},

    {'name': 'Haricots rouges sautés (petit-déj)',
     'category': 'Petit-déjeuner',
     'calories_per_100g': 135, 'proteins_per_100g': 8.5,
     'carbs_per_100g': 20.0, 'fats_per_100g': 2.5,  'fiber_per_100g': 5.0,
     'is_local': true, 'typical_serving_g': 250},

    {'name': 'Omelette (2 œufs)',
     'category': 'Petit-déjeuner',
     'calories_per_100g': 155, 'proteins_per_100g': 11.0,
     'carbs_per_100g': 1.5,  'fats_per_100g': 11.5, 'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 120},

    {'name': 'Pain beurre (tartine)',
     'category': 'Petit-déjeuner',
     'calories_per_100g': 340, 'proteins_per_100g': 7.0,
     'carbs_per_100g': 42.0, 'fats_per_100g': 16.0, 'fiber_per_100g': 2.0,
     'is_local': false, 'typical_serving_g': 100},

    // ══════════════════════════════════════════════════════════════════════════
    // BOISSONS
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Eau',
     'category': 'Boissons',
     'calories_per_100g': 0,   'proteins_per_100g': 0.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 0.0,  'fiber_per_100g': 0.0,
     'is_local': false, 'typical_serving_g': 250},

    {'name': 'Jus de bissap (hibiscus)',
     'category': 'Boissons',
     'calories_per_100g': 45,  'proteins_per_100g': 0.5,
     'carbs_per_100g': 10.0, 'fats_per_100g': 0.1,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 250,
     'description': "Infusion de fleurs d'hibiscus sucrée, servie froide"},

    {'name': 'Jus de gingembre local',
     'category': 'Boissons',
     'calories_per_100g': 35,  'proteins_per_100g': 0.2,
     'carbs_per_100g': 8.0,  'fats_per_100g': 0.1,  'fiber_per_100g': 0.0,
     'is_local': true, 'typical_serving_g': 250},

    {'name': 'Jus de mangue naturel',
     'category': 'Boissons',
     'calories_per_100g': 55,  'proteins_per_100g': 0.5,
     'carbs_per_100g': 13.0, 'fats_per_100g': 0.2,  'fiber_per_100g': 0.3,
     'is_local': true, 'typical_serving_g': 250},

    // ══════════════════════════════════════════════════════════════════════════
    // CÉRÉALES (international)
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Riz blanc cuit',
     'category': 'Céréales',
     'calories_per_100g': 130, 'proteins_per_100g': 2.7,
     'carbs_per_100g': 28.2, 'fats_per_100g': 0.3,  'fiber_per_100g': 0.4,
     'is_local': false, 'typical_serving_g': 200},

    {'name': 'Pâtes cuites',
     'category': 'Céréales',
     'calories_per_100g': 158, 'proteins_per_100g': 5.8,
     'carbs_per_100g': 31.0, 'fats_per_100g': 0.9,  'fiber_per_100g': 1.8,
     'is_local': false, 'typical_serving_g': 200},

    {'name': 'Pain blanc',
     'category': 'Céréales',
     'calories_per_100g': 265, 'proteins_per_100g': 9.0,
     'carbs_per_100g': 49.0, 'fats_per_100g': 3.2,  'fiber_per_100g': 2.7,
     'is_local': false, 'typical_serving_g': 80},

    {'name': 'Haricots rouges cuits',
     'category': 'Céréales',
     'calories_per_100g': 127, 'proteins_per_100g': 8.7,
     'carbs_per_100g': 22.0, 'fats_per_100g': 0.5,  'fiber_per_100g': 6.4,
     'is_local': false, 'typical_serving_g': 200},

    // ══════════════════════════════════════════════════════════════════════════
    // PROTÉINES (international)
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Poulet rôti (sans peau)',
     'category': 'Protéines',
     'calories_per_100g': 165, 'proteins_per_100g': 31.0,
     'carbs_per_100g': 0.0,  'fats_per_100g': 3.6,  'fiber_per_100g': 0.0,
     'is_local': false, 'typical_serving_g': 150},

    {'name': 'Œuf entier',
     'category': 'Protéines',
     'calories_per_100g': 155, 'proteins_per_100g': 13.0,
     'carbs_per_100g': 1.1,  'fats_per_100g': 10.6, 'fiber_per_100g': 0.0,
     'is_local': false, 'typical_serving_g': 60},

    {'name': 'Thon en boîte (naturel)',
     'category': 'Protéines',
     'calories_per_100g': 116, 'proteins_per_100g': 25.5,
     'carbs_per_100g': 0.0,  'fats_per_100g': 1.0,  'fiber_per_100g': 0.0,
     'is_local': false, 'typical_serving_g': 100},

    {'name': 'Sardines en boîte',
     'category': 'Protéines',
     'calories_per_100g': 208, 'proteins_per_100g': 24.6,
     'carbs_per_100g': 0.0,  'fats_per_100g': 11.5, 'fiber_per_100g': 0.0,
     'is_local': false, 'typical_serving_g': 125},

    // ══════════════════════════════════════════════════════════════════════════
    // LAITIERS
    // ══════════════════════════════════════════════════════════════════════════
    {'name': 'Lait entier',
     'category': 'Laitiers',
     'calories_per_100g': 61,  'proteins_per_100g': 3.2,
     'carbs_per_100g': 4.8,  'fats_per_100g': 3.3,  'fiber_per_100g': 0.0,
     'is_local': false, 'typical_serving_g': 250},

    {'name': 'Yaourt nature',
     'category': 'Laitiers',
     'calories_per_100g': 59,  'proteins_per_100g': 3.5,
     'carbs_per_100g': 4.7,  'fats_per_100g': 3.3,  'fiber_per_100g': 0.0,
     'is_local': false, 'typical_serving_g': 125},
  ];

  // ── API publique ───────────────────────────────────────────────────────────

  /// Peuple Firestore si la collection est vide ou presque (< 5 docs).
  /// Appelée automatiquement au premier lancement.
  static Future<void> seedIfEmpty() async {
    final snap = await _db.collection('foods').limit(5).get();
    if (snap.size >= 5) return; // déjà peuplé
    await _doSeed();
  }

  /// Peuple ou complète Firestore (ne duplique jamais un aliment existant).
  /// Utilisé par le bouton admin.
  static Future<int> seedAll() async {
    return _doSeed();
  }

  // ── Implémentation ─────────────────────────────────────────────────────────

  static Future<int> _doSeed() async {
    // Récupère les noms déjà présents
    final existing = await _db.collection('foods').get();
    final existingNames = existing.docs
        .map((d) => d.data()['name'] as String? ?? '')
        .toSet();

    final batch = _db.batch();
    int count = 0;

    for (final food in _foods) {
      final name = food['name'] as String;
      if (existingNames.contains(name)) continue;

      final ref = _db.collection('foods').doc();
      batch.set(ref, {
        'name':               name,
        'category':           food['category'],
        'calories_per_100g':  (food['calories_per_100g'] as num).toDouble(),
        'proteins_per_100g':  (food['proteins_per_100g'] as num).toDouble(),
        'carbs_per_100g':     (food['carbs_per_100g']    as num).toDouble(),
        'fats_per_100g':      (food['fats_per_100g']     as num).toDouble(),
        'fiber_per_100g':     (food['fiber_per_100g']    as num).toDouble(),
        'is_local':           food['is_local'] as bool,
        'typical_serving_g':  (food['typical_serving_g'] as num).toDouble(),
        'description':        food['description'] ?? '',
      });
      count++;

      // Firestore batch max = 500 opérations
      if (count % 490 == 0) {
        await batch.commit();
      }
    }

    if (count > 0) await batch.commit();
    return count;
  }
}
