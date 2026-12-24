set -Eeuo pipefail

# ==========================================
#              CYBER-BAIT
#          INSTALLATION SCRIPT
# ==========================================

VERDE='\033[1;32m'
AMARELO='\033[1;33m'
ROXO='\033[1;35m'
VERMELHO='\033[1;31m'
AZUL='\033[1;36m'
RESET='\033[0m'

APP="CyberBait"
COMMAND="cyber-bait"
REPO="https://github.com/kennedy-0/CyberBait.git"
INSTALL_DIR="$HOME/.local/share/cyber-bait"
BIN_DIR="$HOME/.local/bin"

banner() {
    clear

    echo -e "${ROXO}"
    echo "   ██████╗██╗   ██╗██████╗ ███████╗██████╗"
    echo "  ██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗"
    echo "  ██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝"
    echo "  ██║       ╚██╔╝  ██╔══██╗██╔══██╗██╔══██╗"
    echo "  ╚██████╗   ██║   ██████╔╝███████╗██║  ██║"
    echo "   ╚═════╝   ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝"
    echo -e "${RESET}"

    echo -e "${AZUL}             CYBER-BAIT INSTALLER${RESET}"
    echo -e "${ROXO}------------------------------------------${RESET}"
    echo -e "${AMARELO} Author : Cyber Wanderer${RESET}"
    echo -e "${AMARELO} GitHub : kennedy-0/CyberBait${RESET}"
    echo -e "${ROXO}------------------------------------------${RESET}"
    echo
}

error() {
    echo -e "${VERMELHO}[ERROR] $1${RESET}"
    exit 1
}

info() {
    echo -e "${AZUL}[*] $1${RESET}"
}

success() {
    echo -e "${VERDE}[+] $1${RESET}"
}

install_dependencies() {
    info "Checking dependencies..."

    if ! command -v python3 >/dev/null 2>&1; then
        error "Python3 is required."
    fi

    if ! command -v git >/dev/null 2>&1; then
        error "Git is required to clone the repository."
    fi

    success "Dependencies available."
}

install_application() {
    info "Downloading Cyber-Bait..."

    mkdir -p "$(dirname "$INSTALL_DIR")"

    if [[ -d "$INSTALL_DIR/.git" ]]; then
        git -C "$INSTALL_DIR" pull ||
            error "Unable to update repository."
    else
        git clone "$REPO" "$INSTALL_DIR" ||
            error "Unable to clone repository."
    fi

    [[ -f "$INSTALL_DIR/Script/main.py" ]] ||
        error "Script/main.py not found."

    info "Checking Python environment..."

    if ! command -v python3 >/dev/null 2>&1; then
        error "Python3 is not installed."
    fi

    if [[ ! -x "$INSTALL_DIR/venv/bin/python" ]]; then
        info "Creating virtual environment..."

        rm -rf "$INSTALL_DIR/venv"

        python3 -m venv "$INSTALL_DIR/venv" ||
            error "Unable to create virtual environment."
    fi

    PYTHON="$INSTALL_DIR/venv/bin/python"

    info "Upgrading pip..."

    "$PYTHON" -m pip install --upgrade pip ||
        error "Unable to upgrade pip."

    info "Installing dependencies..."

    "$PYTHON" -m pip install --upgrade Flask ||
        error "Unable to install Flask."

    info "Testing Flask installation..."

    "$PYTHON" -c "import flask" ||
        error "Flask installation failed."
    
    success "Cyber-Bait dependencies installed successfully."
}

create_launcher() {
    info "Creating Cyber-Bait launcher..."

    mkdir -p "$HOME/.local/bin"

    cat > "$HOME/.local/bin/cyber-bait" <<'EOF'
#!/bin/bash

cd "$HOME/.local/share/cyber-bait/Script" || exit 1

exec "$HOME/.local/share/cyber-bait/venv/bin/python" main.py "$@"
EOF

    chmod +x "$HOME/.local/bin/cyber-bait"

    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        export PATH="$HOME/.local/bin:$PATH"
    fi

    success "Cyber-Bait command created successfully."
}

configure_path() {
    local shell_config=""

    case "$(basename "${SHELL:-bash}")" in
        zsh)
            shell_config="$HOME/.zshrc"
            ;;
        bash)
            shell_config="$HOME/.bashrc"
            ;;
    esac

    if [[ -n "$shell_config" ]]; then
        touch "$shell_config"

        if ! grep -qF '.local/bin' "$shell_config"; then
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$shell_config"
        fi
    fi

    export PATH="$BIN_DIR:$PATH"
}

main() {
    banner

    install_dependencies
    install_application
    create_launcher
    configure_path

    echo
    echo -e "${ROXO}------------------------------------------${RESET}"
    success "CYBER-BAIT INSTALLED SUCCESSFULLY!"
    echo -e "${ROXO}------------------------------------------${RESET}"

    echo
    echo -e "${AMARELO}Execute:${RESET}"
    echo -e "${VERDE}cyber-bait${RESET}"
    echo

    echo -e "${AZUL}Installation directory:${RESET}"
    echo "$INSTALL_DIR"
    echo
}
main
