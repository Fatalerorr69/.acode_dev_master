#!/bin/bash

# =============================================
# Powerful AI Station Installer for TwisterOS on Raspberry Pi 5
# =============================================

set -e  # Exit on any error

echo "========================================"
echo " Installing Powerful AI Station"
echo "========================================"

# ----------------------------
# 1. System Update & Dependencies
# ----------------------------
echo "[1/6] Updating system and installing dependencies..."
sudo apt update && sudo apt upgrade -y
sudo apt install -y python3-pip git curl wget

# Install Docker
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
fi

# ----------------------------
# 2. Core AI Backend (Ollama)
# ----------------------------
echo "[2/6] Installing Ollama AI engine..."
if ! command -v ollama &> /dev/null; then
    curl -fsSL https://ollama.ai/install.sh | sh
    sudo systemctl enable ollama
    # Wait for service to be ready
    sleep 10
fi

# Pull efficient AI models
echo "Downloading AI models (this may take a while)..."
ollama pull tinyllama:1.1b &
ollama pull phi3:mini &
wait

# ----------------------------
# 3. Central Management UI (Open WebUI)
# ----------------------------
echo "[3/6] Deploying Open WebUI..."
docker pull ghcr.io/open-webui/open-webui:main
docker run -d \
    --name open-webui \
    -p 3000:8080 \
    --add-host=host.docker.internal:host-gateway \
    -v open-webui:/app/backend/data \
    --restart always \
    ghcr.io/open-webui/open-webui:main

# ----------------------------
# 4. Creating CLI control scripts
# ----------------------------
echo "[4/6] Creating CLI control scripts..."

# ai-station script
sudo tee /usr/local/bin/ai-station > /dev/null << 'EOF_CLI'
#!/bin/bash

case "$1" in
    start)
        echo "Starting AI Station (Ollama, WebUI)..."
        sudo systemctl start ollama
        docker start open-webui
        ;;
    stop)
        echo "Stopping AI Station (Ollama, WebUI)..."
        docker stop open-webui
        sudo systemctl stop ollama
        ;;
    status)
        echo "--- Ollama Status ---"
        sudo systemctl status ollama --no-pager
        echo "--- WebUI Status ---"
        docker ps -f name=open-webui
        ;;
    web)
        echo "Opening WebUI in browser..."
        xdg-open http://localhost:3000
        ;;
    log)
        docker logs open-webui -f
        ;;
    *)
        echo "Usage: ai-station {start|stop|status|web|log}"
        ;;
esac
EOF_CLI

# ai-model-list script
sudo tee /usr/local/bin/ai-model-list > /dev/null << 'EOF_LIST'
#!/bin/bash
ollama list
EOF_LIST

# Make scripts executable
sudo chmod +x /usr/local/bin/ai-station
sudo chmod +x /usr/local/bin/ai-model-list

# Create desktop shortcut
mkdir -p ~/Desktop
cat > ~/Desktop/AI-Station.desktop << EOF_DESKTOP
[Desktop Entry]
Version=1.0
Type=Application
Name=AI Station
Comment=Central AI Management
Exec=xdg-open http://localhost:3000
Icon=applications-ai
Terminal=false
Categories=AI;
EOF_DESKTOP

chmod +x ~/Desktop/AI-Station.desktop

# ----------------------------
# Completion
# ----------------------------
echo "========================================"
echo " Installation Complete!"
echo "========================================"
echo ""
echo "ACCESS POINTS:"
echo "• Web Interface: http://$(hostname -I | awk '{print $1}'):3000"
echo "• Terminal: Run 'ai-station' for control"
echo "• Desktop: Click 'AI Station' icon"
echo ""
echo "FIRST STEPS:"
echo "1. Open the WebUI in your browser"
echo "2. Create an account when prompted"
echo "3. Start chatting with AI models"
echo "4. Use 'ai-station-status' to check services"
echo ""
echo "MODELS INSTALLED:"
echo "• TinyLlama (1.1B) - Fast response"
echo "• Phi-3 Mini (3.8B) - High quality"
echo ""
echo "----------------------------------------"
