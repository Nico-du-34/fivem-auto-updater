#!/bin/bash

# Script de configuration du cron job pour les mises à jour automatiques
# Auteur: Assistant IA

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPDATER_SCRIPT="$SCRIPT_DIR/fivem_updater.sh"

# Vérifier que le script principal existe
if [ ! -f "$UPDATER_SCRIPT" ]; then
    echo "ERREUR: Le script fivem_updater.sh n'existe pas dans $SCRIPT_DIR"
    exit 1
fi

# Rendre le script exécutable
chmod +x "$UPDATER_SCRIPT"

# Créer le cron job pour s'exécuter tous les jours à minuit
CRON_JOB="0 0 * * * $UPDATER_SCRIPT update >> $SCRIPT_DIR/cron.log 2>&1"

# Vérifier si le cron job existe déjà
if crontab -l 2>/dev/null | grep -q "$UPDATER_SCRIPT update"; then
    echo "Le cron job existe déjà. Suppression de l'ancien..."
    crontab -l 2>/dev/null | grep -v "$UPDATER_SCRIPT update" | crontab -
fi

# Ajouter le nouveau cron job
(crontab -l 2>/dev/null; echo "$CRON_JOB") | crontab -

echo "Cron job configuré avec succès!"
echo "Le script s'exécutera automatiquement tous les jours à minuit"
echo "Logs disponibles dans: $SCRIPT_DIR/cron.log"
echo ""
echo "Pour vérifier les cron jobs: crontab -l"
echo "Pour supprimer le cron job: crontab -r" 