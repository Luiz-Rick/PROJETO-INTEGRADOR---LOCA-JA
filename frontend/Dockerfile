# 1. Compila o Flutter Web
FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
COPY . .
RUN flutter pub get
RUN flutter build web --release

# 2. Liga o servidor web na porta do Railway
FROM python:3.11-slim
WORKDIR /app
COPY --from=build /app/build/web .
COPY serve_web.py /usr/local/bin/serve_web.py
CMD ["python3", "/usr/local/bin/serve_web.py"]

