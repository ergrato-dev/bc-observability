# syntax=docker/dockerfile:1
# Node.js 26 ya no trae corepack: pnpm se instala desde su release oficial,
# verificado con el sha256 que publica GitHub para cada arquitectura.
FROM node:26.15.1-trixie-slim AS base

FROM base AS pnpm-amd64
ADD --checksum=sha256:49bb526fbc273538be733746d044ac016f20b12c74bf57dd35f5296c433ca2c2 \
    https://github.com/pnpm/pnpm/releases/download/v12.30.1/pnpm-linux-x64.tar.gz /tmp/pnpm.tar.gz

FROM base AS pnpm-arm64
ADD --checksum=sha256:678a1e17b3c7e2c47222b6b0c64e461bac9aa5a392c093fe86842591a9c48322 \
    https://github.com/pnpm/pnpm/releases/download/v12.30.1/pnpm-linux-arm64.tar.gz /tmp/pnpm.tar.gz

FROM pnpm-${TARGETARCH} AS deps
RUN mkdir -p /opt/pnpm && tar -xzf /tmp/pnpm.tar.gz -C /opt/pnpm
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN /opt/pnpm/pnpm install --frozen-lockfile --prod

FROM base
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY package.json ./
COPY src ./src
USER node
EXPOSE 3000
CMD ["node", "src/index.js"]
