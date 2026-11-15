# Test image for the Neovim config: only dependencies, config and plugins are installed.
#
#   podman build -t nvimrc .
#   podman run -it --rm nvimrc
#   podman run -it --rm -v "$PWD":/root/work -w /root/work nvimrc   # with a directory mapped in
#
FROM ubuntu:24.04

ENV LANG=C.UTF-8 \
    TERM=xterm-256color

# Only the files install.sh needs; they are removed after installing (/tmp/*).
COPY install.sh init.lua lazy-lock.json /tmp/nvimrc/
COPY lua /tmp/nvimrc/lua

RUN /tmp/nvimrc/install.sh && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

WORKDIR /root
CMD ["/bin/bash"]
