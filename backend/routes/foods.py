from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required
from firebase_admin import db as rtdb

import firebase_db as fdb
from models import food_to_dict

foods_bp = Blueprint('foods', __name__)


@foods_bp.route('', methods=['GET'])
@jwt_required()
def list_foods():
    q          = request.args.get('q', '').strip().lower()
    category   = request.args.get('category', '').strip()
    local_only = request.args.get('local', 'false').lower() == 'true'

    all_foods = rtdb.reference('/foods').get() or {}
    result = []
    for fid, fdata in all_foods.items():
        if not isinstance(fdata, dict):
            continue
        if local_only and not fdata.get('is_local', False):
            continue
        if category and fdata.get('category', '') != category:
            continue
        if q and q not in fdata.get('name', '').lower():
            continue
        result.append(food_to_dict(fid, fdata))

    result.sort(key=lambda x: x['name'])
    return jsonify({'foods': result[:100]}), 200


@foods_bp.route('/<food_id>', methods=['GET'])
@jwt_required()
def get_food(food_id):
    fdata = rtdb.reference(f'/foods/{food_id}').get()
    if not fdata:
        return jsonify({'error': 'Aliment introuvable'}), 404
    return jsonify({'food': food_to_dict(food_id, fdata)}), 200


@foods_bp.route('', methods=['POST'])
@jwt_required()
def add_food():
    data = request.get_json()
    if not data or not data.get('name') or data.get('calories_per_100g') is None:
        return jsonify({'error': 'Nom et calories requis'}), 400

    fid = fdb.next_id('foods')
    food_data = {
        'name':              data['name'].strip(),
        'category':          data.get('category', 'Autre'),
        'calories_per_100g': float(data['calories_per_100g']),
        'proteins_per_100g': float(data.get('proteins_per_100g', 0)),
        'carbs_per_100g':    float(data.get('carbs_per_100g',    0)),
        'fats_per_100g':     float(data.get('fats_per_100g',     0)),
        'fiber_per_100g':    float(data.get('fiber_per_100g',    0)),
        'is_local':          bool(data.get('is_local', False)),
        'description':       data.get('description', ''),
    }

    rtdb.reference(f'/foods/{fid}').set(food_data)
    return jsonify({'food': food_to_dict(fid, food_data)}), 201


@foods_bp.route('/categories', methods=['GET'])
@jwt_required()
def get_categories():
    all_foods = rtdb.reference('/foods').get() or {}
    cats = sorted({
        v.get('category', '')
        for v in all_foods.values()
        if isinstance(v, dict) and v.get('category')
    })
    return jsonify({'categories': cats}), 200
