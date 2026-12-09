module pressure_solver_factory
   use config_class, only: config
   use linsol_class, only: linsol
   implicit none
   private

   !> Build-time solver name, used by the driver to reject unsupported setups
   character(len=*), parameter, public :: pressure_solver_name='FFT'

   public :: pressure_solver_init

contains

   subroutine pressure_solver_init(ps,cfg)
      use fft2d_class, only: fft2d
      use param,       only: param_exists
      use messager,    only: log
      class(linsol), allocatable, intent(out) :: ps
      class(config), target, intent(in) :: cfg

      allocate(ps,source=fft2d(cfg=cfg,name='Pressure',nst=7))
      ! The direct FFT solve has no iteration cap or tolerance.
      if (param_exists('Pressure iteration').or.param_exists('Pressure tolerance')) &
      &  call log('WARNING: Pressure iteration/tolerance are ignored by the FFT pressure solver')
   end subroutine pressure_solver_init

end module pressure_solver_factory
