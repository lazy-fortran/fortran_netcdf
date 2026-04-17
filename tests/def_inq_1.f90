program def_inq_1
    use netcdf, only: nf90_create, nf90_def_dim, nf90_def_var, &
                      nf90_enddef, nf90_close, nf90_open, nf90_inq_dimid, &
                      nf90_inq_varid, nf90_inquire_dimension, nf90_strerror, &
                      NF90_NOERR, NF90_CLOBBER, NF90_NOWRITE, NF90_DOUBLE, NF90_INT
    implicit none

    character(len=*), parameter :: path = "/tmp/fortran_netcdf_def_inq_1.nc"
    integer :: ierr, ncid, did_x, did_y, vid_a, vid_b, len_x, len_y

    ierr = nf90_create(path, NF90_CLOBBER, ncid)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 1; end if

    ierr = nf90_def_dim(ncid, "x", 4, did_x)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 2; end if
    ierr = nf90_def_dim(ncid, "y", 7, did_y)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 3; end if

    ierr = nf90_def_var(ncid, "a", NF90_INT, did_x, vid_a)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 4; end if
    ierr = nf90_def_var(ncid, "b", NF90_DOUBLE, (/ did_x, did_y /), vid_b)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 5; end if

    ierr = nf90_enddef(ncid)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 6; end if
    ierr = nf90_close(ncid)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 7; end if

    ! Reopen and inquire
    ierr = nf90_open(path, NF90_NOWRITE, ncid)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 8; end if

    ierr = nf90_inq_dimid(ncid, "x", did_x)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 9; end if
    ierr = nf90_inquire_dimension(ncid, did_x, len=len_x)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 10; end if
    if (len_x /= 4) then
        print *, "x length wrong:", len_x
        error stop 11
    end if

    ierr = nf90_inq_dimid(ncid, "y", did_y)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 12; end if
    ierr = nf90_inquire_dimension(ncid, did_y, len=len_y)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 13; end if
    if (len_y /= 7) then
        print *, "y length wrong:", len_y
        error stop 14
    end if

    ierr = nf90_inq_varid(ncid, "a", vid_a)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 15; end if
    ierr = nf90_inq_varid(ncid, "b", vid_b)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 16; end if

    ierr = nf90_close(ncid)
    if (ierr /= NF90_NOERR) then; print *, trim(nf90_strerror(ierr)); error stop 17; end if

    print *, "def_inq_1 passed"
end program def_inq_1
