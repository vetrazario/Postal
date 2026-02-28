# ===========================================
# EMAIL SENDER TRACKING SERVICE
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

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
        libpq5 \
        libyaml-0-2 \
        libffi8 \
        libjemalloc2 \
        curl \
    && rm -rf /var/lib/apt/lists/*

ENV LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libjemalloc.so.2

WORKDIR /app

COPY --from=builder /usr/local/bundle /usr/local/bundle
COPY --from=builder /app /app

RUN mkdir -p public log

EXPOSE 3001

HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD curl -f http://localhost:3001/health || exit 1

CMD ["bundle", "exec", "puma", "-p", "3001", "config.ru"]

# ===========================================
# Target: test — for running RSpec
# ===========================================
FROM ruby:3.2-slim AS test

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
        build-essential \
        libpq-dev \
        libyaml-dev \
        libffi-dev \
        curl \
        git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./

RUN bundle install --jobs 4 --retry 3

COPY . .

RUN mkdir -p public log

CMD ["bundle", "exec", "rspec"]
