from flask import Blueprint, request, jsonify
from flask_jwt_extended import create_access_token, jwt_required, get_jwt_identity # type: ignore
from werkzeug.security import generate_password_hash, check_password_hash
from firebase_admin import db as rtdb

import firebase_db as fdb
from models import user_to_dict
from services.nutrition import calculate_daily_targets

auth_bp = Blueprint('auth', __name__)


# ── Helpers ───────────────────────────────────────────────────────────────────

def _get_user_data(uid: str) -> dict | None:
    return rtdb.reference(f'/users/{uid}').get()


# ── Routes ────────────────────────────────────────────────────────────────────

@auth_bp.route('/register', methods=['POST'])
def register():
    data = request.get_json()
    if not data:
        return jsonify({'error': 'Données manquantes'}), 400

    email    = data.get('email', '').strip().lower()
    password = data.get('password', '')
    name     = data.get('name', '').strip()

    if not email or not password or not name:
        return jsonify({'error': 'Email, mot de passe et nom sont requis'}), 400
    if len(password) < 6:
        return jsonify({'error': 'Le mot de passe doit contenir au moins 6 caractères'}), 400

    # Check email uniqueness via index
    email_key = fdb.encode_email(email)
    if rtdb.reference(f'/email_to_uid/{email_key}').get() is not None:
        return jsonify({'error': 'Cet email est déjà utilisé'}), 409

    uid = fdb.next_id('users')
    user_data = {
        'email':            email,
        'password_hash':    generate_password_hash(password),
        'name':             name,
        'profile_complete': False,
        'restrictions':     [],
    }

    rtdb.reference(f'/users/{uid}').set(user_data)
    rtdb.reference(f'/email_to_uid/{email_key}').set(uid)

    token = create_access_token(identity=str(uid))
    return jsonify({'token': token, 'user': user_to_dict(uid, user_data)}), 201


@auth_bp.route('/login', methods=['POST'])
def login():
    data = request.get_json()
    if not data:
        return jsonify({'error': 'Données manquantes'}), 400

    email    = data.get('email', '').strip().lower()
    password = data.get('password', '')

    email_key = fdb.encode_email(email)
    uid = rtdb.reference(f'/email_to_uid/{email_key}').get()
    if uid is None:
        return jsonify({'error': 'Email ou mot de passe incorrect'}), 401

    user_data = _get_user_data(str(uid))
    if not user_data or not check_password_hash(user_data.get('password_hash', ''), password):
        return jsonify({'error': 'Email ou mot de passe incorrect'}), 401

    token = create_access_token(identity=str(uid))
    return jsonify({'token': token, 'user': user_to_dict(uid, user_data)}), 200


@auth_bp.route('/me', methods=['GET'])
@jwt_required()
def me():
    uid = get_jwt_identity()
    user_data = _get_user_data(uid)
    if not user_data:
        return jsonify({'error': 'Utilisateur introuvable'}), 404
    return jsonify({'user': user_to_dict(uid, user_data)}), 200


@auth_bp.route('/profile', methods=['PUT'])
@jwt_required()
def update_profile():
    uid = get_jwt_identity()
    user_data = _get_user_data(uid)
    if not user_data:
        return jsonify({'error': 'Utilisateur introuvable'}), 404

    body = request.get_json()
    if not body:
        return jsonify({'error': 'Données manquantes'}), 400

    for field in ['age', 'sex', 'weight', 'height', 'activity_level', 'goal']:
        if field in body:
            user_data[field] = body[field]
    if 'restrictions' in body:
        user_data['restrictions'] = body['restrictions']

    if all(user_data.get(f) for f in ['age', 'sex', 'weight', 'height', 'activity_level', 'goal']):
        targets = calculate_daily_targets(
            user_data['sex'], user_data['weight'], user_data['height'],
            user_data['age'], user_data['activity_level'], user_data['goal'],
        )
        user_data.update({
            'daily_calories': targets['daily_calories'],
            'protein_target': targets['protein_target'],
            'carbs_target':   targets['carbs_target'],
            'fat_target':     targets['fat_target'],
            'profile_complete': True,
        })

    rtdb.reference(f'/users/{uid}').update(user_data)
    return jsonify({'user': user_to_dict(uid, user_data)}), 200


@auth_bp.route('/profile/name', methods=['PUT'])
@jwt_required()
def update_name():
    uid = get_jwt_identity()
    user_data = _get_user_data(uid)
    if not user_data:
        return jsonify({'error': 'Utilisateur introuvable'}), 404

    body = request.get_json()
    name = (body or {}).get('name', '').strip()
    if not name:
        return jsonify({'error': 'Nom requis'}), 400

    rtdb.reference(f'/users/{uid}/name').set(name)
    user_data['name'] = name
    return jsonify({'user': user_to_dict(uid, user_data)}), 200
