# CRG Scoreboard in a container.
# Build from the repository root:
#   docker build -f docker/Dockerfile --build-arg CRG_VERSION=$(cat crg-version) -t crg .
# With dist/crg.zip present, CRG comes from that zip (a build from source)
# instead of the release download; CRG_VERSION then only sets the label.

# Unpacking happens on the build machine, so the image for other platforms
# needs no emulation: its stage only copies files.
FROM --platform=$BUILDPLATFORM debian:trixie-slim AS unpack
ARG CRG_VERSION
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip \
    && rm -rf /var/lib/apt/lists/*
COPY common/ /src/
COPY dist/ /dist/
RUN test -n "$CRG_VERSION" \
    && if [ -f /dist/crg.zip ]; then cp /dist/crg.zip /tmp/crg.zip; else curl -fsSL -o /tmp/crg.zip \
       "https://github.com/rollerderby/scoreboard/releases/download/${CRG_VERSION}/crg-scoreboard_${CRG_VERSION}.zip"; fi \
    && /src/crg-install.sh /tmp/crg.zip /opt/crg /data \
    && mkdir -p /data
COPY docker/entrypoint.sh /opt/crg/bin/

# Debian's Java, as in the Raspberry Pi and USB images: it exists for amd64, arm64 and armv7
# (eclipse-temurin:21-jre has no armv7)
FROM debian:trixie-slim
ARG CRG_VERSION
# the man1 folder: openjdk's install script needs it, and slim images leave it out
RUN mkdir -p /usr/share/man/man1 \
    && apt-get update && apt-get install -y --no-install-recommends openjdk-21-jre-headless \
    && rm -rf /var/lib/apt/lists/* \
    && useradd -u 1000 -d /data -M -s /usr/sbin/nologin crg
LABEL org.opencontainers.image.title="CRG Scoreboard" \
      org.opencontainers.image.description="CRG roller derby scoreboard ${CRG_VERSION}" \
      org.opencontainers.image.version="${CRG_VERSION}" \
      org.opencontainers.image.licenses="GPL-3.0-or-later OR Apache-2.0"
COPY --from=unpack /opt/crg /opt/crg
COPY --from=unpack --chown=1000:1000 /data /data
USER 1000:1000
WORKDIR /opt/crg
VOLUME /data
EXPOSE 8000
ENTRYPOINT ["/opt/crg/bin/entrypoint.sh"]
