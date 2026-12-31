#!/usr/bin/env bash
# Cria a imagem, roda o conteiner e salva Dockerfile, .dockerignore e saidas em um .txt.
# Uso: bash coletar_docker.sh   (dentro de minha-app-cloud)
set -euo pipefail
cd "$(dirname "$0")"

DIGITOS=$(grep -oE 'aluno-[0-9]{4}' app.py | head -1 | cut -d- -f2)
IMAGEM="minha-app-cloud:${DIGITOS}-v1"
NOME="api-${DIGITOS}"
SAIDA="entrega-docker-${DIGITOS}.txt"

echo "[info] pasta:     $PWD"
echo "[info] docker:    $(command -v docker)"
echo "[info] imagem:    $IMAGEM"
echo "[info] conteiner: $NOME"
echo "[info] saida:     $PWD/$SAIDA"

echo "[info] removendo o conteiner $NOME de uma execucao anterior, se existir"
docker rm -f "$NOME" >/dev/null 2>&1 || true
if curl -s -o /dev/null http://localhost:8080/; then
  echo "[erro] ja existe algo na porta 8080. Pare esse processo e rode de novo."; exit 1
fi

echo "[info] rodando: docker build -t $IMAGEM ."
docker build -t "$IMAGEM" .
echo "[info] rodando: docker run -d -p 8080:8080 --name $NOME $IMAGEM"
docker run -d -p 8080:8080 --name "$NOME" "$IMAGEM"
trap 'echo "[info] parando e removendo o conteiner $NOME"; docker rm -f "$NOME" >/dev/null' EXIT
for _ in $(seq 30); do curl -s -o /dev/null http://localhost:8080/health && break; sleep 0.5; done
curl -s -o /dev/null http://localhost:8080/health || { echo "[erro] a API nao respondeu:"; docker logs "$NOME"; exit 1; }

# Mostra o comando e, embaixo, a saida dele sem nenhum corte
rodar() { echo "\$ $*"; "$@" 2>&1; echo; }

{
  rodar date
  rodar cat Dockerfile
  rodar cat .dockerignore
  rodar docker images minha-app-cloud
  rodar docker history "$IMAGEM"
  rodar docker ps --filter "name=$NOME"
  rodar curl -v --no-progress-meter http://localhost:8080/health
  rodar docker exec "$NOME" whoami
  rodar docker exec "$NOME" id
} | tee "$SAIDA"

echo "[info] pronto. Anexe no Moodle: $PWD/$SAIDA"
