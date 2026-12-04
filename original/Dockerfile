ARG  ALPINE_VER=3.24.4
ARG    BASH_VER=5.3
ARG   BISON_VER=3.8.2
ARG DEJAGNU_VER=1.6.3
ARG     GCC_VER=14.1.0
ARG    GAWK_VER=5.4.1
ARG GETTEXT_VER=1.0
ARG     GMP_VER=6.3.0
ARG      M4_VER=1.4.20
ARG  LIBTOOL_VER=2.6.2
ARG    MPFR_VER=4.2.2
ARG     MPC_VER=1.4.1
ARG     TCL_VER=9.1.0
ARG      TK_VER=9.1.0
ARG     GCC_TAR=/tmp/install-gcc-${GCC_VER}-linux-x86_64.tar.gz
ARG INSTALL_DIR=/tmp/install-gcc-${GCC_VER}

# look at https://ftp.gnu.org/gnu/ for the latest GNU versions
# look at tags https://sourceware.org/git/?p=glibc.git for the latest GNU. versions

# Setup a build environment on Alpine that allows you to build the latest
# version of GNU software to-date.
# For details see https://www.gnu.org/software/software.html
FROM alpine:${ALPINE_VER} AS base

ARG GCC_TAR

WORKDIR /tmp/src

# gettext contains msgfmt
# texinfo contains makeinfo
# make check fails with error about ctype.h which is part of musl-dev
RUN apk --no-progress --purge --no-cache upgrade \
 && apk --no-progress --purge --no-cache add --upgrade \
    bash \
    binutils \
    file \
    gawk \
    gnupg \
    grep \
    linux-headers \
    make \
    perl \
    python3 \
    texinfo \
 && apk --no-progress --purge --no-cache upgrade \
 && rm -vrf /var/cache/apk/* \
 && sed -i -e 's|root:x:0:0:root:/root:/bin/ash|root:x:0:0:root:/root:/bin/bash|g' /etc/passwd \
 && wget https://ftp.gnu.org/gnu/gnu-keyring.gpg

# TODO: Get GCC from kohirens/docker-build-alpine-gcc when available.
# We'll have to start with this because it has what is needed to build the GNU
# packages. However, its some how different than vanilla GNU GCC.
RUN apk --no-progress --purge --no-cache add --upgrade --virtual .build.deps.gcc \
    gcc \
    g++

ENTRYPOINT [ "start.sh" ]

COPY --chmod=755 start.sh /usr/local/bin
COPY --chmod=755 gnu-*.sh /usr/local/bin

FROM base AS build

ARG M4_VER

RUN gnu-install.sh -j "$(nproc)" -t "xz" "m4" "${M4_VER}"

ARG BISON_VER

RUN gnu-install.sh -j "$(nproc)" -t "xz" "bison" "${BISON_VER}"

ARG GMP_VER

RUN export CFLAGS="-O2 -std=gnu17" \
 && gnu-install.sh -j "$(nproc)" -t "xz" "gmp" "${GMP_VER}"

ARG MPFR_VER

RUN gnu-install.sh -j "$(nproc)" -t "xz" "mpfr" "${MPFR_VER}"

ARG MPC_VER

RUN gnu-install.sh -j "$(nproc)" -t "xz" "mpc" "${MPC_VER}"

ARG GETTEXT_VER

RUN gnu-install.sh -j "$(nproc)" -t "xz" "gettext" "${GETTEXT_VER}"

ARG DEJAGNU_VER

RUN gnu-install.sh -j "$(nproc)" "dejagnu" "${DEJAGNU_VER}"

ARG BASH_VER

RUN gnu-install.sh -j "$(nproc)" "bash" "${BASH_VER}"

ARG GAWK_VER

RUN gnu-install.sh -j "$(nproc)" -t "xz" "gawk" "${GAWK_VER}"

ARG TCL_VER
RUN apk add zlib-dev bsd-compat-headers --virtual=build_deps

RUN wget http://prdownloads.sourceforge.net/tcl/tcl${TCL_VER}-src.tar.gz \
 && gunzip < tcl${TCL_VER}-src.tar.gz | tar xvf - \
 && cd tcl${TCL_VER}/unix \
 && ./configure options \
 && make \
 && make install

ARG TK_VER
RUN apk add harfbuzz-dev libxft-dev zip --virtual=build_deps

RUN wget http://prdownloads.sourceforge.net/tcl/tk${TK_VER}-src.tar.gz \
 && gunzip < tk${TCL_VER}-src.tar.gz | tar xvf - \
 && cd tk${TCL_VER}/unix \
 && ./configure options \
 && make \
 && make install

ARG LIBTOOL_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "libtool" "${LIBTOOL_VER}"

FROM build AS gcc_install

ARG INSTALL_DIR

RUN apk del .build.deps.gcc
COPY --from=kohirens/gnu-gcc:14.1.0-alpine3.24.4 "${INSTALL_DIR}"-linux-x86_64.tar.gz /tmp

RUN tar x -zvf "${INSTALL_DIR}"-linux-x86_64.tar.gz \
    -C / --strip-components 2 \
 && gcc --version


# Let us reduce bloat
FROM gcc_install AS cleanup

RUN apk del build_deps
RUN rm -rf /tmp/*

FROM scratch AS release

COPY --from=cleanup / /

WORKDIR /tmp

ENTRYPOINT [ "start.sh" ]
