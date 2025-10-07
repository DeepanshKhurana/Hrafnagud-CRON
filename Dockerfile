# syntax=docker/dockerfile:1.7

FROM alpine/git:latest AS creds
RUN apk add --no-cache openssh-client
RUN --mount=type=ssh \
    mkdir -p /root/.ssh && \
    ssh-keyscan -t rsa,ed25519 github.com >> /root/.ssh/known_hosts && \
    git clone git@github.com:DeepanshKhurana/Hrafnagud-Creds.git /tmp/Hrafnagud-Creds

FROM rocker/r-ver AS app
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    libcurl4-gnutls-dev \
    libssl-dev \
    libxml2-dev \
    libpq-dev \
    libv8-dev \
    libsodium-dev \
    libgit2-dev \
    tzdata \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*
WORKDIR /usr/local/Hrafnagud-CRON
COPY . .
RUN R -q -e "source('.Rprofile')"
RUN R -q -e "renv::restore()"
RUN mkdir -p /usr/local/Hrafnagud-CRON
COPY --from=creds /tmp/Hrafnagud-Creds/creds.txt /usr/local/Hrafnagud-CRON/.Renviron
EXPOSE 8008
CMD ["R","-e","source('/usr/local/Hrafnagud-CRON/crontab.R')"]
