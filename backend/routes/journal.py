from datetime import date as date_type, timedelta
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from firebase_admin import db as rtdb

from models import meal_to_dict

journal_bp = Blueprint('journal', __name__)


# ── Private helpers ───────────────────────────────────────────────────────────

def _user_target(uid: str) -> float:
    data = rtdb.reference(f'/users/{uid}').get() or {}
    return data.get('daily_calories') or 2000.0


def _meals_for_date(uid: str, date_str: str) -> list[tuple]:
    """Return sorted list of (mid, meal_data) for a given date."""
    nodes = (
        rtdb.reference(f'/meals/{uid}')
        .order_by_child('date')
        .equal_to(date_str)
        .get() or {}
    )
    return sorted(nodes.items())


def _day_summary(uid: str, date_str: str, daily_target: float, include_meals=False) -> dict:
    pairs = _meals_for_date(uid, date_str)
    meals = [m for _, m in pairs]

    total_cal  = sum(m.get('total_calories', 0) for m in meals)
    total_prot = sum(m.get('total_proteins', 0) for m in meals)
    total_carb = sum(m.get('total_carbs',    0) for m in meals)
    total_fat  = sum(m.get('total_fats',     0) for m in meals)

    summary = {
        'date':            date_str,
        'total_calories':  round(total_cal,  1),
        'total_proteins':  round(total_prot, 1),
        'total_carbs':     round(total_carb, 1),
        'total_fats':      round(total_fat,  1),
        'target_calories': daily_target,
        'progress_pct':    round(min(100, total_cal / daily_target * 100) if daily_target else 0, 1),
        'meal_count':      len(meals),
    }
    if include_meals:
        summary['meals'] = [meal_to_dict(mid, mdata) for mid, mdata in pairs]
    return summary


# ── Routes ────────────────────────────────────────────────────────────────────

@journal_bp.route('/daily', methods=['GET'])
@jwt_required()
def daily():
    uid      = get_jwt_identity()
    date_str = request.args.get('date', date_type.today().isoformat())
    try:
        date_type.fromisoformat(date_str)
    except ValueError:
        return jsonify({'error': 'Format de date invalide'}), 400

    target  = _user_target(uid)
    summary = _day_summary(uid, date_str, target, include_meals=True)
    return jsonify(summary), 200


@journal_bp.route('/weekly', methods=['GET'])
@jwt_required()
def weekly():
    uid      = get_jwt_identity()
    end_date = date_type.today()
    target   = _user_target(uid)

    days = []
    for i in range(6, -1, -1):
        ds = (end_date - timedelta(days=i)).isoformat()
        days.append(_day_summary(uid, ds, target))

    return jsonify({'days': days, 'target_calories': target}), 200


@journal_bp.route('/history', methods=['GET'])
@jwt_required()
def history():
    uid       = get_jwt_identity()
    days_back = min(int(request.args.get('days', 30)), 90)
    end_date  = date_type.today()
    start_date = end_date - timedelta(days=days_back - 1)
    target    = _user_target(uid)

    # Fetch all meals in the date range in one query
    nodes = (
        rtdb.reference(f'/meals/{uid}')
        .order_by_child('date')
        .start_at(start_date.isoformat())
        .end_at(end_date.isoformat())
        .get() or {}
    )

    by_date: dict[str, list] = {}
    for mdata in nodes.values():
        by_date.setdefault(mdata.get('date', ''), []).append(mdata)

    days = []
    for i in range(days_back):
        ds    = (end_date - timedelta(days=i)).isoformat()
        meals = by_date.get(ds, [])
        if meals:
            total_cal  = sum(m.get('total_calories', 0) for m in meals)
            total_prot = sum(m.get('total_proteins', 0) for m in meals)
            total_carb = sum(m.get('total_carbs',    0) for m in meals)
            total_fat  = sum(m.get('total_fats',     0) for m in meals)
            days.append({
                'date':            ds,
                'total_calories':  round(total_cal,  1),
                'total_proteins':  round(total_prot, 1),
                'total_carbs':     round(total_carb, 1),
                'total_fats':      round(total_fat,  1),
                'target_calories': target,
                'progress_pct':    round(min(100, total_cal / target * 100) if target else 0, 1),
                'meal_count':      len(meals),
            })

    return jsonify({'days': days, 'target_calories': target}), 200


@journal_bp.route('/stats', methods=['GET'])
@jwt_required()
def stats():
    uid        = get_jwt_identity()
    end_date   = date_type.today()
    start_date = end_date - timedelta(days=29)
    target     = _user_target(uid)

    nodes = (
        rtdb.reference(f'/meals/{uid}')
        .order_by_child('date')
        .start_at(start_date.isoformat())
        .end_at(end_date.isoformat())
        .get() or {}
    )

    by_date: dict[str, float] = {}
    for mdata in nodes.values():
        d = mdata.get('date', '')
        by_date[d] = by_date.get(d, 0) + mdata.get('total_calories', 0)

    active_days = len(by_date)
    avg_cal     = round(sum(by_date.values()) / active_days, 1) if active_days else 0

    return jsonify({
        'avg_daily_calories': avg_cal,
        'active_days':        active_days,
        'target_calories':    target,
        'adherence_pct':      round(min(100, avg_cal / target * 100) if target else 0, 1),
    }), 200
