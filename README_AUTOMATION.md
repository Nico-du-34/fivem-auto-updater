# Système d'Automatisation des Mises à Jour FiveM

Ce système automatise les mises à jour des artifacts FiveM en utilisant l'API [fivem-artifacts-db](https://github.com/jgscripts/fivem-artifacts-db) pour vérifier les versions recommandées et éviter les versions cassées.

## Fonctionnalités

- ✅ **Vérification automatique** des mises à jour tous les jours à minuit
- ✅ **Détection des versions cassées** pour éviter les problèmes
- ✅ **Sauvegarde automatique** de l'ancienne version avant mise à jour
- ✅ **Redémarrage automatique** du serveur après mise à jour
- ✅ **Gestion des sessions screen** pour la persistance
- ✅ **Logs détaillés** pour le suivi des opérations
- ✅ **Restauration automatique** en cas d'échec

## Fichiers du Système

- `fivem_updater.sh` - Script principal de mise à jour
- `start_fivem.sh` - Script de démarrage et configuration
- `setup_cron.sh` - Configuration du cron job automatique
- `current_version.txt` - Fichier de suivi de la version actuelle
- `update.log` - Logs des mises à jour (créé automatiquement)
- `cron.log` - Logs du cron job (créé automatiquement)

## Installation et Démarrage

### Première Installation

```bash
cd /root/nocturn_dev
chmod +x start_fivem.sh
./start_fivem.sh
```

Ce script va :
1. Vérifier et installer les dépendances (curl, jq, wget, screen)
2. Configurer le cron job pour les mises à jour automatiques
3. Démarrer le serveur FiveM avec la version recommandée

### Commandes Disponibles

```bash
# Démarrer le serveur
./fivem_updater.sh start

# Vérifier les mises à jour manuellement
./fivem_updater.sh update

# Voir le statut du serveur
./fivem_updater.sh status

# Redémarrer le serveur
./fivem_updater.sh restart
```

## Fonctionnement

### Vérification Quotidienne (Minuit)

Le système vérifie automatiquement :
1. La version recommandée depuis l'API
2. Si la version actuelle est à jour
3. Si la version recommandée n'est pas cassée
4. Télécharge et installe la nouvelle version si nécessaire
5. Redémarre le serveur automatiquement

### Gestion des Versions Cassées

Le système consulte la base de données des artifacts cassés et évite automatiquement les versions problématiques, conservant la version actuelle si la version recommandée est marquée comme cassée.

### Sauvegarde et Restauration

Avant chaque mise à jour :
- L'ancienne version est sauvegardée avec un timestamp
- En cas d'échec, la version précédente est automatiquement restaurée

## Logs et Surveillance

### Fichiers de Log

- `update.log` - Logs détaillés des mises à jour
- `cron.log` - Logs du cron job automatique

### Exemple de Log

```
[2025-01-08 02:10:35] === Début de la vérification de mise à jour ===
[2025-01-08 02:10:36] Version recommandée: 17871
[2025-01-08 02:10:36] Version actuelle: 17870
[2025-01-08 02:10:37] Téléchargement de l'artifact version 17871
[2025-01-08 02:10:45] Installation réussie de l'artifact version 17871
[2025-01-08 02:10:46] Serveur redémarré avec succès
[2025-01-08 02:10:46] === Mise à jour terminée avec succès ===
```

## Configuration

### Modifier l'Heure de Vérification

Pour changer l'heure de vérification automatique, éditez le fichier `setup_cron.sh` et modifiez la ligne :

```bash
CRON_JOB="0 0 * * * $UPDATER_SCRIPT update >> $SCRIPT_DIR/cron.log 2>&1"
```

Format : `minute heure jour mois jour_semaine commande`

### Désactiver les Mises à Jour Automatiques

```bash
crontab -r  # Supprime tous les cron jobs
```

### Réactiver les Mises à Jour Automatiques

```bash
./setup_cron.sh
```

## Dépannage

### Vérifier le Statut

```bash
./fivem_updater.sh status
```

### Voir les Logs

```bash
tail -f update.log    # Logs des mises à jour
tail -f cron.log      # Logs du cron job
```

### Vérifier les Cron Jobs

```bash
crontab -l
```

### Redémarrer Manuellement

```bash
./fivem_updater.sh restart
```

## Sécurité

- Le système vérifie les versions cassées avant mise à jour
- Sauvegarde automatique avant modification
- Restauration automatique en cas d'échec
- Logs détaillés pour audit

## Support

En cas de problème, vérifiez :
1. Les logs dans `update.log` et `cron.log`
2. Le statut du serveur avec `./fivem_updater.sh status`
3. Les cron jobs avec `crontab -l`
4. La connectivité internet pour l'API

Le système est conçu pour être robuste et se récupérer automatiquement des erreurs courantes.

---

## 🚀 Partenaire d'Hébergement

### AN Hosting - Hébergement Professionnel de Serveurs de Jeu

Vous cherchez un hébergement fiable pour votre serveur ? Découvrez [AN Hosting](https://anhosting.fr) pour des solutions d'hébergement professionnel de serveurs de jeu.

**Fonctionnalités :**
- Support technique 24/7
- Protection DDoS
- Sauvegardes automatiques
- Localisations de serveurs mondiales

**Visitez :** [https://anhosting.fr](https://anhosting.fr) 