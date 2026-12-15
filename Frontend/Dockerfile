# Build the frontend once and serve the static result. The Vite development
# server must never run in a deployment: exposed to the network it allows
# remote code execution (CVE-2026-140097).
# Base images are pinned by digest: with the image already present no registry
# lookup is needed at startup, and builds do not change when the tag moves.
# To update: docker buildx imagetools inspect <image:tag>
FROM node:22-slim@sha256:bb1bfa8eeb0ecbb463fc52f1b689d147b73f53cc57ab6cf0d22eb27504e27070 AS build
WORKDIR /app
COPY package.json package-lock.json ./
# Exact versions from the lockfile, with integrity checks and no install scripts
RUN npm ci --ignore-scripts --no-audit --no-fund
COPY . .
# Vite embeds VITE_* variables into the bundle at build time
ARG VITE_BACKEND_IP
ENV VITE_BACKEND_IP=$VITE_BACKEND_IP
RUN npm run build

# Runs as a non-root user and listens on 8080
FROM nginxinc/nginx-unprivileged:1.27-alpine@sha256:65e3e85dbaed8ba248841d9d58a899b6197106c23cb0ff1a132b7bfe0547e4c0
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
