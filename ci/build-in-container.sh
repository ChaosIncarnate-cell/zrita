#!/bin/bash
# Baut Zrita (angepasstes Krita) fuer Android arm64-v8a.
# Laeuft im offiziellen KDE-Android-Bauimage, nachgebaut nach
# build-tools/ci-scripts/android.yml aus dem Krita-Quellcode.
set -eo pipefail

. /var/lib/ci-files/setup-environment.sh

SRC=/src/krita
OUT=/out
cd "$SRC"

git config --global --add safe.directory "$SRC"

git clone https://invent.kde.org/packaging/krita-deps-management.git -b master --depth=1
git clone https://invent.kde.org/packaging/krita-ci-utilities.git krita-deps-management/ci-utilities --depth=1

python3 -m venv venv --upgrade-deps
. venv/bin/activate
pip install -r krita-deps-management/requirements.txt
. venv/bin/activate
unset VIRTUAL_ENV

export KDECI_BUILD_TYPE=Release
export KDECI_GITLAB_SERVER=https://invent.kde.org/
export KDECI_REPO_METADATA_PATH=$SRC/krita-deps-management/repo-metadata
export KDECI_COMPRESS_PACKAGES_ON_DOWNLOAD=False
export KDECI_SKIP_ECM_ANDROID_TOOLCHAIN=True
export CMAKE_TOOLCHAIN_FILE=$SRC/krita-deps-management/tools/android-toolchain-krita.cmake
export KDECI_EXTRA_CMAKE_ARGS="-DHIDE_SAFE_ASSERTS=OFF -DBUILD_TESTING=OFF"
export KRITACI_ANDROID_PACKAGE_TYPE=debug
export KDECI_WORKDIR_PATH=/tmp/wd
export KDECI_ANDROID_ABI=arm64-v8a
export KDECI_PACKAGE_PROJECT=teams/ci-artifacts/krita-android-arm64-v8a
export KDECI_CACHE_PATH=/tmp/kdeci-cache
export KDECI_CC_CACHE=/tmp/kdeci-ccache
export KRITACI_SKIP_COMMON_ARTIFACTS=False
mkdir -p "$KDECI_CACHE_PATH" "$KDECI_CC_CACHE"

python3 -u krita-deps-management/tools/replace-branch-in-seed-file.py \
    krita-deps-management/latest/krita-deps.yml -p -o branch-corrected-deps.yml -d master
python3 -u krita-deps-management/tools/generate-deps-file.py -s branch-corrected-deps.yml -o .kde-ci.yml

python3 -u krita-deps-management/ci-utilities/run-ci-build.py \
    --project krita --branch master \
    --platform Android/$KDECI_ANDROID_ABI/Qt5/Shared \
    --only-build --skip-publishing 2>&1 | tee "$OUT/build-krita.log"

python3 -u build-tools/ci-scripts/build-android-package.py 2>&1 | tee "$OUT/build-apk.log"

cp -v "$KDECI_WORKDIR_PATH"/krita/_packaging/*.apk "$OUT/"
