import json
import os
from pathlib import Path

from flask import Flask, jsonify, request

app = Flask(__name__)

# Dados simulados, guardados so em memoria (somem quando o processo reinicia)
ITENS = {}

# Gerado pelo consumidor.py e publicado junto com a API
RESUMO = Path(__file__).parent / "dados" / "resumo.json"


@app.route("/health", methods=["GET"])
def health():
    # 7876 = identificador do aluno (4 digitos, regra de autenticidade do curso)
    return jsonify({"status": "ok", "aluno_id": "aluno-7876"}), 200


@app.route("/resumo", methods=["GET"])
def resumo():
    if not RESUMO.exists():
        return jsonify({"erro": "resumo ainda nao processado"}), 404
    return jsonify(json.loads(RESUMO.read_text())), 200


@app.route("/itens/<item_id>", methods=["PUT"])
def upsert_item(item_id):
    dados = request.get_json(silent=True) or {}
    if "nome" not in dados:
        return jsonify({"erro": "campo 'nome' obrigatorio"}), 400
    ITENS[item_id] = {"id": item_id, "nome": dados["nome"]}
    return jsonify(ITENS[item_id]), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 8080)))
