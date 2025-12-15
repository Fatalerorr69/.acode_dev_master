#!/usr/bin/env bash
# =================================================================
# STARKO DEV MASTER - ZÁLOHOVACÍ SKRIPT (pro WSL/Linux)
# =================================================================

# --- KONFIGURACE ---
# Kořenový adresář projektu (aktuální adresář, kde skript běží)
readonly PROJECT_ROOT="$(pwd)"

# Cesta k zálohovacímu adresáři na Windows C: disku (doporučeno)
# POZOR: Musíš zajistit, že adresář existuje!
readonly BACKUP_DIR="/mnt/c/Users/fatal/Desktop/Starko_Backups"

# Soubory a složky, které chceme zálohovat (relativní cesty)
readonly TARGETS=(
    "master_full_autoinstall.sh"
    "starko_final_srtup.sh"
    "Projects/"
    "venv/"
    ".acode_dev_master/"
)

# --- FUNKCE ---
log() {
    echo "[BACKUP] $(date +%H:%M:%S) | $1"
}

perform_backup() {
    log "Zahajuji zálohování projektu $PROJECT_ROOT"
    
    # 1. Kontrola cílového adresáře
    if [ ! -d "$BACKUP_DIR" ]; then
        log "Vytvářím cílový adresář pro zálohy: $BACKUP_DIR"
        mkdir -p "$BACKUP_DIR" || { log "CHYBA: Nelze vytvořit zálohovací adresář. Zkontroluj přístupová práva na /mnt/c/"; exit 1; }
    fi
    
    # 2. Vytvoření názvu záložního souboru
    local TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    local BACKUP_FILENAME="starko_backup_${TIMESTAMP}.tar.gz"
    local FULL_BACKUP_PATH="$BACKUP_DIR/$BACKUP_FILENAME"

    log "Cílový soubor zálohy: $FULL_BACKUP_PATH"

    # 3. Spuštění komprese (tar)
    log "Komprimuji cíle: ${TARGETS[*]}"
    
    # Používáme -C pro změnu adresáře před kompresí, aby tar nezahrnoval celou cestu /home/fatal/...
    tar -czvf "$FULL_BACKUP_PATH" -C "$PROJECT_ROOT" "${TARGETS[@]}"
    
    if [ $? -eq 0 ]; then
        log "Záloha úspěšně dokončena!"
        log "Velikost: $(du -sh "$FULL_BACKUP_PATH" | awk '{print $1}')"
    else
        log "CHYBA: Zálohování selhalo (tar se neúspěšně dokončil)."
        exit 1
    fi
}

# --- SPUŠTĚNÍ ---
perform_backup

