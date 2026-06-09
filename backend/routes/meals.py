from datetime import date as date_type
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from firebase_admin import db as rtdb

import firebase_db as fdb
from models import meal_to_dict
from services.nutrition import calculate_meal_totals, compute_health_score

meals_bp = Blueprint('meals', __name__)


@meals_bp.route('', methods=['POST'])
@jwt_required()
def add_meal():
    uid  = get_jwt_identity()
    data = request.get_json()
    if not data:
        return jsonify({'error': 'Données manquantes'}), 400

    meal_type    = data.get('meal_type', 'snack')
    meal_date_str = data.get('date')
    notes        = data.get('notes', '')
    items_data   = data.get('items', [])

    if not items_data:
        return jsonify({'error': 'Ajoutez au moins un aliment'}), 400

    try:
        meal_date = date_type.fromisoformat(meal_date_str) if meal_date_str else date_type.today()
    except ValueError:
        return jsonify({'error': 'Format de date invalide (YYYY-MM-DD)'}), 400

    # Validate foods and build embedded item data
    enriched   = []   # for totals calculation
    items_fb   = {}   # to persist in Firebase
    for item in items_data:
        fid   = str(item.get('food_id'))
        fdata = rtdb.reference(f'/foods/{fid}').get()
        if not fdata:
            return jsonify({'error': f'Aliment introuvable: {fid}'}), 404
        qty = float(item.get('quantity_g', 0))
        if qty <= 0:
            return jsonify({'error': f'Quantité invalide pour {fdata.get("name")}'}), 400

        iid = fdb.next_id('items')
        enriched.append({
            'quantity_g':       qty,
            'calories_per_100g': fdata.get('calories_per_100g', 0),
            'proteins_per_100g': fdata.get('proteins_per_100g', 0),
            'carbs_per_100g':    fdata.get('carbs_per_100g',    0),
            'fats_per_100g':     fdata.get('fats_per_100g',     0),
        })
        # Embed food data so reads never need a second Firebase query
        items_fb[str(iid)] = {
            'food_id':           int(fid) if fid.isdigit() else fid,
            'food_name':         fdata.get('name', ''),
            'quantity_g':        qty,
            'calories_per_100g': fdata.get('calories_per_100g', 0),
            'proteins_per_100g': fdata.get('proteins_per_100g', 0),
            'carbs_per_100g':    fdata.get('carbs_per_100g',    0),
            'fats_per_100g':     fdata.get('fats_per_100g',     0),
        }

    totals = calculate_meal_totals(enriched)

    user_data    = rtdb.reference(f'/users/{uid}').get() or {}
    daily_target = user_data.get('daily_calories') or 2000
    health_score = compute_health_score(
        totals['calories'], daily_target,
        totals['proteins'], totals['carbs'], totals['fats'],
    )

    mid = fdb.next_id('meals')
    meal_data = {
        'user_id':        int(uid),
        'date':           meal_date.isoformat(),
        'meal_type':      meal_type,
        'notes':          notes,
        'total_calories': totals['calories'],
        'total_proteins': totals['proteins'],
        'total_carbs':    totals['carbs'],
        'total_fats':     totals['fats'],
        'health_score':   health_score,
        'items':          items_fb,
    }
    rtdb.reference(f'/meals/{uid}/{mid}').set(meal_data)
    return jsonify({'meal': meal_to_dict(mid, meal_data)}), 201


@meals_bp.route('', methods=['GET'])
@jwt_required()
def get_meals():
    uid      = get_jwt_identity()
    date_str = request.args.get('date', date_type.today().isoformat())
    try:
        date_type.fromisoformat(date_str)
    except ValueError:
        return jsonify({'error': 'Format de date invalide'}), 400

    nodes = (
        rtdb.reference(f'/meals/{uid}')
        .order_by_child('date')
        .equal_to(date_str)
        .get() or {}
    )
    meals = [meal_to_dict(mid, mdata) for mid, mdata in sorted(nodes.items())]
    return jsonify({'meals': meals}), 200


@meals_bp.route('/<meal_id>', methods=['GET'])
@jwt_required()
def get_meal(meal_id):
    uid       = get_jwt_identity()
    meal_data = rtdb.reference(f'/meals/{uid}/{meal_id}').get()
    if not meal_data:
        return jsonify({'error': 'Repas introuvable'}), 404
    return jsonify({'meal': meal_to_dict(meal_id, meal_data)}), 200


@meals_bp.route('/<meal_id>', methods=['DELETE'])
@jwt_required()
def delete_meal(meal_id):
    uid      = get_jwt_identity()
    meal_ref = rtdb.reference(f'/meals/{uid}/{meal_id}')
    if not meal_ref.get():
        return jsonify({'error': 'Repas introuvable'}), 404
    meal_ref.delete()
    return jsonify({'message': 'Repas supprimé'}), 200
