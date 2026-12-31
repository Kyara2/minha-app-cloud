FROM python:3.11-slim
WORKDIR /app

# Dependencias primeiro: mudar o codigo nao refaz a instalacao (cache de camadas)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .
COPY dados/resumo.json dados/

# Usuario sem privilegios
RUN useradd -m appuser
USER appuser

EXPOSE 8080
# A nuvem informa a porta em PORT; localmente usa 8080
CMD ["sh", "-c", "exec python3 -m gunicorn --bind 0.0.0.0:${PORT:-8080} app:app"]
