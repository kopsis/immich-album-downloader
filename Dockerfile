FROM oven/bun:1.2.21-alpine AS deps

WORKDIR /app

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --production

FROM oven/bun:1.2.21-alpine AS runtime

WORKDIR /app

ENV DEFAULT_OUTPUT=/downloads \
    NODE_ENV=production

RUN mkdir -p /downloads /app/data && \
    chown bun:users /downloads /app/data

COPY --from=deps --chown=app:users /app/node_modules ./node_modules
COPY --chown=bun:users package.json bun.lock ./
COPY --chown=bun:users src ./src

USER bun

ENTRYPOINT ["bun", "src/main.ts"]
CMD []
