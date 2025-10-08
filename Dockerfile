# syntax=docker/dockerfile:1.7

FROM rocker/r-ver:latest

RUN apt-get update && apt-get install -y --no-install-recommends \
    libcurl4-gnutls-dev libssl-dev libxml2-dev libpq-dev \
    libv8-dev libsodium-dev libgit2-dev tzdata ca-certificates \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/local/Hrafnagud-CRON
COPY . .

RUN R -e "renv::restore()"

EXPOSE 8008
CMD ["R","-e","source('/usr/local/Hrafnagud-CRON/crontab.R')"]
