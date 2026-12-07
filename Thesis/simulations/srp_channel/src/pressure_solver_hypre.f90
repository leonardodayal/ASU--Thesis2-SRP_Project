module pressure_solver_factory
   use config_class, only: config
   use linsol_class, only: linsol
   use precision, only: WP
   implicit none
   private

   !> Build-time solver name, used by the driver to select solver-specific setup
   character(len=*), parameter, public :: pressure_solver_name='HYPRE'

   public :: pressure_solver_init

contains

   subroutine pressure_solver_init(ps,cfg)
      use hypre_str_class, only: hypre_str,gmres_pfmg2
      use param, only: param_read
      class(linsol), allocatable, intent(out) :: ps
      class(config), target, intent(in) :: cfg

      allocate(ps,source=hypre_str(cfg=cfg,name='Pressure',method=gmres_pfmg2,nst=7))
      call param_read('Pressure iteration',ps%maxit,default=100)
      call param_read('Pressure tolerance',ps%rcvg,default=1.0e-8_WP)
      ps%acvg=0.0_WP
      select type (ps)
      type is (hypre_str)
         ps%maxlevel=16
      end select
   end subroutine pressure_solver_init

end module pressure_solver_factory
