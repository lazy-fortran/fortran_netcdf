program att_1
    use iso_c_binding, only: c_double
    use netcdf, only: nf90_create, nf90_enddef, nf90_close, nf90_open, &
                      nf90_put_att, nf90_get_att, nf90_strerror, &
                      NF90_NOERR, NF90_CLOBBER, NF90_NOWRITE, NF90_GLOBAL
    implicit none

    character(len=*), parameter :: path = "/tmp/fortran_netcdf_att_1.nc"
    integer :: ierr, ncid
    integer :: iv, iv_r
    real(c_double) :: rv, rv_r
    character(len=32) :: sv_r
    character(len=*), parameter :: sv = "hello netcdf"

    ierr = nf90_create(path, NF90_CLOBBER, ncid); if (ierr /= NF90_NOERR) error stop 1

    iv = 42
    rv = 3.141592653589793_c_double

    ierr = nf90_put_att(ncid, NF90_GLOBAL, "int_att", iv); if (ierr /= NF90_NOERR) error stop 2
    ierr = nf90_put_att(ncid, NF90_GLOBAL, "dbl_att", rv); if (ierr /= NF90_NOERR) error stop 3
    ierr = nf90_put_att(ncid, NF90_GLOBAL, "str_att", sv); if (ierr /= NF90_NOERR) error stop 4

    ierr = nf90_enddef(ncid); if (ierr /= NF90_NOERR) error stop 5
    ierr = nf90_close(ncid); if (ierr /= NF90_NOERR) error stop 6

    ierr = nf90_open(path, NF90_NOWRITE, ncid); if (ierr /= NF90_NOERR) error stop 7
    ierr = nf90_get_att(ncid, NF90_GLOBAL, "int_att", iv_r); if (ierr /= NF90_NOERR) error stop 8
    ierr = nf90_get_att(ncid, NF90_GLOBAL, "dbl_att", rv_r); if (ierr /= NF90_NOERR) error stop 9
    ierr = nf90_get_att(ncid, NF90_GLOBAL, "str_att", sv_r); if (ierr /= NF90_NOERR) error stop 10
    ierr = nf90_close(ncid); if (ierr /= NF90_NOERR) error stop 11

    if (iv_r /= iv) then
        print *, "int roundtrip failed: got", iv_r
        error stop 12
    end if
    if (abs(rv_r - rv) > 1.0e-14_c_double) then
        print *, "double roundtrip failed: got", rv_r
        error stop 13
    end if
    if (trim(sv_r) /= sv) then
        print *, "string roundtrip failed: got [", trim(sv_r), "]"
        error stop 14
    end if

    print *, "att_1 passed"
end program att_1
