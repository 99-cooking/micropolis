# Build stage
FROM node:22-alpine AS builder

WORKDIR /app

# Install pnpm
RUN corepack enable && corepack prepare pnpm@10.28.0 --activate

# Copy package files
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY apps/web/package.json apps/web/
COPY packages/ packages/

# Install dependencies
RUN pnpm install --frozen-lockfile --ignore-scripts

# Copy source
COPY . .

# Build
RUN pnpm build

# Production stage
FROM node:22-alpine AS runner

WORKDIR /app

# Install simple http server
RUN npm install -g serve

# Copy built files
COPY --from=builder /app/apps/web/dist ./dist

EXPOSE 3000

# Railway sets PORT env var
CMD ["sh", "-c", "serve -s dist -l ${PORT:-3000}"]
