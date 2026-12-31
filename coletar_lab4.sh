#!/usr/bin/env bash
# Gera o arquivo de entrega do Lab 4, em duas etapas:
#   1) bash coletar_lab4.sh pipeline             roda simulador e consumidor
#   2) bash coletar_lab4.sh publicado URL        consulta a API ja publicada
set -euo pipefail
cd "$(dirname "$0")"
DIGITOS=$(grep -oE 'aluno-[0-9]{4}' app.py | head -1 | cut -d- -f2)
SAIDA="entrega-lab4-${DIGITOS}.txt"
echo "[info] pasta: $PWD"
echo "[info] saida: $PWD/$SAIDA"

# Mostra o comando e, embaixo, a saida dele sem nenhum corte
rodar() { echo "\$ $*"; "$@" 2>&1; echo; }

case "${1:-}" in
  pipeline)
    echo "[info] gerando eventos novos e recomecando o arquivo de saida"
    { rodar date; rodar python3 simulador_iot.py; rodar python3 consumidor.py; } | tee "$SAIDA"
    echo "[info] proximo passo: enviar dados/resumo.json ao GitHub e publicar"
    ;;
  publicado)
    URL="${2:-}"; URL="${URL%/}"; URL="${URL%/resumo}"
    [[ "$URL" == http* ]] || { echo "[erro] faltou a URL. Ex.: bash coletar_lab4.sh publicado https://NOME.onrender.com"; exit 1; }
    [ -f "$SAIDA" ] || { echo "[erro] rode antes: bash coletar_lab4.sh pipeline"; exit 1; }
    echo "[info] acordando a API (no plano gratuito pode levar 1 minuto): $URL/health"
    curl -sS -f --max-time 180 -o /dev/null "$URL/health" || { echo "[erro] a API nao respondeu."; exit 1; }
    echo "[info] comparando $URL/resumo com dados/resumo.json"
    if ! curl -sS -f "$URL/resumo" | python3 -c 'import json,sys; sys.exit(json.load(sys.stdin) != json.load(open("dados/resumo.json")))'; then
      echo "[erro] o resumo publicado nao e o desta execucao. Confira o git push e o deploy."; exit 1
    fi
    echo "[ok] sao iguais"
    { rodar date; rodar curl -v --no-progress-meter "$URL/resumo"; } | tee -a "$SAIDA"
    echo "[info] pronto. Anexe no Moodle: $PWD/$SAIDA"
    ;;
  *) echo "Uso: bash coletar_lab4.sh pipeline | publicado URL"; exit 1;;
esac
