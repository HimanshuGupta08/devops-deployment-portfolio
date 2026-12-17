FROM node:24-bookworm-slim AS test

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci --ignore-scripts

COPY src ./src
COPY tests ./tests

RUN npm test

FROM gcr.io/distroless/nodejs24-debian13:nonroot AS runtime

LABEL org.opencontainers.image.title="DevOps Demo API"
LABEL org.opencontainers.image.version="1.0.0"

ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=3000 \
    APP_VERSION=1.0.0

WORKDIR /app

COPY --from=test --chown=65532:65532 /app/package.json ./
COPY --from=test --chown=65532:65532 /app/src ./src

USER 65532:65532

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["/nodejs/bin/node", "-e", "fetch('http://127.0.0.1:3000/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"]

STOPSIGNAL SIGTERM

CMD ["src/server.js"]
