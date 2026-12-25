FROM ghcr.io/astral-sh/uv:python3.13-trixie-slim@sha256:c6596cb2d83b5631eadfed47fc0e764ff04410627982464a773739d93a8a23a6

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    openssh-server \
    apt-utils \
    bash \
    build-essential \
    ca-certificates \
    curl \
    wget \
    git \
    nano \
    zip \
    unzip \
    net-tools \
    dnsutils \
    htop \
    lsof \
    strace \
    man \
    graphviz \
    pandoc \
    swig \
    gnupg \
    less \
    pinentry-curses \
    libegl1 \
    libgl1-mesa-dri \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/sshd

RUN gpg --keyserver hkps://keyserver.ubuntu.com --recv-keys A6310ACC4672475C \
    && curl "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m).zip" -o awscliv2.zip \
    && curl "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m).zip.sig" -o awscliv2.sig \
    && gpg --verify awscliv2.sig awscliv2.zip \
    && unzip -q awscliv2.zip \
    && ./aws/install \
    && rm -rf awscliv2.zip awscliv2.sig aws

RUN curl -fsSL "https://github.com/99designs/aws-vault/releases/download/v7.2.0/aws-vault-linux-$(dpkg --print-architecture)" -o /usr/local/bin/aws-vault \
    && chmod +x /usr/local/bin/aws-vault

RUN UV_TOOL_DIR=/opt/uv-tools UV_TOOL_BIN_DIR=/usr/local/bin \
    uv tool install --no-cache jupyterlab --with jupyterlab-widgets

COPY uv.toml /etc/uv/uv.toml
COPY --chmod=755 devserver /usr/local/bin/devserver

LABEL org.opencontainers.image.source=https://github.com/thewillyP/python-devenv \
    org.opencontainers.image.url=https://github.com/thewillyP/python-devenv \
    org.opencontainers.image.title=python-devenv \
    org.opencontainers.image.description="Python development environment for Docker and Singularity"

CMD ["bash"]
