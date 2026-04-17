program open_close_1
    use netcdf, only: nf90_create, nf90_enddef, nf90_close, nf90_open, &
                      nf90_strerror, NF90_NOERR, NF90_CLOBBER, NF90_NOWRITE
    implicit none

    character(len=*), parameter :: path = "/tmp/fortran_netcdf_open_close_1.nc"
    integer :: ierr, ncid

    ierr = nf90_create(path, NF90_CLOBBER, ncid)
    if (ierr /= NF90_NOERR) then
        print *, "nf90_create failed: ", trim(nf90_strerror(ierr))
        error stop 1
    end if

    ierr = nf90_enddef(ncid)
    if (ierr /= NF90_NOERR) then
        print *, "nf90_enddef failed: ", trim(nf90_strerror(ierr))
        error stop 2
    end if

    ierr = nf90_close(ncid)
    if (ierr /= NF90_NOERR) then
        print *, "nf90_close failed: ", trim(nf90_strerror(ierr))
        error stop 3
    end if

    ierr = nf90_open(path, NF90_NOWRITE, ncid)
    if (ierr /= NF90_NOERR) then
        print *, "nf90_open failed: ", trim(nf90_strerror(ierr))
        error stop 4
    end if

    ierr = nf90_close(ncid)
    if (ierr /= NF90_NOERR) then
        print *, "nf90_close (after open) failed: ", trim(nf90_strerror(ierr))
        error stop 5
    end if

    print *, "open_close_1 passed"
end program open_close_1
