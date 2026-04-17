module netcdf
    use iso_c_binding, only: c_int, c_char, c_null_char, c_size_t, c_double, &
                             c_ptr, c_f_pointer, c_associated
    implicit none

    ! Mirror of netcdf-c NC_* constants (/usr/include/netcdf.h, netcdf-c 4.9.x).
    integer, parameter :: NF90_NOERR     = 0
    integer, parameter :: NF90_GLOBAL    = -1
    integer, parameter :: NF90_CHAR      = 2
    integer, parameter :: NF90_INT       = 4
    integer, parameter :: NF90_FLOAT     = 5
    integer, parameter :: NF90_DOUBLE    = 6
    integer, parameter :: NF90_NOWRITE   = 0
    integer, parameter :: NF90_WRITE     = 1
    integer, parameter :: NF90_CLOBBER   = 0
    integer, parameter :: NF90_NETCDF4   = 4096     ! 0x1000
    integer, parameter :: NF90_UNLIMITED = 0

    integer, parameter, private :: NC_MAX_NAME = 256

    interface nf90_create
        module procedure nf90_create_proc
    end interface nf90_create
    interface nf90_open
        module procedure nf90_open_proc
    end interface nf90_open
    interface nf90_close
        module procedure nf90_close_proc
    end interface nf90_close
    interface nf90_enddef
        module procedure nf90_enddef_proc
    end interface nf90_enddef
    interface nf90_redef
        module procedure nf90_redef_proc
    end interface nf90_redef

    interface nf90_def_dim
        module procedure nf90_def_dim_proc
    end interface nf90_def_dim
    interface nf90_def_var
        module procedure nf90_def_var_scalar_dim
        module procedure nf90_def_var_array_dim
    end interface nf90_def_var
    interface nf90_def_grp
        module procedure nf90_def_grp_proc
    end interface nf90_def_grp

    interface nf90_inq_dimid
        module procedure nf90_inq_dimid_proc
    end interface nf90_inq_dimid
    interface nf90_inq_varid
        module procedure nf90_inq_varid_proc
    end interface nf90_inq_varid
    interface nf90_inq_ncid
        module procedure nf90_inq_grp_ncid_proc
    end interface nf90_inq_ncid
    interface nf90_inq_grp_ncid
        module procedure nf90_inq_grp_ncid_proc
    end interface nf90_inq_grp_ncid
    interface nf90_inq_grps
        module procedure nf90_inq_grps_proc
    end interface nf90_inq_grps
    interface nf90_inquire_dimension
        module procedure nf90_inquire_dimension_proc
    end interface nf90_inquire_dimension
    interface nf90_inquire_attribute
        module procedure nf90_inquire_attribute_proc
    end interface nf90_inquire_attribute

    interface nf90_get_var
        module procedure nf90_get_var_int_1d
        module procedure nf90_get_var_int_3d
        module procedure nf90_get_var_double_1d
        module procedure nf90_get_var_double_2d
        module procedure nf90_get_var_double_3d
    end interface nf90_get_var
    interface nf90_put_var
        module procedure nf90_put_var_int_1d
        module procedure nf90_put_var_int_3d
        module procedure nf90_put_var_double_1d
        module procedure nf90_put_var_double_2d
        module procedure nf90_put_var_double_3d
    end interface nf90_put_var

    interface nf90_get_att
        module procedure nf90_get_att_int_scalar
        module procedure nf90_get_att_double_scalar
        module procedure nf90_get_att_text_scalar
    end interface nf90_get_att
    interface nf90_put_att
        module procedure nf90_put_att_int_scalar
        module procedure nf90_put_att_double_scalar
        module procedure nf90_put_att_text_scalar
    end interface nf90_put_att

    contains

    !------------------------------------------------------------------
    ! String helpers
    !------------------------------------------------------------------
    function to_c_string(s) result(cs)
        character(len=*), intent(in) :: s
        character(kind=c_char), allocatable :: cs(:)
        integer :: i, n
        n = len_trim(s)
        allocate(cs(n + 1))
        do i = 1, n
            cs(i) = s(i:i)
        end do
        cs(n + 1) = c_null_char
    end function to_c_string

    subroutine c_buf_to_string(cbuf, s)
        character(kind=c_char), dimension(:), intent(in) :: cbuf
        character(len=*), intent(out) :: s
        integer :: i, n
        n = 0
        do i = 1, size(cbuf)
            if (cbuf(i) == c_null_char) exit
            n = i
        end do
        s = ""
        do i = 1, min(n, len(s))
            s(i:i) = cbuf(i)
        end do
    end subroutine c_buf_to_string

    !------------------------------------------------------------------
    ! File-level
    !------------------------------------------------------------------
    function nf90_create_proc(path, cmode, ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_create
        character(len=*), intent(in) :: path
        integer, intent(in)  :: cmode
        integer, intent(out) :: ncid
        integer :: ierr
        integer(c_int) :: c_ncid
        character(kind=c_char), allocatable :: cpath(:)
        cpath = to_c_string(path)
        ierr = int(c_nc_create(cpath, int(cmode, c_int), c_ncid))
        ncid = int(c_ncid)
    end function nf90_create_proc

    function nf90_open_proc(path, mode, ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_open
        character(len=*), intent(in) :: path
        integer, intent(in)  :: mode
        integer, intent(out) :: ncid
        integer :: ierr
        integer(c_int) :: c_ncid
        character(kind=c_char), allocatable :: cpath(:)
        cpath = to_c_string(path)
        ierr = int(c_nc_open(cpath, int(mode, c_int), c_ncid))
        ncid = int(c_ncid)
    end function nf90_open_proc

    function nf90_close_proc(ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_close
        integer, intent(in) :: ncid
        integer :: ierr
        ierr = int(c_nc_close(int(ncid, c_int)))
    end function nf90_close_proc

    function nf90_enddef_proc(ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_enddef
        integer, intent(in) :: ncid
        integer :: ierr
        ierr = int(c_nc_enddef(int(ncid, c_int)))
    end function nf90_enddef_proc

    function nf90_redef_proc(ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_redef
        integer, intent(in) :: ncid
        integer :: ierr
        ierr = int(c_nc_redef(int(ncid, c_int)))
    end function nf90_redef_proc

    function nf90_strerror(ncerr) result(msg)
        use netcdf_c_bindings, only: c_nc_strerror
        integer, intent(in) :: ncerr
        character(len=:), allocatable :: msg
        type(c_ptr) :: cp
        character(kind=c_char), pointer :: cbuf(:)
        integer :: n, i

        cp = c_nc_strerror(int(ncerr, c_int))
        if (.not. c_associated(cp)) then
            msg = ""
            return
        end if
        call c_f_pointer(cp, cbuf, [1024])
        n = 0
        do i = 1, 1024
            if (cbuf(i) == c_null_char) exit
            n = i
        end do
        allocate(character(len=n) :: msg)
        do i = 1, n
            msg(i:i) = cbuf(i)
        end do
    end function nf90_strerror

    !------------------------------------------------------------------
    ! Definition
    !------------------------------------------------------------------
    function nf90_def_dim_proc(ncid, name, len, dimid) result(ierr)
        use netcdf_c_bindings, only: c_nc_def_dim
        integer, intent(in)  :: ncid
        character(len=*), intent(in) :: name
        integer, intent(in)  :: len
        integer, intent(out) :: dimid
        integer :: ierr
        integer(c_int) :: c_dimid
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        ierr = int(c_nc_def_dim(int(ncid, c_int), cname, &
                                int(len, c_size_t), c_dimid))
        dimid = int(c_dimid)
    end function nf90_def_dim_proc

    function nf90_def_var_scalar_dim(ncid, name, xtype, dimids, varid) result(ierr)
        use netcdf_c_bindings, only: c_nc_def_var
        integer, intent(in)  :: ncid
        character(len=*), intent(in) :: name
        integer, intent(in)  :: xtype
        integer, intent(in)  :: dimids
        integer, intent(out) :: varid
        integer :: ierr
        integer(c_int) :: c_varid
        integer(c_int) :: c_dimids(1)
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        c_dimids(1) = int(dimids, c_int)
        ierr = int(c_nc_def_var(int(ncid, c_int), cname, &
                                int(xtype, c_int), 1, c_dimids, c_varid))
        varid = int(c_varid)
    end function nf90_def_var_scalar_dim

    function nf90_def_var_array_dim(ncid, name, xtype, dimids, varid) result(ierr)
        use netcdf_c_bindings, only: c_nc_def_var
        integer, intent(in)  :: ncid
        character(len=*), intent(in) :: name
        integer, intent(in)  :: xtype
        integer, dimension(:), intent(in) :: dimids
        integer, intent(out) :: varid
        integer :: ierr
        integer(c_int) :: c_varid
        integer(c_int), allocatable :: c_dimids(:)
        character(kind=c_char), allocatable :: cname(:)
        integer :: i
        cname = to_c_string(name)
        allocate(c_dimids(size(dimids)))
        do i = 1, size(dimids)
            c_dimids(i) = int(dimids(i), c_int)
        end do
        ierr = int(c_nc_def_var(int(ncid, c_int), cname, &
                                int(xtype, c_int), &
                                int(size(dimids), c_int), c_dimids, c_varid))
        varid = int(c_varid)
    end function nf90_def_var_array_dim

    function nf90_def_grp_proc(parent_ncid, name, new_ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_def_grp
        integer, intent(in)  :: parent_ncid
        character(len=*), intent(in) :: name
        integer, intent(out) :: new_ncid
        integer :: ierr
        integer(c_int) :: c_ncid
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        ierr = int(c_nc_def_grp(int(parent_ncid, c_int), cname, c_ncid))
        new_ncid = int(c_ncid)
    end function nf90_def_grp_proc

    !------------------------------------------------------------------
    ! Inquiry
    !------------------------------------------------------------------
    function nf90_inq_dimid_proc(ncid, name, dimid) result(ierr)
        use netcdf_c_bindings, only: c_nc_inq_dimid
        integer, intent(in)  :: ncid
        character(len=*), intent(in) :: name
        integer, intent(out) :: dimid
        integer :: ierr
        integer(c_int) :: c_dimid
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        ierr = int(c_nc_inq_dimid(int(ncid, c_int), cname, c_dimid))
        dimid = int(c_dimid)
    end function nf90_inq_dimid_proc

    function nf90_inq_varid_proc(ncid, name, varid) result(ierr)
        use netcdf_c_bindings, only: c_nc_inq_varid
        integer, intent(in)  :: ncid
        character(len=*), intent(in) :: name
        integer, intent(out) :: varid
        integer :: ierr
        integer(c_int) :: c_varid
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        ierr = int(c_nc_inq_varid(int(ncid, c_int), cname, c_varid))
        varid = int(c_varid)
    end function nf90_inq_varid_proc

    function nf90_inq_grp_ncid_proc(ncid, name, grp_ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_inq_grp_ncid
        integer, intent(in)  :: ncid
        character(len=*), intent(in) :: name
        integer, intent(out) :: grp_ncid
        integer :: ierr
        integer(c_int) :: c_ncid
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        ierr = int(c_nc_inq_grp_ncid(int(ncid, c_int), cname, c_ncid))
        grp_ncid = int(c_ncid)
    end function nf90_inq_grp_ncid_proc

    function nf90_inq_grps_proc(ncid, numgrps, ncids) result(ierr)
        use netcdf_c_bindings, only: c_nc_inq_grps
        integer, intent(in)  :: ncid
        integer, intent(out) :: numgrps
        integer, dimension(:), intent(out) :: ncids
        integer :: ierr
        integer(c_int) :: c_numgrps
        integer(c_int), allocatable :: c_ncids(:)
        integer :: i
        allocate(c_ncids(size(ncids)))
        ierr = int(c_nc_inq_grps(int(ncid, c_int), c_numgrps, c_ncids))
        numgrps = int(c_numgrps)
        do i = 1, size(ncids)
            ncids(i) = int(c_ncids(i))
        end do
    end function nf90_inq_grps_proc

    function nf90_inquire_dimension_proc(ncid, dimid, name, len) result(ierr)
        use netcdf_c_bindings, only: c_nc_inq_dim
        integer, intent(in)  :: ncid, dimid
        character(len=*), intent(out), optional :: name
        integer, intent(out), optional :: len
        integer :: ierr
        character(kind=c_char) :: cname(NC_MAX_NAME + 1)
        integer(c_size_t) :: c_len
        integer :: i
        do i = 1, NC_MAX_NAME + 1
            cname(i) = c_null_char
        end do
        ierr = int(c_nc_inq_dim(int(ncid, c_int), int(dimid, c_int), cname, c_len))
        if (present(name)) call c_buf_to_string(cname, name)
        if (present(len)) len = int(c_len)
    end function nf90_inquire_dimension_proc

    function nf90_inquire_attribute_proc(ncid, varid, name, xtype, len, attnum) &
            result(ierr)
        use netcdf_c_bindings, only: c_nc_inq_att
        integer, intent(in)  :: ncid, varid
        character(len=*), intent(in) :: name
        integer, intent(out), optional :: xtype, len, attnum
        integer :: ierr
        integer(c_int) :: c_xtype
        integer(c_size_t) :: c_len
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        ierr = int(c_nc_inq_att(int(ncid, c_int), int(varid, c_int), cname, &
                                c_xtype, c_len))
        if (present(xtype)) xtype = int(c_xtype)
        if (present(len)) len = int(c_len)
        if (present(attnum)) attnum = -1    ! not queried; PARALLAX does not use.
    end function nf90_inquire_attribute_proc

    !------------------------------------------------------------------
    ! Data transfer
    !------------------------------------------------------------------
    function nf90_get_var_int_1d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_get_var_int
        integer, intent(in)  :: ncid, varid
        integer, dimension(:), intent(out), target :: values
        integer :: ierr
        integer(c_int), allocatable :: buf(:)
        integer :: i
        allocate(buf(size(values)))
        ierr = int(c_nc_get_var_int(int(ncid, c_int), int(varid, c_int), buf))
        do i = 1, size(values)
            values(i) = int(buf(i))
        end do
    end function nf90_get_var_int_1d

    function nf90_get_var_int_3d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_get_var_int
        integer, intent(in)  :: ncid, varid
        integer, dimension(:,:,:), intent(out), target :: values
        integer :: ierr
        integer(c_int), allocatable :: buf(:)
        integer :: i, j, k, n
        n = size(values)
        allocate(buf(n))
        ierr = int(c_nc_get_var_int(int(ncid, c_int), int(varid, c_int), buf))
        n = 0
        do k = 1, size(values, 3)
            do j = 1, size(values, 2)
                do i = 1, size(values, 1)
                    n = n + 1
                    values(i, j, k) = int(buf(n))
                end do
            end do
        end do
    end function nf90_get_var_int_3d

    function nf90_put_var_int_1d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_put_var_int
        integer, intent(in)  :: ncid, varid
        integer, dimension(:), intent(in) :: values
        integer :: ierr
        integer(c_int), allocatable :: buf(:)
        integer :: i
        allocate(buf(size(values)))
        do i = 1, size(values)
            buf(i) = int(values(i), c_int)
        end do
        ierr = int(c_nc_put_var_int(int(ncid, c_int), int(varid, c_int), buf))
    end function nf90_put_var_int_1d

    function nf90_put_var_int_3d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_put_var_int
        integer, intent(in)  :: ncid, varid
        integer, dimension(:,:,:), intent(in) :: values
        integer :: ierr
        integer(c_int), allocatable :: buf(:)
        integer :: i, j, k, n
        n = size(values)
        allocate(buf(n))
        n = 0
        do k = 1, size(values, 3)
            do j = 1, size(values, 2)
                do i = 1, size(values, 1)
                    n = n + 1
                    buf(n) = int(values(i, j, k), c_int)
                end do
            end do
        end do
        ierr = int(c_nc_put_var_int(int(ncid, c_int), int(varid, c_int), buf))
    end function nf90_put_var_int_3d

    function nf90_get_var_double_1d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_get_var_double
        integer, intent(in)  :: ncid, varid
        real(c_double), dimension(:), intent(out) :: values
        integer :: ierr
        ierr = int(c_nc_get_var_double(int(ncid, c_int), int(varid, c_int), values))
    end function nf90_get_var_double_1d

    function nf90_get_var_double_2d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_get_var_double
        integer, intent(in)  :: ncid, varid
        real(c_double), dimension(:,:), intent(out) :: values
        integer :: ierr
        real(c_double), allocatable :: buf(:)
        integer :: i, j, n
        n = size(values)
        allocate(buf(n))
        ierr = int(c_nc_get_var_double(int(ncid, c_int), int(varid, c_int), buf))
        n = 0
        do j = 1, size(values, 2)
            do i = 1, size(values, 1)
                n = n + 1
                values(i, j) = buf(n)
            end do
        end do
    end function nf90_get_var_double_2d

    function nf90_get_var_double_3d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_get_var_double
        integer, intent(in)  :: ncid, varid
        real(c_double), dimension(:,:,:), intent(out) :: values
        integer :: ierr
        real(c_double), allocatable :: buf(:)
        integer :: i, j, k, n
        n = size(values)
        allocate(buf(n))
        ierr = int(c_nc_get_var_double(int(ncid, c_int), int(varid, c_int), buf))
        n = 0
        do k = 1, size(values, 3)
            do j = 1, size(values, 2)
                do i = 1, size(values, 1)
                    n = n + 1
                    values(i, j, k) = buf(n)
                end do
            end do
        end do
    end function nf90_get_var_double_3d

    function nf90_put_var_double_1d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_put_var_double
        integer, intent(in)  :: ncid, varid
        real(c_double), dimension(:), intent(in) :: values
        integer :: ierr
        ierr = int(c_nc_put_var_double(int(ncid, c_int), int(varid, c_int), values))
    end function nf90_put_var_double_1d

    function nf90_put_var_double_2d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_put_var_double
        integer, intent(in)  :: ncid, varid
        real(c_double), dimension(:,:), intent(in) :: values
        integer :: ierr
        real(c_double), allocatable :: buf(:)
        integer :: i, j, n
        allocate(buf(size(values)))
        n = 0
        do j = 1, size(values, 2)
            do i = 1, size(values, 1)
                n = n + 1
                buf(n) = values(i, j)
            end do
        end do
        ierr = int(c_nc_put_var_double(int(ncid, c_int), int(varid, c_int), buf))
    end function nf90_put_var_double_2d

    function nf90_put_var_double_3d(ncid, varid, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_put_var_double
        integer, intent(in)  :: ncid, varid
        real(c_double), dimension(:,:,:), intent(in) :: values
        integer :: ierr
        real(c_double), allocatable :: buf(:)
        integer :: i, j, k, n
        allocate(buf(size(values)))
        n = 0
        do k = 1, size(values, 3)
            do j = 1, size(values, 2)
                do i = 1, size(values, 1)
                    n = n + 1
                    buf(n) = values(i, j, k)
                end do
            end do
        end do
        ierr = int(c_nc_put_var_double(int(ncid, c_int), int(varid, c_int), buf))
    end function nf90_put_var_double_3d

    !------------------------------------------------------------------
    ! Attributes (scalar)
    !------------------------------------------------------------------
    function nf90_get_att_int_scalar(ncid, varid, name, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_get_att_int
        integer, intent(in)  :: ncid, varid
        character(len=*), intent(in) :: name
        integer, intent(out) :: values
        integer :: ierr
        integer(c_int) :: buf(1)
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        ierr = int(c_nc_get_att_int(int(ncid, c_int), int(varid, c_int), &
                                    cname, buf))
        values = int(buf(1))
    end function nf90_get_att_int_scalar

    function nf90_put_att_int_scalar(ncid, varid, name, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_put_att_int
        integer, intent(in)  :: ncid, varid
        character(len=*), intent(in) :: name
        integer, intent(in)  :: values
        integer :: ierr
        integer(c_int) :: buf(1)
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        buf(1) = int(values, c_int)
        ierr = int(c_nc_put_att_int(int(ncid, c_int), int(varid, c_int), &
                                    cname, int(NF90_INT, c_int), &
                                    1_c_size_t, buf))
    end function nf90_put_att_int_scalar

    function nf90_get_att_double_scalar(ncid, varid, name, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_get_att_double
        integer, intent(in)  :: ncid, varid
        character(len=*), intent(in) :: name
        real(c_double), intent(out) :: values
        integer :: ierr
        real(c_double) :: buf(1)
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        ierr = int(c_nc_get_att_double(int(ncid, c_int), int(varid, c_int), &
                                       cname, buf))
        values = buf(1)
    end function nf90_get_att_double_scalar

    function nf90_put_att_double_scalar(ncid, varid, name, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_put_att_double
        integer, intent(in)  :: ncid, varid
        character(len=*), intent(in) :: name
        real(c_double), intent(in)  :: values
        integer :: ierr
        real(c_double) :: buf(1)
        character(kind=c_char), allocatable :: cname(:)
        cname = to_c_string(name)
        buf(1) = values
        ierr = int(c_nc_put_att_double(int(ncid, c_int), int(varid, c_int), &
                                       cname, int(NF90_DOUBLE, c_int), &
                                       1_c_size_t, buf))
    end function nf90_put_att_double_scalar

    function nf90_get_att_text_scalar(ncid, varid, name, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_get_att_text, c_nc_inq_att
        integer, intent(in)  :: ncid, varid
        character(len=*), intent(in) :: name
        character(len=*), intent(out) :: values
        integer :: ierr
        integer(c_int) :: xtype
        integer(c_size_t) :: clen
        character(kind=c_char), allocatable :: cname(:)
        character(kind=c_char), allocatable :: cbuf(:)
        integer :: n
        cname = to_c_string(name)
        ierr = int(c_nc_inq_att(int(ncid, c_int), int(varid, c_int), &
                                cname, xtype, clen))
        if (ierr /= NF90_NOERR) return
        n = int(clen)
        allocate(cbuf(n + 1))
        cbuf = c_null_char
        ierr = int(c_nc_get_att_text(int(ncid, c_int), int(varid, c_int), &
                                     cname, cbuf))
        if (ierr /= NF90_NOERR) return
        call c_buf_to_string(cbuf, values)
    end function nf90_get_att_text_scalar

    function nf90_put_att_text_scalar(ncid, varid, name, values) result(ierr)
        use netcdf_c_bindings, only: c_nc_put_att_text
        integer, intent(in)  :: ncid, varid
        character(len=*), intent(in) :: name, values
        integer :: ierr
        character(kind=c_char), allocatable :: cname(:), cval(:)
        integer :: i, n
        cname = to_c_string(name)
        n = len_trim(values)
        allocate(cval(max(n, 1)))
        do i = 1, n
            cval(i) = values(i:i)
        end do
        ierr = int(c_nc_put_att_text(int(ncid, c_int), int(varid, c_int), &
                                     cname, int(n, c_size_t), cval))
    end function nf90_put_att_text_scalar

end module netcdf
