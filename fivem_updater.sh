#!/bin/bash

# Script d'automatisation des mises à jour FiveM
# Auteur: Assistant IA
# Date: $(date)

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION_FILE="$SCRIPT_DIR/current_version.txt"
LOG_FILE="$SCRIPT_DIR/update.log"
API_URL="https://artifacts.jgscripts.com/json"
SCREEN_NAME="nocturn_dev"
RUN_SCRIPT="$SCRIPT_DIR/run.sh"

# Fonction de logging
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Fonction pour vérifier si une version est cassée
is_broken_version() {
    local version=$1
    local broken_artifacts=$(curl -s "$API_URL" | jq -r '.brokenArtifacts | keys[]' 2>/dev/null)
    
    for broken in $broken_artifacts; do
        if [[ "$version" == "$broken" ]]; then
            return 0  # Version cassée
        fi
    done
    return 1  # Version OK
}

# Fonction pour obtenir la version recommandée
get_recommended_version() {
    curl -s "$API_URL" | jq -r '.recommendedArtifact' 2>/dev/null
}

# Fonction pour obtenir le lien de téléchargement Linux
get_linux_download_link() {
    curl -s "$API_URL" | jq -r '.linuxDownloadLink' 2>/dev/null
}

# Fonction pour tuer la session screen existante
kill_screen_session() {
    if screen -list | grep -q "$SCREEN_NAME"; then
        log "Arrêt de la session screen $SCREEN_NAME"
        screen -S "$SCREEN_NAME" -X quit
        sleep 2
    fi
}

# Fonction pour démarrer une nouvelle session screen
start_screen_session() {
    log "Démarrage d'une nouvelle session screen $SCREEN_NAME"
    cd "$SCRIPT_DIR"
    screen -dmS "$SCREEN_NAME" bash -c "$RUN_SCRIPT +set serverProfile dev_server +set txAdminPort 40125; exec bash"
    sleep 3
    
    if screen -list | grep -q "$SCREEN_NAME"; then
        log "Session screen $SCREEN_NAME démarrée avec succès"
        return 0
    else
        log "ERREUR: Impossible de démarrer la session screen $SCREEN_NAME"
        return 1
    fi
}

# Fonction pour télécharger et installer un nouvel artifact
download_and_install_artifact() {
    local version=$1
    local download_url=$2
    
    log "Téléchargement de l'artifact version $version"
    
    # Créer un dossier temporaire
    local temp_dir=$(mktemp -d)
    cd "$temp_dir"
    
    # Télécharger l'artifact
    if wget -q "$download_url" -O "fx.tar.xz"; then
        log "Téléchargement réussi"
        
        # Arrêter le serveur
        kill_screen_session
        
        # Sauvegarder l'ancienne version
        if [ -d "$SCRIPT_DIR/alpine" ]; then
            mv "$SCRIPT_DIR/alpine" "$SCRIPT_DIR/alpine.backup.$(date +%Y%m%d_%H%M%S)"
            log "Sauvegarde de l'ancienne version créée"
        fi
        
        # Extraire la nouvelle version
        log "Extraction de la nouvelle version"
        tar -xf fx.tar.xz -C "$SCRIPT_DIR"
        
        if [ $? -eq 0 ]; then
            log "Installation réussie de l'artifact version $version"
            
            # Mettre à jour le fichier de version
            echo "$version" > "$VERSION_FILE"
            log "Fichier de version mis à jour: $version"
            
            # Démarrer le serveur
            if start_screen_session; then
                log "Serveur redémarré avec succès"
                return 0
            else
                log "ERREUR: Impossible de redémarrer le serveur"
                return 1
            fi
        else
            log "ERREUR: Échec de l'extraction"
            # Restaurer l'ancienne version
            if [ -d "$SCRIPT_DIR/alpine.backup"* ]; then
                rm -rf "$SCRIPT_DIR/alpine"
                mv "$SCRIPT_DIR"/alpine.backup.* "$SCRIPT_DIR/alpine"
                log "Restauration de l'ancienne version"
            fi
            return 1
        fi
    else
        log "ERREUR: Échec du téléchargement"
        return 1
    fi
    
    # Nettoyer
    cd "$SCRIPT_DIR"
    rm -rf "$temp_dir"
}

# Fonction principale de mise à jour
perform_update() {
    log "=== Début de la vérification de mise à jour ==="
    
    # Vérifier si curl et jq sont installés
    if ! command -v curl &> /dev/null; then
        log "ERREUR: curl n'est pas installé"
        exit 1
    fi
    
    if ! command -v jq &> /dev/null; then
        log "ERREUR: jq n'est pas installé. Installation..."
        apt-get update && apt-get install -y jq
    fi
    
    # Obtenir la version recommandée
    local recommended_version=$(get_recommended_version)
    if [ -z "$recommended_version" ] || [ "$recommended_version" == "null" ]; then
        log "ERREUR: Impossible d'obtenir la version recommandée depuis l'API"
        exit 1
    fi
    
    log "Version recommandée: $recommended_version"
    
    # Lire la version actuelle
    local current_version=""
    if [ -f "$VERSION_FILE" ]; then
        current_version=$(cat "$VERSION_FILE")
        log "Version actuelle: $current_version"
    else
        log "Aucun fichier de version trouvé, première installation"
    fi
    
    # Vérifier si une mise à jour est nécessaire
    if [ "$current_version" == "$recommended_version" ]; then
        log "Aucune mise à jour nécessaire (version actuelle: $current_version)"
        return 0
    fi
    
    # Vérifier si la version recommandée est cassée
    if is_broken_version "$recommended_version"; then
        log "ATTENTION: La version recommandée $recommended_version est marquée comme cassée"
        log "Conservation de la version actuelle $current_version"
        return 0
    fi
    
    # Obtenir le lien de téléchargement
    local download_url=$(get_linux_download_link)
    if [ -z "$download_url" ] || [ "$download_url" == "null" ]; then
        log "ERREUR: Impossible d'obtenir le lien de téléchargement"
        exit 1
    fi
    
    log "Lien de téléchargement: $download_url"
    
    # Effectuer la mise à jour
    if download_and_install_artifact "$recommended_version" "$download_url"; then
        log "=== Mise à jour terminée avec succès ==="
        return 0
    else
        log "=== Échec de la mise à jour ==="
        return 1
    fi
}

# Fonction pour démarrer le serveur au premier lancement
initial_start() {
    log "=== Démarrage initial du serveur ==="
    
    if [ ! -f "$VERSION_FILE" ]; then
        log "Premier démarrage détecté, vérification de la version recommandée"
        perform_update
    fi
    
    # Démarrer le serveur s'il n'est pas déjà en cours
    if ! screen -list | grep -q "$SCREEN_NAME"; then
        start_screen_session
    else
        log "Serveur déjà en cours d'exécution"
    fi
}

# Gestion des arguments
case "${1:-}" in
    "update")
        perform_update
        ;;
    "start")
        initial_start
        ;;
    "status")
        if screen -list | grep -q "$SCREEN_NAME"; then
            echo "Serveur en cours d'exécution"
            if [ -f "$VERSION_FILE" ]; then
                echo "Version actuelle: $(cat "$VERSION_FILE")"
            fi
        else
            echo "Serveur arrêté"
        fi
        ;;
    "restart")
        kill_screen_session
        sleep 2
        start_screen_session
        ;;
    *)
        echo "Usage: $0 {start|update|status|restart}"
        echo "  start   - Démarrer le serveur (première fois ou redémarrage)"
        echo "  update  - Vérifier et effectuer les mises à jour"
        echo "  status  - Afficher le statut du serveur"
        echo "  restart - Redémarrer le serveur"
        exit 1
        ;;
esac 