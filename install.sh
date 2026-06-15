#!/usr/bin/env bash
# =============================================================================
#  install.sh — prépare l'environnement du lab (versions épinglées via Docker).
#
#  Aucune installation d'outil sur votre poste : on pré-télécharge simplement
#  les images Docker épinglées. Cela évite tout conflit de versions
#  (PHP, Semgrep, Composer) entre les machines de l'équipe.
# =============================================================================
set -euo pipefail

SEMGREP_IMAGE="semgrep/semgrep:1.97.0"
COMPOSER_IMAGE="composer:2.8"

if ! command -v docker >/dev/null 2>&1; then
  cat <<'EOF'
Docker est requis pour ce lab (il garantit des versions d'outils identiques
pour toute l'équipe).

  - Linux  : https://docs.docker.com/engine/install/
  - macOS  : https://docs.docker.com/desktop/install/mac-install/
  - Windows: Docker Desktop + WSL2

Alternative sans Docker (versions NON garanties) :
  - Semgrep : pip install semgrep==1.97.0
  - Composer: https://getcomposer.org/download/
EOF
  exit 1
fi

echo "==> Téléchargement des images épinglées..."
docker pull "${SEMGREP_IMAGE}"
docker pull "${COMPOSER_IMAGE}"

echo
echo "Prêt. Lancez le premier scan avec :  ./scan.sh code"
