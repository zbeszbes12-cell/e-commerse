# Texnoqurilma — production image
# Node 24 includes the built-in `node:sqlite` module, so no npm dependencies are needed.
FROM node:24-alpine

ENV NODE_ENV=production \
    PORT=3000 \
    DB_PATH=/app/data/shop.db \
    UPLOAD_DIR=/app/data/uploads

WORKDIR /app

# Application source (no node_modules: the app has zero runtime dependencies)
COPY package.json package-lock.json ./
COPY server.js ./
COPY lib ./lib
COPY public ./public
COPY scripts ./scripts

# Persistent data lives here; mount a volume/disk at /app/data
RUN mkdir -p /app/data/uploads

EXPOSE 3000
VOLUME ["/app/data"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:'+(process.env.PORT||3000)+'/healthz').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["node", "--disable-warning=ExperimentalWarning", "server.js"]
