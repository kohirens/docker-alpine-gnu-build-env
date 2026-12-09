# Docker Alpine GNU Build Environment

## Build

To build the development image for testing, run:

```shell
docker compose build
```

or without Docker Compose installed

```shell
docker build -t "kohirens/gnu-build-env:release" --build-arg "ALPINE_VER=3.17" --target "release" .
```

## Test

```shell
docker run -it --rm --entrypoint "" "kohirens/alpine-glibc:release"
```


## Toolchain Explained

Initially we have to build GNU packages with what is out there, starting with
the dependencies required to build our Initial GNU GCC vanilla (with no
modifications). Once we have that, we need to build GNU Library C. From there
we can then begin to make our GNU GCC build self-hosted. Meaning we then build
new versions GNU GCC from previously built versions. Then we replace all
packages in this environment with GNU vanilla versions.

Current evolution:

```
Environment A
  └─ Build GCC

New GCC
  └─ Build glibc

New glibc
  └─ Rebuild GCC

New GCC
  └─ Build coreutils/bash/gawk (basically all the things)
```
