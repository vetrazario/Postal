FROM node:18-alpine AS builder

# Build dependencies (needed for bcrypt native addon)
RUN apk add --no-cache python3 make g++

WORKDIR /app

COPY package*.json ./

RUN npm ci --production

# ---- Production ----
FROM node:18-alpine

RUN apk add --no-cache netcat-openbsd

WORKDIR /app

# Copy only node_modules and app code (no build tools)
COPY --from=builder /app/node_modules ./node_modules
COPY . .

RUN mkdir -p /app/logs && chmod 777 /app/logs

EXPOSE 587

HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD nc -z localhost 587 || exit 1

# Run as non-root user
RUN addgroup -g 1001 -S smtprelay && \
    adduser -S smtprelay -u 1001 && \
    chown -R smtprelay:smtprelay /app

USER smtprelay

# Reduce Node.js memory footprint
ENV NODE_OPTIONS="--max-old-space-size=128"

CMD ["node", "server.js"]
