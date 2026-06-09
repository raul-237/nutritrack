"""
Shared data helpers for the Firebase-backed NutriTrack API.
SQLAlchemy has been removed — all persistence goes through Firebase RTDB.
"""


def meal_to_dict(mid, meal_data: dict) -> dict:
    """Convert a Firebase meal node + its key into the API response shape."""
    items = []
    for iid, item in sorted((meal_data.get('items') or {}).items()):
        qty = item.get('quantity_g', 0)
        items.append({
            'id': int(iid) if str(iid).isdigit() else iid,
            'food_id': item.get('food_id', 0),
            'food_name': item.get('food_name', ''),
            'quantity_g': qty,
            'calories': round(item.get('calories_per_100g', 0) * qty / 100, 1),
            'proteins': round(item.get('proteins_per_100g', 0) * qty / 100, 1),
            'carbs':    round(item.get('carbs_per_100g',    0) * qty / 100, 1),
            'fats':     round(item.get('fats_per_100g',     0) * qty / 100, 1),
        })
    return {
        'id':             int(mid) if str(mid).isdigit() else mid,
        'user_id':        meal_data.get('user_id', 0),
        'date':           meal_data.get('date', ''),
        'meal_type':      meal_data.get('meal_type', ''),
        'notes':          meal_data.get('notes', ''),
        'total_calories': meal_data.get('total_calories', 0),
        'total_proteins': meal_data.get('total_proteins', 0),
        'total_carbs':    meal_data.get('total_carbs',    0),
        'total_fats':     meal_data.get('total_fats',     0),
        'health_score':   meal_data.get('health_score',  'green'),
        'items':          items,
    }


def user_to_dict(uid, data: dict) -> dict:
    """Convert a Firebase user node + its key into the public API response shape."""
    return {
        'id':               int(uid) if str(uid).isdigit() else uid,
        'email':            data.get('email', ''),
        'name':             data.get('name', ''),
        'age':              data.get('age'),
        'sex':              data.get('sex'),
        'weight':           data.get('weight'),
        'height':           data.get('height'),
        'activity_level':   data.get('activity_level'),
        'goal':             data.get('goal'),
        'restrictions':     data.get('restrictions') or [],
        'daily_calories':   data.get('daily_calories'),
        'protein_target':   data.get('protein_target'),
        'carbs_target':     data.get('carbs_target'),
        'fat_target':       data.get('fat_target'),
        'profile_complete': data.get('profile_complete', False),
    }


def food_to_dict(fid, data: dict) -> dict:
    """Convert a Firebase food node + its key into the API response shape."""
    return {
        'id':                int(fid) if str(fid).isdigit() else fid,
        'name':              data.get('name', ''),
        'category':          data.get('category', 'Autre'),
        'calories_per_100g': data.get('calories_per_100g', 0),
        'proteins_per_100g': data.get('proteins_per_100g', 0),
        'carbs_per_100g':    data.get('carbs_per_100g',    0),
        'fats_per_100g':     data.get('fats_per_100g',     0),
        'fiber_per_100g':    data.get('fiber_per_100g',    0),
        'is_local':          data.get('is_local',          False),
        'description':       data.get('description',       ''),
    }
