# syntax=docker/dockerfile:1

# Debian-Basis statt Alpine: Chromium (für LIDL-Beleg-PDFs, siehe docs/api-lidlplus.md
# Abschnitt 4.4) ist gegen glibc gelinkt und läuft nicht auf Alpines musl.
# node:sqlite braucht ebenfalls keine native Compile-Toolchain, das bleibt unverändert einfach.
FROM node:26.15.0-bookworm-slim AS builder
WORKDIR /app
# `npm ci` statt `npm install`: installiert exakt den Stand aus package-lock.json (Lockfile ist
# Pflicht) -- ein Image-Build zieht damit nie stillschweigend neuere transitive Versionen als die
# lokal getesteten. legacy-peer-deps aus .npmrc gilt für npm ci genauso.
COPY package.json package-lock.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run build
RUN npm prune --omit=dev

FROM node:26.15.0-bookworm-slim AS runtime
WORKDIR /app
ENV NODE_ENV=production
# Von der CI mitgegeben (git describe, z.B. "v1.0.0"); ohne --build-arg beim lokalen
# `docker compose up --build` bleibt es bei "dev". Wird unten in der UI angezeigt.
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION
# node:sqlite ist in älteren 22.x-Patches noch hinter diesem Flag (in neueren
# Patches bereits Default-an) -- explizit setzen macht es versionsunabhängig sicher.
ENV NODE_OPTIONS=--experimental-sqlite
# gosu zum Rechte-Abgeben im Entrypoint (Debian-Äquivalent zu Alpines su-exec)
RUN groupadd -r bonsync && useradd -r -g bonsync bonsync

COPY --from=builder /app/build ./build
COPY server.js ./server.js
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./package.json
# Chromium aus Debian statt `playwright install`: Playwrights Browser-Download stürzt beim
# arm64-Build unter QEMU ab ("Illegal instruction"), apt-Pakete laufen dagegen auch emuliert
# durch. Das Debian-Paket zieht seine Shared Libraries selbst mit; htmlToPdf.ts startet es
# über CHROMIUM_PATH.
ENV CHROMIUM_PATH=/usr/bin/chromium
RUN apt-get update \
	# tesseract-ocr(-deu): lokale Texterkennung für fotografierte Kassenzettel (src/lib/server/ocr.ts)
	&& apt-get install -y --no-install-recommends chromium gosu tesseract-ocr tesseract-ocr-deu \
	&& rm -rf /var/lib/apt/lists/*
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Bewusst KEIN `USER bonsync` hier: der Container startet als root, damit der
# Entrypoint den gemounteten ./data-Ordner chownen kann, bevor er auf den
# unprivilegierten User wechselt (siehe docker-entrypoint.sh).
EXPOSE 3000
ENV PORT=3000
# Fotos von Kassenzetteln (Upload unter /receipts/neu) sind größer als das adapter-node-Standardlimit
# von 512 KB; der Server begrenzt selbst auf 10 MB pro Foto.
ENV BODY_SIZE_LIMIT=12M
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["node", "server.js"]
