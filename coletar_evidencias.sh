ls ~#!/usr/bin/env bash
# Sobe a API, roda os curl -v da tarefa e salva a saida bruta em um .txt.
# Uso: bash coletar_evidencias.sh   (dentro de minha-app-cloud, com o venv ativo)
set -euo pipefail
cd "$(dirname "$0")"

DIGITOS=$(grep -oE 'aluno-[0-9]{4}' app.py | head -1 | cut -d- -f2)
SAIDA="evidencias-${DIGITOS}.txt"
URL="http://localhost:8080"

echo "[info] pasta:   $PWD"
echo "[info] python:  $(command -v python3)"
echo "[info] digitos: $DIGITOS (lidos de app.py)"
echo "[info] saida:   $PWD/$SAIDA"

if [ "$DIGITOS" = "0000" ]; then
  echo "[erro] app.py ainda tem aluno-0000. Troque pelos seus 4 digitos."; exit 1
fi
if curl -s -o /dev/null "$URL/health"; then
  echo "[erro] ja existe algo na porta 8080. Pare esse processo e rode de novo."; exit 1
fi

echo "[info] subindo: python3 app.py (log em $PWD/servidor.log)"
python3 app.py > servidor.log 2>&1 &
PID=$!
trap 'echo "[info] parando a API (pid $PID)"; kill $PID 2>/dev/null || true' EXIT
for _ in $(seq 20); do curl -s -o /dev/null "$URL/health" && break; sleep 0.5; done
curl -s -o /dev/null "$URL/health" || { echo "[erro] a API nao subiu:"; cat servidor.log; exit 1; }

# Mostra o comando exato e, embaixo, a saida dele sem nenhum corte
rodar() {
  printf '$'; printf ' %q' "$@"; printf '\n'
  "$@" 2>&1
  printf '\n'
}

{
  rodar date
  rodar curl -v --no-progress-meter -H "X-Aluno: aluno-$DIGITOS" "$URL/health"
  rodar curl -v --no-progress-meter -X PUT "$URL/itens/1" \
    -H "Content-Type: application/json" -H "X-Aluno: aluno-$DIGITOS" \
    -d "{\"tipo\":\"sensor-$DIGITOS\"}"
} | tee "$SAIDA"

echo "[info] pronto. Anexe no Moodle: $PWD/$SAIDA"
