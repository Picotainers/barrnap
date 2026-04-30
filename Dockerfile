# syntax=docker/dockerfile:1

FROM debian:bookworm AS builder
ARG BARRNAP_VERSION=v1.10.6

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --depth 1 --branch "${BARRNAP_VERSION}" https://github.com/tseemann/barrnap.git

FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        libfile-which-perl \
        liblist-moreutils-perl \
        libpath-tiny-perl \
        perl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /src/barrnap/bin/barrnap /usr/local/bin/barrnap
COPY --from=builder /src/barrnap/db /usr/local/db

RUN chmod +x /usr/local/bin/barrnap

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/barrnap"]
CMD ["--help"]
