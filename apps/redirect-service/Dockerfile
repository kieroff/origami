FROM node:20-alpine AS base

# Install pnpm
RUN corepack enable && corepack prepare pnpm@9.0.0 --activate

WORKDIR /app

# ─── Dependencies ─────────────────────────────────────────
FROM base AS deps
COPY package.json pnpm-lock.yaml ./
COPY apps/redirect-service/package.json apps/redirect-service/
COPY apps/redirect-service/prisma/ apps/redirect-service/prisma/
RUN pnpm install --frozen-lockfile --filter @origami/redirect-service

# ─── Build ────────────────────────────────────────────────
FROM base AS build
COPY --from=deps /app/node_modules ./node_modules
COPY --from=deps /app/apps/redirect-service/node_modules ./apps/redirect-service/node_modules
COPY apps/redirect-service/ apps/redirect-service/
WORKDIR /app/apps/redirect-service
RUN npx prisma generate
RUN npx tsc -p tsconfig.json

# ─── Production ──────────────────────────────────────────
FROM base AS production
WORKDIR /app/apps/redirect-service
COPY --from=build /app/apps/redirect-service/dist ./dist
COPY --from=build /app/apps/redirect-service/node_modules ./node_modules
COPY --from=build /app/apps/redirect-service/prisma ./prisma
COPY --from=deps /app/node_modules/.prisma ./node_modules/.prisma

ENV NODE_ENV=production
EXPOSE 3002

CMD ["node", "dist/server.js"]
