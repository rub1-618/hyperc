FROM ubuntu:24.04

WORKDIR /work

RUN <<EOF
set -eux
apt-get update
apt-get install -y wget build-essential lsb-release software-properties-common gnupg
wget -O /work/llvm.sh https://apt.llvm.org/llvm.sh
chmod +x /work/llvm.sh
test -s /work/llvm.sh
/work/llvm.sh 23
wget -O /tmp/rustup-init.sh https://sh.rustup.rs
sh /tmp/rustup-init.sh -y --profile minimal
apt-get install -y llvm-23-dev libpolly-23-dev clang-23 libzstd-dev zlib1g-dev
EOF

ENV PATH="/root/.cargo/bin:${PATH}"

RUN <<EOF
rustup --version
cargo --version
rustc --version
clang-23 --version
llvm-as --version
llvm-config-23 --version
EOF

COPY . /work

RUN cargo test --release
RUN cargo build --release

RUN install -D /work/target/release/hyperc /usr/local/bin/hyperc
ENTRYPOINT ["/usr/local/bin/hyperc"]
