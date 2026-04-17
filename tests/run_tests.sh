#!/bin/bash
# Build fortran_netcdf sources and run every tests/*_1.f90 standalone.
#
# Env:
#   FC        Fortran compiler (default: lfortran on PATH)
#   FC_FLAGS  extra Fortran flags
#   NETCDF_INCLUDE_DIR  netcdf.h include dir (default: /usr/include)
#   NETCDF_LIB_DIR      libnetcdf.so dir (default: /usr/lib)

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

FC="${FC:-lfortran}"
FC_FLAGS="${FC_FLAGS:---cpp --implicit-typing --implicit-interface --separate-compilation}"
NETCDF_INCLUDE_DIR="${NETCDF_INCLUDE_DIR:-/usr/include}"
NETCDF_LIB_DIR="${NETCDF_LIB_DIR:-/usr/lib}"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${HERE}/../src"

echo -e "${RED}Removing build artefacts${NC}"
find "${HERE}" -maxdepth 1 \( -name '*.o' -o -name '*.mod' -o -name '*_1' -o -name '*_1.nc' \) -delete 2>/dev/null || true
rm -f /tmp/fortran_netcdf_*.nc

echo -e "${YELLOW}FC=${FC} FC_FLAGS=${FC_FLAGS}${NC}"
echo -e "${YELLOW}Building fortran_netcdf module${NC}"

cd "${HERE}"
"${FC}" ${FC_FLAGS} -c "${SRC}/netcdf_c_bindings.f90"
"${FC}" ${FC_FLAGS} -c "${SRC}/netcdf.f90"

if [[ $# -gt 0 ]]; then
    TEST_FILES=("$@")
else
    TEST_FILES=(*_1.f90)
fi

start_time=$(date +%s)

for file in "${TEST_FILES[@]}"; do
    if [[ ! -f "${file}" ]]; then
        echo -e "${RED}${file} not found, skipping${NC}"
        continue
    fi
    name="$(basename "${file}" .f90)"
    echo -e "${YELLOW}--- ${name} ---${NC}"
    "${FC}" ${FC_FLAGS} -c "${file}"
    "${FC}" netcdf_c_bindings.o netcdf.o "${name}.o" \
        -L"${NETCDF_LIB_DIR}" -l netcdf \
        -Wl,-rpath,"${NETCDF_LIB_DIR}" \
        -o "${name}"
    if ./"${name}"; then
        echo -e "${GREEN}${name} PASSED${NC}"
    else
        echo -e "${RED}${name} FAILED${NC}"
        exit 1
    fi
done

end_time=$(date +%s)
echo -e "${YELLOW}Done in $((end_time - start_time))s${NC}"
