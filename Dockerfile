ARG  ALPINE_VER=3.24.4
ARG    BASH_VER=5.3
ARG   BISON_VER=3.8.2
ARG   BINUTILS_VER=2.47
ARG DEJAGNU_VER=1.6.3
ARG    GAWK_VER=5.4.1
ARG     GCC_VER=14.1.0
ARG GETTEXT_VER=1.0
ARG   GLIBC_VER=2.39
ARG     GMP_VER=6.3.0
ARG   GNUPG_VER=2.5.24
ARG    GREP_VER=3.12
ARG LIBTOOL_VER=2.6.2
ARG      M4_VER=1.4.20
ARG    MAKE_VER=4.4.1
ARG    MPFR_VER=4.2.2
ARG     MPC_VER=1.4.1
ARG TEXINFO_VER=7.3
ARG     TCL_VER=9.1.0
ARG      TK_VER=9.1.0
ARG     GCC_TAR=/tmp/install-gcc-${GCC_VER}-linux-x86_64.tar.gz
ARG INSTALL_DIR=/tmp/install-gcc-${GCC_VER}
ARG   GLIBC_TAR=/tmp/install-glibc-"${GLIBC_VER}"-linux-x86_64.tar.gz

FROM kohirens/gnu-gcc:${GCC_VER}-alpine${ALPINE_VER} AS gcc

RUN gcc --version

FROM kohirens/gnu-build-env:alpine${ALPINE_VER} AS gnu_build

#RUN set -x; \
#    command -v as; \
#    ls -l /usr/local/bin/as /usr/bin/as 2>&1; \
#    command -v ld; \
#    command -v ar

# look at https://ftp.gnu.org/gnu/ for the latest GNU versions
# look at tags https://sourceware.org/git/?p=glibc.git for the latest GNU. versions
# For GnuPG look here for the source: https://www.gnupg.org/download/index.html
# and instructions: https://www.gnupg.org/documentation/manuals/gnupg/Installation.html

# Setup a build environment on Alpine that allows you to build the latest
# version of GNU software to-date.
# For details see https://www.gnu.org/software/software.html
FROM alpine:${ALPINE_VER} AS base

ARG GCC_TAR
ARG INSTALL_DIR

WORKDIR /tmp/src

# Get musl-dev so that the compiler will work.
# make check fails with error about ctype.h which is part of musl-dev
RUN apk --no-progress --purge --no-cache upgrade \
 && apk --no-progress --purge --no-cache add --upgrade \
    file \
    linux-headers \
    musl-dev \
    perl \
    python3 \
 && apk --no-progress --purge --no-cache upgrade \
 && rm -vrf /var/cache/apk/* \
 && sed -i -e 's|root:x:0:0:root:/root:/bin/ash|root:x:0:0:root:/root:/bin/bash|g' /etc/passwd

RUN apk --no-progress --purge --no-cache add --upgrade --virtual .short.term.build.deps \
    bash \
    binutils \
    gnupg \
    make

# make check fails with error about ctype.h which is part of musl-dev
RUN apk --no-progress --purge --no-cache add --upgrade --virtual .build.deps \
    zlib-dev bsd-compat-headers harfbuzz-dev libxft-dev zip

# Get GNU and GnuPG packages public keys.
RUN wget https://ftp.gnu.org/gnu/gnu-keyring.gpg \
 && wget https://gnupg.org/signature_key.asc \
 && gpg --import ./signature_key.asc

# Use GNU Packages built previously in ealier versions of this environment.
COPY --from=gnu_build /usr/local/lib /usr/local/lib
COPY --from=gnu_build /usr/local/ /usr/local/

# Install GNU GCC version previously built on Alpine.
# GNU GCC takes longer to build by itself, so it is done in another repo. We
# pull that GCC in here.
COPY --from=gcc "${GCC_TAR}" /tmp
RUN tar x -zvf "${INSTALL_DIR}"-linux-x86_64.tar.gz \
    -C / --strip-components 2
RUN gcc --version

# Install some helper scripts.
COPY --chmod=755 start.sh /usr/local/bin
COPY --chmod=755 gnu-*.sh /usr/local/bin

ENTRYPOINT [ "start.sh" ]

FROM base AS build

#RUN set -x; \
#    command -v gcc; \
#    command -v as; \
#    gcc -print-prog-name=as; \
#    ls -l /usr/bin/as /usr/local/bin/as 2>&1; \
#    as --version

ARG BINUTILS_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "binutils" "${BINUTILS_VER}"
RUN as --version && ld --version

RUN gnu-install.sh -j "$(nproc)" -t "bz2" -u "https://gnupg.org/ftp/gcrypt" -c "gnupg" "libgpg-error" "1.62"
ARG NPATH_VER=1.8
RUN gnu-install.sh -j "$(nproc)" -t "bz2" -u "https://gnupg.org/ftp/gcrypt" -c "gnupg" "npth" "${NPATH_VER}"
RUN gnu-install.sh -j "$(nproc)" -t "bz2" -u "https://gnupg.org/ftp/gcrypt" -c "gnupg" "libgcrypt" "1.12.5"
RUN gnu-install.sh -j "$(nproc)" -t "bz2" -u "https://gnupg.org/ftp/gcrypt" -c "gnupg" "libassuan" "3.0.2"
RUN gnu-install.sh -j "$(nproc)" -t "bz2" -u "https://gnupg.org/ftp/gcrypt" -c "gnupg" "libksba" "1.9.2"

ARG GNUPG_VER
RUN gnu-install.sh -j "$(nproc)" -t "bz2" -u "https://gnupg.org/ftp/gcrypt" -c "gnupg" "gnupg" "${GNUPG_VER}"

ARG BASH_VER
RUN gnu-install.sh -j "$(nproc)" "bash" "${BASH_VER}"

ARG MAKE_VER
RUN gnu-install.sh -j "$(nproc)" "make" "${MAKE_VER}"

# now that we built bash, gnupg, and make, we can remove the apk versions.
RUN apk del .short.term.build.deps

ARG GAWK_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "gawk" "${GAWK_VER}"

ARG LIBTOOL_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "libtool" "${LIBTOOL_VER}"

# texinfo contains makeinfo
ARG TEXINFO_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "texinfo" "${TEXINFO_VER}"

ARG GREP_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "grep" "${GREP_VER}"

ARG M4_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "m4" "${M4_VER}"

ARG BISON_VER
ENV BISON_VER=${BISON_VER}

RUN gnu-install.sh -j "$(nproc)" -t "xz" "bison" "${BISON_VER}"

ARG GMP_VER
RUN export CFLAGS="-O2 -std=gnu17" \
 && gnu-install.sh -j "$(nproc)" -t "xz" "gmp" "${GMP_VER}"

ARG MPFR_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "mpfr" "${MPFR_VER}"

ARG MPC_VER
RUN gnu-install.sh -j "$(nproc)" -t "xz" "mpc" "${MPC_VER}"

ARG GETTEXT_VER
# gettext contains msgfmt
RUN gnu-install.sh -j "$(nproc)" -t "xz" "gettext" "${GETTEXT_VER}"

ARG DEJAGNU_VER
RUN gnu-install.sh -j "$(nproc)" "dejagnu" "${DEJAGNU_VER}"

ARG TCL_VER
RUN wget http://prdownloads.sourceforge.net/tcl/tcl${TCL_VER}-src.tar.gz \
 && gunzip < tcl${TCL_VER}-src.tar.gz | tar xvf - \
 && cd tcl${TCL_VER}/unix \
 && ./configure options \
 && make \
 && make install

ARG TK_VER
RUN wget http://prdownloads.sourceforge.net/tcl/tk${TK_VER}-src.tar.gz \
 && gunzip < tk${TCL_VER}-src.tar.gz | tar xvf - \
 && cd tk${TCL_VER}/unix \
 && ./configure options \
 && make \
 && make install

# Let us reduce bloat
FROM build AS cleanup

RUN apk del .build.deps
RUN rm -rf /tmp/*

FROM scratch AS release

COPY --from=cleanup / /

WORKDIR /tmp

ENTRYPOINT [ "start.sh" ]
#docker build --rm -t kohirens/gnu-build-env:dev .