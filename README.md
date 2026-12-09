# Docker Alpine GNU Build Environment

A GNU-first build environment bootstrapped from Alpine Linux.

A containerized environment for building GNU software on Alpine. Its recursive
because each new version of this environment uses the very artifacts it builds.

## Status

[![CircleCI](https://dl.circleci.com/status-badge/img/gh/kohirens/docker-alpine-gnu-build-env/tree/main.svg?style=svg&circle-token=CCIPRJ_WVf9PiBPzDgTLfFapwTVLo_838a1d8f22302e05c2158026645f456ccc2d81ae)](https://dl.circleci.com/status-badge/redirect/gh/kohirens/docker-alpine-gnu-build-env/tree/main)

## GNU Build Environment on Alpine (Musl)

This build environment should allow GNU sources to compile on Alpine. It
depends on the artifacts from the [Kohirens Alpine GNU Library C] image. This
creates a self-hosted toolchain, as the packages built are also used to build
themselves.

You can see usage examples over at [Kohirens Alpine GNU Compiler Collection]
and [Kohirens Alpine GNU Library C] projects. These projects also provide
artifacts that this projects uses, such as libstd++.so, libgcc_s.so.1,
etc. It's a real Uroborus, kinda deal, but Linux is kinda weird like that.

## What is in It

Here's a list of the GNU packages that are built and installed in this
environment:

bash
binutils
coreutils
findutils
gawk
gcc
glibc
grep
make
sed

## Background

For a bit of history. Khalifah K. Shabazz first hacked together a system in a
Docker container using Alpine to build GNU Lib C. It was meant to produce the
Lib C artifacts, for running AWS Cli and NodeJS, and Java in an Alpine
container back in the day when options were not so abundant. After much trial
and error it evolved into 4 separate containers.

1. The [GNU build environment].
2. The [Docker Build Alpine GCC].
3. Another to [Build GLibC for Alpine].
4. ABuild container to streamline adding the package to APK.

## Usage

Use as a base.

```Dockerfile
FROM kohirens/gnu-build-env:latest AS base

# We include a helper script in the container that should be able to build and
# install script just about any GNU package with default settings.
RUN gnu-install.sh -j "$(nproc)" -t "xz" "m4" "${M4_VER}"
```

For Docker image tags see [kohirens/docker-alpine-gnu-build-env]

## Build Time

**Local Machine**

| Package | Version | Local Time  | CircleCI |
|---------|---------|-------------|----------|
| bash    | 5.3     | 25.5s       | 39.1s    |
| gawk    | 5.4.1   | 12.8s       | 21.8s    |
| make    | 4.4.1   | 6.3s        | 6.3s     |
| libtool | 2.6.2   | 5.5s        | 5.8s     |
| binutils| 2.47    | 48.6s       |          |
| texinfo | 7.3     | 39.6s       |          |
| grep    | 3.12    | 26.4s       |          |
| m4      | 1.4.20  | 26.9s       | 43.3s    |
| bison   | 3.8.2   | 20.7s       | 42.0s    |
| gmp     | 6.3.0   | 21.8s       | 76.5s    |
| mpfr    | 4.2.2   | 12.4s       | 53.4s    |
| mpc     | 1.4.1   | 5.2s        | 14.0s    |
| gettext | 1.0     | 213.3s      | 331.1s   |
| dejagnu | 1.6.3   | 2.2s        | 1.6s     |
| Tcl     | 9.1.0   | 105.0s      | 148.8s   |
| Tk      | 9.1.0   | 37.7s       | 51.9s    |

## Resources

* [Binutils Porting Guide To A New Target/Processor Architecture]
* [How do I parse command line arguments in Bash]

---

[kohirens/docker-alpine-gnu-build-env]: https://hub.docker.com/repository/docker/kohirens/docker-alpine-gnu-build-env
[Kohirens Alpine GNU Library C]: https://github.com/kohirens/docker-build-alpine-glibc
[Binutils Porting Guide To A New Target/Processor Architecture]: https://sourceware.org/binutils/binutils-porting-guide.txt
[How do I parse command line arguments in Bash]: https://stackoverflow.com/questions/192249/how-do-i-parse-command-line-arguments-in-bash
[Kohirens Alpine GNU Compiler Collection]: https://github.com/kohirens/docker-build-alpine-gcc
[GNU build environment]: https://github.com/kohirens/docker-alpine-gnu-build-env
[Docker Build Alpine GCC]: https://github.com/kohirens/docker-build-alpine-gcc
[Build GLibC for Alpine]: https://github.com/kohirens/docker-build-alpine-glibc
