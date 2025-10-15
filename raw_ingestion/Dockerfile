FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY ingest_siesa.py /app/
ENTRYPOINT ["python", "/app/ingest_siesa.py"]
