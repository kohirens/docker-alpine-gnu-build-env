ARG ALPINE_VER=3.24.4

FROM kohirens/gnu-build-env:alpine${ALPINE_VER} AS test

WORKDIR /tmp

COPY --chmod=0644 test.cpp .
COPY --chmod=0655 test.sh .

RUN apk add musl-dev \
 && ./test.sh