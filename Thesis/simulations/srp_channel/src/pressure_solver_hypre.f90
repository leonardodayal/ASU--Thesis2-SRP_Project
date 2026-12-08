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
      use hypre_str_class, only: hypre_str,gmres_pfmg2,gmres_pfmg,gmres_smg,pcg_pfmg,pcg_smg
      use param, only: param_read
      class(linsol), allocatable, intent(out) :: ps
      class(config), target, intent(in) :: cfg
      character(len=32) :: method_name
      integer :: method

      ! Optional 'Pressure method'.  The default pcg_pfmg (Galerkin coarse
      ! grids) converges every step with solid walls; gmres_pfmg2 forces a
      ! 7-point non-Galerkin coarse stencil, which stalls when solid regions
      ! are mixed into coarse cells (G1 test 2026-12-07: same net drop to six
      ! digits, 0 vs 45/2026 residual misses, about 2.5x faster).
      call param_read('Pressure method',method_name,default='pcg_pfmg')
      select case (trim(method_name))
      case ('gmres_pfmg2'); method=gmres_pfmg2
      case ('gmres_pfmg');  method=gmres_pfmg
      case ('gmres_smg');   method=gmres_smg
      case ('pcg_pfmg');    method=pcg_pfmg
      case ('pcg_smg');     method=pcg_smg
      case default
         error stop 'Pressure method must be gmres_pfmg2, gmres_pfmg, gmres_smg, pcg_pfmg or pcg_smg'
      end select
      allocate(ps,source=hypre_str(cfg=cfg,name='Pressure',method=method,nst=7))
      call param_read('Pressure iteration',ps%maxit,default=100)
      call param_read('Pressure tolerance',ps%rcvg,default=1.0e-8_WP)
      ps%acvg=0.0_WP
      select type (ps)
      type is (hypre_str)
         ps%maxlevel=16
      end select
   end subroutine pressure_solver_init

end module pressure_solver_factory
