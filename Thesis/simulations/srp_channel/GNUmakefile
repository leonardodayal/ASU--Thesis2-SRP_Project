# NGA2 source location relative to this case directory
NGA_HOME ?= ../../../NGA2

# Compilation parameters
PRECISION = DOUBLE
USE_MPI   = TRUE
USE_FFTW  = TRUE
USE_HYPRE = FALSE
USE_LAPACK= FALSE
PROFILE   = FALSE
DEBUG     = FALSE
COMP      = gnu
EXEBASE   = nga
PRESSURE_SOLVER ?= FFT

ifneq ($(filter-out FFT HYPRE,$(PRESSURE_SOLVER)),)
$(error PRESSURE_SOLVER must be FFT or HYPRE (got '$(PRESSURE_SOLVER)'))
endif
ifeq ($(PRESSURE_SOLVER),HYPRE)
USE_HYPRE = TRUE
USE_FFTW  = FALSE
endif

# Both solvers produce the same executable and module names, so a solver
# switch without 'make clean' could silently relink stale objects.
SOLVER_STAMP := .pressure_solver
ifeq ($(filter clean realclean,$(MAKECMDGOALS)),)
ifneq ($(wildcard $(SOLVER_STAMP)),)
ifneq ($(shell cat $(SOLVER_STAMP)),$(PRESSURE_SOLVER))
$(error Existing build used PRESSURE_SOLVER=$(shell cat $(SOLVER_STAMP)); run 'make clean' first)
endif
endif
endif

# Thesis-owned source code
Udirs   := src
Upack   += $(foreach dir, $(Udirs), $(wildcard $(dir)/Make.package))
Ulocs   += $(foreach dir, $(Udirs), $(wildcard $(dir)))
include $(Upack)
INCLUDE_LOCATIONS += $(Ulocs)
VPATH_LOCATIONS   += $(Ulocs)

# NGA2 build definitions and base source packages
include $(NGA_HOME)/tools/GNUMake/Make.defs

Bdirs   := core constant_density data transform solver config grid libraries
Bpack   += $(foreach dir, $(Bdirs), $(NGA_HOME)/src/$(dir)/Make.package)
include $(Bpack)

ifdef Ulocs
   $(info Taking user code from: $(Ulocs))
endif
$(info Taking base code from: $(Bdirs))

all: $(executable)
	@echo $(PRESSURE_SOLVER) > $(SOLVER_STAMP)
	@echo COMPILATION SUCCESSFUL

clean::
	$(SILENT) $(RM) $(SOLVER_STAMP)

include $(NGA_HOME)/tools/GNUMake/Make.rules
