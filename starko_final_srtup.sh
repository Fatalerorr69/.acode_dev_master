#!/usr/bin/env bash
# 🚀 Starko Final Setup verze-10+ FULL
# Kompletní univerzální setup pro Starko Workspace s vizuálním WebGUI, CI/CD a AI poradcem

set -e
echo "🌟 Starko Final Setup FULL v10+ začíná..."

# --- DETEKCE OS ---
OS_TYPE=$(uname | tr '[:upper:]' '[:lower:]')
IS_WINDOWS=false
IS_LINUX=false
if [[ "$OS_TYPE" == *"mingw"* || "$OS_TYPE" == *"msys"* || "$OS_TYPE" == *"cygwin"* ]]; then
    IS_WINDOWS=true
else
    IS_LINUX=true
fi

# --- PYTHON DETEKCE ---
PYTHON_CMD=""
for cmd in python3.11 python3 python; do
    if command -v $cmd >/dev/null 2>&1; then
        PYTHON_CMD=$cmd
        break
    fi
done
if [ -z "$PYTHON_CMD" ]; then
    echo "❌ Python 3.11+ nebyl nalezen."
    exit 1
fi
echo "🐍 Používám Python: $($PYTHON_CMD --version)"

# --- VENV ---
if [ ! -d "venv" ]; then
    $PYTHON_CMD -m venv venv
fi
if [ "$IS_WINDOWS" = true ]; then
    source venv/Scripts/activate
else
    source venv/bin/activate
fi

# --- INSTALACE ZÁVISLOSTÍ ---
echo "📦 Instalace Python závislostí..."
pip install flask Flask-WTF requests

# --- NASTAVENÍ ADRESÁŘŮ ---
echo "📁 Nastavení pracovních adresářů..."
mkdir -p Projects/{WebGUI/{templates,static,logs},CI_CD,Reports}

# --- WEB GUI (FLASK) ---
echo "🌐 Generování hlavního WebGUI souboru (app.py)..."
cat > Projects/WebGUI/app.py << 'EOL'
import os
import subprocess
import threading
import json
from datetime import datetime
from flask import Flask, render_template, request, jsonify

app = Flask(__name__)
app.config['SECRET_KEY'] = 'super_secret_key' # Change me!

HISTORY_FILE = "Projects/WebGUI/logs/ai_history.json"
LOG_FILE = "Projects/WebGUI/logs/system.log"

def append_log(message):
    with open(LOG_FILE, "a") as f:
        f.write(f"[{datetime.now()}] {message}\n")

def load_history():
    if os.path.exists(HISTORY_FILE):
        with open(HISTORY_FILE, "r") as f:
            return json.load(f)
    return []

def save_history(history):
    with open(HISTORY_FILE, "w") as f:
        json.dump(history, f, indent=4)

def run_system_command(command):
    append_log(f"Spouštím příkaz: {command}")
    try:
        if command.endswith(".sh"):
            subprocess.run(["bash", command], check=True, cwd=os.path.expanduser("~/Projekty/projekt1"), capture_output=True, text=True)
        elif command.endswith(".py"):
            subprocess.run(["python3", command], check=True, cwd=os.path.expanduser("~/Projekty/projekt1"), capture_output=True, text=True)
        
        append_log(f"Příkaz dokončen: {command}")
    except subprocess.CalledProcessError as e:
        append_log(f"CHYBA PŘÍKAZU {command}: {e.stderr}")
    except FileNotFoundError:
        append_log(f"CHYBA: Příkaz nebo soubor {command} nebyl nalezen.")

@app.route("/")
def index():
    return render_template("index.html", history=load_history())

@app.route("/ai_query", methods=["POST"])
def ai_query():
    data = request.json
    query = data.get("query", "")
    
    # SUPER JEDNODUCHÝ AI PORADCE
    recommendations = []
    if "update" in query.lower(): recommendations.append("Spustit aktualizaci systému: sudo apt update && sudo apt upgrade -y")
    if "docker" in query.lower(): recommendations.append("Spustit další Docker kontejnery s AI projekty.")
    if "waydroid" in query.lower(): recommendations.append("Aktualizovat Android modul.")
    if "starkos" in query.lower(): recommendations.append("Zkontrolovat ROM a BIOSy pro StarkOS.")
    if "ci" in query.lower() or "pipeline" in query.lower(): recommendations.append("Spustit lokální CI/CD skript: bash Projects/ci_cd.sh")
    response=f"AI odpovídá: {query}\nDoporučení: {'; '.join(recommendations)}"
    history=load_history()
    history.append({"query":query,"reply":response})
    save_history(history)
    append_log(f"AI query: {query}")
    append_log(f"AI reply: {response}")
    return jsonify({"reply":response})

@app.route("/run_module",methods=["POST"])
def run_module():
    data=request.json
    module=data.get("module","")
    threading.Thread(target=run_system_command,args=(module,)).start()
    return jsonify({"status":"ok","module":module})

if __name__=="__main__":
    os.makedirs("Projects/WebGUI/logs",exist_ok=True)
    app.run(host="0.0.0.0",port=8080,debug=True)
EOL

# --- WEB GUI TEMPLATE (HTML) ---
echo "🎨 Generování WebGUI šablony (index.html)..."
cat > Projects/WebGUI/templates/index.html << 'EOL_HTML'
<!DOCTYPE html>
<html lang="cs">
<head>
    <meta charset="UTF-8">
    <title>Starko Workspace Dashboard</title>
    <style>
        body { font-family: sans-serif; background-color: #1e1e1e; color: #d4d4d4; margin: 0; padding: 20px; }
        .container { max-width: 1000px; margin: 0 auto; background-color: #252526; padding: 20px; border-radius: 8px; box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2); }
        h1 { color: #569cd6; border-bottom: 2px solid #569cd6; padding-bottom: 10px; margin-bottom: 20px; }
        .module-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 15px; margin-bottom: 30px; }
        .module-button { background-color: #3c3c3c; color: #fff; padding: 15px; border: none; border-radius: 4px; cursor: pointer; text-align: left; transition: background-color 0.2s; }
        .module-button:hover { background-color: #4a4a4a; }
        .module-button .desc { font-size: 0.9em; color: #9cd656; display: block; margin-top: 5px; }
        
        /* AI Chat */
        .ai-chat { background-color: #1e1e1e; padding: 15px; border-radius: 4px; height: 300px; overflow-y: scroll; margin-top: 20px; }
        .user-msg { background-color: #569cd6; color: #fff; padding: 8px; border-radius: 10px 10px 0 10px; margin-bottom: 10px; max-width: 80%; margin-left: auto; }
        .ai-msg { background-color: #3c3c3c; color: #d4d4d4; padding: 8px; border-radius: 10px 10px 10px 0; margin-bottom: 10px; max-width: 80%; }
        #ai-input { width: calc(100% - 80px); padding: 10px; border: 1px solid #3c3c3c; border-radius: 4px 0 0 4px; background-color: #1e1e1e; color: #d4d4d4; }
        #ai-button { width: 70px; padding: 10px; background-color: #9cd656; color: #1e1e1e; border: none; border-radius: 0 4px 4px 0; cursor: pointer; }

    </style>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body>
    <div class="container">
        <h1>Starko Dev Master v1.0</h1>

        <h2>🚀 Moduly (Fáze 2)</h2>
        <div class="module-grid">
            <button class="module-button" data-module="/home/fatal/.acode_dev_master/plugins/starkos_nspawn.sh">
                **StarkOS nSpawn**
                <span class="desc">Spustí izolované Kali/Arch Lab (systemd-nspawn)</span>
            </button>
            <button class="module-button" data-module="/home/fatal/.acode_dev_master/plugins/starkos_nethunter.sh">
                **Kali NetHunter Lab**
                <span class="desc">Spustí ARM64 NetHunter v chrootu</span>
            </button>
            <button class="module-button" data-module="/home/fatal/.acode_dev_master/plugins/ai_station.sh">
                **AI Station (Ollama/WebUI)**
                <span class="desc">Spustí lokální AI chatbot stanici (Docker)</span>
            </button>
            <button class="module-button" data-module="/home/fatal/.acode_dev_master/plugins/ai_analyzer.sh">
                **AI Project Analyzer**
                <span class="desc">Spustí webové UI pro analýzu kódu (Streamlit)</span>
            </button>
             <button class="module-button" data-module="/home/fatal/.acode_dev_master/plugins/termux_toolkit.sh">
                **Termux/Android Toolkit**
                <span class="desc">Spustí nástroje pro Android/Termux (FRP, Magisk, atd.)</span>
            </button>
            <button class="module-button" data-module="Projects/ci_cd.sh">
                **Spustit CI/CD Pipeline**
                <span class="desc">Spustí kontinuální integraci/deploy (vyžaduje úpravu)</span>
            </button>
        </div>

        <h2>💬 AI Poradce (Fáze 3)</h2>
        <div class="ai-chat" id="chat-history">
            {% for item in history %}
            <div class="user-msg">Ty: {{ item.query }}</div>
            <div class="ai-msg">AI: {{ item.reply }}</div>
            {% endfor %}
        </div>
        <div style="margin-top: 10px;">
            <input type="text" id="ai-input" placeholder="Zeptej se na cokoliv (např. 'jak aktualizovat docker?')...">
            <button id="ai-button">Odeslat</button>
        </div>
    </div>

    <script>
        // Modul Handler
        $('.module-button').on('click', function() {
            const modulePath = $(this).data('module');
            if (confirm('Opravdu spustit modul ' + modulePath + '?')) {
                $.ajax({
                    url: '/run_module',
                    type: 'POST',
                    contentType: 'application/json',
                    data: JSON.stringify({ module: modulePath }),
                    success: function(response) {
                        alert('Modul ' + modulePath + ' byl spuštěn na pozadí. Zkontrolujte logy.');
                    },
                    error: function() {
                        alert('Chyba při spouštění modulu.');
                    }
                });
            }
        });

        // AI Chat Handler
        $('#ai-button').on('click', function() {
            const query = $('#ai-input').val();
            if (query.trim() === '') return;

            // Zobraz dotaz uživatele
            $('#chat-history').append('<div class="user-msg">Ty: ' + query + '</div>');
            $('#ai-input').val(''); // Vyčisti input

            // Volej API
            $.ajax({
                url: '/ai_query',
                type: 'POST',
                contentType: 'application/json',
                data: JSON.stringify({ query: query }),
                success: function(response) {
                    // Zobraz odpověď AI
                    $('#chat-history').append('<div class="ai-msg">AI: ' + response.reply + '</div>');
                    $('#chat-history').scrollTop($('#chat-history')[0].scrollHeight); // Scroll dolů
                },
                error: function() {
                    $('#chat-history').append('<div class="ai-msg">AI: Chyba komunikace se serverem.</div>');
                }
            });
        });
        
        // Povol Enter pro odeslání dotazu
        $('#ai-input').on('keypress', function(e) {
            if(e.which === 13) {
                $('#ai-button').click();
            }
        });
        
        // Po načtení stránky scrolluj dolů v chatu
        $(document).ready(function() {
             $('#chat-history').scrollTop($('#chat-history')[0].scrollHeight);
        });

    </script>
</body>
</html>
EOL_HTML

# --- CI/CD Skript (Základní šablona) ---
echo "⚙️  Generování základního CI/CD skriptu (ci_cd.sh)..."
cat > Projects/ci_cd.sh << 'EOL_CI'
#!/usr/bin/env bash
# Základní CI/CD Pipeline pro Starko Dev Master
# Místo pro integraci Git, Docker Build, Testování

set -e
LOG_FILE="./Projects/WebGUI/logs/ci_cd_$(date +%Y%m%d_%H%M%S).log"

log() { echo "[CI/CD] $1" | tee -a "$LOG_FILE"; }

log "--- START CI/CD PIPELINE ---"
log "Datum: $(date)"

# Krok 1: Kontrola Gitu
log "Kontrola stavu Git repozitáře..."
git status -uno || log "Varování: Nejedná se o Git repozitář nebo je nečistý."

# Krok 2: Testy (fiktivní)
log "Spouštím unit testy..."
echo "Simuluji běh testů..."
sleep 2
log "Testy: OK (Fiktivní)"

# Krok 3: Docker Build
if command -v docker &> /dev/null; then
    log "Build Docker image (fiktivní)..."
    # docker build -t my-starko-app:latest .
    log "Docker Build: OK"
else
    log "Přeskočeno: Docker není nainstalován."
fi

# Krok 4: Deploy
log "Deploy na lokální prostředí (fiktivní)..."
# /home/fatal/.acode_dev_master/plugins/starkos_nspawn.sh stop
# /home/fatal/.acode_dev_master/plugins/starkos_nspawn.sh start

log "--- CI/CD PIPELINE DOKONČEN ---"
EOL_CI
chmod +x Projects/ci_cd.sh

# --- ZÁVĚR ---
echo "🎉 Starko Final Setup (Fáze 3) dokončen!"
echo " "
echo "Nyní můžeš spustit WebGUI s AI poradcem:"
echo "1. Ujisti se, že jsi aktivoval virtuální prostředí: source venv/bin/activate"
echo "2. Spusť WebGUI: python3 Projects/WebGUI/app.py"
echo "3. Otevři v prohlížeči: http://0.0.0.0:8080"
echo " "
echo "=========================================="
echo " CELÁ INSTALACE JE DOKONČENA! "
echo "=========================================="

