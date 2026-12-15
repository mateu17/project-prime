#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
origin_dir=$PWD
echo "PRIME 6.2 · Actualizar la raíz de un repositorio dedicado a PRIME"
read -r -p "Usuario/repositorio de GitHub (sin URL): " dest
[[ "$dest" =~ ^[A-Za-z0-9-]+/[A-Za-z0-9_-][A-Za-z0-9_.-]*$ && "$dest" != *.git ]] || { echo "Destino no válido"; exit 1; }
url="https://github.com/$dest.git"
files=(index.html sw.js manifest.json icon-180.png icon-192.png icon-512.png Dreamfit_Vallecas.csv)
for f in "${files[@]}"; do [[ -f web/$f && ! -L web/$f ]] || { echo "Falta web/$f";exit 1; };done
tmp=$(mktemp -d)
trap 'cd "$origin_dir"; rm -rf -- "$tmp"' EXIT
git clone --depth 1 -- "$url" "$tmp/site"
cd "$tmp/site"
if git rev-parse --verify HEAD >/dev/null 2>&1; then
  branch=$(git symbolic-ref --short HEAD)
  if [[ -e index.html ]] && ! grep -qi 'project prime\|prime-v1' index.html; then echo "El index.html existente no parece de PRIME. Revisa el destino.";exit 1;fi
else
  git symbolic-ref HEAD refs/heads/main
  branch=main
fi
for f in "${files[@]}";do
 if [[ -L $f || -d $f ]];then echo "Ruta inesperada: $f";exit 1;fi
 cp "$origin_dir/web/$f" "$f"
done
git add -- "${files[@]}"
if git diff --cached --quiet; then echo "Ya está actualizado.";exit 0;fi
git diff --cached --stat
echo "Destino: $url · rama $branch · raíz"
echo "Revisa los archivos. Si Pages está activo, la web se puede publicar al subir."
read -r -p "Escribe SUBIR para confirmar: " confirm
[[ "$confirm" == SUBIR ]] || { echo "Cancelado sin enviar cambios.";exit 0; }
git commit -m "Actualizar PROJECT PRIME 6.2"
git push origin "HEAD:refs/heads/$branch"
echo "Cambios subidos a https://github.com/$dest"
