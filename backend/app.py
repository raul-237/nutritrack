from flask import Flask
from flask_cors import CORS
from flask_jwt_extended import JWTManager

from config import Config
import firebase_db


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    firebase_db.init_firebase(
        database_url=app.config['FIREBASE_DATABASE_URL'],
        credentials_path=app.config['FIREBASE_CREDENTIALS_PATH'],
    )

    JWTManager(app)
    CORS(app, origins='*')

    from routes.auth import auth_bp
    from routes.foods import foods_bp
    from routes.meals import meals_bp
    from routes.journal import journal_bp

    app.register_blueprint(auth_bp,    url_prefix='/api/auth')
    app.register_blueprint(foods_bp,   url_prefix='/api/foods')
    app.register_blueprint(meals_bp,   url_prefix='/api/meals')
    app.register_blueprint(journal_bp, url_prefix='/api/journal')

    @app.route('/api/health')
    def health():
        return {'status': 'ok', 'message': 'NutriTrack API is running'}, 200

    return app


if __name__ == '__main__':
    app = create_app()
    app.run(debug=True, host='0.0.0.0', port=5000)
