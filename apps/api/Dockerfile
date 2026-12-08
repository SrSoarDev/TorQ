# Se construye desde la raíz: docker build -f apps/api/Dockerfile .
FROM node:26-slim AS build
RUN npm install -g pnpm@10.34.9
WORKDIR /repo
COPY . .
RUN pnpm install --frozen-lockfile --filter @torq/api... \
  && pnpm --filter @torq/api build \
  && pnpm --filter @torq/api deploy --prod --legacy /out \
  && cp -r apps/api/dist /out/dist

FROM node:26-slim
ENV NODE_ENV=production PORT=8080
WORKDIR /app
COPY --from=build /out/package.json ./
COPY --from=build /out/node_modules ./node_modules
COPY --from=build /out/dist ./dist
USER node
CMD ["node", "dist/main.js"]
