#!/bin/bash

# Script de démarrage principal FiveM avec automatisation des mises à jour
# Auteur: Assistant IA

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPDATER_SCRIPT="$SCRIPT_DIR/fivem_updater.sh"
SETUP_SCRIPT="$SCRIPT_DIR/setup_cron.sh"

echo "=== Démarrage du système FiveM avec automatisation ==="
echo "Répertoire: $SCRIPT_DIR"
echo ""

# Vérifier que les scripts nécessaires existent
if [ ! -f "$UPDATER_SCRIPT" ]; then
    echo "ERREUR: Script fivem_updater.sh manquant"
    exit 1
fi

if [ ! -f "$SETUP_SCRIPT" ]; then
    echo "ERREUR: Script setup_cron.sh manquant"
    exit 1
fi

# Rendre les scripts exécutables
chmod +x "$UPDATER_SCRIPT"
chmod +x "$SETUP_SCRIPT"

# Vérifier les dépendances
echo "Vérification des dépendances..."

# Vérifier curl
if ! command -v curl &> /dev/null; then
    echo "Installation de curl..."
    apt-get update && apt-get install -y curl
fi

# Vérifier jq
if ! command -v jq &> /dev/null; then
    echo "Installation de jq..."
    apt-get update && apt-get install -y jq
fi

# Vérifier wget
if ! command -v wget &> /dev/null; then
    echo "Installation de wget..."
    apt-get update && apt-get install -y wget
fi

# Vérifier screen
if ! command -v screen &> /dev/null; then
    echo "Installation de screen..."
    apt-get update && apt-get install -y screen
fi

echo "Dépendances vérifiées ✓"
echo ""

# Configurer le cron job pour les mises à jour automatiques
echo "Configuration du cron job pour les mises à jour automatiques..."
bash "$SETUP_SCRIPT"
echo ""

# Démarrer le serveur FiveM
echo "Démarrage du serveur FiveM..."
bash "$UPDATER_SCRIPT" start

echo ""
echo "=== Configuration terminée ==="
echo "Le serveur FiveM est maintenant configuré avec:"
echo "- Mises à jour automatiques tous les jours à minuit"
echo "- Vérification des versions cassées"
echo "- Redémarrage automatique après mise à jour"
echo ""
echo "Commandes disponibles:"
echo "  ./fivem_updater.sh start   - Démarrer le serveur"
echo "  ./fivem_updater.sh update  - Vérifier les mises à jour"
echo "  ./fivem_updater.sh status  - Statut du serveur"
echo "  ./fivem_updater.sh restart - Redémarrer le serveur"
echo ""
echo "Logs disponibles dans:"
echo "  $SCRIPT_DIR/update.log    - Logs des mises à jour"
echo "  $SCRIPT_DIR/cron.log      - Logs du cron job" 