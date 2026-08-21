ARG N8N_VERSION=2.35.7
ARG APK_DONOR_VERSION=3.22

# Temporary Alpine stage used only to obtain apk.static
FROM alpine:${APK_DONOR_VERSION} AS apktools

RUN apk add --no-cache apk-tools-static


# Official n8n image
FROM n8nio/n8n:${N8N_VERSION}

USER root

# Modern n8n hardened images remove apk.
# Bring in the static apk binary temporarily.
COPY --from=apktools /sbin/apk.static /sbin/apk.static
COPY --from=apktools /etc/apk/keys /tmp/apk-keys

RUN set -eux; \
    RUNTIME_ALPINE_VERSION="$(. /etc/os-release && printf '%s' "$VERSION_ID" | cut -d. -f1,2)"; \
    mkdir -p /etc/apk/keys; \
    cp -n /tmp/apk-keys/* /etc/apk/keys/ || true; \
    printf 'https://dl-cdn.alpinelinux.org/alpine/v%s/main\nhttps://dl-cdn.alpinelinux.org/alpine/v%s/community\n' \
        "$RUNTIME_ALPINE_VERSION" \
        "$RUNTIME_ALPINE_VERSION" \
        > /etc/apk/repositories; \
    /sbin/apk.static add --no-cache ffmpeg; \
    rm -f /sbin/apk.static; \
    rm -rf /tmp/apk-keys /var/cache/apk/*

USER node

# Verify during Docker build
RUN n8n --version \
    && ffmpeg -version \
    && ffprobe -version
