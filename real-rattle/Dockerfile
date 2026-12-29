# Compiles a small Rattle program with AnTT alone. Works on Apple silicon and on x86-64.
FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates coreutils curl findutils gcc git grep libc6-dev sed \
 && rm -rf /var/lib/apt/lists/*

# Rust. AnTT's own rust-toolchain.toml then picks the exact version.
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain none
ENV PATH=/root/.cargo/bin:$PATH

# Rattle, at the commit that this was tested with.
RUN git init -q /rattle && cd /rattle \
 && git fetch -q --depth 1 https://github.com/anthropics/rattle.git 3237c1496bb7566637d2bacf51c67d8c984d4e56 \
 && git checkout -q FETCH_HEAD

# AnTT, with lighter settings than the default, so that it fits in less memory.
ARG BUILD_JOBS=2
RUN cd /rattle/antt \
 && CARGO_PROFILE_RELEASE_LTO=false CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 \
    CARGO_PROFILE_RELEASE_OPT_LEVEL=1 CARGO_PROFILE_RELEASE_DEBUG=0 \
    cargo build --release -p antt -j $BUILD_JOBS

COPY compile.sh /compile.sh
CMD ["bash", "/compile.sh"]
