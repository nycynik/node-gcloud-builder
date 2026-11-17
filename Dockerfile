# Build a Docker image with Node.js, Google Cloud SDK, pnpm, Firebase CLI, and Flutter SDK

FROM node:24-trixie-slim

ENV CLOUDSDK_INSTALL_DIR=/usr/local/google-cloud-sdk
ENV PATH="$PATH:/usr/local/google-cloud-sdk/bin"

RUN apt-get update && apt-get install -y --no-install-recommends \
    tini \
    python3 \
    openjdk-21-jre-headless \
    netcat-openbsd \
    ca-certificates \
    curl \
    git \
    unzip \
    && curl -sSL https://sdk.cloud.google.com | bash -s -- --disable-prompts --install-dir=/usr/local \
    && ln -sf /usr/local/google-cloud-sdk/bin/gcloud /usr/local/bin/gcloud \
    && corepack enable \
    && npm install -g firebase-tools \
    # OS-level Chromium deps only — no browser binary, so no version pin needed here
    && npx -y playwright@1.61.1 install-deps chromium \
    # pre-cache the emulator JARs so builds don't re-download them every run
    && firebase setup:emulators:firestore \
    && firebase setup:emulators:database \
    && firebase setup:emulators:storage \
    && firebase setup:emulators:ui \
    && rm -rf /var/lib/apt/lists/*

# Flutter SDK for `flutter test` — keep in sync with the app's local Flutter version
ARG FLUTTER_VERSION=3.47.7
ENV FLUTTER_ROOT=/usr/local/flutter
ENV PATH="$PATH:/usr/local/flutter/bin"

RUN apt-get update && apt-get install -y --no-install-recommends \
    xz-utils \
    zip \
    && git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git ${FLUTTER_ROOT} \
    # Jenkins may run the container as a non-root uid; let it use the SDK checkout
    && git config --system --add safe.directory '*' \
    && flutter config --no-analytics --no-cli-animations \
    && dart --disable-analytics \
    # download Dart SDK + engine artifacts needed for tests only (no Android/iOS/web)
    && flutter precache --no-android --no-ios --no-web --no-linux --no-macos --no-windows --no-fuchsia \
    && flutter --version \
    && chmod -R a+rwX ${FLUTTER_ROOT} \
    && rm -rf /var/lib/apt/lists/*

ENTRYPOINT ["/usr/bin/tini", "--"]

WORKDIR /app
