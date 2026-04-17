module netcdf_c_bindings
    use iso_c_binding, only: c_int, c_char, c_ptr, c_size_t, c_double, c_float
    implicit none

    interface

        function c_nc_create(path, cmode, ncidp) bind(C, name="nc_create")
            import :: c_int, c_char
            character(kind=c_char), dimension(*), intent(in) :: path
            integer(c_int), value :: cmode
            integer(c_int), intent(out) :: ncidp
            integer(c_int) :: c_nc_create
        end function c_nc_create

        function c_nc_open(path, mode, ncidp) bind(C, name="nc_open")
            import :: c_int, c_char
            character(kind=c_char), dimension(*), intent(in) :: path
            integer(c_int), value :: mode
            integer(c_int), intent(out) :: ncidp
            integer(c_int) :: c_nc_open
        end function c_nc_open

        function c_nc_close(ncid) bind(C, name="nc_close")
            import :: c_int
            integer(c_int), value :: ncid
            integer(c_int) :: c_nc_close
        end function c_nc_close

        function c_nc_enddef(ncid) bind(C, name="nc_enddef")
            import :: c_int
            integer(c_int), value :: ncid
            integer(c_int) :: c_nc_enddef
        end function c_nc_enddef

        function c_nc_redef(ncid) bind(C, name="nc_redef")
            import :: c_int
            integer(c_int), value :: ncid
            integer(c_int) :: c_nc_redef
        end function c_nc_redef

        function c_nc_strerror(ncerr) bind(C, name="nc_strerror")
            import :: c_int, c_ptr
            integer(c_int), value :: ncerr
            type(c_ptr) :: c_nc_strerror
        end function c_nc_strerror

    end interface
end module netcdf_c_bindings
