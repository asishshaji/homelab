#!/usr/bin/env bash

set -Eeuo pipefail

echo "=========================================="
echo "   UBUNTU DEVELOPMENT ENVIRONMENT SETUP"
echo "=========================================="

ARCH=$(dpkg --print-architecture)
CURRENT_USER="${SUDO_USER:-$USER}"
USER_HOME=$(getent passwd "$CURRENT_USER" | cut -d: -f6)

if [[ "$ARCH" != "amd64" && "$ARCH" != "arm64" ]]; then
    echo "Unsupported architecture: $ARCH"
    exit 1
fi

# --------------------------------------------------
# Helper functions
# --------------------------------------------------

is_installed() {
    dpkg-query -W -f='${Status}' "$1" 2>/dev/null \
        | grep -q "install ok installed"
}

install_missing_packages() {
    local missing=()
    local package

    for package in "$@"; do
        if ! is_installed "$package"; then
            missing+=("$package")
        fi
    done

    if ((${#missing[@]})); then
        sudo apt-get install -y "${missing[@]}"
    else
        echo "All packages already installed."
    fi
}

add_repo_if_missing() {
    local file="$1"

    if [[ ! -f "$file" ]]; then
        echo "Repository configuration missing: $file"
    else
        echo "Repository already configured: $file"
    fi
}

# --------------------------------------------------
# 1. Essential dependencies
# --------------------------------------------------

echo "[1/11] Installing essential packages..."

sudo apt-get update

install_missing_packages \
    ca-certificates \
    curl \
    wget \
    gnupg \
    gpg \
    lsb-release \
    apt-transport-https \
    software-properties-common \
    build-essential \
    gcc \
    g++ \
    make \
    cmake \
    ninja-build \
    clang \
    lldb \
    gdb \
    pkg-config \
    autoconf \
    automake \
    libtool \
    libssl-dev \
    libffi-dev \
    zlib1g-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    liblzma-dev \
    tk-dev \
    git \
    git-lfs \
    openssh-client \
    rsync \
    jq \
    tree \
    htop \
    tmux \
    ripgrep \
    fd-find \
    unzip \
    zip \
    xz-utils \
    tar \
    file \
    less \
    net-tools \
    dnsutils \
    iputils-ping \
    traceroute \
    shellcheck \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev

# --------------------------------------------------
# 2. Git configuration
# --------------------------------------------------

echo "[2/11] Configuring Git..."

git lfs install

# --------------------------------------------------
# 3. GitHub CLI
# --------------------------------------------------

echo "[3/11] Checking GitHub CLI..."

if ! command -v gh >/dev/null 2>&1; then

    sudo install -d -m 755 /etc/apt/keyrings

    curl -fsSL \
        https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg \
        > /dev/null

    sudo chmod go+r \
        /etc/apt/keyrings/githubcli-archive-keyring.gpg

    if [[ ! -f /etc/apt/sources.list.d/github-cli.sources ]]; then
        sudo tee /etc/apt/sources.list.d/github-cli.sources > /dev/null <<EOF
Types: deb
URIs: https://cli.github.com/packages
Suites: stable
Components: main
Architectures: ${ARCH}
Signed-By: /etc/apt/keyrings/githubcli-archive-keyring.gpg
EOF
    fi

else
    echo "GitHub CLI already installed."
fi

# --------------------------------------------------
# 4. Brave Browser
# --------------------------------------------------

echo "[4/11] Checking Brave..."

if ! is_installed brave-browser; then

    sudo install -d -m 755 /usr/share/keyrings

    sudo curl -fsSLo \
        /usr/share/keyrings/brave-browser-archive-keyring.gpg \
        https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg

    if [[ ! -f /etc/apt/sources.list.d/brave-browser-release.sources ]]; then
        sudo curl -fsSLo \
            /etc/apt/sources.list.d/brave-browser-release.sources \
            https://brave-browser-apt-release.s3.brave.com/brave-browser.sources
    fi

else
    echo "Brave already installed."
fi

# --------------------------------------------------
# 5. Visual Studio Code
# --------------------------------------------------

echo "[5/11] Checking VS Code..."

if ! is_installed code; then

    sudo install -d -m 755 /usr/share/keyrings

    curl -fsSL https://packages.microsoft.com/keys/microsoft.asc \
        | sudo gpg --dearmor --yes \
            -o /usr/share/keyrings/microsoft.gpg

    sudo chmod 644 /usr/share/keyrings/microsoft.gpg

    if [[ ! -f /etc/apt/sources.list.d/vscode.sources ]]; then
        sudo tee /etc/apt/sources.list.d/vscode.sources > /dev/null <<EOF
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64 arm64
Signed-By: /usr/share/keyrings/microsoft.gpg
EOF
    fi

else
    echo "VS Code already installed."
fi

# --------------------------------------------------
# 6. Docker
# --------------------------------------------------

echo "[6/11] Checking Docker..."

DOCKER_PACKAGES=(
    docker-ce
    docker-ce-cli
    containerd.io
    docker-buildx-plugin
    docker-compose-plugin
)

DOCKER_MISSING=false

for package in "${DOCKER_PACKAGES[@]}"; do
    if ! is_installed "$package"; then
        DOCKER_MISSING=true
        break
    fi
done

if [[ "$DOCKER_MISSING" == true ]]; then

    sudo install -d -m 0755 /etc/apt/keyrings

    if [[ ! -f /etc/apt/keyrings/docker.asc ]]; then
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
            | sudo tee /etc/apt/keyrings/docker.asc > /dev/null
    fi

    sudo chmod a+r /etc/apt/keyrings/docker.asc

    if [[ ! -f /etc/apt/sources.list.d/docker.sources ]]; then

        source /etc/os-release

        sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME}
Components: stable
Architectures: ${ARCH}
Signed-By: /etc/apt/keyrings/docker.asc
EOF

    fi

else
    echo "Docker already installed."
fi

# --------------------------------------------------
# Install missing applications
# --------------------------------------------------

echo "Installing missing applications..."

sudo apt-get update

install_missing_packages \
    brave-browser \
    code \
    gh \
    "${DOCKER_PACKAGES[@]}"

# Enable Docker
if command -v systemctl >/dev/null 2>&1; then
    sudo systemctl enable --now docker || \
        echo "WARNING: Docker service could not start."
fi

# Docker non-root access
echo "Configuring Docker group..."

if ! getent group docker >/dev/null 2>&1; then
    sudo groupadd docker
fi

if ! id -nG "$CURRENT_USER" | grep -qw docker; then
    sudo usermod -aG docker "$CURRENT_USER"
    echo "Added $CURRENT_USER to Docker group."
else
    echo "$CURRENT_USER is already in Docker group."
fi

# --------------------------------------------------
# 7. uv
# --------------------------------------------------

echo "[7/11] Checking uv..."

if ! command -v uv >/dev/null 2>&1 \
    && [[ ! -x "$USER_HOME/.local/bin/uv" ]]; then

    curl -LsSf https://astral.sh/uv/install.sh | sh

else
    echo "uv already installed."
fi

# --------------------------------------------------
# 8. Rust
# --------------------------------------------------

echo "[8/11] Checking Rust..."

if [[ ! -x "$USER_HOME/.cargo/bin/rustup" ]]; then

    curl --proto '=https' --tlsv1.2 -sSf \
        https://sh.rustup.rs | sh -s -- -y

else
    echo "Rust already installed."
fi

if [[ -f "$USER_HOME/.cargo/env" ]]; then
    source "$USER_HOME/.cargo/env"
fi

# --------------------------------------------------
# 9. Go
# --------------------------------------------------

echo "[9/11] Checking Go..."

if ! command -v go >/dev/null 2>&1; then

    GO_VERSION=$(curl -fsSL https://go.dev/dl/?mode=json \
        | jq -r '.[0].version')

    GO_FILE="${GO_VERSION}.linux-${ARCH}.tar.gz"

    echo "Installing ${GO_VERSION}..."

    wget -q "https://go.dev/dl/${GO_FILE}" \
        -O "/tmp/${GO_FILE}"

    sudo rm -rf /usr/local/go

    sudo tar -C /usr/local -xzf "/tmp/${GO_FILE}"

    rm -f "/tmp/${GO_FILE}"

else
    echo "Go already installed."
fi

# --------------------------------------------------
# 10. Ollama
# --------------------------------------------------

echo "[10/11] Checking Ollama..."

if ! command -v ollama >/dev/null 2>&1; then

    echo "Installing Ollama..."

    curl -fsSL https://ollama.com/install.sh | sh

else
    echo "Ollama already installed."
fi

# Start Ollama
if command -v systemctl >/dev/null 2>&1 \
    && systemctl list-unit-files ollama.service 2>/dev/null \
        | grep -q ollama.service; then

    sudo systemctl enable --now ollama || \
        echo "WARNING: Ollama service could not start."
fi

# --------------------------------------------------
# 11. Environment configuration
# --------------------------------------------------

echo "[11/11] Configuring environment..."

mkdir -p "$USER_HOME/go/bin"

# Configure PATH
for RC in "$USER_HOME/.bashrc" "$USER_HOME/.profile"; do

    touch "$RC"

    if ! grep -q 'BEGIN DEV ENVIRONMENT PATH' "$RC"; then

        cat >> "$RC" <<'EOF'

# BEGIN DEV ENVIRONMENT PATH
export GOROOT=/usr/local/go
export GOPATH="$HOME/go"
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$GOROOT/bin:$GOPATH/bin:$PATH"
# END DEV ENVIRONMENT PATH

EOF

    fi

done

export GOROOT=/usr/local/go
export GOPATH="$USER_HOME/go"
export PATH="$USER_HOME/.local/bin:$USER_HOME/.cargo/bin:$GOROOT/bin:$GOPATH/bin:$PATH"

# --------------------------------------------------
# FINAL VERIFICATION
# --------------------------------------------------

echo ""
echo "=========================================="
echo "       INSTALLATION VERIFICATION"
echo "=========================================="

PASS=0
FAIL=0
WARN=0

check() {
    local name="$1"
    shift

    if "$@" >/dev/null 2>&1; then
        printf "  [PASS] %s\n" "$name"
        ((PASS+=1))
    else
        printf "  [FAIL] %s\n" "$name"
        ((FAIL+=1))
    fi
}

check_warn() {
    local name="$1"
    shift

    if "$@" >/dev/null 2>&1; then
        printf "  [PASS] %s\n" "$name"
        ((PASS+=1))
    else
        printf "  [WARN] %s\n" "$name"
        ((WARN+=1))
    fi
}

check_version() {
    local name="$1"
    local command="$2"

    if output=$(eval "$command" 2>&1); then
        printf "  [PASS] %-20s %s\n" "$name" "$(echo "$output" | head -n 1)"
        ((PASS+=1))
    else
        printf "  [FAIL] %s\n" "$name"
        ((FAIL+=1))
    fi
}

echo ""
echo "SYSTEM PACKAGES"

ESSENTIAL_PACKAGES=(
    ca-certificates curl wget gnupg gpg
    build-essential gcc g++ make cmake ninja-build
    clang lldb gdb pkg-config
    autoconf automake libtool
    libssl-dev libffi-dev zlib1g-dev
    libbz2-dev libreadline-dev libsqlite3-dev
    liblzma-dev tk-dev
    git git-lfs openssh-client rsync jq
    tree htop tmux ripgrep fd-find
    unzip zip xz-utils tar file less
    net-tools dnsutils iputils-ping traceroute
    shellcheck python3 python3-pip python3-venv python3-dev
)

for package in "${ESSENTIAL_PACKAGES[@]}"; do
    check "APT: $package" is_installed "$package"
done

echo ""
echo "PYTHON"

check_version "Python" "python3 --version"
check_version "pip" "python3 -m pip --version"
check "Python venv" python3 -m venv --help

echo ""
echo "DEVELOPMENT TOOLS"

check_version "Git" "git --version"
check_version "Git LFS" "git lfs version"
check_version "uv" "uv --version"
check_version "Rustup" "rustup --version"
check_version "Rust compiler" "rustc --version"
check_version "Cargo" "cargo --version"
check_version "Go" "go version"

echo ""
echo "BUILD TOOLS"

check_version "GCC" "gcc --version"
check_version "G++" "g++ --version"
check_version "CMake" "cmake --version"
check_version "Ninja" "ninja --version"
check_version "Clang" "clang --version"
check_version "GDB" "gdb --version"
check_version "LLDB" "lldb --version"

echo ""
echo "APPLICATIONS"

check_version "GitHub CLI" "gh --version"
check_version "VS Code" "code --version"
check_version "Brave" "brave-browser --version"

echo ""
echo "DOCKER"

for package in "${DOCKER_PACKAGES[@]}"; do
    check "APT: $package" is_installed "$package"
done

check_version "Docker CLI" "docker --version"
check_version "Docker Compose" "docker compose version"
check_version "Docker Buildx" "docker buildx version"

check "Docker group exists" getent group docker
check "User in Docker group" id -nG "$CURRENT_USER" 

check_warn "Docker daemon active" \
    systemctl is-active --quiet docker

# Check actual socket access in a Docker-enabled group context.
if getent group docker >/dev/null 2>&1 \
    && command -v sg >/dev/null 2>&1; then

    check_warn "Docker socket access" \
        sg docker -c 'docker info'

    check_warn "Docker hello-world test" \
        sg docker -c 'docker run --rm hello-world'

else
    echo "  [WARN] Docker access test skipped."
    ((WARN+=1))
fi

echo ""
echo "OLLAMA"

check_version "Ollama" "ollama --version"

check_warn "Ollama service active" \
    systemctl is-active --quiet ollama

check_warn "Ollama API responding" \
    curl --fail --silent --max-time 5 \
        http://127.0.0.1:11434/api/tags

echo ""
echo "ENVIRONMENT"

check "Go installation directory" test -x /usr/local/go/bin/go
check "Go workspace" test -d "$USER_HOME/go"
check "Go bin directory" test -d "$USER_HOME/go/bin"
check "Cargo environment" test -f "$USER_HOME/.cargo/env"

check "uv PATH" command -v uv
check "Rust PATH" command -v rustc
check "Go PATH" command -v go

check "Bash PATH configuration" \
    grep -q 'BEGIN DEV ENVIRONMENT PATH' "$USER_HOME/.bashrc"

check "Profile PATH configuration" \
    grep -q 'BEGIN DEV ENVIRONMENT PATH' "$USER_HOME/.profile"

# --------------------------------------------------
# Summary
# --------------------------------------------------

echo ""
echo "=========================================="
echo "           VERIFICATION SUMMARY"
echo "=========================================="

echo "Passed:   $PASS"
echo "Failed:   $FAIL"
echo "Warnings: $WARN"

echo "=========================================="

if ((FAIL > 0)); then
    echo "Some checks failed. Review the output above."
else
    echo "All mandatory checks passed!"
fi

echo ""
echo "Next steps:"
echo "1. Restart your terminal or log out and back in."
echo "2. Docker group membership requires a new login session."
echo "3. Run: docker run --rm hello-world"
echo "4. Run: ollama list"
echo "5. Run: ollama run qwen3"

echo ""
echo "=========================================="

if ((FAIL > 0)); then
    exit 1
fi