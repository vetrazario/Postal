# ===========================================
# EMAIL SENDER API
# Dockerfile — multi-stage build
# ===========================================

# ---- Stage 1: Build ----
FROM ruby:3.2-slim AS builder

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
        build-essential \
        libpq-dev \
        libyaml-dev \
        libffi-dev \
        libjemalloc2 \
        git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./

RUN bundle config set --local without 'development test' && \
    bundle config set --local deployment 'true' && \
    bundle install --jobs 4 --retry 3 && \
    rm -rf /usr/local/bundle/cache/*.gem && \
    find /usr/local/bundle/gems/ -name "*.c" -delete && \
    find /usr/local/bundle/gems/ -name "*.o" -delete

COPY . .

# ---- Stage 2: Production ----
FROM ruby:3.2-slim

# Runtime deps only (no build-essential, no git, no nodejs)
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
        libpq5 \
        libyaml-0-2 \
        libffi8 \
        libjemalloc2 \
        curl \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Use jemalloc for better memory management (reduces fragmentation ~30%)
ENV LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libjemalloc.so.2
ENV MALLOC_CONF="dirty_decay_ms:1000,narenas:2,background_thread:true"

# Ruby memory optimizations
ENV RUBY_GC_HEAP_INIT_SLOTS=600000
ENV RUBY_GC_HEAP_FREE_SLOTS_MIN_RATIO=0.20
ENV RUBY_GC_HEAP_FREE_SLOTS_GOAL_RATIO=0.40
ENV RUBY_GC_HEAP_FREE_SLOTS_MAX_RATIO=0.65

WORKDIR /app

# Copy bundled gems and app from builder
COPY --from=builder /usr/local/bundle /usr/local/bundle
COPY --from=builder /app /app

RUN mkdir -p tmp/pids log

COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:3000/api/v1/health || exit 1

ENTRYPOINT ["docker-entrypoint.sh"]

CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
