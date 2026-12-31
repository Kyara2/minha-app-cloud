"""Processamento: le a fila, valida, ignora duplicados e gera o resumo.

- event_id e chave primaria no SQLite: o mesmo evento nunca conta duas vezes.
- Evento invalido vai para a tabela dlq (Dead-Letter Queue), sem travar a fila.
"""
import json
import sqlite3
from datetime import datetime, timezone
from pathlib import Path

FILA = Path("dados/fila.jsonl")
BANCO = Path("dados/eventos.db")
RESUMO = Path("dados/resumo.json")
LIMITE_ALERTA_C = 38.0


def motivo_invalido(e):
    """Devolve o motivo da rejeicao, ou None se o evento for valido."""
    for campo in ("event_id", "device_id", "timestamp"):
        if not isinstance(e.get(campo), str) or not e[campo]:
            return f"campo '{campo}' ausente ou invalido"
    for campo, minimo, maximo in (("temperatura_c", -40, 85), ("umidade_pct", 0, 100)):
        valor = e.get(campo)
        if isinstance(valor, bool) or not isinstance(valor, (int, float)):
            return f"campo '{campo}' nao e numero: {valor!r}"
        if not minimo <= valor <= maximo:
            return f"campo '{campo}' fora da faixa: {valor}"
    return None


def main():
    BANCO.unlink(missing_ok=True)  # cada execucao processa a fila do zero
    db = sqlite3.connect(BANCO)
    db.execute("CREATE TABLE eventos (event_id TEXT PRIMARY KEY, device_id TEXT,"
               " timestamp TEXT, temperatura_c REAL, umidade_pct REAL)")
    db.execute("CREATE TABLE dlq (mensagem TEXT, motivo TEXT)")

    def total():
        return db.execute("SELECT COUNT(*) FROM eventos").fetchone()[0]

    recebidos = duplicados = 0
    for linha in FILA.read_text().splitlines():
        recebidos += 1
        try:
            e = json.loads(linha)
            motivo = motivo_invalido(e) if isinstance(e, dict) else "nao e um objeto JSON"
        except json.JSONDecodeError:
            e, motivo = {}, "JSON malformado"

        if motivo:
            db.execute("INSERT INTO dlq VALUES (?, ?)", (linha, motivo))
            resultado = f"INVALIDO  -> isolado na DLQ ({motivo})"
        else:
            antes = total()
            db.execute("INSERT OR IGNORE INTO eventos VALUES (?, ?, ?, ?, ?)",
                       (e["event_id"], e["device_id"], e["timestamp"],
                        e["temperatura_c"], e["umidade_pct"]))
            if total() == antes:
                duplicados += 1
                resultado = f"DUPLICADO -> ignorado, event_id {e['event_id']} ja processado"
            else:
                resultado = f"OK        -> gravado, event_id {e['event_id']}"
        db.commit()
        print(f"[PROCESSAMENTO] msg {recebidos}: {resultado} | total valido: {total()}")

    media, minimo, maximo, umidade, alertas = db.execute(
        "SELECT ROUND(AVG(temperatura_c), 2), MIN(temperatura_c), MAX(temperatura_c),"
        " ROUND(AVG(umidade_pct), 1), COALESCE(SUM(temperatura_c > ?), 0) FROM eventos",
        (LIMITE_ALERTA_C,)).fetchone()
    resumo = {
        "aluno_id": "aluno-7876",
        "devices": [d for (d,) in db.execute("SELECT DISTINCT device_id FROM eventos")],
        "processado_em": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "mensagens_recebidas": recebidos,
        "eventos_validos": total(),
        "duplicados_ignorados": duplicados,
        "invalidos_na_dlq": db.execute("SELECT COUNT(*) FROM dlq").fetchone()[0],
        "temperatura_c": {"media": media, "minima": minimo, "maxima": maximo},
        "umidade_media_pct": umidade,
        "alertas_acima_de_38c": alertas,
    }
    db.close()
    RESUMO.write_text(json.dumps(resumo, indent=2) + "\n")
    print(f"[PROCESSAMENTO] resumo gravado em {RESUMO}:")
    print(json.dumps(resumo, indent=2))


if __name__ == "__main__":
    main()
