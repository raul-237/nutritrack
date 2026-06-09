"""
Seed the Firebase Realtime Database with 50+ foods (including local African dishes).
Run: python seed_data.py
"""
from app import create_app
import firebase_db as fdb
from firebase_admin import db as rtdb

FOODS = [
    # ── Plats locaux africains ──────────────────────────────────────────────
    {'name': 'Ndolé (plat camerounais)', 'category': 'Plats locaux',
     'calories_per_100g': 180, 'proteins_per_100g': 15, 'carbs_per_100g': 8,
     'fats_per_100g': 10, 'fiber_per_100g': 3, 'is_local': True,
     'description': 'Plat à base de feuilles amères, cacahuètes et viande'},
    {'name': 'Poulet DG', 'category': 'Plats locaux',
     'calories_per_100g': 165, 'proteins_per_100g': 18, 'carbs_per_100g': 10,
     'fats_per_100g': 6, 'fiber_per_100g': 1.5, 'is_local': True,
     'description': 'Poulet sauté avec plantain mûr et légumes'},
    {'name': 'Eru (soupe)', 'category': 'Plats locaux',
     'calories_per_100g': 120, 'proteins_per_100g': 8, 'carbs_per_100g': 5,
     'fats_per_100g': 7, 'fiber_per_100g': 2.5, 'is_local': True,
     'description': "Soupe à base de feuilles d'eru et waterleaf"},
    {'name': 'Koki', 'category': 'Plats locaux',
     'calories_per_100g': 250, 'proteins_per_100g': 10, 'carbs_per_100g': 20,
     'fats_per_100g': 15, 'fiber_per_100g': 4, 'is_local': True,
     'description': "Gâteau de haricots à la vapeur à l'huile de palme"},
    {'name': 'Mbongo Tchobi', 'category': 'Plats locaux',
     'calories_per_100g': 150, 'proteins_per_100g': 15, 'carbs_per_100g': 3,
     'fats_per_100g': 9, 'fiber_per_100g': 1, 'is_local': True,
     'description': 'Poisson ou viande en sauce noire épicée'},
    {'name': 'Okok (feuilles de manioc)', 'category': 'Légumes locaux',
     'calories_per_100g': 97, 'proteins_per_100g': 7, 'carbs_per_100g': 13,
     'fats_per_100g': 2, 'fiber_per_100g': 4, 'is_local': True,
     'description': 'Feuilles de manioc pilées'},
    {'name': 'Fufu de maïs', 'category': 'Féculents locaux',
     'calories_per_100g': 360, 'proteins_per_100g': 8, 'carbs_per_100g': 75,
     'fats_per_100g': 4, 'fiber_per_100g': 2.5, 'is_local': True,
     'description': 'Pâte de maïs cuite'},
    {'name': 'Bâton de manioc', 'category': 'Féculents locaux',
     'calories_per_100g': 190, 'proteins_per_100g': 1, 'carbs_per_100g': 46,
     'fats_per_100g': 0.3, 'fiber_per_100g': 1.8, 'is_local': True,
     'description': 'Manioc fermenté et cuit dans des feuilles de bananier'},
    {'name': 'Macabo bouilli', 'category': 'Féculents locaux',
     'calories_per_100g': 105, 'proteins_per_100g': 1.7, 'carbs_per_100g': 24,
     'fats_per_100g': 0.3, 'fiber_per_100g': 1.5, 'is_local': True},
    {'name': 'Taro bouilli', 'category': 'Féculents locaux',
     'calories_per_100g': 112, 'proteins_per_100g': 1.5, 'carbs_per_100g': 26,
     'fats_per_100g': 0.2, 'fiber_per_100g': 4.1, 'is_local': True},
    {'name': 'Plantain frit', 'category': 'Féculents locaux',
     'calories_per_100g': 240, 'proteins_per_100g': 1.5, 'carbs_per_100g': 38,
     'fats_per_100g': 10, 'fiber_per_100g': 2.3, 'is_local': True},
    {'name': 'Plantain bouilli', 'category': 'Féculents locaux',
     'calories_per_100g': 122, 'proteins_per_100g': 1.3, 'carbs_per_100g': 32,
     'fats_per_100g': 0.4, 'fiber_per_100g': 2.3, 'is_local': True},
    {'name': 'Manioc bouilli', 'category': 'Féculents locaux',
     'calories_per_100g': 160, 'proteins_per_100g': 1.4, 'carbs_per_100g': 38,
     'fats_per_100g': 0.3, 'fiber_per_100g': 1.8, 'is_local': True},
    {'name': 'Igname bouillie', 'category': 'Féculents locaux',
     'calories_per_100g': 118, 'proteins_per_100g': 1.5, 'carbs_per_100g': 28,
     'fats_per_100g': 0.2, 'fiber_per_100g': 4.1, 'is_local': True},
    {'name': 'Mil / Sorgho', 'category': 'Céréales',
     'calories_per_100g': 329, 'proteins_per_100g': 11, 'carbs_per_100g': 68,
     'fats_per_100g': 3.5, 'fiber_per_100g': 8.5, 'is_local': True},
    {'name': 'Poisson fumé', 'category': 'Protéines locales',
     'calories_per_100g': 280, 'proteins_per_100g': 40, 'carbs_per_100g': 0,
     'fats_per_100g': 14, 'fiber_per_100g': 0, 'is_local': True},
    {'name': 'Tilapia grillé', 'category': 'Protéines locales',
     'calories_per_100g': 128, 'proteins_per_100g': 26, 'carbs_per_100g': 0,
     'fats_per_100g': 2.7, 'fiber_per_100g': 0, 'is_local': True},
    {'name': 'Arachides (cacahuètes)', 'category': 'Légumineuses',
     'calories_per_100g': 567, 'proteins_per_100g': 26, 'carbs_per_100g': 16,
     'fats_per_100g': 49, 'fiber_per_100g': 8.5, 'is_local': True},
    {'name': 'Huile de palme', 'category': 'Matières grasses',
     'calories_per_100g': 884, 'proteins_per_100g': 0, 'carbs_per_100g': 0,
     'fats_per_100g': 100, 'fiber_per_100g': 0, 'is_local': True},
    {'name': 'Gombo cuit', 'category': 'Légumes locaux',
     'calories_per_100g': 33, 'proteins_per_100g': 2, 'carbs_per_100g': 7,
     'fats_per_100g': 0.2, 'fiber_per_100g': 3.2, 'is_local': True},
    # ── Céréales & féculents ────────────────────────────────────────────────
    {'name': 'Riz blanc cuit', 'category': 'Céréales',
     'calories_per_100g': 130, 'proteins_per_100g': 2.7, 'carbs_per_100g': 28,
     'fats_per_100g': 0.3, 'fiber_per_100g': 0.4},
    {'name': 'Pain blanc', 'category': 'Céréales',
     'calories_per_100g': 265, 'proteins_per_100g': 9, 'carbs_per_100g': 49,
     'fats_per_100g': 3.2, 'fiber_per_100g': 2.7},
    {'name': 'Pâtes cuites', 'category': 'Céréales',
     'calories_per_100g': 131, 'proteins_per_100g': 5, 'carbs_per_100g': 25,
     'fats_per_100g': 1.1, 'fiber_per_100g': 1.8},
    {'name': 'Farine de blé', 'category': 'Céréales',
     'calories_per_100g': 364, 'proteins_per_100g': 10, 'carbs_per_100g': 76,
     'fats_per_100g': 1, 'fiber_per_100g': 2.7},
    {'name': 'Pomme de terre bouillie', 'category': 'Féculents',
     'calories_per_100g': 87, 'proteins_per_100g': 1.9, 'carbs_per_100g': 20,
     'fats_per_100g': 0.1, 'fiber_per_100g': 1.8},
    {'name': 'Patate douce cuite', 'category': 'Féculents locaux',
     'calories_per_100g': 86, 'proteins_per_100g': 1.6, 'carbs_per_100g': 20,
     'fats_per_100g': 0.1, 'fiber_per_100g': 3, 'is_local': True},
    # ── Protéines ───────────────────────────────────────────────────────────
    {'name': 'Poulet rôti (sans peau)', 'category': 'Viandes & Volailles',
     'calories_per_100g': 165, 'proteins_per_100g': 31, 'carbs_per_100g': 0,
     'fats_per_100g': 3.6, 'fiber_per_100g': 0},
    {'name': 'Bœuf maigre grillé', 'category': 'Viandes & Volailles',
     'calories_per_100g': 215, 'proteins_per_100g': 26, 'carbs_per_100g': 0,
     'fats_per_100g': 12, 'fiber_per_100g': 0},
    {'name': 'Œuf entier', 'category': 'Œufs & Produits laitiers',
     'calories_per_100g': 155, 'proteins_per_100g': 13, 'carbs_per_100g': 1.1,
     'fats_per_100g': 11, 'fiber_per_100g': 0},
    {'name': 'Thon en conserve (au naturel)', 'category': 'Poissons',
     'calories_per_100g': 116, 'proteins_per_100g': 25.5, 'carbs_per_100g': 0,
     'fats_per_100g': 1, 'fiber_per_100g': 0},
    {'name': 'Sardines en conserve', 'category': 'Poissons',
     'calories_per_100g': 208, 'proteins_per_100g': 24.6, 'carbs_per_100g': 0,
     'fats_per_100g': 11.5, 'fiber_per_100g': 0},
    {'name': 'Crevettes cuites', 'category': 'Poissons',
     'calories_per_100g': 99, 'proteins_per_100g': 21, 'carbs_per_100g': 0.2,
     'fats_per_100g': 1.1, 'fiber_per_100g': 0},
    {'name': 'Haricots rouges cuits', 'category': 'Légumineuses',
     'calories_per_100g': 127, 'proteins_per_100g': 8.7, 'carbs_per_100g': 22,
     'fats_per_100g': 0.5, 'fiber_per_100g': 6.4},
    {'name': 'Lentilles cuites', 'category': 'Légumineuses',
     'calories_per_100g': 116, 'proteins_per_100g': 9, 'carbs_per_100g': 20,
     'fats_per_100g': 0.4, 'fiber_per_100g': 7.9},
    {'name': 'Pois chiches cuits', 'category': 'Légumineuses',
     'calories_per_100g': 164, 'proteins_per_100g': 8.9, 'carbs_per_100g': 27,
     'fats_per_100g': 2.6, 'fiber_per_100g': 7.6},
    # ── Produits laitiers ───────────────────────────────────────────────────
    {'name': 'Lait entier', 'category': 'Œufs & Produits laitiers',
     'calories_per_100g': 61, 'proteins_per_100g': 3.2, 'carbs_per_100g': 4.8,
     'fats_per_100g': 3.3, 'fiber_per_100g': 0},
    {'name': 'Yaourt nature entier', 'category': 'Œufs & Produits laitiers',
     'calories_per_100g': 59, 'proteins_per_100g': 3.5, 'carbs_per_100g': 4.7,
     'fats_per_100g': 3.3, 'fiber_per_100g': 0},
    {'name': 'Fromage (type emmental)', 'category': 'Œufs & Produits laitiers',
     'calories_per_100g': 402, 'proteins_per_100g': 25, 'carbs_per_100g': 1.3,
     'fats_per_100g': 33, 'fiber_per_100g': 0},
    # ── Légumes ─────────────────────────────────────────────────────────────
    {'name': 'Tomates', 'category': 'Légumes',
     'calories_per_100g': 18, 'proteins_per_100g': 0.9, 'carbs_per_100g': 3.9,
     'fats_per_100g': 0.2, 'fiber_per_100g': 1.2},
    {'name': 'Oignons', 'category': 'Légumes',
     'calories_per_100g': 40, 'proteins_per_100g': 1.1, 'carbs_per_100g': 9.3,
     'fats_per_100g': 0.1, 'fiber_per_100g': 1.7},
    {'name': 'Épinards', 'category': 'Légumes',
     'calories_per_100g': 23, 'proteins_per_100g': 2.9, 'carbs_per_100g': 3.6,
     'fats_per_100g': 0.4, 'fiber_per_100g': 2.2},
    {'name': 'Carottes', 'category': 'Légumes',
     'calories_per_100g': 41, 'proteins_per_100g': 0.9, 'carbs_per_100g': 10,
     'fats_per_100g': 0.2, 'fiber_per_100g': 2.8},
    # ── Fruits ──────────────────────────────────────────────────────────────
    {'name': 'Banane', 'category': 'Fruits',
     'calories_per_100g': 89, 'proteins_per_100g': 1.1, 'carbs_per_100g': 23,
     'fats_per_100g': 0.3, 'fiber_per_100g': 2.6},
    {'name': 'Mangue', 'category': 'Fruits',
     'calories_per_100g': 60, 'proteins_per_100g': 0.8, 'carbs_per_100g': 15,
     'fats_per_100g': 0.4, 'fiber_per_100g': 1.6, 'is_local': True},
    {'name': 'Papaye', 'category': 'Fruits',
     'calories_per_100g': 43, 'proteins_per_100g': 0.5, 'carbs_per_100g': 11,
     'fats_per_100g': 0.3, 'fiber_per_100g': 1.7, 'is_local': True},
    {'name': 'Ananas', 'category': 'Fruits',
     'calories_per_100g': 50, 'proteins_per_100g': 0.5, 'carbs_per_100g': 13,
     'fats_per_100g': 0.1, 'fiber_per_100g': 1.4, 'is_local': True},
    {'name': 'Avocat', 'category': 'Fruits',
     'calories_per_100g': 160, 'proteins_per_100g': 2, 'carbs_per_100g': 9,
     'fats_per_100g': 15, 'fiber_per_100g': 6.7},
    {'name': 'Orange', 'category': 'Fruits',
     'calories_per_100g': 47, 'proteins_per_100g': 0.9, 'carbs_per_100g': 12,
     'fats_per_100g': 0.1, 'fiber_per_100g': 2.4},
    {'name': 'Pomme', 'category': 'Fruits',
     'calories_per_100g': 52, 'proteins_per_100g': 0.3, 'carbs_per_100g': 14,
     'fats_per_100g': 0.2, 'fiber_per_100g': 2.4},
    # ── Matières grasses & condiments ───────────────────────────────────────
    {"name": "Huile d'arachide", 'category': 'Matières grasses',
     'calories_per_100g': 884, 'proteins_per_100g': 0, 'carbs_per_100g': 0,
     'fats_per_100g': 100, 'fiber_per_100g': 0},
    {'name': 'Sucre blanc', 'category': 'Sucres',
     'calories_per_100g': 387, 'proteins_per_100g': 0, 'carbs_per_100g': 100,
     'fats_per_100g': 0, 'fiber_per_100g': 0},
    # ── Boissons ────────────────────────────────────────────────────────────
    {"name": "Jus d'orange naturel", 'category': 'Boissons',
     'calories_per_100g': 45, 'proteins_per_100g': 0.7, 'carbs_per_100g': 10.4,
     'fats_per_100g': 0.2, 'fiber_per_100g': 0.2},
    {'name': 'Lait de soja', 'category': 'Boissons',
     'calories_per_100g': 33, 'proteins_per_100g': 3.3, 'carbs_per_100g': 1.7,
     'fats_per_100g': 1.8, 'fiber_per_100g': 0.4},
]


def seed():
    create_app()   # initializes Firebase

    existing_foods = rtdb.reference('/foods').get() or {}
    existing_names = {v['name'] for v in existing_foods.values() if isinstance(v, dict)}

    if existing_names:
        print(f'{len(existing_names)} aliment(s) déjà en base. Ajout des nouveaux seulement.')

    added = 0
    for food_data in FOODS:
        if food_data['name'] not in existing_names:
            fid = fdb.next_id('foods')
            payload = {
                'name':              food_data['name'],
                'category':          food_data.get('category', 'Autre'),
                'calories_per_100g': float(food_data.get('calories_per_100g', 0)),
                'proteins_per_100g': float(food_data.get('proteins_per_100g', 0)),
                'carbs_per_100g':    float(food_data.get('carbs_per_100g',    0)),
                'fats_per_100g':     float(food_data.get('fats_per_100g',     0)),
                'fiber_per_100g':    float(food_data.get('fiber_per_100g',    0)),
                'is_local':          bool(food_data.get('is_local',           False)),
                'description':       food_data.get('description', ''),
            }
            rtdb.reference(f'/foods/{fid}').set(payload)
            added += 1

    total = len(rtdb.reference('/foods').get() or {})
    print(f'✓ {added} aliment(s) ajouté(s). Total en base: {total}')


if __name__ == '__main__':
    seed()
