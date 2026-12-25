#!/bin/bash
# Archive des sources de la libmpv LGPL pour Windows, jointe à la Release (LGPL, section 6 de la version 2.1).
#   ./sources.sh <tar.gz de sortie>
# Contenu : chaque projet de sources.txt au commit indiqué (sans l'historique Git), les trois sources livrées en archive
# (empreinte SHA-256 vérifiée), les recettes de compilation d'origine au commit exact et les fichiers de ce dépôt.
# Outils demandés : git, curl, tar, gzip, sha256sum.
set -euo pipefail

out="$(realpath -m "$1")"
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
dest="$work/sources"
mkdir -p "$dest/archives" "$dest/recettes" "$dest/fabrication"

un_projet() {
  local name="$1" url="$2" commit="$3" sous="$4" d="$dest/$1"
  git init -q "$d"
  # Angle et AMF : seuls leurs en-têtes servent (le reste : plusieurs Go, dont des binaires).
  local garde=()
  case "$name" in
    angle-headers) garde=(include/EGL include/KHR LICENSE) ;;
    amf-headers) garde=(amf/public/include LICENSE.txt) ;;
  esac
  if [ "${#garde[@]}" -gt 0 ]; then
    git -C "$d" sparse-checkout set --no-cone "${garde[@]}"
    git -C "$d" config remote.origin.url "$url"
    git -C "$d" config remote.origin.promisor true
    git -C "$d" fetch -q --depth 1 --filter=blob:none origin "$commit"
  else
    git -C "$d" fetch -q --depth 1 "$url" "$commit"
  fi
  git -C "$d" -c advice.detachedHead=false checkout -q FETCH_HEAD
  [ "$(git -C "$d" rev-parse HEAD)" = "$commit" ] || { echo "$name : commit inattendu" >&2; return 1; }
  if [ "$sous" = oui ]; then
    git -C "$d" remote add origin "$url" 2>/dev/null || true
    git -C "$d" submodule -q update --init --depth 1 --recursive
  fi
  echo "$name $commit"
}

# Plusieurs projets à la fois ; le premier échec arrête tout.
export -f un_projet
export dest
# « lien » : projet laissé dans son dépôt officiel (adresse et commit dans sources.txt).
grep -v '^#' "$here/sources.txt" | awk 'NF && $5 != "lien" { print $1, $2, $4, $5 }' |
  xargs -P 8 -L 1 bash -c 'set -euo pipefail; for essai in 1 2 3; do un_projet "$@" && exit 0; rm -rf "$dest/$1"; sleep 3; done; exit 255' _

archive() {
  local url="$1" sum="$2" f
  f="$dest/archives/$(basename "$url")"
  curl -fsSL --retry 3 "$url" -o "$f"
  echo "$sum  $f" | sha256sum -c - > /dev/null
  echo "$(basename "$url") : empreinte vérifiée"
}
archive https://ftp.gnu.org/pub/gnu/libiconv/libiconv-1.19.1.tar.gz \
  9a06844846d664d7122161700c10a64480d7c7bcead3091925a785b38c91edab
archive "https://lib.openmpt.org/files/libopenmpt/src/libopenmpt-0.8.10+release.autotools.tar.gz" \
  976d259288c40cd285771f77d09eff3d02514511d5677ecfcfb53be5013317e2
archive https://media.xiph.org/opus/models/opus_data-8a07d57c4fce6fb30f23b3e0d264004e04f1d7b421f5392ef61543d021a439af.tar.gz \
  8a07d57c4fce6fb30f23b3e0d264004e04f1d7b421f5392ef61543d021a439af

# Recettes de compilation et correctifs d'origine.
recette() {
  git init -q "$dest/recettes/$1"
  git -C "$dest/recettes/$1" fetch -q --depth 1 "$2" "$3"
  git -C "$dest/recettes/$1" -c advice.detachedHead=false checkout -q FETCH_HEAD
  [ "$(git -C "$dest/recettes/$1" rev-parse HEAD)" = "$3" ]
}
recette mpv-winbuild https://github.com/zhongfly/mpv-winbuild.git 49520b9987f0e6dc7cf0db83634e45c416bd58b6
recette mpv-winbuild-cmake https://github.com/shinchiro/mpv-winbuild-cmake.git 7e36e1eab5094a642c5a3c1771551f06b5ec3224

# Historique Git retiré : seul le code reste.
find "$dest" -name .git -prune -exec rm -rf {} +

# Retirés, car inutiles à la compilation : données et clés d'essai, exemples, documentation des contributeurs et
# journaux des changements. Les licences, les notices et les listes d'auteurs restent.
(cd "$dest" && rm -rf libmysofa/tests openssl/{test,demos,fuzz} harfbuzz/test brotli/tests brotli/js/test_data.* \
  glslang/Test libsdl2/test/shapes libarchive/libarchive/test ffmpeg/tests/ref curl/{docs,tests} curl/RELEASE-NOTES \
  highway/hwy/contrib/testdata ngtcp2/examples nghttp2/{integration-tests,tests/testdata} \
  nghttp2/third-party/{mruby,neverbleed} zlib/test/CVE-2018-25032 fribidi/NEWS
find . -mindepth 2 -maxdepth 3 -path ./recettes -prune -o \( -type f -o -type l \) -name '*.md' \
  ! -iname 'readme*' ! -iname 'licen*' ! -iname 'copy*' ! -iname 'notice*' ! -iname 'authors*' ! -iname 'patents*' \
  -exec rm -f {} +
find . -path ./recettes -prune -o \( -name .gitignore -o -name .github \) -prune -exec rm -rf {} +
find . \( -name '*.pem' -o -name '*.key' \) -delete)

cp "$here/sources.txt" "$here/sources.sh" "$here/README.md" "$here/LICENSE" \
  "$here/journal-compilation-origine.txt" "$dest/fabrication/"
cat > "$dest/LISEZ-MOI.txt" <<'TXT'
Sources de la libmpv LGPL fournie avec Velka (Windows x86_64)

Un dossier par projet, au commit indiqué dans fabrication/sources.txt.
libssh et libpsl (« lien ») ne sont pas copiées ici : les prendre dans leur dépôt officiel, au commit indiqué dans ce
même fichier (git fetch <dépôt> <commit>).
Retirés, car inutiles à la compilation : données et clés d'essai, exemples, documentation des contributeurs.
archives/ : sources livrées en archive (libiconv, libopenmpt, données d'Opus).
recettes/ : mpv-winbuild (build.sh et compile-lgpl-libmpv.patch, qui donne la version LGPL) et mpv-winbuild-cmake
(recettes CMake et correctifs de chaque projet, dossier packages/). Pour refaire la bibliothèque : appliquer
compile-lgpl-libmpv.patch à mpv-winbuild-cmake, puis « bash build.sh -t 64 -c clang -s true ».
Licences : mpv compilé avec -Dgpl=false, FFmpeg sans --enable-gpl ni --enable-nonfree, avec --enable-version3 : GNU LGPL
version 3 ou plus récente pour l'ensemble. Les textes de licence de chaque projet sont dans son dossier.
TXT

rm -f "$out"
tar -czf "$out" -C "$work" sources
ls -l "$out"
