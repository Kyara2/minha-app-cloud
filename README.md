# minha-app-cloud

API REST em Flask do Lab 1 (Módulo 4.2, Computação em Nuvem). Identificação: `aluno-7876`.

| Método | Rota | Resposta |
|---|---|---|
| GET | `/health` | 200 com o status da API |
| GET | `/resumo` | 200 com o resumo do pipeline IoT, ou 404 se ele ainda não rodou |
| PUT | `/itens/<id>` | 200 com o item, ou 400 se faltar o campo `nome` |

## Como rodar

```bash
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
python3 app.py
```

A API responde em `http://localhost:8080`. Os dados são simulados e ficam só em memória.

## Custos e segurança

O desenvolvimento roda no Google Cloud Shell, que é gratuito, e a API é publicada no plano gratuito do Render. Nenhuma VM ou outro recurso cobrado é criado.

Cuidados adotados:

- `verificar_custos.sh` mostra se algum projeto da conta tem faturamento ativo. Ele só lê, não altera nada.
- `coletar_evidencias.sh` encerra a API assim que termina os testes.
- O repositório não tem credenciais, e o `.gitignore` bloqueia `.env` e arquivos de chave.

## Testes e CI

`test_app.py` confere o `/health` e o contrato do `PUT /itens/<id>`. O GitHub Actions roda esses testes a cada push ou pull request (`.github/workflows/ci.yml`) e marca a execução como falha se algum quebrar.

```bash
pip install pytest
pytest -v
```

## Pipeline IoT (Lab 4)

```
simulador_iot.py -> dados/fila.jsonl -> consumidor.py -> SQLite + DLQ -> dados/resumo.json -> GET /resumo
```

- **Ingestão:** o simulador publica 7 mensagens do `sensor-7876`: 5 válidas, 1 duplicada e 1 inválida. Um arquivo faz o papel da fila; em produção seria um serviço como o Pub/Sub.
- **Duplicado:** o `event_id` é chave primária, então o mesmo evento não conta duas vezes.
- **Inválido:** vai para a tabela `dlq` com o motivo, sem travar os demais.
- **Publicação:** a API mostra o resumo da última execução enviada ao repositório.

```bash
python3 simulador_iot.py && python3 consumidor.py
```

## Docker

```bash
docker build -t minha-app-cloud:7876-v2 .
docker run -p 8080:8080 minha-app-cloud:7876-v2
```
