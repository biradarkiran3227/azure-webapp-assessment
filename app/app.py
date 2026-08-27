import os
from flask import Flask, jsonify

app = Flask(__name__)

@app.get("/")
def index():
    return jsonify(
        application="azure-webapp-assessment",
        environment=os.getenv("APP_ENV", "local"),
        release=os.getenv("RELEASE_ID", "local")
    )

@app.get("/health")
def health():
    return jsonify(status="healthy"), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "8000")))
