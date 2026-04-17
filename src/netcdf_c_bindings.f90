module netcdf_c_bindings
    use iso_c_binding, only: c_int, c_char, c_ptr, c_size_t, c_double
    implicit none

    interface

        !--------------------------------------------------------------
        ! File-level operations
        !--------------------------------------------------------------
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

        !--------------------------------------------------------------
        ! Definition
        !--------------------------------------------------------------
        function c_nc_def_dim(ncid, name, len, idp) bind(C, name="nc_def_dim")
            import :: c_int, c_char, c_size_t
            integer(c_int), value :: ncid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_size_t), value :: len
            integer(c_int), intent(out) :: idp
            integer(c_int) :: c_nc_def_dim
        end function c_nc_def_dim

        function c_nc_def_var(ncid, name, xtype, ndims, dimidsp, varidp) &
                bind(C, name="nc_def_var")
            import :: c_int, c_char
            integer(c_int), value :: ncid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), value :: xtype
            integer(c_int), value :: ndims
            integer(c_int), dimension(*), intent(in) :: dimidsp
            integer(c_int), intent(out) :: varidp
            integer(c_int) :: c_nc_def_var
        end function c_nc_def_var

        function c_nc_def_grp(parent_ncid, name, new_ncid) &
                bind(C, name="nc_def_grp")
            import :: c_int, c_char
            integer(c_int), value :: parent_ncid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), intent(out) :: new_ncid
            integer(c_int) :: c_nc_def_grp
        end function c_nc_def_grp

        !--------------------------------------------------------------
        ! Inquiry
        !--------------------------------------------------------------
        function c_nc_inq_dimid(ncid, name, idp) bind(C, name="nc_inq_dimid")
            import :: c_int, c_char
            integer(c_int), value :: ncid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), intent(out) :: idp
            integer(c_int) :: c_nc_inq_dimid
        end function c_nc_inq_dimid

        function c_nc_inq_varid(ncid, name, varidp) bind(C, name="nc_inq_varid")
            import :: c_int, c_char
            integer(c_int), value :: ncid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), intent(out) :: varidp
            integer(c_int) :: c_nc_inq_varid
        end function c_nc_inq_varid

        function c_nc_inq_grp_ncid(ncid, name, grp_ncid) &
                bind(C, name="nc_inq_grp_ncid")
            import :: c_int, c_char
            integer(c_int), value :: ncid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), intent(out) :: grp_ncid
            integer(c_int) :: c_nc_inq_grp_ncid
        end function c_nc_inq_grp_ncid

        function c_nc_inq_grps(ncid, numgrps, ncids) bind(C, name="nc_inq_grps")
            import :: c_int
            integer(c_int), value :: ncid
            integer(c_int), intent(out) :: numgrps
            integer(c_int), dimension(*), intent(out) :: ncids
            integer(c_int) :: c_nc_inq_grps
        end function c_nc_inq_grps

        function c_nc_inq_dim(ncid, dimid, name, lenp) bind(C, name="nc_inq_dim")
            import :: c_int, c_char, c_size_t
            integer(c_int), value :: ncid
            integer(c_int), value :: dimid
            character(kind=c_char), dimension(*), intent(out) :: name
            integer(c_size_t), intent(out) :: lenp
            integer(c_int) :: c_nc_inq_dim
        end function c_nc_inq_dim

        function c_nc_inq_att(ncid, varid, name, xtypep, lenp) &
                bind(C, name="nc_inq_att")
            import :: c_int, c_char, c_size_t
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), intent(out) :: xtypep
            integer(c_size_t), intent(out) :: lenp
            integer(c_int) :: c_nc_inq_att
        end function c_nc_inq_att

        !--------------------------------------------------------------
        ! Data transfer (typed)
        !--------------------------------------------------------------
        function c_nc_get_var_int(ncid, varid, ip) bind(C, name="nc_get_var_int")
            import :: c_int
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            integer(c_int), dimension(*), intent(out) :: ip
            integer(c_int) :: c_nc_get_var_int
        end function c_nc_get_var_int

        function c_nc_put_var_int(ncid, varid, ip) bind(C, name="nc_put_var_int")
            import :: c_int
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            integer(c_int), dimension(*), intent(in) :: ip
            integer(c_int) :: c_nc_put_var_int
        end function c_nc_put_var_int

        function c_nc_get_var_double(ncid, varid, dp) &
                bind(C, name="nc_get_var_double")
            import :: c_int, c_double
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            real(c_double), dimension(*), intent(out) :: dp
            integer(c_int) :: c_nc_get_var_double
        end function c_nc_get_var_double

        function c_nc_put_var_double(ncid, varid, dp) &
                bind(C, name="nc_put_var_double")
            import :: c_int, c_double
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            real(c_double), dimension(*), intent(in) :: dp
            integer(c_int) :: c_nc_put_var_double
        end function c_nc_put_var_double

        !--------------------------------------------------------------
        ! Attributes (typed)
        !--------------------------------------------------------------
        function c_nc_get_att_int(ncid, varid, name, ip) &
                bind(C, name="nc_get_att_int")
            import :: c_int, c_char
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), dimension(*), intent(out) :: ip
            integer(c_int) :: c_nc_get_att_int
        end function c_nc_get_att_int

        function c_nc_put_att_int(ncid, varid, name, xtype, len, ip) &
                bind(C, name="nc_put_att_int")
            import :: c_int, c_char, c_size_t
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), value :: xtype
            integer(c_size_t), value :: len
            integer(c_int), dimension(*), intent(in) :: ip
            integer(c_int) :: c_nc_put_att_int
        end function c_nc_put_att_int

        function c_nc_get_att_double(ncid, varid, name, dp) &
                bind(C, name="nc_get_att_double")
            import :: c_int, c_char, c_double
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            character(kind=c_char), dimension(*), intent(in) :: name
            real(c_double), dimension(*), intent(out) :: dp
            integer(c_int) :: c_nc_get_att_double
        end function c_nc_get_att_double

        function c_nc_put_att_double(ncid, varid, name, xtype, len, dp) &
                bind(C, name="nc_put_att_double")
            import :: c_int, c_char, c_double, c_size_t
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_int), value :: xtype
            integer(c_size_t), value :: len
            real(c_double), dimension(*), intent(in) :: dp
            integer(c_int) :: c_nc_put_att_double
        end function c_nc_put_att_double

        function c_nc_get_att_text(ncid, varid, name, tp) &
                bind(C, name="nc_get_att_text")
            import :: c_int, c_char
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            character(kind=c_char), dimension(*), intent(in) :: name
            character(kind=c_char), dimension(*), intent(out) :: tp
            integer(c_int) :: c_nc_get_att_text
        end function c_nc_get_att_text

        function c_nc_put_att_text(ncid, varid, name, len, tp) &
                bind(C, name="nc_put_att_text")
            import :: c_int, c_char, c_size_t
            integer(c_int), value :: ncid
            integer(c_int), value :: varid
            character(kind=c_char), dimension(*), intent(in) :: name
            integer(c_size_t), value :: len
            character(kind=c_char), dimension(*), intent(in) :: tp
            integer(c_int) :: c_nc_put_att_text
        end function c_nc_put_att_text

    end interface
end module netcdf_c_bindings
