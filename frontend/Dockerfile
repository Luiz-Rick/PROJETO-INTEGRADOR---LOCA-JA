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
CMD ["sh", "-c", "python3 -m http.server ${PORT:-8080}"]

