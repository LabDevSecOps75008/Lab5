#!/usr/bin/env bash
# =============================================================================
#  scan.sh — lance les deux scans de sécurité avec des versions ÉPINGLÉES.
#
#  Pourquoi Docker ?  Pour que tout le monde exécute EXACTEMENT la même version
#  des outils, quelle que soit la machine. C'est la réponse au classique
#  "ça marche chez moi / version contre version".
#
#  Usage :
#    ./scan.sh            # scan complet (code + dépendances)
#    ./scan.sh code       # uniquement Semgrep (analyse du code)
#    ./scan.sh deps       # uniquement composer audit (dépendances)
# =============================================================================
set -euo pipefail

# --- Versions épinglées (ne pas remplacer par :latest) -----------------------
SEMGREP_IMAGE="semgrep/semgrep:1.97.0"
COMPOSER_IMAGE="composer:2.8"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="${1:-all}"

scan_code() {
  echo "==> Analyse du code (Semgrep ${SEMGREP_IMAGE##*:})"
  docker run --rm -v "${ROOT}:/src" -w /src "${SEMGREP_IMAGE}" \
    semgrep --config policies/security.yaml src/
}

scan_deps() {
  echo "==> Analyse des dépendances (composer audit)"
  # On installe (depuis composer.lock) puis on audite les paquets installés.
  # COMPOSER_ALLOW_SUPERUSER + safe.directory : le conteneur tourne en root
  # sur un dépôt monté ; ces réglages évitent les avertissements git/composer.
  docker run --rm -v "${ROOT}:/app" -w /app \
    -e COMPOSER_ALLOW_SUPERUSER=1 "${COMPOSER_IMAGE}" sh -c '
      git config --global --add safe.directory /app
      composer install --no-interaction --no-progress --quiet
      composer audit
    '
}

case "${MODE}" in
  code) scan_code ;;
  deps) scan_deps ;;
  all)  scan_code; echo; scan_deps ;;
  *)    echo "Usage: ./scan.sh [code|deps|all]" && exit 1 ;;
esac
