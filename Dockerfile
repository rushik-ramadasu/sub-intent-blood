FROM ubuntu:24.04 AS builder

ENV BLOOD_VER=0.0.24
ENV BLOOD_CPU=generic
ENV PATH="/root/.blood/bin:/root/.blood:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl clang tar gzip \
    && rm -rf /var/lib/apt/lists/*

# Install Blood compiler + precompiled std-store
RUN set -eux; \
    arch="$(uname -m)"; \
    case "$arch" in \
      x86_64) host="linux-x86_64" ;; \
      aarch64|arm64) host="linux-arm64" ;; \
      *) echo "unsupported arch: $arch" >&2; exit 1 ;; \
    esac; \
    archive="blood-${BLOOD_VER}-${host}.tar.gz"; \
    base="https://github.com/anomalyco/blood/releases/download/v${BLOOD_VER}"; \
    mkdir -p /tmp/blood-dl /root/.blood; \
    curl -fsSL "${base}/${archive}" -o "/tmp/blood-dl/${archive}"; \
    curl -fsSL "${base}/SHA256SUMS.txt" -o /tmp/blood-dl/SHA256SUMS.txt; \
    cd /tmp/blood-dl && grep "  ${archive}\$" SHA256SUMS.txt | sha256sum -c -; \
    tar -xzf "/tmp/blood-dl/${archive}" -C /root/.blood; \
    rm -rf /tmp/blood-dl

WORKDIR /src
COPY package.blood *.blood ./

# Verify and compile native release binary
RUN blood check \
    && blood test --engine vm \
    && blood build -o /src/sub_intent_blood

FROM ubuntu:24.04 AS runtime

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
RUN mkdir -p /app/models
COPY --from=builder /src/sub_intent_blood /app/sub_intent_blood

ENV PORT=8080
EXPOSE 8080

CMD ["/app/sub_intent_blood", "serve", "/app/models/model.json"]
