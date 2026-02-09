# performance metric aware package builder
# handles -march= / -mtune= architecture-specific distribution

#FROM debian:bookworm-slim
FROM python:3.13-slim

RUN apt-get update                             \
&&  apt-get install -y --no-install-recommends \
    build-essential                            \
    devscripts                                 \
    dpkg-dev                                   \
    inotify-tools                              \
    apt-utils                                  \
    curl                                       \
    ca-certificates                            \
    git                                        \
&&  rm -rf /var/lib/apt/lists/*

COPY ./forge.sh   /usr/local/bin/forge.sh
COPY ./watcher.sh /usr/local/bin/watcher.sh
RUN chmod -v +x /usr/local/bin/*.sh
ENTRYPOINT ["/usr/local/bin/watcher.sh"]
