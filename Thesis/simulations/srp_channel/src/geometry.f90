!> Rectangular SRP open-channel geometry.
!>
!> The physical passage is nonperiodic in x.  Two lateral treatments exist:
!> - 'wall' (FFT or HYPRE): the grid is periodic in y and z and immersed-boundary
!>   walls separate the passage from added periodic padding cells, because the
!>   NGA2 FFT pressure solver requires periodic y and z.
!> - 'slip' (HYPRE only): y and z are nonperiodic with free-slip boundaries and
!>   no padding.
!> - 'periodic' (FFT or HYPRE): y and z are periodic with no walls and no
!>   padding, for close-ups of one repeating section of a larger stack.
module geometry
   use ibconfig_class, only: ibconfig
   use precision,      only: WP
   implicit none
   private

   type(ibconfig), public :: cfg

   public :: geometry_init

contains

   subroutine geometry_init
      use param,       only: param_read,param_exists
      use sgrid_class, only: sgrid,cartesian
      use pressure_solver_factory, only: pressure_solver_name
      implicit none
      type(sgrid) :: grid
      integer :: i,j,k,l,m,nx,ny,nz,npad,n_rods,n_sheets,iunit
      real(WP) :: Lx,Ly,Lz,x_origin,dy,dz,Ly_grid,Lz_grid
      real(WP) :: rod_diameter,rod_thickness,rod_span,sheet_x,stack_center_x,sheet_spacing
      real(WP) :: separator_thickness,separator_depth,separator_y,divider_gib,seal_overlap
      real(WP) :: divider_ylo,divider_yhi,divider_height,requested_height
      character(len=32) :: porous_geometry,lateral_boundary
      logical :: y_periodic,z_periodic,staggered_sheets,stagger_sheet,flat_stack
      real(WP) :: sheet_y
      real(WP), dimension(:), allocatable :: x,y,z
      real(WP), dimension(:,:), allocatable :: wall_area
      real(WP) :: vf_floor
      real(WP) :: rod_length,rod_taper_length,plate_thickness,hy,stick_half,taper,dz_rel,expo,pitch
      real(WP) :: rod_edge_thickness
      character(len=32) :: rod_cross_section

      ! Lx, Ly, and Lz describe the open passage.  In 'wall' mode, extra cells
      ! outside Ly and Lz provide a periodic padding region.
      call param_read('Lx',Lx); call param_read('nx',nx); allocate(x(nx+1))
      call param_read('X origin',x_origin,default=0.0_WP)
      call param_read('Ly',Ly); call param_read('ny',ny); allocate(y(ny+1))
      call param_read('Lz',Lz); call param_read('nz',nz); allocate(z(nz+1))
      call param_read('Wall padding cells',npad)
      call param_read('Lateral boundary',lateral_boundary,default='wall')
      select case (trim(lateral_boundary))
      case ('wall')
         y_periodic=.true.
         z_periodic=.true.
      case ('periodic')
         if (npad.ne.0) error stop 'Periodic lateral boundary requires zero wall-padding cells'
         y_periodic=.true.
         z_periodic=.true.
      case ('slip')
         if (npad.ne.0) error stop 'Slip lateral boundary requires zero wall-padding cells'
         if (pressure_solver_name.eq.'FFT') error stop &
         &  'Slip lateral boundary needs a HYPRE build: make clean; make PRESSURE_SOLVER=HYPRE'
         y_periodic=.false.
         z_periodic=.false.
      case default
         error stop 'Lateral boundary must be wall, slip or periodic'
      end select

      if (ny.le.2*npad.or.nz.le.2*npad) error stop 'Wall padding leaves no open-channel cells'
      dy=Ly/real(ny-2*npad,WP)
      dz=Lz/real(nz-2*npad,WP)
      Ly_grid=Ly+2.0_WP*real(npad,WP)*dy
      Lz_grid=Lz+2.0_WP*real(npad,WP)*dz

      do i=1,nx+1
         x(i)=x_origin+real(i-1,WP)/real(nx,WP)*Lx
      end do
      do j=1,ny+1
         y(j)=real(j-1,WP)/real(ny,WP)*Ly_grid-0.5_WP*Ly_grid
      end do
      do k=1,nz+1
         z(k)=real(k-1,WP)/real(nz,WP)*Lz_grid-0.5_WP*Lz_grid
      end do

      ! The x direction carries the imposed flow.  In 'wall' mode, periodicity
      ! in y and z is a numerical property of the padded grid, not a physical
      ! open boundary; in 'slip' mode y and z are nonperiodic.
      grid=sgrid(coord=cartesian,no=2,x=x,y=y,z=z,&
      &          xper=.false.,yper=y_periodic,zper=z_periodic,name='srp_channel')

      create_cfg: block
         use parallel, only: group
         integer, dimension(3) :: partition
         call param_read('Partition',partition,short='p')
         cfg=ibconfig(grp=group,decomp=partition,grid=grid)
      end block create_cfg

      create_rectangular_walls: block
         use ibconfig_class, only: sharp
         do k=cfg%kmino_,cfg%kmaxo_
            do j=cfg%jmino_,cfg%jmaxo_
               do i=cfg%imino_,cfg%imaxo_
                  if (npad.eq.0) then
                     ! A zero-padding case is a fully open periodic
                     ! cross-section for uniform-flow verification.
                     cfg%Gib(i,j,k)=-min(Ly,Lz)
                  else
                     ! Gib is negative in the rectangular passage and positive
                     ! in the padding.  NGA2 converts this signed-distance-like
                     ! field into wall normals and fluid volume fractions.
                     cfg%Gib(i,j,k)=max(abs(cfg%ym(j))-0.5_WP*Ly,&
                     &                  abs(cfg%zm(k))-0.5_WP*Lz)
                  end if
               end do
            end do
         end do

         ! Optional thermo-sealed dividers between adjacent bead sticks plus
         ! edge closures from the two outer sticks to the channel walls.  The
         ! dividers span z and are rectangular in the x-y sheet cross-section.
         ! A positive Gib value denotes solid, so max() forms the union of the
         ! channel walls and every divider.  A zero default preserves all
         ! historical inputs exactly.
         separator_thickness=0.0_WP
         if (param_exists('Separator wall thickness')) &
         &  call param_read('Separator wall thickness',separator_thickness)
         if (separator_thickness.lt.0.0_WP) &
         &  error stop 'Separator wall thickness must be nonnegative'
         if (separator_thickness.gt.0.0_WP) then
            call param_read('Porous geometry',porous_geometry,default='slab')
            if (trim(porous_geometry).ne.'aligned_rods_z'.and.&
            &   trim(porous_geometry).ne.'stacked_aligned_rods_z'.and.&
            &   trim(porous_geometry).ne.'flat_stacked_rods_z') &
            &  error stop 'Separator walls require an aligned-rod geometry'
            call param_read('Rod count',n_rods)
            call param_read('Rod diameter',rod_diameter)
            call param_read('Rod thickness',rod_thickness,default=rod_diameter)
            call param_read('Rod center span',rod_span)
            separator_depth=rod_thickness
            if (param_exists('Separator wall depth')) &
            &  call param_read('Separator wall depth',separator_depth)
            if (n_rods.lt.2) error stop 'Separator walls require at least two rods'
            if (separator_depth.le.0.0_WP) &
            &  error stop 'Separator wall depth must be positive'
            ! Optional seal width: extend every divider and closure this far
            ! into each adjacent rod, so a stick meets its seal over a finite
            ! chord instead of at a point.  Zero preserves earlier inputs.
            call param_read('Separator seal overlap',seal_overlap,default=0.0_WP)
            if (seal_overlap.lt.0.0_WP.or.seal_overlap.ge.0.5_WP*rod_diameter) &
            &  error stop 'Separator seal overlap must be in [0, rod radius)'
            if (trim(porous_geometry).eq.'aligned_rods_z') then
               call param_read('Rod sheet x',stack_center_x)
               n_sheets=1
               sheet_spacing=0.0_WP
            else
               call param_read('Sheet count',n_sheets)
               call param_read('Sheet spacing',sheet_spacing)
               call param_read('Stack center x',stack_center_x)
            end if
            ! Even-numbered sheets of a staggered stack are shifted by half the
            ! rod pitch; simulation.f90 validates the layout.  Their seals then
            ! tile the cross-section at the unshifted rod centres.
            call param_read('Staggered sheets',staggered_sheets,default=.false.)
            ! Flat stack: sheets lie parallel to the flow, stacked in y and
            ! centred on y=0; each sheet's sticks and seals alternate along x.
            flat_stack=trim(porous_geometry).eq.'flat_stacked_rods_z'
            ! Fraction of each x-y cell covered by separators, accumulated
            ! exactly from the (axis-aligned, z-invariant) rectangles.
            allocate(wall_area(cfg%imino_:cfg%imaxo_,cfg%jmino_:cfg%jmaxo_)); wall_area=0.0_WP
            if (cfg%amRoot) then
               open(newunit=iunit,file='monitor/separator_audit.csv',status='replace',action='write')
               write(iunit,'(a)') 'sheet,divider,y_center,requested_height,effective_height,depth'
            end if
            do m=1,n_sheets
               sheet_x=stack_center_x+(real(m-1,WP)-&
               &       0.5_WP*real(n_sheets-1,WP))*sheet_spacing
               stagger_sheet=staggered_sheets.and.mod(m,2).eq.0
               if (flat_stack) then
                  call add_flat_seals(m)
                  cycle
               end if
               do l=0,n_rods
                  if (stagger_sheet) then
                     separator_y=-0.5_WP*rod_span+real(l,WP)*rod_span/real(n_rods-1,WP)
                     divider_ylo=max(separator_y-0.5_WP*separator_thickness-seal_overlap,-0.5_WP*Ly)
                     divider_yhi=min(separator_y+0.5_WP*separator_thickness+seal_overlap, 0.5_WP*Ly)
                     if (divider_yhi.le.divider_ylo) cycle
                  else if (l.eq.0) then
                     divider_ylo=-0.5_WP*Ly
                     divider_yhi=-0.5_WP*rod_span-0.5_WP*rod_diameter+seal_overlap
                  else if (l.eq.n_rods) then
                     divider_ylo=0.5_WP*rod_span+0.5_WP*rod_diameter-seal_overlap
                     divider_yhi=0.5_WP*Ly
                  else
                     separator_y=-0.5_WP*rod_span+(real(l,WP)-0.5_WP)*&
                     &           rod_span/real(n_rods-1,WP)
                     divider_ylo=separator_y-0.5_WP*separator_thickness-seal_overlap
                     divider_yhi=separator_y+0.5_WP*separator_thickness+seal_overlap
                  end if
                  if (divider_yhi.lt.divider_ylo) &
                  &  error stop 'Outer rod extends beyond the channel wall'
                  divider_height=divider_yhi-divider_ylo
                  if (divider_height.le.0.0_WP) cycle
                  separator_y=0.5_WP*(divider_ylo+divider_yhi)
                  ! The sharp immersed-boundary reconstruction requires at
                  ! least one positive cell-center sample.  Preserve the
                  ! requested thickness when resolved; otherwise use one y
                  ! cell so a thin seal cannot disappear on a coarse grid.
                  requested_height=divider_height
                  divider_height=max(divider_height,&
                  &  1.1_WP*minval(cfg%dy(cfg%jmin_:cfg%jmax_)))
                  ! Record the height actually modelled: on coarse grids the
                  ! floor above enlarges thin walls, changing the geometry.
                  if (cfg%amRoot) write(iunit,'(i0,",",i0,4(",",es24.16))') m,l,&
                  &  separator_y,requested_height,divider_height,separator_depth
                  do j=cfg%jmino_,cfg%jmaxo_
                     do i=cfg%imino_,cfg%imaxo_
                        wall_area(i,j)=wall_area(i,j)+&
                        &  max(0.0_WP,min(cfg%x(i+1),sheet_x+0.5_WP*separator_depth)-&
                        &             max(cfg%x(i  ),sheet_x-0.5_WP*separator_depth))*&
                        &  max(0.0_WP,min(cfg%y(j+1),separator_y+0.5_WP*divider_height)-&
                        &             max(cfg%y(j  ),separator_y-0.5_WP*divider_height))/&
                        &  (cfg%dx(i)*cfg%dy(j))
                     end do
                  end do
                  do k=cfg%kmino_,cfg%kmaxo_
                     do j=cfg%jmino_,cfg%jmaxo_
                        do i=cfg%imino_,cfg%imaxo_
                           divider_gib=min(0.5_WP*separator_depth-&
                           &               abs(cfg%xm(i)-sheet_x),&
                           &               0.5_WP*divider_height-&
                           &               abs(cfg%ym(j)-separator_y))
                           cfg%Gib(i,j,k)=max(cfg%Gib(i,j,k),divider_gib)
                        end do
                     end do
                  end do
               end do
            end do
            if (cfg%amRoot) close(iunit)
         end if
         ! Streamwise sticks: each sheet is a thin solid plate (Sheet plate
         ! thickness in y, at least one cell) over the stick length, present
         ! wherever the stick is thinner than the plate (the seals between
         ! sticks and the flattened stick ends), so air cannot cross the
         ! sheet beside the sticks.
         call param_read('Porous geometry',porous_geometry,default='slab')
         if (trim(porous_geometry).eq.'flat_stacked_rods_x') then
            call param_read('Sheet plate thickness',plate_thickness,default=0.0_WP)
            if (plate_thickness.gt.0.0_WP) then
               call param_read('Rod count',n_rods)
               call param_read('Rod diameter',rod_diameter)
               call param_read('Rod thickness',rod_thickness)
               call param_read('Rod length',rod_length)
               call param_read('Rod taper length',rod_taper_length,default=0.0_WP)
               call param_read('Rod center span',rod_span,default=0.0_WP)
               call param_read('Sheet count',n_sheets)
               call param_read('Sheet spacing',sheet_spacing)
               call param_read('Stack center x',stack_center_x)
               call param_read('Rod cross section',rod_cross_section,default='ellipse')
               call param_read('Rod pinch exponent',expo,default=2.0_WP)
               if (trim(rod_cross_section).eq.'ellipse') expo=2.0_WP
               call param_read('Rod edge thickness',rod_edge_thickness,default=rod_thickness)
               pitch=0.0_WP
               if (n_rods.gt.1) pitch=rod_span/real(n_rods-1,WP)
               hy=max(0.5_WP*plate_thickness,0.55_WP*minval(cfg%dy(cfg%jmin_:cfg%jmax_)))
               do m=1,n_sheets
                  sheet_y=(real(m-1,WP)-0.5_WP*real(n_sheets-1,WP))*sheet_spacing
                  do k=cfg%kmino_,cfg%kmaxo_
                     do j=cfg%jmino_,cfg%jmaxo_
                        if (abs(cfg%ym(j)-sheet_y).ge.hy) cycle
                        do i=cfg%imino_,cfg%imaxo_
                           if (abs(cfg%xm(i)-stack_center_x).ge.0.5_WP*rod_length) cycle
                           ! Local stick half-thickness (largest over the sticks).
                           if (abs(cfg%xm(i)-stack_center_x).le.0.5_WP*rod_length-rod_taper_length) then
                              taper=1.0_WP
                           else
                              taper=(0.5_WP*rod_length-abs(cfg%xm(i)-stack_center_x))/rod_taper_length
                           end if
                           stick_half=0.0_WP
                           do l=1,n_rods
                              dz_rel=abs(cfg%zm(k)-(-0.5_WP*rod_span+real(l-1,WP)*pitch))/(0.5_WP*rod_diameter)
                              if (dz_rel.ge.1.0_WP) cycle
                              if (trim(rod_cross_section).eq.'rectangle') then
                                 stick_half=max(stick_half,0.5_WP*rod_thickness*taper)
                              else if (trim(rod_cross_section).eq.'tapered') then
                                 stick_half=max(stick_half,0.5_WP*taper*(rod_edge_thickness+&
                                 &  (rod_thickness-rod_edge_thickness)*(1.0_WP-dz_rel**2)))
                              else
                                 stick_half=max(stick_half,0.5_WP*rod_thickness*taper*(1.0_WP-dz_rel**expo)**(1.0_WP/expo))
                              end if
                           end do
                           if (stick_half.ge.hy) cycle
                           cfg%Gib(i,j,k)=max(cfg%Gib(i,j,k),min(hy-abs(cfg%ym(j)-sheet_y),&
                           &  0.5_WP*rod_length-abs(cfg%xm(i)-stack_center_x)))
                        end do
                     end do
                  end do
               end do
            end if
         end if
         call cfg%calculate_normal()
         if (pressure_solver_name.eq.'HYPRE') then
            call cfg%calculate_vf(method=sharp,allow_zero_vf=.true.)
            vf_floor=0.0_WP
         else
            call cfg%calculate_vf(method=sharp,allow_zero_vf=.false.)
            vf_floor=epsilon(1.0_WP)
         end if
         if (allocated(wall_area)) then
            ! Exact fluid fraction in separator cut cells.  The sharp
            ! reconstruction from cell-centred Gib misjudges thin rectangles on
            ! coarse grids (G1: VF 0.94 where 28% of a cell is wall, 0.26-0.34
            ! inside 0.02 walls), which distorts the porous weighting and open
            ! area at stick-wall junctions.  Channel-wall padding cells keep
            ! their sharp value; passage cells meet the channel wall on faces.
            do k=cfg%kmino_,cfg%kmaxo_
               do j=cfg%jmino_,cfg%jmaxo_
                  do i=cfg%imino_,cfg%imaxo_
                     if (wall_area(i,j).le.0.0_WP) cycle
                     if (npad.gt.0.and.(abs(cfg%ym(j)).gt.0.5_WP*Ly.or.&
                     &   abs(cfg%zm(k)).gt.0.5_WP*Lz)) cycle
                     cfg%VF(i,j,k)=max(1.0_WP-min(wall_area(i,j),1.0_WP),vf_floor)
                  end do
               end do
            end do
         end if
         if (pressure_solver_name.eq.'HYPRE') then
            ! Staircase-solid walls: the sharp reconstruction alone leaves thin
            ! walls partly fluid on coarse grids (VF>0 everywhere), so flow
            ! passes through them.  Cells whose centre lies inside a wall are
            ! made fully solid (VF=0), which NGA2 removes from the momentum and
            ! pressure systems.  HYPRE handles such masked cells; FFT cannot.
            where (cfg%Gib.gt.0.0_WP) cfg%VF=0.0_WP
         end if
      end block create_rectangular_walls

   contains

      !> Seals of flat sheet m: the n_rods-1 seals between neighbouring sticks,
      !> Separator wall thickness long in x and Separator wall depth thick in
      !> y, at the sheet's height.  Even sheets of a staggered stack are
      !> shifted half a rod pitch downstream.
      subroutine add_flat_seals(m)
         integer, intent(in) :: m
         integer :: l,i,j,k
         real(WP) :: pitch,shift,seal_x,hx,hy,seal_gib
         pitch=0.0_WP
         if (n_rods.gt.1) pitch=rod_span/real(n_rods-1,WP)
         shift=0.0_WP
         if (stagger_sheet) shift=0.5_WP*pitch
         sheet_y=(real(m-1,WP)-0.5_WP*real(n_sheets-1,WP))*sheet_spacing
         ! As above, keep at least one cell centre inside each seal.
         hx=max(0.5_WP*separator_thickness+seal_overlap,0.55_WP*minval(cfg%dx(cfg%imin_:cfg%imax_)))
         hy=max(0.5_WP*separator_depth,0.55_WP*minval(cfg%dy(cfg%jmin_:cfg%jmax_)))
         do l=1,n_rods-1
            seal_x=stack_center_x-0.5_WP*rod_span+(real(l,WP)-0.5_WP)*pitch+shift
            if (cfg%amRoot) write(iunit,'(i0,",",i0,4(",",es24.16))') m,l,&
            &  sheet_y,separator_thickness+2.0_WP*seal_overlap,2.0_WP*hx,2.0_WP*hy
            do j=cfg%jmino_,cfg%jmaxo_
               do i=cfg%imino_,cfg%imaxo_
                  wall_area(i,j)=wall_area(i,j)+&
                  &  max(0.0_WP,min(cfg%x(i+1),seal_x+hx)-max(cfg%x(i),seal_x-hx))*&
                  &  max(0.0_WP,min(cfg%y(j+1),sheet_y+hy)-max(cfg%y(j),sheet_y-hy))/&
                  &  (cfg%dx(i)*cfg%dy(j))
               end do
            end do
            do k=cfg%kmino_,cfg%kmaxo_
               do j=cfg%jmino_,cfg%jmaxo_
                  do i=cfg%imino_,cfg%imaxo_
                     seal_gib=min(hx-abs(cfg%xm(i)-seal_x),hy-abs(cfg%ym(j)-sheet_y))
                     cfg%Gib(i,j,k)=max(cfg%Gib(i,j,k),seal_gib)
                  end do
               end do
            end do
         end do
      end subroutine add_flat_seals

   end subroutine geometry_init

end module geometry
