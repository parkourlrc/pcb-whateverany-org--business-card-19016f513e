# -+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
#
#  BCPY
#
# -+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
ifndef BCPY_MK
BCPY_MK         := 
define BCPY_USAGE
Available targets:
  _bcpy-all    - Build all bcpy components.
  _bcpy-usage  - Display this message.
endef

BCPY_DEBUG    ?= false
BCPY_DEBUG_CMD = :
ifneq ($(findstring true,$(BCPY_DEBUG) $(BASE_DEBUG)),)
  BCPY_DEBUG_CMD = echo "INFO: TARGET=$@"; set -x
endif

INSIDE_BCPY_OCI := $(shell grep -q -x '0::/' /proc/self/cgroup && echo 1 || echo 0)
# --- Build Rules (Inside OCI) ---
ifeq ($(INSIDE_BCPY_OCI),1)

ifeq ($(SERVICE),bcpy)

DEVOPS_DATA_DIR := data/$(SERVICE)

SHELL        := /bin/bash
.ONESHELL:

ENV_FILE        := .env
BASE_RUN_ID     ?= 0
BASE_RUN_FILE   := $(ENV_FILE).$(BASE_RUN_ID)
-include $(BASE_RUN_FILE)

# --- Directories / Environment ---

.PHONY: _bcpy-all
_bcpy-all:
	@$(BCPY_DEBUG_CMD)
	$(info INFO: $@ OK)

.PHONY: _bcpy-clean
_bcpy-clean:
	@$(BCPY_DEBUG_CMD)
	rm -f $(BCPY_DATA_DIR)/*

.PHONY: _bcpy-shell
_bcpy-shell:
	@$(BCPY_DEBUG_CMD)
	SHELL="$(SHELL)" $(SHELL)

.PHONY: _bcpy-shell-%
_bcpy-shell-%: _bcpy-shell
	@$(BCPY_DEBUG_CMD)

_bcpy-usage:
	@$(BCPY_DEBUG_CMD)
	echo "$(BCPY_USAGE)"

.PHONY: _bcpy-test _bcpy-test-arg1 _bcpy-test-arg1-arg2
_bcpy-test _bcpy-test-arg1 _bcpy-test-arg1-arg2 data/bcpy/test data/bcpy/test-arg1 data/bcpy/test-arg1-arg2:
	@$(eval $(call TARGET_INIT_FN,$@))
	$(BCPY_DEBUG_CMD)
	echo "TARGET_RAW=$(TARGET_RAW),TARGET_TYPE=$(TARGET_TYPE),SERVICE=$(SERVICE),SERVICE_TASK=$(SERVICE_TASK),SERVICE_TASK_ARGS=$(SERVICE_TASK_ARGS)"
	if [ "$(TARGET_TYPE)" = "data" ]; then
	  mkdir -p $(dir $@)
	  touch "$@"
	fi

_bcpy-pcbdraw:
	@$(eval $(call TARGET_INIT_FN,$@))
	#$./scripts/pcbdraw.sh plot business-card.kicad_pcb business-card-front.svg
	./scripts/pcbdraw.sh plot business-card.kicad_pcb business-card-front.png
	#./scripts/pcbdraw.sh plot business-card.kicad_pcb business-card-front.svg
	#./scripts/pcbdraw.sh render business-card.kicad_pcb business-card-front.svg
	#./scripts/pcbdraw.sh plot --back business-card.kicad_pcb business-card-back.svg

endif # SERVICE

# --- Build Rules (on HOST) ---
else # INSIDE_BCPY_OCI
.PHONY: ~bcpy-usage
~bcpy-usage:
	@$(BCPY_DEBUG_CMD)
	echo "$(BCPY_USAGE)"

.PHONY: ~bcpy-test ~bcpy-test-arg1 ~bcpy-test-arg1-arg2
~bcpy-test ~bcpy-test-arg1 ~bcpy-test-arg1-arg2:
	@$(eval $(call TARGET_INIT_FN,$@))
	$(BCPY_DEBUG_CMD)
	echo "TARGET_RAW=$(TARGET_RAW),TARGET_TYPE=$(TARGET_TYPE),SERVICE=$(SERVICE),SERVICE_TASK=$(SERVICE_TASK),SERVICE_TASK_ARGS=$(SERVICE_TASK_ARGS)"

endif # INSIDE_BCPY_OCI

endif # BCPY_MK
