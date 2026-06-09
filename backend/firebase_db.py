"""
Firebase Realtime Database helpers for NutriTrack.

Database URL: https://nutritrack-39587-default-rtdb.europe-west1.firebasedatabase.app/

Schema
------
/counters/{entity}          – auto-increment integer counters
/users/{uid}/               – user profile + credentials
/email_to_uid/{key}/        – email → uid index (for fast login lookup)
/foods/{fid}/               – food catalogue
/meals/{uid}/{mid}/         – meals with embedded items (food macros cached)
"""

import os
import firebase_admin
from firebase_admin import credentials, db as rtdb


def init_firebase(database_url: str, credentials_path: str | None = None) -> None:
    """Initialize Firebase Admin SDK. Safe to call multiple times."""
    if firebase_admin._apps:
        return

    opts = {'databaseURL': database_url}

    if credentials_path and os.path.exists(credentials_path):
        cred = credentials.Certificate(credentials_path)
        firebase_admin.initialize_app(cred, opts)
    else:
        # Fallback: Application Default Credentials (works with gcloud CLI login
        # or in GCP-hosted environments like Cloud Run / App Engine).
        firebase_admin.initialize_app(options=opts)


def ref(path: str):
    """Return a Firebase DatabaseReference for the given path."""
    return rtdb.reference(path)


def next_id(entity: str) -> int:
    """Atomically increment and return the next integer ID for an entity type."""
    counter_ref = rtdb.reference(f'/counters/{entity}')
    return counter_ref.transaction(lambda current: (current or 0) + 1)


def encode_email(email: str) -> str:
    """
    Encode an email address to be a valid Firebase key.
    Firebase keys cannot contain: . $ # [ ] /
    """
    return email.replace('.', '_DOT_').replace('@', '_AT_')
