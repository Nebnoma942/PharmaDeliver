#!/bin/bash
# Script pour pousser le code PharmaDeliver vers GitHub
# Exécutez ce script dans le Shell Replit : bash scripts/push-to-github.sh

set -e

REPO_URL="https://Nebnoma942:${GITHUB_PERSONAL_ACCESS_TOKEN}@github.com/Nebnoma942/PharmaDeliver.git"

echo "🔧 Configuration du remote GitHub..."
git remote remove github 2>/dev/null || true
git remote add github "$REPO_URL"

echo "📦 Push du code vers GitHub..."
git push github main

echo ""
echo "✅ Code disponible sur : https://github.com/Nebnoma942/PharmaDeliver"

# Nettoyage : supprime le remote avec le token (sécurité)
git remote remove github
echo "🔒 Remote temporaire supprimé (sécurité)"
