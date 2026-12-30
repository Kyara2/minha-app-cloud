#!/usr/bin/env bash
# Mostra se algum projeto da sua conta Google Cloud pode gerar cobranca.
# SO LEITURA: nao cria, nao altera e nao apaga nada.
# Uso: bash verificar_custos.sh   (no Cloud Shell)
set -uo pipefail
# Impede o gcloud de fazer perguntas ou de oferecer a ativacao de APIs
export CLOUDSDK_CORE_DISABLE_PROMPTS=1
export CLOUDSDK_CORE_SHOULD_PROMPT_TO_ENABLE_API=false
PAINEL="https://console.cloud.google.com/billing/projects"

command -v gcloud >/dev/null || { echo "[erro] gcloud nao encontrado. Rode no Cloud Shell."; exit 1; }
echo "[info] gcloud: $(command -v gcloud)"

echo '[info] rodando: gcloud projects list --format="value(projectId)"'
if ! PROJETOS=$(gcloud projects list --format="value(projectId)"); then
  echo "[aviso] nao consegui listar os projetos. Confira em $PAINEL"; exit 2
fi
if [ -z "$PROJETOS" ]; then
  echo "[ok] nenhum projeto nesta conta: nao ha onde gerar cobranca."; exit 0
fi

COM=0; DUVIDA=0
for P in $PROJETOS; do
  echo "[info] rodando: gcloud billing projects describe $P --format=\"value(billingEnabled)\""
  if ! B=$(gcloud billing projects describe "$P" --format="value(billingEnabled)"); then
    echo "[aviso] $P: nao consegui ler. Confira em $PAINEL"; DUVIDA=1
  elif [ "$B" = "True" ]; then
    echo "[atencao] $P: faturamento ATIVO (pode gerar cobranca se houver recursos ligados)"; COM=1
  else
    echo "[ok] $P: sem faturamento"
  fi
done

echo
if [ $COM -eq 1 ]; then
  echo "[resultado] ha projeto com faturamento ativo. Este lab nao usa nenhum recurso pago dele."
elif [ $DUVIDA -eq 1 ]; then
  echo "[resultado] verificacao incompleta. Confira em $PAINEL"
else
  echo "[resultado] nenhum projeto com faturamento ativo."
fi
