FROM rust:1.96-bookworm AS builder
RUN apt-get update && apt-get install -y --no-install-recommends \
    clang cmake libclang-dev protobuf-compiler pkg-config libssl-dev \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY . .
RUN cargo build --release --bin simply-kaspa-indexer

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libssl3 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /src/target/release/simply-kaspa-indexer /usr/local/bin/simply-kaspa-indexer
RUN useradd -m -u 1000 dncoin
USER dncoin
EXPOSE 8500
ENTRYPOINT ["simply-kaspa-indexer"]
CMD ["--rpc-url", "ws://dncoin-node:27110", \
     "--network", "mainnet", \
     "--listen", "0.0.0.0:8500"]
