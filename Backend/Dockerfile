# Base images are pinned by digest: with the image already present no registry
# lookup is needed at startup, and builds do not change when the tag moves.
# To update: docker buildx imagetools inspect <image:tag>
FROM node:22-slim@sha256:bb1bfa8eeb0ecbb463fc52f1b689d147b73f53cc57ab6cf0d22eb27504e27070
WORKDIR /app
COPY package.json package-lock.json ./
# Exact versions from the lockfile, with integrity checks and no install scripts
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund
COPY . .
EXPOSE 3000
CMD ["node", "index.js"]
