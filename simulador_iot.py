"""Ingestao: gera a telemetria e publica na fila (dados/fila.jsonl).

Publica 5 eventos validos, 1 duplicado (mesmo event_id) e 1 invalido.
"""
import json
import random
import time
import uuid
from datetime import datetime, timezone
from pathlib import Path

DEVICE_ID = "sensor-7876"
FILA = Path("dados/fila.jsonl")


def gerar_evento():
    return {
        "event_id": str(uuid.uuid4()),
        "device_id": DEVICE_ID,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "temperatura_c": round(random.uniform(18.0, 42.0), 2),
        "umidade_pct": round(random.uniform(30.0, 85.0), 1),
    }


def main():
    eventos = [("normal", gerar_evento()) for _ in range(5)]
    invalido = gerar_evento()
    invalido["temperatura_c"] = "erro_de_leitura"
    eventos.insert(3, ("DUPLICADO", eventos[1][1]))  # repete o 2o evento
    eventos.insert(5, ("INVALIDO", invalido))

    FILA.parent.mkdir(exist_ok=True)
    with FILA.open("w") as fila:
        for n, (tipo, evento) in enumerate(eventos, 1):
            fila.write(json.dumps(evento) + "\n")
            print(f"[INGESTAO] {n}/{len(eventos)} {tipo}: {json.dumps(evento)}", flush=True)
            time.sleep(1)
    print(f"[INGESTAO] {len(eventos)} mensagens publicadas em {FILA}")


if __name__ == "__main__":
    main()
