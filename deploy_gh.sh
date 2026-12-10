#!/data/data/com.termux/files/usr/bin/bash
# Déploie la page Dilan TV sur GitHub Pages (URL fixe).
# Usage : bash deploy_gh.sh <pseudo_github> <token>
set -e
W="$(cd "$(dirname "$0")" && pwd)"
USER="$1"
TOKEN="$2"
REPO="${3:-dilantv.github.io}"
if [ -z "$USER" ] || [ -z "$TOKEN" ]; then
  echo "usage: bash deploy_gh.sh <pseudo_github> <token> [repo]"; exit 1
fi
API="https://api.github.com"
echo "[1/4] dépôt $USER/$REPO"
curl -s -o /dev/null -w "  création: %{http_code}\n" -X POST "$API/user/repos" \
  -H "Authorization: token $TOKEN" -H "Accept: application/vnd.github+json" \
  -d "{\"name\":\"$REPO\",\"private\":false,\"description\":\"Dilan TV page + APK\"}"

cd "$W"
echo "[2/4] envoi des fichiers"
rm -rf .git
git init -q
git config user.email "dilan@example.com"
git config user.name "Dilan TV"
git add -A
git commit -qm "Dilan TV page + APK"
git branch -M main
git remote add origin "https://$USER:$TOKEN@github.com/$USER/$REPO.git"
git push -q -f origin main && echo "  push OK"

echo "[3/4] activation de GitHub Pages"
sleep 4
curl -s -o /dev/null -w "  pages: %{http_code}\n" -X POST "$API/repos/$USER/$REPO/pages" \
  -H "Authorization: token $TOKEN" -H "Accept: application/vnd.github+json" \
  -d '{"source":{"branch":"main","path":"/"}}' || true

echo "[4/4] terminé"
echo "=============================="
if [ "$REPO" = "dilantv.github.io" ]; then BASE="https://$USER.github.io/"; else BASE="https://$USER.github.io/$REPO/"; fi
echo " Page famille : $BASE"
echo " Découverte   : ${BASE}panel.json"
echo " APK          : ${BASE}DilanTV.apk"
echo "=============================="
echo " (GitHub peut mettre 1-2 minutes à publier la première fois)"
