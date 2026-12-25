# ---- build ----
FROM docker.io/library/golang:1.25-bookworm AS build
ARG REPO=https://github.com/kostfuciy/qWDTT
ARG REF=854a72f
WORKDIR /src
RUN git clone ${REPO} . && git checkout ${REF}
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /wdtt-server .

# ---- runtime ----
FROM docker.io/library/debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
      iptables iproute2 ca-certificates procps curl \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /wdtt-server /usr/local/bin/wdtt-server
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
VOLUME /etc/wdtt
ENTRYPOINT ["/entrypoint.sh"]
