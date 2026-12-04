# CRG Scoreboard in a container.
# Build from the repository root:
#   docker build -f docker/Dockerfile --build-arg CRG_VERSION=$(cat crg-version) -t crg .

# Unpacking happens on the build machine, so the image for other platforms
# needs no emulation: its stage only copies files.
FROM --platform=$BUILDPLATFORM debian:trixie-slim AS unpack
ARG CRG_VERSION
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip \
    && rm -rf /var/lib/apt/lists/*
COPY common/ /src/
RUN test -n "$CRG_VERSION" \
    && curl -fsSL -o /tmp/crg.zip \
       "https://github.com/rollerderby/scoreboard/releases/download/${CRG_VERSION}/crg-scoreboard_${CRG_VERSION}.zip" \
    && /src/crg-install.sh /tmp/crg.zip /opt/crg /data \
    && mkdir -p /data
COPY docker/entrypoint.sh /opt/crg/bin/

FROM eclipse-temurin:21-jre
ARG CRG_VERSION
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
