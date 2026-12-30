#!/bin/sh

set -eu

: "${SAC_TARGETS:=seq;seq_checks}"
: "${SAC_STDLIB_BUILD_EXT:=OFF}"

git clone --recursive --single-branch \
  https://gitlab.sac-home.org/sac-group/sac2c.git "${HOME}/sac2c"
cmake -S "${HOME}/sac2c" -B "${HOME}/sac2c/build" -G Ninja \
  -DCMAKE_BUILD_TYPE=RELEASE \
  -DBUILDGENERIC=ON
cmake --build "${HOME}/sac2c/build" -j4

mkdir -p "${HOME}/.local/bin"
ln -s "${HOME}/sac2c/build/sac2c_p" "${HOME}/.local/bin/sac2c"
"${HOME}/.local/bin/sac2c" -V

git clone --recursive --single-branch \
  https://github.com/SacBase/Stdlib.git "${HOME}/sac-stdlib"
cmake -S "${HOME}/sac-stdlib" -B "${HOME}/sac-stdlib/build" -G Ninja \
  -DTARGETS="${SAC_TARGETS}" \
  -DBUILD_EXT="${SAC_STDLIB_BUILD_EXT}" \
  -DLINKSETSIZE=200 \
  -DBUILDGENERIC=ON
cmake --build "${HOME}/sac-stdlib/build" -j2
