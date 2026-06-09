import os
from datetime import timedelta


class Config:
    SECRET_KEY = os.environ.get('SECRET_KEY', 'nutritrack-dev-secret-2025')
    JWT_SECRET_KEY = os.environ.get('JWT_SECRET_KEY', 'nutritrack-jwt-secret-2025')
    JWT_ACCESS_TOKEN_EXPIRES = timedelta(days=30)
    CORS_ORIGINS = ['*']

    # Firebase Realtime Database
    FIREBASE_DATABASE_URL = os.environ.get(
        'FIREBASE_DATABASE_URL',
        'https://nutritrack-39587-default-rtdb.europe-west1.firebasedatabase.app/',
    )
    # Path to the service account JSON key downloaded from Firebase Console →
    # Project Settings → Service Accounts → Generate new private key.
    FIREBASE_CREDENTIALS_PATH = os.environ.get('FIREBASE_CREDENTIALS', 'serviceAccountKey.json')
