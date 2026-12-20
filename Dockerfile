FROM node:26-bookworm-slim AS build
WORKDIR /app
RUN npm install -g pnpm@12
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile
COPY tsconfig.json ./
COPY src ./src
RUN pnpm run build && pnpm prune --prod --yes

FROM node:26-bookworm-slim
WORKDIR /app
ENV NODE_ENV=production PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
COPY --from=build /app/node_modules ./node_modules
RUN npm exec -- playwright install --with-deps chromium-headless-shell \
    && rm -rf /var/lib/apt/lists/*
COPY package.json ./
COPY --from=build /app/dist ./dist
USER node
CMD ["node", "dist/index.js"]
