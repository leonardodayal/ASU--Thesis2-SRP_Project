!> Constant-density airflow and porous resistance in the SRP channel.
!>
!> NGA2 supplies the incompressible-flow, pressure, velocity, MPI, immersed-
!> boundary, time-tracking, monitor, and Ensight infrastructure.  This module
!> supplies the SRP boundary conditions, porous masks, Darcy-Forchheimer source,
!> and the pressure-drop and flow-distribution diagnostics used by the thesis.
module simulation
   use precision,         only: WP
   use geometry,          only: cfg
   use ddadi_class,       only: ddadi
   use incomp_class,      only: incomp
   use linsol_class,      only: linsol
   use timetracker_class, only: timetracker
   use ensight_class,     only: ensight
   use event_class,       only: event
   use monitor_class,     only: monitor
   use pressure_solver_factory, only: pressure_solver_name
   implicit none
   private

   type(incomp),      public :: fs
   type(timetracker), public :: time
   class(linsol), allocatable, public :: ps
   type(ddadi),       public :: vs

   type(ensight) :: ens_out
   type(event)   :: ens_evt
   type(monitor) :: simfile,cflfile,flowfile,splitfile,sheetfile,sheetsplitfile

   real(WP), dimension(:,:,:), allocatable :: resU,resV,resW
   real(WP), dimension(:,:,:), allocatable :: Ui,Vi,Wi
   real(WP), dimension(:,:,:), allocatable :: chi_p,chi_mesh,speed_mag
   real(WP) :: darcy_coeff,forchheimer_coeff,mesh_darcy_coeff
   real(WP) :: mesh_forchheimer_coeff,x_pressure_up,x_pressure_down
   integer :: n_flow_bands
   real(WP) :: x_flow_split,y_flow_min,y_flow_max
   real(WP), dimension(:), allocatable :: y_band_edge
   real(WP), dimension(:), allocatable, target :: band_mfr,band_fraction
   integer :: n_pressure_sheets
   real(WP), dimension(:), allocatable :: x_sheet_pressure_up,x_sheet_pressure_down
   real(WP), dimension(:), allocatable, target :: sheet_pressure_up,sheet_pressure_down,sheet_delta_p
   real(WP), dimension(:,:), allocatable, target :: sheet_band_mfr,sheet_band_fraction
   real(WP), dimension(:), allocatable, target :: sheet_split_mfr_sum
   real(WP), dimension(:), allocatable, target :: sheet_split_fraction_sum
   real(WP), dimension(:), allocatable, target :: sheet_flow_maldistribution
   real(WP), target :: mfr_in,mfr_out,mfr_error,p_in,p_out,delta_p
   real(WP), target :: p_upstream,p_downstream,porous_delta_p
   real(WP), target :: split_mfr_sum,split_fraction_sum,flow_maldistribution
   real(WP), target :: sheet_delta_p_sum,stack_sample_delta_p,sheet_delta_p_closure
   logical :: write_ensight
   ! Checkpoint/restart: each rank saves its U, V, W and P blocks including
   ! ghost cells (so a restart is bit-for-bit), with t, dt and the step number.
   ! Geometry, masks and audits are rebuilt from the input on every start.
   type(event)   :: save_evt
   logical :: restarted
   real(WP) :: wallclock_limit

   public :: simulation_init,simulation_run,simulation_final

contains

   pure function ellipse_cell_fraction(xlo,xhi,ylo,yhi,xc,yc,xradius,yradius,&
   &                                   samples_per_direction) result(fraction)
      real(WP), intent(in) :: xlo,xhi,ylo,yhi,xc,yc,xradius,yradius
      integer, intent(in) :: samples_per_direction
      real(WP) :: fraction,dx_near,dy_near,dx_far,dy_far,xq,yq
      integer :: ii,jj,n_inside

      dx_near=max(xlo-xc,0.0_WP,xc-xhi)
      dy_near=max(ylo-yc,0.0_WP,yc-yhi)
      dx_far=max(abs(xlo-xc),abs(xhi-xc))
      dy_far=max(abs(ylo-yc),abs(yhi-yc))
      ! Classify cells that are entirely inside or outside analytically.  Only
      ! cells cut by the ellipse use deterministic subcell sampling.  Returning
      ! a fractional mask avoids changing represented rod area with grid size.
      if ((dx_far/xradius)**2+(dy_far/yradius)**2.le.1.0_WP) then
         fraction=1.0_WP
      else if ((dx_near/xradius)**2+(dy_near/yradius)**2.ge.1.0_WP) then
         fraction=0.0_WP
      else
         n_inside=0
         do jj=1,samples_per_direction
            yq=ylo+(real(jj,WP)-0.5_WP)*(yhi-ylo)/real(samples_per_direction,WP)
            do ii=1,samples_per_direction
               xq=xlo+(real(ii,WP)-0.5_WP)*(xhi-xlo)/real(samples_per_direction,WP)
               if (((xq-xc)/xradius)**2+((yq-yc)/yradius)**2.le.1.0_WP) &
               &  n_inside=n_inside+1
            end do
         end do
         fraction=real(n_inside,WP)/real(samples_per_direction**2,WP)
      end if
   end function ellipse_cell_fraction

   ! Exact fraction of a cell covered by an axis-aligned rectangle with the
   ! given centre and half-widths (flat-ended stick cross-section).
   pure function rectangle_cell_fraction(xlo,xhi,ylo,yhi,xc,yc,xhalf,yhalf) result(fraction)
      real(WP), intent(in) :: xlo,xhi,ylo,yhi,xc,yc,xhalf,yhalf
      real(WP) :: fraction
      fraction=max(0.0_WP,min(xhi,xc+xhalf)-max(xlo,xc-xhalf))*&
      &        max(0.0_WP,min(yhi,yc+yhalf)-max(ylo,yc-yhalf))/((xhi-xlo)*(yhi-ylo))
   end function rectangle_cell_fraction

   ! Fraction of a cell covered by a 'tapered' stick: flat ends at |y-yc|=yhalf
   ! and a parabolic streamwise half-thickness from xhalf_max at the centre to
   ! xhalf_edge at the ends (pillow-shaped pocket, measured 2026-12-07).
   pure function tapered_cell_fraction(xlo,xhi,ylo,yhi,xc,yc,xhalf_max,xhalf_edge,yhalf,&
   &                                   samples_per_direction) result(fraction)
      real(WP), intent(in) :: xlo,xhi,ylo,yhi,xc,yc,xhalf_max,xhalf_edge,yhalf
      integer, intent(in) :: samples_per_direction
      real(WP) :: fraction,dx_near,dy_near,dx_far,dy_far,xq,yq
      integer :: ii,jj,n_inside
      dx_near=max(xlo-xc,0.0_WP,xc-xhi)
      dy_near=max(ylo-yc,0.0_WP,yc-yhi)
      dx_far=max(abs(xlo-xc),abs(xhi-xc))
      dy_far=max(abs(ylo-yc),abs(yhi-yc))
      ! The half-thickness decreases with |y-yc|, so the far corner decides full
      ! coverage and the near corner decides no coverage.
      if (dy_far.le.yhalf.and.dx_far.le.half(dy_far)) then
         fraction=1.0_WP
      else if (dy_near.ge.yhalf.or.dx_near.ge.half(dy_near)) then
         fraction=0.0_WP
      else
         n_inside=0
         do jj=1,samples_per_direction
            yq=ylo+(real(jj,WP)-0.5_WP)*(yhi-ylo)/real(samples_per_direction,WP)
            if (abs(yq-yc).gt.yhalf) cycle
            do ii=1,samples_per_direction
               xq=xlo+(real(ii,WP)-0.5_WP)*(xhi-xlo)/real(samples_per_direction,WP)
               if (abs(xq-xc).le.half(abs(yq-yc))) n_inside=n_inside+1
            end do
         end do
         fraction=real(n_inside,WP)/real(samples_per_direction**2,WP)
      end if
   contains
      pure real(WP) function half(d)
         real(WP), intent(in) :: d
         half=xhalf_edge+(xhalf_max-xhalf_edge)*(1.0_WP-min(d/yhalf,1.0_WP)**2)
      end function half
   end function tapered_cell_fraction

   ! Fraction of a cell covered by a superellipse |x/a|^p+|y/b|^p<=1 ('pinched'
   ! stick: full over most of its height, pinching to the seal at |y|=b).
   pure function superellipse_cell_fraction(xlo,xhi,ylo,yhi,xc,yc,xradius,yradius,&
   &                                        expo,samples_per_direction) result(fraction)
      real(WP), intent(in) :: xlo,xhi,ylo,yhi,xc,yc,xradius,yradius,expo
      integer, intent(in) :: samples_per_direction
      real(WP) :: fraction,dx_near,dy_near,dx_far,dy_far,xq,yq
      integer :: ii,jj,n_inside
      dx_near=max(xlo-xc,0.0_WP,xc-xhi)
      dy_near=max(ylo-yc,0.0_WP,yc-yhi)
      dx_far=max(abs(xlo-xc),abs(xhi-xc))
      dy_far=max(abs(ylo-yc),abs(yhi-yc))
      if ((dx_far/xradius)**expo+(dy_far/yradius)**expo.le.1.0_WP) then
         fraction=1.0_WP
      else if ((dx_near/xradius)**expo+(dy_near/yradius)**expo.ge.1.0_WP) then
         fraction=0.0_WP
      else
         n_inside=0
         do jj=1,samples_per_direction
            yq=ylo+(real(jj,WP)-0.5_WP)*(yhi-ylo)/real(samples_per_direction,WP)
            do ii=1,samples_per_direction
               xq=xlo+(real(ii,WP)-0.5_WP)*(xhi-xlo)/real(samples_per_direction,WP)
               if ((abs(xq-xc)/xradius)**expo+(abs(yq-yc)/yradius)**expo.le.1.0_WP) &
               &  n_inside=n_inside+1
            end do
         end do
         fraction=real(n_inside,WP)/real(samples_per_direction**2,WP)
      end if
   end function superellipse_cell_fraction

   ! Thickness scale of a streamwise ('flat_stacked_rods_x') stick at x: 1 over
   ! the body, falling linearly to 0 over the taper length at each end, where
   ! the stick flattens into the sheet.
   pure real(WP) function xstick_taper(x,xc,half_length,taper_length)
      real(WP), intent(in) :: x,xc,half_length,taper_length
      real(WP) :: d
      d=abs(x-xc)
      if (d.ge.half_length) then
         xstick_taper=0.0_WP
      else if (taper_length.le.0.0_WP.or.d.le.half_length-taper_length) then
         xstick_taper=1.0_WP
      else
         xstick_taper=(half_length-d)/taper_length
      end if
   end function xstick_taper

   ! Fraction of a 3D cell covered by a streamwise stick centred at (xc,yc,zc):
   ! y-z cross-section with half-thickness ay*taper(x)+pad (y) and half-width
   ! az+pad (z): a superellipse of exponent expo (2 = ellipse), a rectangle, or
   ! 'tapered' (parabolic half-thickness from ay at the centre to ay_edge at
   ! flat ends against the seals, both scaled by the taper).
   ! pad > 0 gives the outer surface of a mesh skin.  Cells cut by the taper
   ! are sampled at 8 x positions.
   pure function xstick_cell_fraction(xlo,xhi,ylo,yhi,zlo,zhi,xc,yc,zc,ay,ay_edge,az,&
   &                                  half_length,taper_length,pad,section,expo,&
   &                                  samples_per_direction) result(fraction)
      real(WP), intent(in) :: xlo,xhi,ylo,yhi,zlo,zhi,xc,yc,zc,ay,ay_edge,az
      real(WP), intent(in) :: half_length,taper_length,pad,expo
      character(len=*), intent(in) :: section
      integer, intent(in) :: samples_per_direction
      real(WP) :: fraction,xq,ry,ry_edge,taper,body_lo,body_hi
      integer :: ii,nxs
      fraction=0.0_WP
      if (xhi.le.xc-half_length-pad.or.xlo.ge.xc+half_length+pad) return
      if (abs(0.5_WP*(ylo+yhi)-yc)-0.5_WP*(yhi-ylo).ge.ay+pad) return
      if (abs(0.5_WP*(zlo+zhi)-zc)-0.5_WP*(zhi-zlo).ge.az+pad) return
      body_lo=xc-half_length+taper_length; body_hi=xc+half_length-taper_length
      nxs=8
      if (xlo.ge.body_lo.and.xhi.le.body_hi) nxs=1
      do ii=1,nxs
         xq=xlo+(real(ii,WP)-0.5_WP)*(xhi-xlo)/real(nxs,WP)
         if (abs(xq-xc).gt.half_length+pad) cycle
         taper=xstick_taper(xq,xc,half_length,taper_length)
         ry=ay*taper+pad; ry_edge=ay_edge*taper+pad
         if (ry.le.0.0_WP) cycle
         if (section.eq.'rectangle') then
            fraction=fraction+rectangle_cell_fraction(ylo,yhi,zlo,zhi,yc,zc,ry,az+pad)
         else if (section.eq.'tapered') then
            fraction=fraction+tapered_cell_fraction(ylo,yhi,zlo,zhi,yc,zc,ry,ry_edge,az+pad,&
            &        samples_per_direction)
         else
            fraction=fraction+superellipse_cell_fraction(ylo,yhi,zlo,zhi,yc,zc,ry,az+pad,&
            &        expo,samples_per_direction)
         end if
      end do
      fraction=fraction/real(nxs,WP)
   end function xstick_cell_fraction

   function left_of_domain(pg,i,j,k) result(isIn)
      use pgrid_class, only: pgrid
      class(pgrid), intent(in) :: pg
      integer, intent(in) :: i,j,k
      logical :: isIn
      isIn=(i.eq.pg%imin)
   end function left_of_domain

   function right_of_domain(pg,i,j,k) result(isIn)
      use pgrid_class, only: pgrid
      class(pgrid), intent(in) :: pg
      integer, intent(in) :: i,j,k
      logical :: isIn
      isIn=(i.eq.pg%imax+1)
   end function right_of_domain

   function bottom_of_domain(pg,i,j,k) result(isIn)
      use pgrid_class, only: pgrid
      class(pgrid), intent(in) :: pg
      integer, intent(in) :: i,j,k
      logical :: isIn
      isIn=(j.eq.pg%jmin)
   end function bottom_of_domain

   function top_of_domain(pg,i,j,k) result(isIn)
      use pgrid_class, only: pgrid
      class(pgrid), intent(in) :: pg
      integer, intent(in) :: i,j,k
      logical :: isIn
      isIn=(j.eq.pg%jmax+1)
   end function top_of_domain

   function back_of_domain(pg,i,j,k) result(isIn)
      use pgrid_class, only: pgrid
      class(pgrid), intent(in) :: pg
      integer, intent(in) :: i,j,k
      logical :: isIn
      isIn=(k.eq.pg%kmin)
   end function back_of_domain

   function front_of_domain(pg,i,j,k) result(isIn)
      use pgrid_class, only: pgrid
      class(pgrid), intent(in) :: pg
      integer, intent(in) :: i,j,k
      logical :: isIn
      isIn=(k.eq.pg%kmax+1)
   end function front_of_domain

   subroutine update_diagnostics
      use mpi_f08,  only: MPI_ALLREDUCE,MPI_SUM
      use parallel, only: MPI_REAL_WP
      integer :: i,j,k,ierr
      real(WP) :: my_pin,my_pout,my_ain,my_aout,ain,aout

      ! NGA2 integrates the boundary mass fluxes; the remaining pressure and
      ! flow diagnostics below define the thesis-specific reported quantities.
      call fs%get_mfr()
      ! Boundary conditions are stored in reverse insertion order: outflow first.
      mfr_out= fs%mfr(1)
      mfr_in =-fs%mfr(2)
      mfr_error=abs(mfr_in-mfr_out)/max(abs(mfr_in),tiny(1.0_WP))

      my_pin=0.0_WP; my_pout=0.0_WP
      my_ain=0.0_WP; my_aout=0.0_WP
      if (cfg%iproc.eq.1) then
         i=cfg%imin
         do k=cfg%kmin_,cfg%kmax_
            do j=cfg%jmin_,cfg%jmax_
               my_pin=my_pin+fs%P(i,j,k)*cfg%VF(i,j,k)*cfg%dy(j)*cfg%dz(k)
               my_ain=my_ain+cfg%VF(i,j,k)*cfg%dy(j)*cfg%dz(k)
            end do
         end do
      end if
      if (cfg%iproc.eq.cfg%npx) then
         i=cfg%imax
         do k=cfg%kmin_,cfg%kmax_
            do j=cfg%jmin_,cfg%jmax_
               my_pout=my_pout+fs%P(i,j,k)*cfg%VF(i,j,k)*cfg%dy(j)*cfg%dz(k)
               my_aout=my_aout+cfg%VF(i,j,k)*cfg%dy(j)*cfg%dz(k)
            end do
         end do
      end if
      call MPI_ALLREDUCE(my_pin ,p_in ,1,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
      call MPI_ALLREDUCE(my_pout,p_out,1,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
      call MPI_ALLREDUCE(my_ain ,ain  ,1,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
      call MPI_ALLREDUCE(my_aout,aout ,1,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
      p_in=p_in/max(ain,tiny(1.0_WP))
      p_out=p_out/max(aout,tiny(1.0_WP))
      delta_p=p_in-p_out
      call sample_pressure_plane(x_pressure_up,p_upstream)
      call sample_pressure_plane(x_pressure_down,p_downstream)
      porous_delta_p=p_upstream-p_downstream
      call sample_flow_bands()
      call sample_sheet_pressures()
      call sample_sheet_flow_bands()
   end subroutine update_diagnostics

   subroutine sample_sheet_pressures
      integer :: m

      if (n_pressure_sheets.eq.0) return
      do m=1,n_pressure_sheets
         call sample_pressure_plane(x_sheet_pressure_up(m),sheet_pressure_up(m))
         call sample_pressure_plane(x_sheet_pressure_down(m),sheet_pressure_down(m))
      end do
      sheet_delta_p=sheet_pressure_up-sheet_pressure_down
      sheet_delta_p_sum=sum(sheet_delta_p)
      stack_sample_delta_p=sheet_pressure_up(1)-sheet_pressure_down(n_pressure_sheets)
      if (abs(stack_sample_delta_p).gt.tiny(1.0_WP)) then
         sheet_delta_p_closure=abs(sheet_delta_p_sum-stack_sample_delta_p)/&
         &                     abs(stack_sample_delta_p)
      else
         sheet_delta_p_closure=0.0_WP
      end if
   end subroutine sample_sheet_pressures

   subroutine sample_sheet_flow_bands
      integer :: m

      if (n_pressure_sheets.eq.0) return
      do m=1,n_pressure_sheets
         call sample_flow_bands_at(x_sheet_pressure_down(m),sheet_band_mfr(:,m),&
         &  sheet_band_fraction(:,m),sheet_split_mfr_sum(m),&
         &  sheet_split_fraction_sum(m),sheet_flow_maldistribution(m))
      end do
   end subroutine sample_sheet_flow_bands

   subroutine initialize_flow_split
      use mpi_f08,  only: MPI_ALLREDUCE,MPI_MIN,MPI_MAX,MPI_SUM,MPI_INTEGER
      use parallel, only: MPI_REAL_WP
      integer :: i,j,k,l,ierr,my_plane_count,plane_count,iunit
      real(WP) :: my_ymin,my_ymax

      my_plane_count=0
      do i=cfg%imin_,cfg%imax_
         if (x_flow_split.ge.cfg%x(i).and.x_flow_split.lt.cfg%x(i+1)) &
         &  my_plane_count=my_plane_count+1
      end do
      call MPI_ALLREDUCE(my_plane_count,plane_count,1,MPI_INTEGER,MPI_SUM,cfg%comm,ierr)
      if (plane_count.eq.0) error stop 'Flow split plane lies outside the domain'

      my_ymin=huge(1.0_WP); my_ymax=-huge(1.0_WP)
      do k=cfg%kmin_,cfg%kmax_
         do j=cfg%jmin_,cfg%jmax_
            do i=cfg%imin_,cfg%imax_
               if (cfg%VF(i,j,k).gt.0.5_WP) then
                  my_ymin=min(my_ymin,cfg%y(j))
                  my_ymax=max(my_ymax,cfg%y(j+1))
               end if
            end do
         end do
      end do
      call MPI_ALLREDUCE(my_ymin,y_flow_min,1,MPI_REAL_WP,MPI_MIN,cfg%comm,ierr)
      call MPI_ALLREDUCE(my_ymax,y_flow_max,1,MPI_REAL_WP,MPI_MAX,cfg%comm,ierr)
      if (y_flow_max.le.y_flow_min) error stop 'Flow split found no open passage'
      allocate(y_band_edge(0:n_flow_bands))
      do l=0,n_flow_bands
         y_band_edge(l)=y_flow_min+real(l,WP)*(y_flow_max-y_flow_min)/&
         &              real(n_flow_bands,WP)
      end do
      if (cfg%amRoot) then
         open(newunit=iunit,file='monitor/flow_band_geometry.csv',status='replace',&
         &    action='write')
         write(iunit,'(a)') 'band,y_min,y_max,width'
         do l=1,n_flow_bands
            write(iunit,'(i0,3(",",es24.16))') l,y_band_edge(l-1),y_band_edge(l),&
            &  y_band_edge(l)-y_band_edge(l-1)
         end do
         close(iunit)
      end if
   end subroutine initialize_flow_split

   subroutine sample_flow_bands
      call sample_flow_bands_at(x_flow_split,band_mfr,band_fraction,&
      &  split_mfr_sum,split_fraction_sum,flow_maldistribution)
   end subroutine sample_flow_bands

   subroutine sample_flow_bands_at(x_target,sampled_mfr,sampled_fraction,&
   &                               mfr_sum,fraction_sum,maldistribution)
      use mpi_f08,  only: MPI_ALLREDUCE,MPI_SUM
      use parallel, only: MPI_REAL_WP
      integer :: i,j,k,l,ierr
      real(WP) :: mean_mfr,x_weight,u_sample,row_lo,row_hi,y_overlap
      real(WP), intent(in) :: x_target
      real(WP), dimension(:), intent(out) :: sampled_mfr,sampled_fraction
      real(WP), intent(out) :: mfr_sum,fraction_sum,maldistribution
      real(WP), dimension(size(sampled_mfr)) :: my_band_mfr

      my_band_mfr=0.0_WP
      do i=cfg%imin_,cfg%imax_
         if (x_target.ge.cfg%x(i).and.x_target.lt.cfg%x(i+1)) then
            x_weight=(x_target-cfg%x(i))/cfg%dx(i)
            do k=cfg%kmin_,cfg%kmax_
               do j=cfg%jmin_,cfg%jmax_
                  row_lo=max(cfg%y(j),y_flow_min)
                  row_hi=min(cfg%y(j+1),y_flow_max)
                  if (row_hi.le.row_lo) cycle
                  ! U is stored on staggered x faces.  Interpolate to the exact
                  ! requested physical plane rather than snapping to a grid face.
                  u_sample=(1.0_WP-x_weight)*fs%U(i,j,k)+&
                  &        x_weight*fs%U(i+1,j,k)
                  do l=1,n_flow_bands
                     y_overlap=max(0.0_WP,min(row_hi,y_band_edge(l))-&
                     &                    max(row_lo,y_band_edge(l-1)))
                     ! Split rows at physical band edges so coarse and fine grids
                     ! integrate identical band widths.  Do not multiply by VF:
                     ! the immersed-wall effect is already present in face U.
                     my_band_mfr(l)=my_band_mfr(l)+fs%rho*u_sample*y_overlap*cfg%dz(k)
                  end do
               end do
            end do
         end if
      end do
      call MPI_ALLREDUCE(my_band_mfr,sampled_mfr,n_flow_bands,&
      &                  MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
      mfr_sum=sum(sampled_mfr)
      if (abs(mfr_sum).gt.tiny(1.0_WP)) then
         sampled_fraction=sampled_mfr/mfr_sum
      else
         sampled_fraction=0.0_WP
      end if
      fraction_sum=sum(sampled_fraction)
      mean_mfr=mfr_sum/real(n_flow_bands,WP)
      if (abs(mean_mfr).gt.tiny(1.0_WP)) then
         maldistribution=sqrt(sum((sampled_mfr-mean_mfr)**2)/&
         &  real(n_flow_bands,WP))/abs(mean_mfr)
      else
         maldistribution=0.0_WP
      end if
   end subroutine sample_flow_bands_at

   subroutine sample_pressure_plane(x_target,p_avg)
      use mpi_f08,  only: MPI_ALLREDUCE,MPI_SUM
      use parallel, only: MPI_REAL_WP
      real(WP), intent(in) :: x_target
      real(WP), intent(out) :: p_avg
      integer :: i,j,k,ierr
      real(WP) :: my_p,my_a,area,x_weight,pv,vf

      my_p=0.0_WP; my_a=0.0_WP
      do i=cfg%imin_,cfg%imax_
         if (x_target.ge.cfg%xm(i).and.x_target.lt.cfg%xm(i+1)) then
            x_weight=(x_target-cfg%xm(i))/(cfg%xm(i+1)-cfg%xm(i))
            do k=cfg%kmin_,cfg%kmax_
               do j=cfg%jmin_,cfg%jmax_
                  pv=(1.0_WP-x_weight)*fs%P(i,j,k)*cfg%VF(i,j,k)+&
                  &  x_weight*fs%P(i+1,j,k)*cfg%VF(i+1,j,k)
                  vf=(1.0_WP-x_weight)*cfg%VF(i,j,k)+x_weight*cfg%VF(i+1,j,k)
                  my_p=my_p+pv*cfg%dy(j)*cfg%dz(k)
                  my_a=my_a+vf*cfg%dy(j)*cfg%dz(k)
               end do
            end do
         end if
      end do
      call MPI_ALLREDUCE(my_p,p_avg,1,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
      call MPI_ALLREDUCE(my_a,area ,1,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
      if (area.le.0.0_WP) error stop 'Pressure sample plane is outside the fluid domain'
      p_avg=p_avg/area
   end subroutine sample_pressure_plane

   !> Make the pressure right-hand side sum to zero over active cells.  The
   !> pressure operator is pure Neumann, so a solution exists only for a
   !> zero-sum RHS; round-off otherwise leaves an unsolvable residual floor
   !> for the iterative HYPRE solver.  (The FFT solver drops this mode itself.)
   subroutine remove_rhs_mean
      use mpi_f08,  only: MPI_ALLREDUCE,MPI_SUM
      use parallel, only: MPI_REAL_WP
      integer :: i,j,k,ierr
      real(WP) :: my_sum(2),total(2)

      my_sum=0.0_WP
      do k=cfg%kmin_,cfg%kmax_
         do j=cfg%jmin_,cfg%jmax_
            do i=cfg%imin_,cfg%imax_
               if (cfg%VF(i,j,k).gt.0.0_WP) my_sum=my_sum+[fs%psolv%rhs(i,j,k),1.0_WP]
            end do
         end do
      end do
      call MPI_ALLREDUCE(my_sum,total,2,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
      do k=cfg%kmin_,cfg%kmax_
         do j=cfg%jmin_,cfg%jmax_
            do i=cfg%imin_,cfg%imax_
               if (cfg%VF(i,j,k).gt.0.0_WP) fs%psolv%rhs(i,j,k)=fs%psolv%rhs(i,j,k)-total(1)/total(2)
            end do
         end do
      end do
   end subroutine remove_rhs_mean

   subroutine simulation_init
      use param, only: param_exists,param_read
      implicit none

      allocate(resU(cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      allocate(resV(cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      allocate(resW(cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      allocate(Ui  (cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      allocate(Vi  (cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      allocate(Wi  (cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      allocate(chi_p(cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      allocate(chi_mesh(cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      allocate(speed_mag(cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_,cfg%kmino_:cfg%kmaxo_))
      time=timetracker(amRoot=cfg%amRoot)
      call param_read('Max timestep size',time%dtmax)
      call param_read('Max cfl number',time%cflmax)
      call param_read('Max time',time%tmax)
      time%dt=time%dtmax
      time%itmax=2

      ! Build the NGA2 flow solver, then layer the SRP porous geometry and
      ! application diagnostics onto the generic incompressible-flow objects.
      create_flow_solver: block
         use incomp_class, only: bcond,dirichlet,clipped_neumann,slip
         use pressure_solver_factory, only: pressure_solver_init
         use messager,     only: log
         use mpi_f08,      only: MPI_ALLREDUCE,MPI_INTEGER,MPI_SUM
         use parallel,     only: MPI_REAL_WP
         type(bcond), pointer :: inflow
         integer :: i,j,k,l,m,n,n_rods,n_sheets,ierr,iunit
         integer :: rod_fraction_samples
         real(WP) :: visc,Uin,alpha,x_start,x_end
         real(WP) :: rod_diameter,rod_thickness,rod_span,rod_y,sheet_x,cell_fraction
         real(WP) :: inner_fraction,outer_fraction,mesh_thickness,vf_open
         real(WP) :: mesh_linear_resistance,mesh_quadratic_resistance,mesh_layer_thickness
         real(WP) :: my_porous_area,porous_area
         integer :: mesh_layer_cells
         real(WP) :: sheet_spacing,stack_center_x,sheet_pressure_offset
         real(WP) :: default_sheet_pressure_offset,nominal_rod_area,max_area_error
         real(WP), dimension(:,:), allocatable :: my_rod_area,rod_area,rod_nominal
         real(WP) :: rod_pitch,Ly
         logical :: staggered_sheets,stagger_sheet,flat_stack
         real(WP) :: rod_xc,rod_yc,rod_ax,rod_ay
         integer, dimension(:,:), allocatable :: my_partial_cells,partial_cells
         character(len=32) :: porous_geometry,lateral_boundary,rod_cross_section
         real(WP) :: rod_edge_thickness,rod_pinch_exponent
         real(WP) :: rod_length,rod_taper_length,rod_zc,rod_expo,nominal_volume
         character(len=160) :: message

         fs=incomp(cfg=cfg,name='SRP open channel')
         call param_read('Density',fs%rho)
         call param_read('Dynamic viscosity',visc); fs%visc=visc
         call param_read('Porous permeability',alpha)
         call param_read('Porous geometry',porous_geometry,default='slab')
         call param_read('Porous slab start',x_start)
         call param_read('Porous slab end',x_end)
         forchheimer_coeff=0.0_WP
         if (param_exists('Forchheimer coefficient')) &
         &  call param_read('Forchheimer coefficient',forchheimer_coeff)
         call param_read('Pressure sample upstream',x_pressure_up)
         call param_read('Pressure sample downstream',x_pressure_down)
         call param_read('Flow split bands',n_flow_bands,default=1)
         call param_read('Flow split plane',x_flow_split,default=x_pressure_down)
         n_pressure_sheets=0
         if (alpha.le.0.0_WP) error stop 'Porous permeability must be positive'
         if (forchheimer_coeff.lt.0.0_WP) error stop 'Forchheimer coefficient must be nonnegative'
         if (x_end.lt.x_start) error stop 'Porous slab end must not precede its start'
         if (n_flow_bands.lt.1) error stop 'Flow split bands must be positive'
         ! Store the linear coefficient once; the velocity-dependent inertial
         ! contribution is evaluated on every staggered face during time stepping.
         darcy_coeff=visc/alpha
         mesh_layer_cells=0
         call param_read('Mesh layer cells',mesh_layer_cells,default=0)
         ! A fixed physical thickness keeps the modelled skin identical on every
         ! grid; 'Mesh layer cells' (thickness scaling with the grid) is kept
         ! for historical inputs.
         mesh_layer_thickness=0.0_WP
         if (param_exists('Mesh layer thickness')) &
         &  call param_read('Mesh layer thickness',mesh_layer_thickness)
         if (mesh_layer_thickness.lt.0.0_WP) error stop 'Mesh layer thickness must be nonnegative'
         if (mesh_layer_thickness.gt.0.0_WP.and.mesh_layer_cells.gt.0) &
         &  error stop 'Set either Mesh layer thickness or Mesh layer cells, not both'
         mesh_thickness=0.0_WP
         mesh_linear_resistance=0.0_WP
         mesh_quadratic_resistance=0.0_WP
         if (param_exists('Mesh linear resistance')) &
         &  call param_read('Mesh linear resistance',mesh_linear_resistance)
         if (param_exists('Mesh quadratic resistance')) &
         &  call param_read('Mesh quadratic resistance',mesh_quadratic_resistance)
         if (mesh_layer_cells.lt.0) error stop 'Mesh layer cells must be nonnegative'
         if (mesh_linear_resistance.lt.0.0_WP.or.mesh_quadratic_resistance.lt.0.0_WP) &
         &  error stop 'Mesh resistance coefficients must be nonnegative'
         mesh_darcy_coeff=0.0_WP; mesh_forchheimer_coeff=0.0_WP
         call param_read('Lateral boundary',lateral_boundary,default='wall')
         if (trim(lateral_boundary).eq.'slip') then
            call fs%add_bcond(name='bottom_slip',type=slip,&
            &  locator=bottom_of_domain,face='y',dir=-1,canCorrect=.false.)
            call fs%add_bcond(name='top_slip',type=slip,&
            &  locator=top_of_domain,face='y',dir=+1,canCorrect=.false.)
            call fs%add_bcond(name='back_slip',type=slip,&
            &  locator=back_of_domain,face='z',dir=-1,canCorrect=.false.)
            call fs%add_bcond(name='front_slip',type=slip,&
            &  locator=front_of_domain,face='z',dir=+1,canCorrect=.false.)
         else if (trim(lateral_boundary).ne.'wall'.and.trim(lateral_boundary).ne.'periodic') then
            error stop 'Lateral boundary must be wall, slip or periodic'
         end if
         call fs%add_bcond(name='inflow', type=dirichlet,&
         &                 locator=left_of_domain,face='x',dir=-1,canCorrect=.false.)
         call fs%add_bcond(name='outflow',type=clipped_neumann,&
         &                 locator=right_of_domain,face='x',dir=+1,canCorrect=.true.)

         call pressure_solver_init(ps,cfg)
         vs=ddadi(cfg=cfg,name='Velocity',nst=7)
         call fs%setup(pressure_solver=ps,implicit_solver=vs)

         call param_read('Inlet velocity',Uin)
         ! chi_p is the cell-centered porous volume fraction used to localize
         ! resistance.  It is distinct from cfg%VF, the fluid fraction of walls.
         chi_p=0.0_WP
         chi_mesh=0.0_WP
         select case (trim(porous_geometry))
         case ('slab')
            do k=cfg%kmino_,cfg%kmaxo_
               do j=cfg%jmino_,cfg%jmaxo_
                  do i=cfg%imino_,cfg%imaxo_
                     if (cfg%xm(i).ge.x_start.and.cfg%xm(i).lt.x_end.and.&
                     &   cfg%VF(i,j,k).gt.0.5_WP) chi_p(i,j,k)=1.0_WP
                  end do
               end do
            end do
         case ('aligned_rods_z','stacked_aligned_rods_z','flat_stacked_rods_z')
            ! flat_stacked_rods_z: sheets lie parallel to the flow, stacked in y
            ! (centred on y=0, Sheet spacing apart); each sheet's sticks sit
            ! along x with Rod diameter along x and Rod thickness along y.
            flat_stack=trim(porous_geometry).eq.'flat_stacked_rods_z'
            call param_read('Rod count',n_rods)
            call param_read('Rod diameter',rod_diameter)
            call param_read('Rod thickness',rod_thickness,default=rod_diameter)
            call param_read('Rod fraction samples per direction',rod_fraction_samples,default=64)
            ! ellipse (default, historical) or rectangle: a flat-ended stick of
            ! the same thickness at every height, for testing tip-flow effects.
            call param_read('Rod cross section',rod_cross_section,default='ellipse')
            if (trim(rod_cross_section).ne.'ellipse'.and.trim(rod_cross_section).ne.'rectangle'.and.&
            &   trim(rod_cross_section).ne.'tapered'.and.trim(rod_cross_section).ne.'pinched') &
            &  error stop 'Rod cross section must be ellipse, rectangle, tapered or pinched'
            ! pinched: superellipse exponent (2 = ellipse; larger = fuller body
            ! with a shorter pinch to the seal).
            call param_read('Rod pinch exponent',rod_pinch_exponent,default=2.0_WP)
            if (rod_pinch_exponent.lt.1.0_WP) error stop 'Rod pinch exponent must be at least 1'
            ! tapered: Rod thickness is the centre (maximum) thickness and Rod
            ! edge thickness the thickness at the flat ends next to the seals.
            call param_read('Rod edge thickness',rod_edge_thickness,default=rod_thickness)
            if (rod_edge_thickness.le.0.0_WP.or.rod_edge_thickness.gt.rod_thickness) &
            &  error stop 'Rod edge thickness must be in (0, Rod thickness]'
            call param_read('Rod center span',rod_span)
            if (trim(porous_geometry).eq.'aligned_rods_z') then
               call param_read('Rod sheet x',stack_center_x)
               n_sheets=1
               sheet_spacing=0.0_WP
            else
               call param_read('Sheet count',n_sheets)
               call param_read('Sheet spacing',sheet_spacing)
               call param_read('Stack center x',stack_center_x)
            end if
            if (n_rods.lt.1) error stop 'Rod count must be positive'
            if (n_sheets.lt.1) error stop 'Sheet count must be positive'
            if (rod_diameter.le.0.0_WP) error stop 'Rod diameter must be positive'
            if (rod_thickness.le.0.0_WP) error stop 'Rod thickness must be positive'
            if (rod_fraction_samples.lt.1) &
            &  error stop 'Rod fraction samples per direction must be positive'
            if (rod_span.lt.0.0_WP) error stop 'Rod center span must be nonnegative'
            if (sheet_spacing.lt.0.0_WP) error stop 'Sheet spacing must be nonnegative'
            ! Staggered stacks shift every even-numbered sheet by half the rod
            ! pitch in y.  With slip y boundaries and Ly equal to n_rods
            ! pitches, the shifted pattern tiles the cross-section: a half rod
            ! is centred on each boundary (mirror symmetry) and the seals sit
            ! behind the rods of the neighbouring sheets.
            call param_read('Staggered sheets',staggered_sheets,default=.false.)
            rod_pitch=0.0_WP
            if (n_rods.gt.1) rod_pitch=rod_span/real(n_rods-1,WP)
            if (flat_stack) then
               ! Even sheets of a staggered flat stack shift half a pitch in x.
               call param_read('Ly',Ly)
               if (staggered_sheets.and.(n_sheets.lt.2.or.n_rods.lt.2)) &
               &  error stop 'Staggered flat sheets require at least two sheets and two rods'
               if (0.5_WP*real(n_sheets-1,WP)*sheet_spacing+0.5_WP*rod_thickness.gt.0.5_WP*Ly) &
               &  error stop 'Flat stack extends beyond the channel in y'
            else if (staggered_sheets) then
               call param_read('Ly',Ly)
               if (trim(porous_geometry).ne.'stacked_aligned_rods_z'.or.n_sheets.lt.2) &
               &  error stop 'Staggered sheets require stacked_aligned_rods_z with at least two sheets'
               if (trim(lateral_boundary).ne.'slip') &
               &  error stop 'Staggered sheets require Lateral boundary : slip'
               if (n_rods.lt.2) error stop 'Staggered sheets require at least two rods'
               if (abs(Ly-real(n_rods,WP)*rod_pitch).gt.1.0e-9_WP*Ly) &
               &  error stop 'Staggered sheets require Ly equal to Rod count times the rod pitch'
            end if
            if (mesh_layer_thickness.gt.0.0_WP) then
               mesh_thickness=mesh_layer_thickness
            else
               mesh_thickness=real(mesh_layer_cells,WP)*minval(cfg%dx(cfg%imin_:cfg%imax_))
               mesh_thickness=min(mesh_thickness,&
               &  real(mesh_layer_cells,WP)*minval(cfg%dy(cfg%jmin_:cfg%jmax_)))
            end if
            if (mesh_thickness.gt.0.0_WP) then
               ! These are integrated coefficients for one traversal of the
               ! represented mesh skin.  Normal flow through a closed annulus
               ! traverses its upstream and downstream sides separately.
               mesh_darcy_coeff=mesh_linear_resistance/mesh_thickness
               mesh_forchheimer_coeff=mesh_quadratic_resistance/mesh_thickness
            end if
            if (n_sheets.gt.1) then
               default_sheet_pressure_offset=0.5_WP*sheet_spacing
            else
               default_sheet_pressure_offset=rod_thickness
            end if
            call param_read('Sheet pressure offset',sheet_pressure_offset,&
            &               default=default_sheet_pressure_offset)
            if (sheet_pressure_offset.le.0.0_WP) &
            &  error stop 'Sheet pressure offset must be positive'
            if (n_sheets.gt.1.and.2.0_WP*sheet_pressure_offset.gt.sheet_spacing) &
            &  error stop 'Sheet pressure sample regions must not overlap'
            ! Flat sheets share one x range, so per-sheet x planes do not
            ! separate them; the upstream/downstream samples give the drop.
            if (.not.flat_stack) then
               n_pressure_sheets=n_sheets
               allocate(x_sheet_pressure_up(n_sheets),x_sheet_pressure_down(n_sheets))
               allocate(sheet_pressure_up(n_sheets),sheet_pressure_down(n_sheets),&
               &        sheet_delta_p(n_sheets))
            end if
            ! Rod 0 exists only in staggered sheets (the half rod on the lower
            ! boundary); there rods 0 and n_rods are the two boundary halves.
            allocate(my_rod_area(0:n_rods,n_sheets),rod_area(0:n_rods,n_sheets))
            allocate(my_partial_cells(0:n_rods,n_sheets),partial_cells(0:n_rods,n_sheets))
            my_rod_area=0.0_WP; my_partial_cells=0
            ! Each rod is z-directed.  Its x-y cross-section is an ellipse with
            ! streamwise thickness along x and the historical diameter along y.
            ! Omitting Rod thickness makes the two axes equal and exactly
            ! preserves the historical circular input behavior.
            do m=1,n_sheets
               if (n_sheets.eq.1) then
                  sheet_x=stack_center_x
               else
                  sheet_x=stack_center_x+(real(m-1,WP)-&
                  &       0.5_WP*real(n_sheets-1,WP))*sheet_spacing
               end if
               if (.not.flat_stack) then
                  x_sheet_pressure_up(m)=sheet_x-sheet_pressure_offset
                  x_sheet_pressure_down(m)=sheet_x+sheet_pressure_offset
               end if
               stagger_sheet=staggered_sheets.and.mod(m,2).eq.0
               do l=0,n_rods
                  if (l.eq.0.and.(flat_stack.or..not.stagger_sheet)) cycle
                  if (flat_stack) then
                     rod_y=0.0_WP
                  else if (stagger_sheet) then
                     rod_y=-0.5_WP*rod_span+(real(l,WP)-0.5_WP)*rod_pitch
                  else if (n_rods.eq.1) then
                     rod_y=0.0_WP
                  else
                     rod_y=-0.5_WP*rod_span+real(l-1,WP)*rod_span/real(n_rods-1,WP)
                  end if
                  ! Ellipse/rectangle centre and semi-axes (x, y).
                  if (flat_stack) then
                     rod_xc=stack_center_x-0.5_WP*rod_span+real(l-1,WP)*rod_pitch
                     if (stagger_sheet) rod_xc=rod_xc+0.5_WP*rod_pitch
                     rod_yc=(real(m-1,WP)-0.5_WP*real(n_sheets-1,WP))*sheet_spacing
                     rod_ax=0.5_WP*rod_diameter; rod_ay=0.5_WP*rod_thickness
                  else
                     rod_xc=sheet_x; rod_yc=rod_y
                     rod_ax=0.5_WP*rod_thickness; rod_ay=0.5_WP*rod_diameter
                  end if
                  do j=cfg%jmino_,cfg%jmaxo_
                     do i=cfg%imino_,cfg%imaxo_
                        if (trim(rod_cross_section).eq.'rectangle') then
                           cell_fraction=rectangle_cell_fraction(cfg%x(i),cfg%x(i+1),&
                           &  cfg%y(j),cfg%y(j+1),rod_xc,rod_yc,rod_ax,rod_ay)
                        else if (trim(rod_cross_section).eq.'tapered'.and.flat_stack) then
                           ! Flat sheet: thickness along y, flat ends along x
                           ! (the function's axes swapped).
                           cell_fraction=tapered_cell_fraction(cfg%y(j),cfg%y(j+1),&
                           &  cfg%x(i),cfg%x(i+1),rod_yc,rod_xc,rod_ay,&
                           &  0.5_WP*rod_edge_thickness,rod_ax,rod_fraction_samples)
                        else if (trim(rod_cross_section).eq.'tapered') then
                           cell_fraction=tapered_cell_fraction(cfg%x(i),cfg%x(i+1),&
                           &  cfg%y(j),cfg%y(j+1),sheet_x,rod_y,0.5_WP*rod_thickness,&
                           &  0.5_WP*rod_edge_thickness,0.5_WP*rod_diameter,rod_fraction_samples)
                        else if (trim(rod_cross_section).eq.'pinched') then
                           cell_fraction=superellipse_cell_fraction(cfg%x(i),cfg%x(i+1),&
                           &  cfg%y(j),cfg%y(j+1),rod_xc,rod_yc,rod_ax,rod_ay,&
                           &  rod_pinch_exponent,rod_fraction_samples)
                        else
                           cell_fraction=ellipse_cell_fraction(cfg%x(i),cfg%x(i+1),&
                           &  cfg%y(j),cfg%y(j+1),rod_xc,rod_yc,rod_ax,rod_ay,&
                           &  rod_fraction_samples)
                        end if
                        inner_fraction=cell_fraction
                        outer_fraction=inner_fraction
                        if (mesh_thickness.gt.0.0_WP) then
                           if (trim(rod_cross_section).eq.'rectangle') then
                              outer_fraction=rectangle_cell_fraction(cfg%x(i),cfg%x(i+1),&
                              &  cfg%y(j),cfg%y(j+1),rod_xc,rod_yc,&
                              &  rod_ax+mesh_thickness,rod_ay+mesh_thickness)
                           else if (trim(rod_cross_section).eq.'tapered'.and.flat_stack) then
                              outer_fraction=tapered_cell_fraction(cfg%y(j),cfg%y(j+1),&
                              &  cfg%x(i),cfg%x(i+1),rod_yc,rod_xc,rod_ay+mesh_thickness,&
                              &  0.5_WP*rod_edge_thickness+mesh_thickness,&
                              &  rod_ax+mesh_thickness,rod_fraction_samples)
                           else if (trim(rod_cross_section).eq.'tapered') then
                              outer_fraction=tapered_cell_fraction(cfg%x(i),cfg%x(i+1),&
                              &  cfg%y(j),cfg%y(j+1),sheet_x,rod_y,&
                              &  0.5_WP*rod_thickness+mesh_thickness,&
                              &  0.5_WP*rod_edge_thickness+mesh_thickness,&
                              &  0.5_WP*rod_diameter+mesh_thickness,rod_fraction_samples)
                           else if (trim(rod_cross_section).eq.'pinched') then
                              outer_fraction=superellipse_cell_fraction(cfg%x(i),cfg%x(i+1),&
                              &  cfg%y(j),cfg%y(j+1),rod_xc,rod_yc,&
                              &  rod_ax+mesh_thickness,rod_ay+mesh_thickness,rod_pinch_exponent,&
                              &  rod_fraction_samples)
                           else
                              outer_fraction=ellipse_cell_fraction(&
                              &  cfg%x(i),cfg%x(i+1),cfg%y(j),cfg%y(j+1),rod_xc,rod_yc,&
                              &  rod_ax+mesh_thickness,rod_ay+mesh_thickness,rod_fraction_samples)
                           end if
                        end if
                        if (i.ge.cfg%imin_.and.i.le.cfg%imax_.and.&
                        &   j.ge.cfg%jmin_.and.j.le.cfg%jmax_.and.cfg%kproc.eq.1) then
                           my_rod_area(l,m)=my_rod_area(l,m)+cell_fraction*&
                           &                    cfg%dx(i)*cfg%dy(j)
                           if (cell_fraction.gt.0.0_WP.and.cell_fraction.lt.1.0_WP) &
                           &  my_partial_cells(l,m)=my_partial_cells(l,m)+1
                        end if
                        ! Keep annulus-only cells: they have zero bead fraction
                        ! but a positive outer mesh fraction.
                        if (outer_fraction.le.0.0_WP) cycle
                        do k=cfg%kmino_,cfg%kmaxo_
                           ! Cut cells at immersed walls also carry resistance;
                           ! otherwise a wall-stick junction becomes an open
                           ! slot.  The fractions are of the whole cell, so
                           ! divide by VF to weight the open part.  VF=1
                           ! cells are unchanged.
                           vf_open=max(cfg%VF(i,j,k),epsilon(1.0_WP))
                           chi_p(i,j,k)=max(chi_p(i,j,k),&
                           &  min(1.0_WP,inner_fraction/vf_open))
                           chi_mesh(i,j,k)=max(chi_mesh(i,j,k),&
                           &  min(1.0_WP,outer_fraction/vf_open)-&
                           &  min(1.0_WP,inner_fraction/vf_open))
                        end do
                     end do
                  end do
               end do
            end do
            ! Neighbouring sticks are combined with max(), so a cut cell can
            ! receive bead fraction from one stick and skin fraction from
            ! another.  Keep the total resistive fraction of a cell at most 1;
            ! the bead takes precedence.
            chi_mesh=min(chi_mesh,1.0_WP-chi_p)
            call MPI_ALLREDUCE(my_rod_area,rod_area,(n_rods+1)*n_sheets,&
            &  MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
            call MPI_ALLREDUCE(my_partial_cells,partial_cells,(n_rods+1)*n_sheets,&
            &  MPI_INTEGER,MPI_SUM,cfg%comm,ierr)
            if (trim(rod_cross_section).eq.'rectangle') then
               nominal_rod_area=rod_thickness*rod_diameter
            else if (trim(rod_cross_section).eq.'pinched') then
               ! Superellipse area 4ab Gamma(1+1/p)^2/Gamma(1+2/p).
               nominal_rod_area=rod_thickness*rod_diameter*&
               &  gamma(1.0_WP+1.0_WP/rod_pinch_exponent)**2/gamma(1.0_WP+2.0_WP/rod_pinch_exponent)
            else if (trim(rod_cross_section).eq.'tapered') then
               ! Integral of the parabolic thickness over the stick height.
               nominal_rod_area=rod_diameter*(rod_edge_thickness+&
               &  2.0_WP/3.0_WP*(rod_thickness-rod_edge_thickness))
            else
               nominal_rod_area=acos(-1.0_WP)*(0.5_WP*rod_thickness)*&
               &                              (0.5_WP*rod_diameter)
            end if
            ! Expected area of each rod inside the domain: boundary halves of
            ! staggered sheets carry half; rod 0 of other sheets does not exist.
            allocate(rod_nominal(0:n_rods,n_sheets))
            rod_nominal=nominal_rod_area; rod_nominal(0,:)=0.0_WP
            if (staggered_sheets.and..not.flat_stack) then
               rod_nominal(0,2:n_sheets:2)=0.5_WP*nominal_rod_area
               rod_nominal(n_rods,2:n_sheets:2)=0.5_WP*nominal_rod_area
            end if
            max_area_error=maxval(abs(100.0_WP*(rod_area/max(rod_nominal,tiny(1.0_WP))-1.0_WP)),&
            &                     mask=rod_nominal.gt.0.0_WP)
            write(message,'("Porous mask audit: maximum rod-area error = ",es12.5," percent")') &
            &  max_area_error
            call log(trim(message))
            if (cfg%amRoot) then
               open(newunit=iunit,file='monitor/geometry_audit.csv',status='replace',&
               &    action='write')
               write(iunit,'(a)') 'sheet,rod,nominal_area,represented_area,error_percent,partial_cells'
               do m=1,n_sheets
                  do l=0,n_rods
                     if (rod_nominal(l,m).le.0.0_WP) cycle
                     write(iunit,'(i0,",",i0,3(",",es24.16),",",i0)') m,l,&
                     &  rod_nominal(l,m),rod_area(l,m),&
                     &  100.0_WP*(rod_area(l,m)/rod_nominal(l,m)-1.0_WP),&
                     &  partial_cells(l,m)
                  end do
               end do
               close(iunit)
            end if
            ! The audit above measures the analytic sticks.  Walls can remove
            ! part of that area (solid cells carry no resistance), so also
            ! report the area that actually carries porous resistance in one
            ! z plane (the one through z=0): chi_p weighted by the fluid fraction.
            my_porous_area=0.0_WP
            do k=cfg%kmin_,cfg%kmax_
               if (cfg%z(k).gt.0.0_WP.or.cfg%z(k+1).le.0.0_WP) cycle
               do j=cfg%jmin_,cfg%jmax_
                  do i=cfg%imin_,cfg%imax_
                     my_porous_area=my_porous_area+chi_p(i,j,k)*cfg%VF(i,j,k)*cfg%dx(i)*cfg%dy(j)
                  end do
               end do
            end do
            call MPI_ALLREDUCE(my_porous_area,porous_area,1,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
            write(message,'("Porous mask audit: effective porous area = ",es12.5," of nominal ",es12.5)') &
            &  porous_area,real(n_rods*n_sheets,WP)*nominal_rod_area
            call log(trim(message))
            if (cfg%amRoot) then
               open(newunit=iunit,file='monitor/porous_area_audit.csv',status='replace',&
               &    action='write')
               write(iunit,'(a)') 'nominal_area,mask_area,effective_area,mesh_thickness'
               write(iunit,'(es24.16,3(",",es24.16))') real(n_rods*n_sheets,WP)*nominal_rod_area,&
               &  sum(rod_area),porous_area,mesh_thickness
               close(iunit)
            end if
            deallocate(my_rod_area,rod_area,rod_nominal,my_partial_cells,partial_cells)
         case ('flat_stacked_rods_x')
            ! Streamwise sticks (2026-12-14): flat sheets parallel to the flow,
            ! stacked in y (centred on y=0, Sheet spacing apart); each sheet has
            ! Rod count sticks side by side in z (Rod center span apart), each
            ! running along x for Rod length around Stack center x.  The y-z
            ! cross-section is Rod thickness (y) by Rod diameter (z); the
            ! thickness falls linearly to zero over Rod taper length at both
            ! ends, so each stick flattens into its sheet.  geometry.f90 adds
            ! the solid sheet between and beyond the sticks.
            call param_read('Rod count',n_rods)
            call param_read('Rod diameter',rod_diameter)
            call param_read('Rod thickness',rod_thickness)
            call param_read('Rod length',rod_length)
            call param_read('Rod taper length',rod_taper_length,default=0.0_WP)
            call param_read('Rod center span',rod_span,default=0.0_WP)
            call param_read('Sheet count',n_sheets)
            call param_read('Sheet spacing',sheet_spacing)
            call param_read('Stack center x',stack_center_x)
            call param_read('Rod fraction samples per direction',rod_fraction_samples,default=16)
            call param_read('Rod cross section',rod_cross_section,default='ellipse')
            call param_read('Rod pinch exponent',rod_pinch_exponent,default=2.0_WP)
            call param_read('Rod edge thickness',rod_edge_thickness,default=rod_thickness)
            call param_read('Staggered sheets',staggered_sheets,default=.false.)
            if (staggered_sheets) error stop 'Streamwise sticks do not support staggered sheets'
            select case (trim(rod_cross_section))
            case ('ellipse'); rod_expo=2.0_WP
            case ('pinched'); rod_expo=rod_pinch_exponent
            case ('rectangle','tapered'); rod_expo=0.0_WP
            case default; error stop 'Streamwise sticks support ellipse, pinched, rectangle or tapered'
            end select
            if (rod_edge_thickness.le.0.0_WP.or.rod_edge_thickness.gt.rod_thickness) &
            &  error stop 'Rod edge thickness must be in (0, Rod thickness]'
            if (n_rods.lt.1.or.n_sheets.lt.1) error stop 'Rod count and Sheet count must be positive'
            if (rod_diameter.le.0.0_WP.or.rod_thickness.le.0.0_WP.or.rod_length.le.0.0_WP) &
            &  error stop 'Rod diameter, thickness and length must be positive'
            if (rod_taper_length.lt.0.0_WP.or.2.0_WP*rod_taper_length.gt.rod_length) &
            &  error stop 'Rod taper length must be in [0, Rod length/2]'
            if (rod_expo.gt.0.0_WP.and.rod_expo.lt.1.0_WP) error stop 'Rod pinch exponent must be at least 1'
            if (rod_fraction_samples.lt.1) error stop 'Rod fraction samples per direction must be positive'
            rod_pitch=0.0_WP
            if (n_rods.gt.1) rod_pitch=rod_span/real(n_rods-1,WP)
            if (mesh_layer_thickness.gt.0.0_WP) then
               mesh_thickness=mesh_layer_thickness
            else
               mesh_thickness=real(mesh_layer_cells,WP)*minval(cfg%dy(cfg%jmin_:cfg%jmax_))
            end if
            if (mesh_thickness.gt.0.0_WP) then
               mesh_darcy_coeff=mesh_linear_resistance/mesh_thickness
               mesh_forchheimer_coeff=mesh_quadratic_resistance/mesh_thickness
            end if
            allocate(my_rod_area(0:n_rods,n_sheets),rod_area(0:n_rods,n_sheets))
            allocate(my_partial_cells(0:n_rods,n_sheets),partial_cells(0:n_rods,n_sheets))
            my_rod_area=0.0_WP; my_partial_cells=0
            do m=1,n_sheets
               rod_yc=(real(m-1,WP)-0.5_WP*real(n_sheets-1,WP))*sheet_spacing
               do l=1,n_rods
                  rod_zc=-0.5_WP*rod_span+real(l-1,WP)*rod_pitch
                  do k=cfg%kmino_,cfg%kmaxo_
                     do j=cfg%jmino_,cfg%jmaxo_
                        do i=cfg%imino_,cfg%imaxo_
                           inner_fraction=xstick_cell_fraction(cfg%x(i),cfg%x(i+1),cfg%y(j),cfg%y(j+1),&
                           &  cfg%z(k),cfg%z(k+1),stack_center_x,rod_yc,rod_zc,0.5_WP*rod_thickness,&
                           &  0.5_WP*rod_edge_thickness,0.5_WP*rod_diameter,0.5_WP*rod_length,&
                           &  rod_taper_length,0.0_WP,trim(rod_cross_section),rod_expo,rod_fraction_samples)
                           outer_fraction=inner_fraction
                           if (mesh_thickness.gt.0.0_WP) outer_fraction=xstick_cell_fraction(&
                           &  cfg%x(i),cfg%x(i+1),cfg%y(j),cfg%y(j+1),cfg%z(k),cfg%z(k+1),&
                           &  stack_center_x,rod_yc,rod_zc,0.5_WP*rod_thickness,&
                           &  0.5_WP*rod_edge_thickness,0.5_WP*rod_diameter,&
                           &  0.5_WP*rod_length,rod_taper_length,mesh_thickness,&
                           &  trim(rod_cross_section),rod_expo,rod_fraction_samples)
                           if (i.ge.cfg%imin_.and.i.le.cfg%imax_.and.j.ge.cfg%jmin_.and.&
                           &   j.le.cfg%jmax_.and.k.ge.cfg%kmin_.and.k.le.cfg%kmax_) then
                              my_rod_area(l,m)=my_rod_area(l,m)+inner_fraction*cfg%dx(i)*cfg%dy(j)*cfg%dz(k)
                              if (inner_fraction.gt.0.0_WP.and.inner_fraction.lt.1.0_WP) &
                              &  my_partial_cells(l,m)=my_partial_cells(l,m)+1
                           end if
                           if (outer_fraction.le.0.0_WP) cycle
                           vf_open=max(cfg%VF(i,j,k),epsilon(1.0_WP))
                           chi_p(i,j,k)=max(chi_p(i,j,k),min(1.0_WP,inner_fraction/vf_open))
                           chi_mesh(i,j,k)=max(chi_mesh(i,j,k),&
                           &  min(1.0_WP,outer_fraction/vf_open)-min(1.0_WP,inner_fraction/vf_open))
                        end do
                     end do
                  end do
               end do
            end do
            chi_mesh=min(chi_mesh,1.0_WP-chi_p)
            call MPI_ALLREDUCE(my_rod_area,rod_area,(n_rods+1)*n_sheets,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
            call MPI_ALLREDUCE(my_partial_cells,partial_cells,(n_rods+1)*n_sheets,MPI_INTEGER,MPI_SUM,cfg%comm,ierr)
            ! Nominal stick volume: cross-section area times (length - taper),
            ! since each linear taper holds half a full-section length.
            if (trim(rod_cross_section).eq.'tapered') then
               nominal_rod_area=rod_diameter*(rod_edge_thickness+&
               &  2.0_WP/3.0_WP*(rod_thickness-rod_edge_thickness))
            else if (rod_expo.eq.0.0_WP) then
               nominal_rod_area=rod_thickness*rod_diameter
            else
               nominal_rod_area=rod_thickness*rod_diameter*&
               &  gamma(1.0_WP+1.0_WP/rod_expo)**2/gamma(1.0_WP+2.0_WP/rod_expo)
            end if
            nominal_volume=nominal_rod_area*(rod_length-rod_taper_length)
            max_area_error=maxval(abs(100.0_WP*(rod_area(1:n_rods,:)/nominal_volume-1.0_WP)))
            write(message,'("Porous mask audit: maximum stick-volume error = ",es12.5," percent")') max_area_error
            call log(trim(message))
            ! Effective porous volume after walls: chi_p weighted by fluid fraction.
            my_porous_area=0.0_WP
            do k=cfg%kmin_,cfg%kmax_
               do j=cfg%jmin_,cfg%jmax_
                  do i=cfg%imin_,cfg%imax_
                     my_porous_area=my_porous_area+chi_p(i,j,k)*cfg%VF(i,j,k)*cfg%dx(i)*cfg%dy(j)*cfg%dz(k)
                  end do
               end do
            end do
            call MPI_ALLREDUCE(my_porous_area,porous_area,1,MPI_REAL_WP,MPI_SUM,cfg%comm,ierr)
            if (cfg%amRoot) then
               open(newunit=iunit,file='monitor/geometry_audit.csv',status='replace',action='write')
               write(iunit,'(a)') 'sheet,rod,nominal_volume,represented_volume,error_percent,partial_cells'
               do m=1,n_sheets
                  do l=1,n_rods
                     write(iunit,'(i0,",",i0,3(",",es24.16),",",i0)') m,l,nominal_volume,rod_area(l,m),&
                     &  100.0_WP*(rod_area(l,m)/nominal_volume-1.0_WP),partial_cells(l,m)
                  end do
               end do
               close(iunit)
               open(newunit=iunit,file='monitor/porous_area_audit.csv',status='replace',action='write')
               write(iunit,'(a)') 'nominal_volume,mask_volume,effective_volume,mesh_thickness'
               write(iunit,'(es24.16,3(",",es24.16))') real(n_rods*n_sheets,WP)*nominal_volume,&
               &  sum(rod_area(1:n_rods,:)),porous_area,mesh_thickness
               close(iunit)
            end if
            deallocate(my_rod_area,rod_area,my_partial_cells,partial_cells)
         case default
            error stop 'Unknown porous geometry'
         end select
         call cfg%sync(chi_p)
         call cfg%sync(chi_mesh)
         fs%U=0.0_WP; fs%V=0.0_WP; fs%W=0.0_WP
         do k=cfg%kmin_,cfg%kmax_
            do j=cfg%jmin_,cfg%jmax_
               do i=cfg%imin_,cfg%imax_
                  ! NGA2 never updates wall-masked faces (umask=1), so they
                  ! must start at zero; a nonzero value would stay frozen and
                  ! carry flow into and out of the solid cells.
                  if (fs%umask(i,j,k).eq.1) cycle
                  fs%U(i,j,k)=sum(fs%itpr_x(:,i,j,k)*cfg%VF(i-1:i,j,k))*Uin
               end do
            end do
         end do
         call cfg%sync(fs%U)
         call fs%get_bcond('inflow',inflow)
         do n=1,inflow%itr%no_
            i=inflow%itr%map(1,n); j=inflow%itr%map(2,n); k=inflow%itr%map(3,n)
            fs%U(i,j,k)=cfg%VF(i,j,k)*Uin
         end do
         call fs%apply_bcond(time%t,time%dt)
         call fs%correct_mfr()
         call fs%interp_vel(Ui,Vi,Wi)
         call fs%get_div()
         allocate(band_mfr(n_flow_bands),band_fraction(n_flow_bands))
         if (n_pressure_sheets.gt.0) then
            allocate(sheet_band_mfr(n_flow_bands,n_pressure_sheets),&
            &        sheet_band_fraction(n_flow_bands,n_pressure_sheets))
            allocate(sheet_split_mfr_sum(n_pressure_sheets),&
            &        sheet_split_fraction_sum(n_pressure_sheets),&
            &        sheet_flow_maldistribution(n_pressure_sheets))
         end if
         call initialize_flow_split()
      end block create_flow_solver

      ! Restart from a checkpoint if one is named; otherwise prepare one.
      perform_restart: block
         use string,   only: str_medium
         use filesys,  only: makedir,isdir
         character(len=str_medium) :: filename
         save_evt=event(time=time,name='Restart output')
         call param_read('Restart output period',save_evt%tper,default=0.0_WP)
         call param_read('Max wallclock time',wallclock_limit,default=huge(1.0_WP))
         call param_read('Restart from',filename,default='')
         restarted=len_trim(filename).gt.0
         if (cfg%amRoot) then
            if (.not.isdir('restart')) call makedir('restart')
         end if
         if (restarted) then
            call read_restart(trim(filename))
            time%told=time%t-time%dt
            call fs%interp_vel(Ui,Vi,Wi)
            call fs%get_div()
         end if
      end block perform_restart

      call param_read('Write Ensight output',write_ensight,default=.true.)
      if (write_ensight) then
         ens_out=ensight(cfg=cfg,name='srp_channel')
         ens_evt=event(time=time,name='Ensight output')
         call param_read('Ensight output period',ens_evt%tper)
         call ens_out%add_vector('velocity',Ui,Vi,Wi)
         call ens_out%add_scalar('pressure',fs%P)
         call ens_out%add_scalar('wall_vf',cfg%VF)
         call ens_out%add_scalar('porous_mask',chi_p)
         call ens_out%add_scalar('mesh_mask',chi_mesh)
         if (ens_evt%occurs()) call ens_out%write_data(time%t)
      end if

      call fs%get_cfl(time%dt,time%cfl)
      call fs%get_max()
      call update_diagnostics()

      simfile=monitor(cfg%amRoot,'simulation',restart=restarted)
      call simfile%add_column(time%n,'Timestep number')
      call simfile%add_column(time%t,'Time')
      call simfile%add_column(time%dt,'Timestep size')
      call simfile%add_column(time%cfl,'Maximum CFL')
      call simfile%add_column(fs%Umax,'Umax')
      call simfile%add_column(fs%Vmax,'Vmax')
      call simfile%add_column(fs%Wmax,'Wmax')
      call simfile%add_column(fs%Pmax,'Pmax')
      call simfile%add_column(fs%divmax,'Maximum divergence')
      call simfile%add_column(fs%psolv%it,'Pressure iteration')
      call simfile%add_column(fs%psolv%rerr,'Pressure error')
      if (.not.restarted) call simfile%write()

      cflfile=monitor(cfg%amRoot,'cfl',restart=restarted)
      call cflfile%add_column(time%n,'Timestep number')
      call cflfile%add_column(time%t,'Time')
      call cflfile%add_column(fs%CFLc_x,'Convective xCFL')
      call cflfile%add_column(fs%CFLc_y,'Convective yCFL')
      call cflfile%add_column(fs%CFLc_z,'Convective zCFL')
      call cflfile%add_column(fs%CFLv_x,'Viscous xCFL')
      call cflfile%add_column(fs%CFLv_y,'Viscous yCFL')
      call cflfile%add_column(fs%CFLv_z,'Viscous zCFL')
      if (.not.restarted) call cflfile%write()

      flowfile=monitor(cfg%amRoot,'flow_balance',restart=restarted)
      call flowfile%add_column(time%n,'Timestep number')
      call flowfile%add_column(time%t,'Time')
      call flowfile%add_column(mfr_in,'Inlet MFR')
      call flowfile%add_column(mfr_out,'Outlet MFR')
      call flowfile%add_column(mfr_error,'Relative MFR error')
      call flowfile%add_column(p_in,'Inlet pressure')
      call flowfile%add_column(p_out,'Outlet pressure')
      call flowfile%add_column(delta_p,'Pressure drop')
      call flowfile%add_column(p_upstream,'Upstream sample pressure')
      call flowfile%add_column(p_downstream,'Downstream sample pressure')
      call flowfile%add_column(porous_delta_p,'Sample pressure drop')
      if (.not.restarted) call flowfile%write()

      create_split_monitor: block
         integer :: l
         character(len=32) :: label
         splitfile=monitor(cfg%amRoot,'flow_split',restart=restarted)
         call splitfile%add_column(time%n,'Timestep number')
         call splitfile%add_column(time%t,'Time')
         do l=1,n_flow_bands
            write(label,'("Band ",i0," MFR")') l
            call splitfile%add_column(band_mfr(l),trim(label))
            write(label,'("Band ",i0," fraction")') l
            call splitfile%add_column(band_fraction(l),trim(label))
         end do
         call splitfile%add_column(split_mfr_sum,'Band MFR sum')
         call splitfile%add_column(split_fraction_sum,'Fraction sum')
         call splitfile%add_column(flow_maldistribution,'MFR coefficient of variation')
         if (.not.restarted) call splitfile%write()
      end block create_split_monitor

      if (n_pressure_sheets.gt.0) then
         create_sheet_monitor: block
            integer :: m
            character(len=32) :: label
            sheetfile=monitor(cfg%amRoot,'sheet_pressure',restart=restarted)
            call sheetfile%add_column(time%n,'Timestep number')
            call sheetfile%add_column(time%t,'Time')
            do m=1,n_pressure_sheets
               write(label,'("Sheet ",i0," upstream pressure")') m
               call sheetfile%add_column(sheet_pressure_up(m),trim(label))
               write(label,'("Sheet ",i0," downstream pressure")') m
               call sheetfile%add_column(sheet_pressure_down(m),trim(label))
               write(label,'("Sheet ",i0," pressure drop")') m
               call sheetfile%add_column(sheet_delta_p(m),trim(label))
            end do
            call sheetfile%add_column(sheet_delta_p_sum,'Sheet pressure-drop sum')
            call sheetfile%add_column(stack_sample_delta_p,'Stack sample pressure drop')
            call sheetfile%add_column(sheet_delta_p_closure,'Sheet pressure-drop closure')
            if (.not.restarted) call sheetfile%write()
         end block create_sheet_monitor

         create_sheet_split_monitor: block
            integer :: l,m
            character(len=32) :: label
            sheetsplitfile=monitor(cfg%amRoot,'sheet_flow_split',restart=restarted)
            call sheetsplitfile%add_column(time%n,'Timestep number')
            call sheetsplitfile%add_column(time%t,'Time')
            do m=1,n_pressure_sheets
               do l=1,n_flow_bands
                  write(label,'("Sheet ",i0," band ",i0," MFR")') m,l
                  call sheetsplitfile%add_column(sheet_band_mfr(l,m),trim(label))
                  write(label,'("Sheet ",i0," band ",i0," fraction")') m,l
                  call sheetsplitfile%add_column(sheet_band_fraction(l,m),trim(label))
               end do
               write(label,'("Sheet ",i0," MFR sum")') m
               call sheetsplitfile%add_column(sheet_split_mfr_sum(m),trim(label))
               write(label,'("Sheet ",i0," fraction sum")') m
               call sheetsplitfile%add_column(sheet_split_fraction_sum(m),trim(label))
               write(label,'("Sheet ",i0," MFR CV")') m
               call sheetsplitfile%add_column(sheet_flow_maldistribution(m),trim(label))
            end do
            if (.not.restarted) call sheetsplitfile%write()
         end block create_sheet_split_monitor
      end if
   end subroutine simulation_init

   subroutine simulation_run
      implicit none
      ! Advance until the configured physical end time.  NGA2 selects a stable
      ! dt from the CFL limit, while the two inner iterations update momentum
      ! and project velocity onto a divergence-free field.
      do while (.not.time%done())
         call fs%get_cfl(time%dt,time%cfl)
         call time%adjust_dt()
         call time%increment()

         fs%Uold=fs%U; fs%Vold=fs%V; fs%Wold=fs%W
         do while (time%it.le.time%itmax)
            fs%U=0.5_WP*(fs%U+fs%Uold)
            fs%V=0.5_WP*(fs%V+fs%Vold)
            fs%W=0.5_WP*(fs%W+fs%Wold)

            ! NGA2 first supplies convection and viscous momentum terms.
            call fs%get_dmomdt(resU,resV,resW)
            add_porous_resistance: block
               integer :: i,j,k
               real(WP) :: chi_face,mesh_face,drag_coeff,speed_face
               ! Speed is most naturally calculated at cell centers, then both
               ! speed and the porous mask are interpolated to NGA2's staggered
               ! velocity faces before adding component-wise resistance.
               call fs%interp_vel(Ui,Vi,Wi)
               speed_mag=sqrt(Ui**2+Vi**2+Wi**2)
               call cfg%sync(speed_mag)
               do k=cfg%kmin_,cfg%kmax_
                  do j=cfg%jmin_,cfg%jmax_
                     do i=cfg%imin_,cfg%imax_
                        chi_face=sum(fs%itpr_x(:,i,j,k)*chi_p(i-1:i,j,k))
                        speed_face=sum(fs%itpr_x(:,i,j,k)*speed_mag(i-1:i,j,k))
                        ! Project Eq. P17: -(mu/alpha + rho*C2*|u|/2) u.
                        ! One scalar alpha and C2 are currently used in every
                        ! direction, so the implemented resistance is isotropic.
                        drag_coeff=darcy_coeff+0.5_WP*fs%rho*forchheimer_coeff*speed_face
                        resU(i,j,k)=resU(i,j,k)-drag_coeff*chi_face*fs%U(i,j,k)
                        mesh_face=sum(fs%itpr_x(:,i,j,k)*chi_mesh(i-1:i,j,k))
                        drag_coeff=mesh_darcy_coeff+mesh_forchheimer_coeff*speed_face
                        resU(i,j,k)=resU(i,j,k)-drag_coeff*mesh_face*fs%U(i,j,k)
                        chi_face=sum(fs%itpr_y(:,i,j,k)*chi_p(i,j-1:j,k))
                        speed_face=sum(fs%itpr_y(:,i,j,k)*speed_mag(i,j-1:j,k))
                        drag_coeff=darcy_coeff+0.5_WP*fs%rho*forchheimer_coeff*speed_face
                        resV(i,j,k)=resV(i,j,k)-drag_coeff*chi_face*fs%V(i,j,k)
                        mesh_face=sum(fs%itpr_y(:,i,j,k)*chi_mesh(i,j-1:j,k))
                        drag_coeff=mesh_darcy_coeff+mesh_forchheimer_coeff*speed_face
                        resV(i,j,k)=resV(i,j,k)-drag_coeff*mesh_face*fs%V(i,j,k)
                        chi_face=sum(fs%itpr_z(:,i,j,k)*chi_p(i,j,k-1:k))
                        speed_face=sum(fs%itpr_z(:,i,j,k)*speed_mag(i,j,k-1:k))
                        drag_coeff=darcy_coeff+0.5_WP*fs%rho*forchheimer_coeff*speed_face
                        resW(i,j,k)=resW(i,j,k)-drag_coeff*chi_face*fs%W(i,j,k)
                        mesh_face=sum(fs%itpr_z(:,i,j,k)*chi_mesh(i,j,k-1:k))
                        drag_coeff=mesh_darcy_coeff+mesh_forchheimer_coeff*speed_face
                        resW(i,j,k)=resW(i,j,k)-drag_coeff*mesh_face*fs%W(i,j,k)
                     end do
                  end do
               end do
            end block add_porous_resistance
            resU=-2.0_WP*(fs%rho*fs%U-fs%rho*fs%Uold)+time%dt*resU
            resV=-2.0_WP*(fs%rho*fs%V-fs%rho*fs%Vold)+time%dt*resV
            resW=-2.0_WP*(fs%rho*fs%W-fs%rho*fs%Wold)+time%dt*resW
            call fs%solve_implicit(time%dt,resU,resV,resW)
            fs%U=2.0_WP*fs%U-fs%Uold+resU
            fs%V=2.0_WP*fs%V-fs%Vold+resV
            fs%W=2.0_WP*fs%W-fs%Wold+resW

            enforce_stationary_walls: block
               integer :: i,j,k
               real(WP) :: vf
               do k=cfg%kmin_,cfg%kmax_
                  do j=cfg%jmin_,cfg%jmax_
                     do i=cfg%imin_,cfg%imax_
                        if (fs%umask(i,j,k).eq.0) then
                           vf=sum(fs%itpr_x(:,i,j,k)*cfg%VF(i-1:i,j,k))
                           fs%U(i,j,k)=vf*fs%U(i,j,k)
                        else if (fs%umask(i,j,k).eq.1) then
                           fs%U(i,j,k)=0.0_WP
                        end if
                        if (fs%vmask(i,j,k).eq.0) then
                           vf=sum(fs%itpr_y(:,i,j,k)*cfg%VF(i,j-1:j,k))
                           fs%V(i,j,k)=vf*fs%V(i,j,k)
                        else if (fs%vmask(i,j,k).eq.1) then
                           fs%V(i,j,k)=0.0_WP
                        end if
                        if (fs%wmask(i,j,k).eq.0) then
                           vf=sum(fs%itpr_z(:,i,j,k)*cfg%VF(i,j,k-1:k))
                           fs%W(i,j,k)=vf*fs%W(i,j,k)
                        else if (fs%wmask(i,j,k).eq.1) then
                           fs%W(i,j,k)=0.0_WP
                        end if
                     end do
                  end do
               end do
               call cfg%sync(fs%U); call cfg%sync(fs%V); call cfg%sync(fs%W)
            end block enforce_stationary_walls

            call fs%apply_bcond(time%t,time%dt)
            call fs%correct_mfr()
            ! Pressure projection: solve a Poisson equation for the pressure
            ! correction and subtract its gradient so continuity is satisfied.
            call fs%get_div()
            fs%psolv%rhs=-cfg%vol*fs%div*fs%rho/time%dt
            if (pressure_solver_name.eq.'HYPRE') call remove_rhs_mean()
            fs%psolv%sol=0.0_WP
            call fs%psolv%solve()
            call fs%shift_p(fs%psolv%sol)
            call fs%get_pgrad(fs%psolv%sol,resU,resV,resW)
            fs%P=fs%P+fs%psolv%sol
            fs%U=fs%U-time%dt*resU/fs%rho
            fs%V=fs%V-time%dt*resV/fs%rho
            fs%W=fs%W-time%dt*resW/fs%rho
            time%it=time%it+1
         end do

         call fs%interp_vel(Ui,Vi,Wi)
         call fs%get_div()
         if (write_ensight) then
            if (ens_evt%occurs()) call ens_out%write_data(time%t)
         end if
         call fs%get_max()
         call update_diagnostics()
         call simfile%write()
         call cflfile%write()
         call flowfile%write()
         call splitfile%write()
         if (n_pressure_sheets.gt.0) then
            call sheetfile%write()
            call sheetsplitfile%write()
         end if

         ! Checkpoint on schedule and at the end, and stop cleanly (with a
         ! checkpoint) before the batch wall-time limit.
         check_wallclock: block
            use mpi_f08,  only: MPI_BCAST,MPI_LOGICAL
            use parallel, only: wtinit,parallel_time
            logical :: out_of_time
            integer :: ierr
            out_of_time=.false.
            if (cfg%amRoot) out_of_time=parallel_time()-wtinit.ge.wallclock_limit
            call MPI_BCAST(out_of_time,1,MPI_LOGICAL,0,cfg%comm,ierr)
            ! Also checkpoint the final state, so a finished run can be extended.
            if (save_evt%occurs().or.out_of_time.or.time%done()) call write_restart()
            if (out_of_time) then
               if (cfg%amRoot) print '(a,es12.5)',' Wallclock limit reached; checkpoint written at t = ',time%t
               exit
            end if
         end block check_wallclock
      end do
   end subroutine simulation_run

   !> Write restart/data_<t>/rank_<rank>: t, dt, n and this rank's U, V, W, P
   !> blocks with ghost cells. Then record the folder in restart/latest so the
   !> next batch segment knows where to resume.
   subroutine write_restart
      use string,  only: str_medium
      use filesys, only: makedir
      use mpi_f08, only: MPI_BARRIER
      implicit none
      character(len=str_medium) :: timestamp,folder,fname
      integer :: iunit,ierr
      write(timestamp,'(es12.5)') time%t
      folder='restart/data_'//trim(adjustl(timestamp))
      if (cfg%amRoot) call makedir(trim(folder))
      call MPI_BARRIER(cfg%comm,ierr)
      write(fname,'(a,"/rank_",i5.5)') trim(folder),cfg%rank
      open(newunit=iunit,file=trim(fname),form='unformatted',access='stream',status='replace',action='write')
      write(iunit) cfg%nproc,cfg%imino_,cfg%imaxo_,cfg%jmino_,cfg%jmaxo_,cfg%kmino_,cfg%kmaxo_
      write(iunit) time%t,time%dt,time%n
      write(iunit) fs%U,fs%V,fs%W,fs%P
      close(iunit)
      call MPI_BARRIER(cfg%comm,ierr)
      if (cfg%amRoot) then
         open(newunit=iunit,file='restart/latest',status='replace',action='write')
         write(iunit,'(a)') trim(folder)
         close(iunit)
      end if
   end subroutine write_restart

   !> Read a checkpoint written by write_restart with the same decomposition.
   subroutine read_restart(folder)
      use string,   only: str_medium
      use messager, only: die
      implicit none
      character(len=*), intent(in) :: folder
      character(len=str_medium) :: fname
      integer :: iunit,ierr,nproc
      integer, dimension(6) :: bounds
      write(fname,'(a,"/rank_",i5.5)') folder,cfg%rank
      open(newunit=iunit,file=trim(fname),form='unformatted',access='stream',status='old',action='read',iostat=ierr)
      if (ierr.ne.0) call die('[read_restart] Cannot open '//trim(fname))
      read(iunit) nproc,bounds
      if (nproc.ne.cfg%nproc.or.any(bounds.ne.[cfg%imino_,cfg%imaxo_,cfg%jmino_,cfg%jmaxo_,cfg%kmino_,cfg%kmaxo_])) &
      &  call die('[read_restart] Checkpoint has a different grid or Partition: '//trim(fname))
      read(iunit) time%t,time%dt,time%n
      read(iunit) fs%U,fs%V,fs%W,fs%P
      close(iunit)
   end subroutine read_restart

   subroutine simulation_final
      implicit none
      call simfile%finalize()
      call cflfile%finalize()
      call flowfile%finalize()
      call splitfile%finalize()
      if (n_pressure_sheets.gt.0) then
         call sheetfile%finalize()
         call sheetsplitfile%finalize()
      end if
      deallocate(resU,resV,resW,Ui,Vi,Wi,chi_p,chi_mesh,speed_mag,band_mfr,band_fraction,&
      &          y_band_edge)
      if (n_pressure_sheets.gt.0) deallocate(x_sheet_pressure_up,x_sheet_pressure_down,&
      &  sheet_pressure_up,sheet_pressure_down,sheet_delta_p,sheet_band_mfr,&
      &  sheet_band_fraction,sheet_split_mfr_sum,sheet_split_fraction_sum,&
      &  sheet_flow_maldistribution)
   end subroutine simulation_final

end module simulation
