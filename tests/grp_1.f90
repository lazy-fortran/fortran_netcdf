program grp_1
    use netcdf, only: nf90_create, nf90_close, nf90_open, nf90_def_grp, &
                      nf90_inq_grp_ncid, nf90_inq_ncid, nf90_strerror, &
                      NF90_NOERR, NF90_NETCDF4, NF90_CLOBBER, NF90_NOWRITE
    implicit none

    character(len=*), parameter :: path = "/tmp/fortran_netcdf_grp_1.nc"
    integer :: ierr, ncid, gid_a, gid_b, gid_a_r, gid_b_r

    ierr = nf90_create(path, ior(NF90_NETCDF4, NF90_CLOBBER), ncid)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 1; end if

    ierr = nf90_def_grp(ncid, "grp_a", gid_a)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 2; end if
    ierr = nf90_def_grp(ncid, "grp_b", gid_b)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 3; end if
    ierr = nf90_close(ncid); if (ierr /= NF90_NOERR) error stop 4

    ierr = nf90_open(path, NF90_NOWRITE, ncid); if (ierr /= NF90_NOERR) error stop 5
    ierr = nf90_inq_grp_ncid(ncid, "grp_a", gid_a_r); if (ierr /= NF90_NOERR) error stop 6
    ierr = nf90_inq_ncid(ncid, "grp_b", gid_b_r); if (ierr /= NF90_NOERR) error stop 7
    if (gid_a_r == 0 .or. gid_b_r == 0) error stop 8
    if (gid_a_r == gid_b_r) error stop 9
    ierr = nf90_close(ncid); if (ierr /= NF90_NOERR) error stop 10

    print *, "grp_1 passed"
end program grp_1
