FROM python:3.13-slim
WORKDIR /app
COPY . .
RUN pip install --no-cache-dir ".[dev]"
ENV COLUMNS=110
CMD ["pytest", "-q"]
