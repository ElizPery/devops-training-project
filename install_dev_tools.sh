#!/bin/bash

# Stop on error
set -e

echo "Checking and installing development tools..."

# Docker
install_docker() {
    if command -v docker >/dev/null 2>&1; then
        echo "Docker is already installed: $(docker --version)"
    else
        echo "Installing Docker..."
        curl -fsSL https://get.docker.com | sh
        sudo usermod -aG docker "$USER"
        echo "Docker installed successfully."
    fi
}

# Docker Compose
install_docker_compose() {
    if command -v docker-compose >/dev/null 2>&1; then
        echo "Docker Compose is already installed: $(docker-compose version)"
    else
        echo "Installing Docker Compose..."
        sudo mkdir -p /usr/local/lib/docker/cli-plugins
        sudo curl -SL \
            "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" \
            -o /usr/local/lib/docker/cli-plugins/docker-compose
        sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
        echo "Docker Compose installed successfully."
    fi
}

# Python v3.9+
install_python() {
    if command -v python3 >/dev/null 2>&1; then
        PYTHON_VERSION=$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:2])))')
        MAJOR=$(echo "$PYTHON_VERSION" | cut -d. -f1)
        MINOR=$(echo "$PYTHON_VERSION" | cut -d. -f2)

        if [ "$MAJOR" -gt 3 ] || { [ "$MAJOR" -eq 3 ] && [ "$MINOR" -ge 9 ]; }; then
            echo "Python is already installed: $(python3 --version)"
        else
            echo "A newer version of Python 3.9 or later is required."
            exit 1
        fi
    else
        echo "Installing Python v3.9+..."
        sudo apt update
        sudo apt install -y python3 python3-pip
        echo "Python v3.9+ installed successfully."
    fi
}

# pip
install_pip() {
    if ! command -v pip3 >/dev/null 2>&1; then
        echo "Installing pip..."
        sudo apt install -y python3-pip
        echo "pip installed successfully."
    fi
}

# Django
install_django() {
    if python3 -m pip show django >/dev/null 2>&1; then
        echo "Django is already installed."
    else
        echo "Installing Django..."
        python3 -m pip install --user django
        echo "Django installed successfully."
    fi
}

install_docker
install_docker_compose
install_python
install_pip
install_django

echo "=== Installation completed ==="