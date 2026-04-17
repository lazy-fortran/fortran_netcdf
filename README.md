# fortran_netcdf

A pure-Fortran `netcdf` module whose procedures are `bind(c)` wrappers over
the netCDF C API (`libnetcdf`). The goal is to let Fortran code compiled by
[lfortran](https://github.com/lfortran/lfortran) use `use netcdf` without
relying on a gfortran-built `netcdf.mod`.

Shaped after [`lfortran/fortran_mpi`](https://github.com/lfortran/fortran_mpi).

## Status

Early draft. Currently covers the subset of the netCDF Fortran API that
[PARALLAX](https://gitlab.mpcdf.mpg.de/phoenix-public/parallax) uses.

## Build and test

```bash
cd tests
FC=/path/to/lfortran ./run_tests.sh
```

Requires `libnetcdf` (C) installed and its headers available (`/usr/include/netcdf.h`
on Arch/Ubuntu). The Fortran shim here does not depend on a Fortran netCDF
library — we bind directly to `nc_*` C functions.

## License

MIT.
