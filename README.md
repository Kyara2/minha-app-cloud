# minha-app-cloud

API REST em Flask do Lab 1 (Módulo 4.2, Computação em Nuvem). Identificação: `aluno-7876`.

| Método | Rota | Resposta |
|---|---|---|
| GET | `/health` | 200 com o status da API |
| PUT | `/itens/<id>` | 200 com o item, ou 400 se faltar o campo `nome` |

## Como rodar

```bash
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
python3 app.py
```

A API responde em `http://localhost:8080`. Os dados são simulados e ficam só em memória.

## Custos e segurança

Este laboratório roda só no Google Cloud Shell, que é gratuito. Nenhuma VM, serviço do Cloud Run ou outro recurso cobrado é criado, e não é preciso ativar faturamento.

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
