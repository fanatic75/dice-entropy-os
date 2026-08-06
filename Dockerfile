FROM debian:12

RUN apt-get -qq update && apt-get -y install --no-install-recommends \
    locales \
    git \
    wget \
    curl \
    make \
    binutils \
    gcc \
    g++ \
    patch \
    gzip \
    bzip2 \
    perl \
    tar \
    cpio \
    unzip \
    rsync \
    file \
    bc \
    libssl-dev \
    build-essential \
    libncurses-dev \
    mtools \
    fdisk \
    dosfstools \
    ccache \
    python3 \
    python3-pip \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen && locale-gen
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

WORKDIR /opt
ENTRYPOINT ["./build.sh"]
