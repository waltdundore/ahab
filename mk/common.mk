# ==============================================================================
# ahab/mk/common.mk — the estate's shared make vocabulary (ticket 24052).
# ==============================================================================
# Canonical copy lives in ahab. Every other repo VENDORS this file verbatim
# (`make mk-vendor`) and proves it has not drifted (`make mk-drift-check`).
#
# A repo includes this file and overrides the HOOK_* variables below to speak
# the shared names with its own verbs. A repo that already provides a shared
# name sets PROVIDES_<NAME> := 1 before including and keeps its own target;
# the vocabulary still names it, the recipe stays the repo's.
#
# Shared vocabulary (same words in every repo):
#   help            <=15 plain-English lines: what can I do here?
#   help-all        every target with a ## comment, one plain-English line each
#   doctor          is this box/repo ready? names every gap and its repair
#   gate            the local mirror of CI: stops at the first failing step
#   status          what is up right now?
#   lab-up          build / bring up this repo's lab
#   lab-check       is the lab healthy right now?
#   lab-down        tear this repo's lab down
#   deploy          deploy ONE fleet service: make deploy SERVICE=<name>
#   check           check ONE fleet service: make check SERVICE=<name>
# Every shared target ends by saying what happened and what to do next.
# ==============================================================================

# --- hooks: what each shared target runs in THIS repo (set before include) ----
HOOK_DOCTOR    ?= ./scripts/check-prerequisites.sh
HOOK_GATE      ?= make test
HOOK_STATUS    ?= make status
HOOK_LAB_UP    ?= make install
HOOK_LAB_CHECK ?= make status
HOOK_LAB_DOWN  ?= make clean
HOOK_DEPLOY    ?= echo "no fleet in this repo; the fleet write path is dundore-homelab: make converge HOST=<host> TAGS=<tag> APPLY=1"
HOOK_CHECK     ?= $(HOOK_DEPLOY)

# Where a sibling ahab checkout lives, for vendoring + drift checks.
AHAB_CHECKOUT ?= ../ahab

# --- help-all: the full menu ---------------------------------------------------
help-all: ## every target with a ## comment, in every makefile make reads
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_.-]+:.*## / {if (!seen[FILENAME]++) printf "\n  from %s:\n", FILENAME; printf "  %-26s%s\n", $$1, $$2}' $(MAKEFILE_LIST)

# --- shared vocabulary ---------------------------------------------------------
ifndef PROVIDES_DOCTOR
doctor: ## is this box/repo ready? names every gap and its repair command
	@echo "doctor: running this repo's prerequisite check"
	@$(HOOK_DOCTOR)
	@echo "doctor: done — anything above is a gap; its repair is named in that output"
endif

ifndef PROVIDES_GATE
gate: ## the local mirror of CI: stops at the first failing step, named
	@echo "gate: running this repo's CI mirror"
	@$(HOOK_GATE)
	@echo "gate: green — safe to push; a red step above is the blocker, named"
endif

ifndef PROVIDES_STATUS
status: ## what is up right now?
	@$(HOOK_STATUS)
endif

ifndef PROVIDES_LAB_UP
lab-up: ## build / bring up this repo's lab
	@echo "lab-up: bringing up this repo's lab"
	@$(HOOK_LAB_UP)
	@echo "lab-up: done — make lab-check to prove it is healthy"
endif

ifndef PROVIDES_LAB_CHECK
lab-check: ## is the lab healthy right now?
	@$(HOOK_LAB_CHECK)
endif

ifndef PROVIDES_LAB_DOWN
lab-down: ## tear this repo's lab down
	@echo "lab-down: tearing down this repo's lab"
	@$(HOOK_LAB_DOWN)
	@echo "lab-down: done — make lab-up to bring it back"
endif

deploy: ## deploy ONE fleet service: make deploy SERVICE=<name>
	@[ -n "$(SERVICE)" ] || { echo "usage: make deploy SERVICE=<name> (the service list lives in inventory/fleet.yml)"; exit 2; }
	@echo "deploy: SERVICE=$(SERVICE)"
	@$(HOOK_DEPLOY)

check: ## check ONE fleet service: make check SERVICE=<name>
	@[ -n "$(SERVICE)" ] || { echo "usage: make check SERVICE=<name> (the service list lives in inventory/fleet.yml)"; exit 2; }
	@echo "check: SERVICE=$(SERVICE)"
	@$(HOOK_CHECK)

# --- vendoring hygiene ---------------------------------------------------------
mk-vendor: ## copy the canonical common.mk from ahab into this repo's mk/
	@test -f "$(AHAB_CHECKOUT)/mk/common.mk" || { echo "mk-vendor: no canonical ahab/mk/common.mk at $(AHAB_CHECKOUT); set AHAB_CHECKOUT=/path/to/ahab"; exit 2; }
	@mkdir -p mk && cp "$(AHAB_CHECKOUT)/mk/common.mk" mk/common.mk && echo "mk-vendor: mk/common.mk refreshed from $(AHAB_CHECKOUT)"

ifeq ($(IS_AHAB),1)
mk-drift-check: ## vendored mk/common.mk matches ahab canonical, or DRIFT + exit 1
	@echo "mk-drift-check: canonical copy (this repo IS ahab); nothing to compare"
else
mk-drift-check: ## vendored mk/common.mk matches ahab canonical, or DRIFT + exit 1
	@test -f "$(AHAB_CHECKOUT)/mk/common.mk" || { echo "mk-drift-check: skipped: no sibling ahab checkout at $(AHAB_CHECKOUT)"; exit 0; }
	@cmp -s mk/common.mk "$(AHAB_CHECKOUT)/mk/common.mk" \
		&& echo "mk-drift-check: IN SYNC with $(AHAB_CHECKOUT)/mk/common.mk" \
		|| { echo "mk-drift-check: DRIFT — mk/common.mk differs from the canonical; re-vendor with make mk-vendor"; exit 1; }
endif
