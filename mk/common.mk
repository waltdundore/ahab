# ==============================================================================
# mk/common.mk — the shared make vocabulary (one home for every repo)
# ==============================================================================
# Source of truth: ahab, mk/common.mk. Repos vendor a copy — do not edit it:
#
#   cp <ahab>/mk/common.mk <your-repo>/mk/common.mk
#   # in <your-repo>/Makefile:   include mk/common.mk
#
# Drift check:  bash mk/drift-check.sh <your-repo>/mk/common.mk <ahab> [ref]
# Hook contract: mk/README.md.
#
# Comment tags (a description must never contain the string '## '):
#   target: ##H plain-English description   -> shows in `make help` (menu)
#   target: ##  any description             -> shows in `make help-all`
#
# Compatible with GNU make 3.81 (macOS default) and 4.x. Recipes run under
# /bin/bash (SHELL is set below), so bashisms are allowed inside recipes.

SHELL := /bin/bash

# --- done: the closing line every verb ends with ----------------------------
# The hook sets three target-specific variables, then calls $(call done):
#
#   my-verb-impl: COMMON_MK_DONE_WHAT    = what just happened
#   my-verb-impl: COMMON_MK_DONE_SUCCESS = what success looks like
#   my-verb-impl: COMMON_MK_DONE_NEXT    = what to do next
#   my-verb-impl:
#       ...the work...
#       $(call done)

define done
	@echo "Done: $(COMMON_MK_DONE_WHAT)"
	@echo "Success looks like: $(COMMON_MK_DONE_SUCCESS)"
	@echo "Next: $(COMMON_MK_DONE_NEXT)"
endef

# --- the menus ---------------------------------------------------------------

# Targets claimed in COMMON_MK_NATIVE_VERBS are skipped *only when the line
# comes from common.mk itself*: its dispatcher lines for those verbs are
# commented but not defined, and the menus must show what make actually has.
# The repo's own native target (in its own Makefile) is still listed.
# A verb line from common.mk is also skipped unless the repo claimed it in
# COMMON_MK_VERBS: an unclaimed dispatcher only fails, so the menu must not
# offer it. help and help-all are always shown.
help: ##H Show the short menu of what this repo can do
	@awk -v lim=13 -v skip=" $(COMMON_MK_NATIVE_VERBS) " -v claim=" help help-all $(COMMON_MK_VERBS) " '/^[a-zA-Z0-9_.-]+:.*##H / { \
		t = $$0; sub(/:.*/, "", t); \
		if (index(skip, " " t " ") > 0 && FILENAME ~ /common\.mk$$/) next; \
		if (index(claim, " " t " ") == 0 && FILENAME ~ /common\.mk$$/) next; \
		d = $$0; sub(/^.*##H /, "", d); \
		n++; \
		if (n <= lim) printf "  %-26s %s\n", t, d; \
		else more++ \
	} \
	END { \
		if (n == 0) print "  (no targets tagged ##H in this repo yet)"; \
		else if (more) printf "  (%d more targets hidden - see make help-all)\n", more \
	}' $(MAKEFILE_LIST)
	@echo "make help-all for everything"

help-all: ##H List every documented target, grouped by file
	@awk -v skip=" $(COMMON_MK_NATIVE_VERBS) " -v claim=" help help-all $(COMMON_MK_VERBS) " 'FNR == 1 && NR != 1 {printf "\n  from %s:\n", FILENAME} \
	/^[a-zA-Z0-9_.-]+:.*##/ { \
		t = $$0; sub(/:.*/, "", t); \
		if (index(skip, " " t " ") > 0 && FILENAME ~ /common\.mk$$/) next; \
		if (index(claim, " " t " ") == 0 && FILENAME ~ /common\.mk$$/) next; \
		d = $$0; sub(/^.*##/, "", d); sub(/^H /, "", d); \
		printf "  %-26s %s\n", t, d \
	}' $(MAKEFILE_LIST)

# --- the verbs: thin dispatchers to repo-provided <verb>-impl hooks ---------
# A repo implements a verb by (1) listing it in COMMON_MK_VERBS and
# (2) providing a <verb>-impl target that ends with $(call done).
# Calling a verb the repo has not claimed fails loudly with a clear message.
#
# Repos that already own a target with a verb's name (e.g. ahab's `status`)
# list it in COMMON_MK_NATIVE_VERBS *before* including this file; the
# dispatcher for that verb is then not defined and the native target wins.

define common-mk-run
	@if ! printf '%s\n' $(COMMON_MK_VERBS) | grep -qx '$(1)'; then \
		echo "make $(1): this repo does not implement $(1)." >&2; \
		echo "  Add a '$(1)-impl' hook and list $(1) in COMMON_MK_VERBS - see mk/README.md." >&2; \
		exit 1; \
	fi
	@$(MAKE) --no-print-directory $(1)-impl
endef

.PHONY: help help-all doctor gate lab-up lab-check lab-down status deploy check

ifeq ($(filter doctor,$(COMMON_MK_NATIVE_VERBS)),)
doctor: ##H Run this repo's health and prerequisite checks
	@$(call common-mk-run,doctor)
endif

ifeq ($(filter gate,$(COMMON_MK_NATIVE_VERBS)),)
gate: ##H Run the quality gate before anything is deployed
	@$(call common-mk-run,gate)
endif

ifeq ($(filter lab-up,$(COMMON_MK_NATIVE_VERBS)),)
lab-up: ##H Bring the lab up
	@$(call common-mk-run,lab-up)
endif

ifeq ($(filter lab-check,$(COMMON_MK_NATIVE_VERBS)),)
lab-check: ##H Verify the lab is healthy
	@$(call common-mk-run,lab-check)
endif

ifeq ($(filter lab-down,$(COMMON_MK_NATIVE_VERBS)),)
lab-down: ##H Tear the lab down
	@$(call common-mk-run,lab-down)
endif

ifeq ($(filter status,$(COMMON_MK_NATIVE_VERBS)),)
status: ##H Show what is running
	@$(call common-mk-run,status)
endif

ifeq ($(filter deploy,$(COMMON_MK_NATIVE_VERBS)),)
deploy: ##H Deploy one service (requires SERVICE=name)
	@if [ -z "$(SERVICE)" ]; then \
		echo "usage: make deploy SERVICE=<service-name>" >&2; \
		echo "  deploys a single service; SERVICE is required." >&2; \
		echo "  example: make deploy SERVICE=<name>" >&2; \
		exit 2; \
	fi
	@$(call common-mk-run,deploy)
endif

ifeq ($(filter check,$(COMMON_MK_NATIVE_VERBS)),)
check: ##H Check one service (requires SERVICE=name)
	@if [ -z "$(SERVICE)" ]; then \
		echo "usage: make check SERVICE=<service-name>" >&2; \
		echo "  checks a single service; SERVICE is required." >&2; \
		echo "  example: make check SERVICE=<name>" >&2; \
		exit 2; \
	fi
	@$(call common-mk-run,check)
endif