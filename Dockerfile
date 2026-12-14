# syntax=docker/dockerfile:1
#
# Imagen web de una de las dos aplicaciones (APP=staff o APP=backoffice): la compila con
# Flutter y la sirve con Caddy. Se construye desde infra (docker compose build app panel),
# que pasa las direcciones de producción. La tablet Android no sale de aquí: es una APK.

# ─── Compilación: la versión de Flutter de la aplicación ───
FROM debian:trixie-slim AS build

ARG FLUTTER_VERSION=3.50.3
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"
RUN flutter config --no-analytics --enable-web \
    && flutter precache --web

# Lo de arriba no depende de la aplicación: las dos imágenes lo comparten en la caché.
ARG APP
ARG EMBED_API_URL
ARG EMBED_IDENTITY_ISSUER
ARG EMBED_IDENTITY_CLIENT_ID

WORKDIR /src
COPY . .
WORKDIR /src/apps/${APP}
# --no-web-resources-cdn: CanvasKit se sirve desde aquí, no desde los servidores de Google.
RUN test -n "${APP}" && test -n "${EMBED_API_URL}" && test -n "${EMBED_IDENTITY_ISSUER}" \
    && flutter pub get \
    && flutter build web --release --no-web-resources-cdn \
        --dart-define=EMBED_API_URL="${EMBED_API_URL}" \
        --dart-define=EMBED_IDENTITY_ISSUER="${EMBED_IDENTITY_ISSUER}" \
        --dart-define=EMBED_IDENTITY_CLIENT_ID="${EMBED_IDENTITY_CLIENT_ID}"

# ─── Servir ───
FROM caddy:2.11-alpine
ARG APP
COPY --from=build /src/apps/${APP}/build/web /srv
# Cache-Control no-cache: el navegador guarda los ficheros pero pregunta si han cambiado
# (ETag). Los de Flutter no llevan huella en el nombre, y con una caché larga una tablet
# seguiría con la versión anterior después de desplegar.
COPY <<'EOF' /etc/caddy/Caddyfile
:8080 {
	root * /srv
	encode zstd gzip
	header Cache-Control "no-cache"
	try_files {path} /index.html
	file_server
}
EOF
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
    CMD wget -q --spider http://localhost:8080/ || exit 1
