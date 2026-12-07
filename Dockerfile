# Rust, Tauri v2's Linux build dependencies, Go (with cgo) and Node + pnpm, on Ubuntu 24.04: everything to build a
# Tauri desktop app with a Go sidecar for Linux. No application code; CI mounts the checkout.
ARG BASE=ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391
FROM ${BASE}

ARG GO_VERSION
ARG GO_SHA256
ARG NODE_VERSION
ARG NODE_SHA256
ARG PNPM_VERSION

ENV DEBIAN_FRONTEND=noninteractive \
    RUSTUP_HOME=/opt/rustup CARGO_HOME=/opt/cargo \
    PATH=/opt/cargo/bin:/usr/local/go/bin:/usr/local/node/bin:$PATH \
    CGO_ENABLED=1

# Security updates, Tauri v2's Linux prerequisites, and what the bundlers (deb, rpm, AppImage) call.
RUN apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl wget git file xz-utils build-essential pkg-config \
      libwebkit2gtk-4.1-dev libxdo-dev libssl-dev libayatana-appindicator3-dev librsvg2-dev patchelf rpm \
 && rm -rf /var/lib/apt/lists/*

RUN test -n "$GO_VERSION" && test -n "$GO_SHA256" \
 && curl -fsSL -o /tmp/go.tgz "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" \
 && echo "${GO_SHA256}  /tmp/go.tgz" | sha256sum -c - \
 && tar -xzf /tmp/go.tgz -C /usr/local \
 && rm /tmp/go.tgz \
 && go version

RUN test -n "$NODE_VERSION" && test -n "$NODE_SHA256" && test -n "$PNPM_VERSION" \
 && curl -fsSL -o /tmp/node.txz "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" \
 && echo "${NODE_SHA256}  /tmp/node.txz" | sha256sum -c - \
 && mkdir /usr/local/node && tar -xJf /tmp/node.txz -C /usr/local/node --strip-components=1 \
 && rm /tmp/node.txz \
 && npm install -g "pnpm@${PNPM_VERSION}" \
 && npm cache clean --force \
 && node --version && pnpm --version

# rustup-init checked against the SHA-256 rustup publishes next to it.
RUN curl -fsSL -o /tmp/rustup-init https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu/rustup-init \
 && echo "$(curl -fsSL https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu/rustup-init.sha256 | cut -d' ' -f1)  /tmp/rustup-init" | sha256sum -c - \
 && chmod +x /tmp/rustup-init \
 && /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain stable \
 && rm /tmp/rustup-init \
 && chmod -R a+w "$RUSTUP_HOME" "$CARGO_HOME" \
 && rustc --version && cargo --version

ENV GO_VERSION=${GO_VERSION} NODE_VERSION=${NODE_VERSION} PNPM_VERSION=${PNPM_VERSION}
