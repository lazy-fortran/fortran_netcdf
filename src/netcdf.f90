module netcdf
    use iso_c_binding, only: c_int, c_char, c_null_char
    implicit none

    ! Mirror of netcdf-c NC_* constants (/usr/include/netcdf.h).
    ! Verified against netcdf-c v4.9.x header.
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

    contains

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

    function nf90_create_proc(path, cmode, ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_create
        character(len=*), intent(in) :: path
        integer, intent(in)  :: cmode
        integer, intent(out) :: ncid
        integer :: ierr
        integer(c_int) :: c_ncid, c_ierr
        character(kind=c_char), allocatable :: cpath(:)

        cpath = to_c_string(path)
        c_ierr = c_nc_create(cpath, int(cmode, c_int), c_ncid)
        ncid = int(c_ncid)
        ierr = int(c_ierr)
    end function nf90_create_proc

    function nf90_open_proc(path, mode, ncid) result(ierr)
        use netcdf_c_bindings, only: c_nc_open
        character(len=*), intent(in) :: path
        integer, intent(in)  :: mode
        integer, intent(out) :: ncid
        integer :: ierr
        integer(c_int) :: c_ncid, c_ierr
        character(kind=c_char), allocatable :: cpath(:)

        cpath = to_c_string(path)
        c_ierr = c_nc_open(cpath, int(mode, c_int), c_ncid)
        ncid = int(c_ncid)
        ierr = int(c_ierr)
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
        use iso_c_binding, only: c_ptr, c_f_pointer, c_associated
        integer, intent(in) :: ncerr
        character(len=:), allocatable :: msg
        type(c_ptr) :: cp
        character(kind=c_char), pointer :: cbuf(:)
        integer :: n

        cp = c_nc_strerror(int(ncerr, c_int))
        if (.not. c_associated(cp)) then
            msg = ""
            return
        end if
        ! Walk C string to find length (bounded by 1024 for safety).
        call c_f_pointer(cp, cbuf, [1024])
        n = 0
        do
            if (n >= 1024) exit
            if (cbuf(n + 1) == c_null_char) exit
            n = n + 1
        end do
        allocate(character(len=n) :: msg)
        do n = 1, len(msg)
            msg(n:n) = cbuf(n)
        end do
    end function nf90_strerror

end module netcdf
