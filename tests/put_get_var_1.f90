program put_get_var_1
    use iso_c_binding, only: c_double
    use netcdf, only: nf90_create, nf90_def_dim, nf90_def_var, nf90_enddef, &
                      nf90_put_var, nf90_get_var, nf90_inq_varid, &
                      nf90_close, nf90_open, nf90_strerror, &
                      NF90_NOERR, NF90_CLOBBER, NF90_NOWRITE, &
                      NF90_INT, NF90_DOUBLE
    implicit none

    character(len=*), parameter :: path = "/tmp/fortran_netcdf_put_get_var_1.nc"
    integer :: ierr, ncid, did_x, did_y, did_z, vid_i1, vid_i3, vid_r1, vid_r2, vid_r3
    integer, parameter :: nx = 3, ny = 4, nz = 5
    integer :: i, j, k
    integer :: ai1(nx), ai1_r(nx)
    integer :: ai3(nx, ny, nz), ai3_r(nx, ny, nz)
    real(c_double) :: ar1(nx), ar1_r(nx)
    real(c_double) :: ar2(nx, ny), ar2_r(nx, ny)
    real(c_double) :: ar3(nx, ny, nz), ar3_r(nx, ny, nz)

    ierr = nf90_create(path, NF90_CLOBBER, ncid)
    if (ierr /= NF90_NOERR) error stop 1

    ierr = nf90_def_dim(ncid, "x", nx, did_x); if (ierr /= NF90_NOERR) error stop 2
    ierr = nf90_def_dim(ncid, "y", ny, did_y); if (ierr /= NF90_NOERR) error stop 3
    ierr = nf90_def_dim(ncid, "z", nz, did_z); if (ierr /= NF90_NOERR) error stop 4

    ierr = nf90_def_var(ncid, "i1", NF90_INT, did_x, vid_i1); if (ierr /= NF90_NOERR) error stop 5
    ierr = nf90_def_var(ncid, "i3", NF90_INT, (/did_x, did_y, did_z/), vid_i3); if (ierr /= NF90_NOERR) error stop 6
    ierr = nf90_def_var(ncid, "r1", NF90_DOUBLE, did_x, vid_r1); if (ierr /= NF90_NOERR) error stop 7
    ierr = nf90_def_var(ncid, "r2", NF90_DOUBLE, (/did_x, did_y/), vid_r2); if (ierr /= NF90_NOERR) error stop 8
    ierr = nf90_def_var(ncid, "r3", NF90_DOUBLE, (/did_x, did_y, did_z/), vid_r3); if (ierr /= NF90_NOERR) error stop 9

    ierr = nf90_enddef(ncid); if (ierr /= NF90_NOERR) error stop 10

    do i = 1, nx
        ai1(i) = i * 10
        ar1(i) = real(i, c_double) * 1.5_c_double
    end do
    do j = 1, ny
        do i = 1, nx
            ar2(i, j) = real(i + 10 * j, c_double)
        end do
    end do
    do k = 1, nz
        do j = 1, ny
            do i = 1, nx
                ai3(i, j, k) = i + 100 * j + 10000 * k
                ar3(i, j, k) = real(i, c_double) + 0.1_c_double * real(j + 10 * k, c_double)
            end do
        end do
    end do

    ierr = nf90_put_var(ncid, vid_i1, ai1); if (ierr /= NF90_NOERR) error stop 11
    ierr = nf90_put_var(ncid, vid_i3, ai3); if (ierr /= NF90_NOERR) error stop 12
    ierr = nf90_put_var(ncid, vid_r1, ar1); if (ierr /= NF90_NOERR) error stop 13
    ierr = nf90_put_var(ncid, vid_r2, ar2); if (ierr /= NF90_NOERR) error stop 14
    ierr = nf90_put_var(ncid, vid_r3, ar3); if (ierr /= NF90_NOERR) error stop 15

    ierr = nf90_close(ncid); if (ierr /= NF90_NOERR) error stop 16

    ! Reopen, read back, compare
    ierr = nf90_open(path, NF90_NOWRITE, ncid); if (ierr /= NF90_NOERR) error stop 17
    ierr = nf90_inq_varid(ncid, "i1", vid_i1); if (ierr /= NF90_NOERR) error stop 18
    ierr = nf90_inq_varid(ncid, "i3", vid_i3); if (ierr /= NF90_NOERR) error stop 19
    ierr = nf90_inq_varid(ncid, "r1", vid_r1); if (ierr /= NF90_NOERR) error stop 20
    ierr = nf90_inq_varid(ncid, "r2", vid_r2); if (ierr /= NF90_NOERR) error stop 21
    ierr = nf90_inq_varid(ncid, "r3", vid_r3); if (ierr /= NF90_NOERR) error stop 22

    ierr = nf90_get_var(ncid, vid_i1, ai1_r); if (ierr /= NF90_NOERR) error stop 23
    ierr = nf90_get_var(ncid, vid_i3, ai3_r); if (ierr /= NF90_NOERR) error stop 24
    ierr = nf90_get_var(ncid, vid_r1, ar1_r); if (ierr /= NF90_NOERR) error stop 25
    ierr = nf90_get_var(ncid, vid_r2, ar2_r); if (ierr /= NF90_NOERR) error stop 26
    ierr = nf90_get_var(ncid, vid_r3, ar3_r); if (ierr /= NF90_NOERR) error stop 27

    ierr = nf90_close(ncid); if (ierr /= NF90_NOERR) error stop 28

    if (any(ai1_r /= ai1)) error stop 29
    if (any(ai3_r /= ai3)) error stop 30
    if (any(abs(ar1_r - ar1) > 1.0e-12_c_double)) error stop 31
    if (any(abs(ar2_r - ar2) > 1.0e-12_c_double)) error stop 32
    if (any(abs(ar3_r - ar3) > 1.0e-12_c_double)) error stop 33

    print *, "put_get_var_1 passed"
end program put_get_var_1
