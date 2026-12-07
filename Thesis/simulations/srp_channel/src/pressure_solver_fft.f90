module pressure_solver_factory
   use config_class, only: config
   use linsol_class, only: linsol
   implicit none
   private

   public :: pressure_solver_init

contains

   subroutine pressure_solver_init(ps,cfg)
      use fft2d_class, only: fft2d
      class(linsol), allocatable, intent(out) :: ps
      class(config), target, intent(in) :: cfg

      allocate(ps,source=fft2d(cfg=cfg,name='Pressure',nst=7))
   end subroutine pressure_solver_init

end module pressure_solver_factory
