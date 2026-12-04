# syntax=docker/dockerfile:1.29

FROM golang AS method

ENV CGO_ENABLED=0

RUN --mount=type=bind,from=apt-transport-oci,target=/src \
    --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    ["go", "-C", "/src", "build", "-trimpath", "-ldflags=-s -w", "-o", "/oci", "./cmd/usr-lib-apt-methods-oci"]

FROM mkosi-image AS rootfs

RUN --security=insecure \
    --mount=type=bind,target=/src \
    --mount=type=bind,from=release,target=/release \
    --mount=type=bind,from=method,source=/oci,target=/usr/lib/apt/methods/oci \
    --mount=type=bind,source=keyrings/debian-archive-keyring.pgp,target=/usr/share/keyrings/debian-archive-keyring.pgp \
    ["mkosi", "-C", "/src/container-images", "--include", "/release", "build"]

FROM scratch

COPY --link --from=rootfs /out/rootfs/ /

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

STOPSIGNAL SIGTERM

CMD ["/bin/bash"]
