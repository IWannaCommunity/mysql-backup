FROM almalinux:10-kitten-20261114

LABEL org.opencontainers.image.source https://github.com/IWannaCommunity/mysql-backup

ARG TARGETARCH
RUN ARCH=$(uname -m)

ENV MYSQL_USER=
ENV MYSQL_PASS=
ENV MYSQL_HOST=
ENV MYSQL_HOST_PORT=
ENV MYSQL_TARGET_DATABASE=

ENV S3_PROVIDER=aws
ENV S3_ACCESS_KEY=
ENV S3_SECRET_KEY=
ENV S3_ENDPOINT=
ENV S3_REGION=
ENV S3_BUCKET=

COPY ./src /root/
WORKDIR /root/

RUN echo -e "[gemfury-nushell]\nname=Gemfury Nushell Repo\nbaseurl=https://yum.fury.io/nushell/\nenabled=1\ngpgcheck=0\ngpgkey=https://yum.fury.io/nushell/gpg.key" | tee /etc/yum.repos.d/fury-nushell.repo

RUN dnf install -y wget-1.24.5 nushell-0.117.0 epel-release-10 zstd-1.5.5
RUN dnf install -y rclone-1.75.2

RUN wget https://github.com/mydumper/mydumper/releases/download/v0.20.1-1/mydumper-0.20.1-1.el9.x86_64.rpm -O mydumper.rpm && dnf install -y ./mydumper.rpm && rm --force ./mydumper.rpm

ENTRYPOINT ["/usr/bin/nu", "main.nu"]
CMD [""]