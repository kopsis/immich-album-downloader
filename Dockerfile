FROM oven/bun:1.2.21-alpine AS deps
ARG UID=1000

WORKDIR /app

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --production

FROM oven/bun:1.2.21-alpine AS runtime

WORKDIR /app

ENV DEFAULT_OUTPUT=/downloads \
    NODE_ENV=production

RUN adduser -u "$UID" app -G "users" && \
    mkdir -p /downloads /app/data && \
    chown app:users /downloads /app/data

COPY --from=deps --chown=app:users /app/node_modules ./node_modules
COPY --chown=app:users package.json bun.lock ./
COPY --chown=app:users src ./src

USER app

ENTRYPOINT ["bun", "src/main.ts"]
CMD []
