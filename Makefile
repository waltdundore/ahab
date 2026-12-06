# ==============================================================================
# Ahab Control - Makefile
# ==============================================================================
# Single source of truth: ahab.conf
# Core command: make install [modules...]
# ==============================================================================

# Makefile.common removed per BLUEPRINT D-18 (single Makefile; helpers are no-ops)

# Include safety system (optional - for advanced safety checks)
-include docs/development/Makefile.safety

.PHONY: all help install clean status ssh test test-security test-security-standards test-integration-simple test-os-journey test-apache-docker test-os-versions test-e2e verify-install shellcheck-baseline test-refs test-nasa test-unit test-property audit check-prerequisites install-prerequisites network-switches network-switches-version network-switches-test milestone-1 milestone-2 milestone-3 milestone-4 milestone-5 milestone-6 milestone-7 milestone-8 milestone-status milestone-reset ctx-audit ctx-audit-check

# `make help` derives its list from the target lines themselves: every target
# carrying a `## ` comment, in every makefile make read ($(MAKEFILE_LIST) —
# this file plus the -include above). A target with no `##` comment is not
# advertised, so internals stay internal; a target that has one can never be
# left behind by the list, which is the defect class the old hand-echo list
# produced (D-45). Descriptions live beside the target, start with a verb, and
# must not contain a literal '## ' (the awk separator is greedy past the last).
help: ## Print this list, generated from the comments on the target lines
	@echo 'Ahab Control - the make surface, read from the Makefiles:'
	@echo ''
	@awk 'BEGIN {FS = ":.*## "} FNR == 1 && NR != 1 {printf "\n  from %s:\n", FILENAME} /^[a-zA-Z0-9_.-]+:.*## / {printf "  %-26s%s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ''
	@echo 'Unknown targets exit 2 (catch-all rule, D-39): a typo cannot fake success.'

# Alias for `help` (plain `make` does NOT reach this: the -include above puts
# the safety file's first target first, so .DEFAULT_GOAL is `checkpoint`).
all: help ## Print this list (alias of help; plain 'make' resolves to checkpoint)

# Extract module arguments (everything after 'install' or 'generate-compose')
MODULES := $(filter-out install generate-compose deploy,$(MAKECMDGOALS))

# ==============================================================================
# Setup Commands
# ==============================================================================

# bootstrap target RETIRED (ticket 24315): bootstrap.sh built a retired
# four-repo layout (inventory/ + config/ are real tracked dirs now) and its
# `ln -s ../ahab-inventory inventory` corrupted a real tracked dir by creating
# a stray symlink inside it. The script is removed (git history + ticket 24315
# preserve it). Setup is `make install` / the Learn Ladder (docs/learn/).

check-prerequisites: ## Check that the tools this Makefile shells out to are installed
	$(call SHOW_SECTION,Checking Ahab Prerequisites)
	@echo "→ Running: ./scripts/check-prerequisites.sh"
	@echo "   Purpose: Verify all required tools are installed"
	@./scripts/check-prerequisites.sh

install-prerequisites: ## Install Vagrant, VirtualBox, Ansible, Docker on the control node
	$(call SHOW_SECTION,Installing Ahab Prerequisites)
	@echo "→ Running: ansible-playbook playbooks/install-prerequisites.yml --ask-become-pass"
	@echo "   Purpose: Install Vagrant, VirtualBox, Ansible, Docker on the control node"
	@ansible-playbook playbooks/install-prerequisites.yml --ask-become-pass

# ==============================================================================
# Network Switch Commands (HP Aruba / Ruckus)
# ==============================================================================
# Inventory is copied from the committed example before first use:
#   cp inventory/dev/network-switches.yml.example inventory/dev/network-switches.yml

network-switches: ## Run every network-switch task against the dev inventory
	$(call SHOW_SECTION,Network Switches - All Tasks)
	@if [ ! -f inventory/dev/network-switches.yml ]; then \
		echo "❌ Missing prerequisite: inventory/dev/network-switches.yml"; \
		echo "   Fix: cp inventory/dev/network-switches.yml.example inventory/dev/network-switches.yml"; \
		exit 1; \
	fi
	@echo "→ Running: ansible-playbook -i inventory/dev/network-switches.yml playbooks/network-switches.yml"
	@ansible-playbook -i inventory/dev/network-switches.yml playbooks/network-switches.yml

network-switches-version: ## Show switch firmware versions only
	$(call SHOW_SECTION,Network Switches - Version Info)
	@if [ ! -f inventory/dev/network-switches.yml ]; then \
		echo "❌ Missing prerequisite: inventory/dev/network-switches.yml"; \
		echo "   Fix: cp inventory/dev/network-switches.yml.example inventory/dev/network-switches.yml"; \
		exit 1; \
	fi
	@ansible-playbook -i inventory/dev/network-switches.yml playbooks/network-switches.yml --tags show_version

network-switches-test: ## Test SSH connectivity to the switches
	$(call SHOW_SECTION,Network Switches - Connectivity Test)
	@if [ ! -f inventory/dev/network-switches.yml ]; then \
		echo "❌ Missing prerequisite: inventory/dev/network-switches.yml"; \
		echo "   Fix: cp inventory/dev/network-switches.yml.example inventory/dev/network-switches.yml"; \
		exit 1; \
	fi
	@ansible-playbook -i inventory/dev/network-switches.yml playbooks/network-switches.yml --tags test

# ==============================================================================
# Core Commands
# ==============================================================================

install: ## Create the workstation VM, and deploy MODULES=<names> when given
	$(call SHOW_SECTION,Ahab - Install)
	@if [ -n "$(MODULES)" ]; then \
		for m in $(MODULES); do \
			if [ ! -f "modules/$$m/module.yml" ]; then \
				echo "❌ Unknown module: $$m"; \
				echo "Valid modules: $$(for d in modules/*/; do [ -f "$$d/module.yml" ] && basename "$$d"; done | tr '\n' ' ')"; \
				exit 1; \
			fi; \
		done; \
		echo "✅ MODULES validated: $(MODULES)"; \
	fi
	@if [ -n "$(MODULES)" ]; then \
		echo "Workstation + Modules: $(MODULES)"; \
	else \
		echo "Workstation only"; \
	fi
	@echo ""
	@echo "→ Running: vagrant up --no-destroy-on-error"
	@echo "   Purpose: Create Fedora 43 VM with Docker and Ansible"
	@vagrant up --no-destroy-on-error || exit 1
	@echo ""
	@echo "→ Running: vagrant ssh -c 'sudo chown -R vagrant:vagrant /home/vagrant/ahab 2>/dev/null || true'"
	@echo "   Purpose: Fix permissions"
	@vagrant ssh -c "sudo chown -R vagrant:vagrant /home/vagrant/ahab 2>/dev/null || true"
	@echo ""
	@if [ -n "$(MODULES)" ]; then \
		echo "→ Deploying modules: $(MODULES)"; \
		echo "→ Running: vagrant ssh -c 'cd /home/vagrant/ahab && python3 scripts/generate-docker-compose.py $(MODULES)'"; \
		echo "   Purpose: Generate docker-compose.yml for modules"; \
		vagrant ssh -c "cd /home/vagrant/ahab && python3 scripts/generate-docker-compose.py $(MODULES)" || exit 1; \
		echo "→ Running: vagrant ssh -c 'cd /home/vagrant/ahab/generated && docker-compose up -d'"; \
		echo "   Purpose: Start services in Docker containers"; \
		vagrant ssh -c "cd /home/vagrant/ahab/generated && docker-compose up -d" || exit 1; \
		echo ""; \
		echo "✅ Modules deployed: $(MODULES)"; \
	fi
	@echo ""
	@echo "✅ Ready - Access: vagrant ssh"

status: ## Show workstation VM state and running containers
	$(call SHOW_SECTION,System Status)
	@echo "→ Running: vagrant status"
	@echo "   Purpose: Check workstation VM status"
	@if vagrant status 2>/dev/null | grep -q "running"; then \
		echo "✓ Workstation: Running"; \
		echo ""; \
		echo "→ Checking services..."; \
		vagrant ssh -c "docker ps --format 'table {{.Names}}\t{{.Status}}'" 2>/dev/null || echo "  No services running"; \
	elif vagrant status 2>/dev/null | grep -q "poweroff\|saved\|aborted"; then \
		echo "⚠ Workstation: Stopped"; \
		echo "  Run: make install"; \
	else \
		echo "○ Workstation: Not Created"; \
		echo "  Run: make install"; \
	fi
	@echo ""
	@echo "✅ Status Check Complete"

ssh: ## Open a shell in the workstation VM
	@echo "→ Running: vagrant ssh"
	@echo "   Purpose: SSH into workstation VM"
	@vagrant ssh

clean: ## Destroy the workstation VM and remove .vagrant
	@echo "→ Running: vagrant destroy -f"
	@echo "   Purpose: Destroy workstation VM"
	@vagrant destroy -f 2>/dev/null || true
	@rm -rf .vagrant
	@echo "✓ Clean complete"

# ==============================================================================
# Testing Commands
# ==============================================================================

test: ## Run the local suite: nasa, security standards, integration, refs, unit, accountability audit
	$(call SHOW_SECTION,Running Ahab Test Suite)
	@echo "This runs:"
	@echo "  1. NASA Power of 10 standards validation"
	@echo "  2. Security standards validation"
	@echo "  3. Simple integration tests (no VM required)"
	@echo "  4. Reference integrity (Makefile + playbooks point at real files/targets)"
	@echo "  5. Unit test suite (tests/unit/) — ticket 24317"
	@echo "  6. Accountability audit (ticket 24329: a gate nobody runs normalizes ignoring red)"
	@echo ""
	@echo "NOTE: the property suite (tests/property/) is NOT gated here — 3 suites are"
	@echo "      honest reds pending product/policy decisions (re-verified 2026-12-06 on"
	@echo "      origin/dev @ 56d2436: 9/12 pass, 3 red; see 'make test-property')."
	@echo "      Run it on demand: make test-property"
	@echo ""
	@if $(MAKE) test-nasa && $(MAKE) test-security-standards && $(MAKE) test-integration-simple && $(MAKE) test-refs && $(MAKE) test-unit && $(MAKE) audit; then \
		echo ""; \
		echo "=========================================="; \
		echo "✅ All Tests Passed"; \
		echo "=========================================="; \
		echo ""; \
		echo "Additional test commands:"; \
		echo "  make audit             - Run accountability audit"; \
		bash scripts/record-test-pass.sh; \
	else \
		echo ""; \
		echo "=========================================="; \
		echo "❌ Tests Failed"; \
		echo "=========================================="; \
		echo ""; \
		bash scripts/record-test-fail.sh; \
		exit 1; \
	fi

test-security: ## Validate security patterns without false positives
	$(call SHOW_SECTION,Security Pattern Validation)
	@echo "→ Running: ./scripts/ci/validate-security-patterns.sh"
	@echo "   Purpose: Validate security patterns without false positives"
	@if [ -f "scripts/ci/validate-security-patterns.sh" ]; then \
		./scripts/ci/validate-security-patterns.sh; \
	else \
		echo "⚠ Security validation script not found"; \
		exit 1; \
	fi

test-security-standards: ## Validate security and code-quality standards
	$(call SHOW_SECTION,Validating Security Standards)
	@echo "→ Running: bash scripts/validate-security-standards.sh"
	@echo "   Purpose: Validate security and code quality standards"
	@if [ -f "scripts/validate-security-standards.sh" ]; then \
		bash scripts/validate-security-standards.sh; \
	else \
		echo "⚠ Security standards validation script not found"; \
		exit 1; \
	fi

test-integration-simple: ## Run the simple integration tests (no VM required)
	$(call SHOW_SECTION,Running Simple Integration Tests)
	@echo "→ Running: bash tests/integration/test-apache-simple.sh"
	@echo "   Purpose: Run simple integration tests"
	@if [ -f "tests/integration/test-apache-simple.sh" ]; then \
		bash tests/integration/test-apache-simple.sh || exit 1; \
		echo "✅ Simple integration tests passed"; \
	else \
		echo "⚠ No simple integration tests found"; \
	fi

test-unit: ## Run the unit test suite (tests/unit/) — ticket 24317
	$(call SHOW_SECTION,Running Unit Test Suite)
	@echo "→ Running: tests/unit/test-*.sh"
	@echo "   Purpose: Unit tests for the dependency-audit tooling + script-usage policy"
	@fail=0; \
	for t in tests/unit/test-*.sh; do \
		echo "  → $$t"; \
		bash "$$t" || fail=1; \
	done; \
	if [ $$fail -eq 0 ]; then \
		echo "✅ Unit suite passed"; \
	else \
		echo "❌ Unit suite: one or more failures"; exit 1; \
	fi

test-property: ## Run the property test suite (tests/property/) — ticket 24312
	$(call SHOW_SECTION,Running Property Test Suite)
	@echo "→ Running: tests/property/test-*.sh"
	@echo "   Purpose: Property tests for ci-cd-enforcement + dependency-minimization"
	@echo "   NOTE: 3 suites are honest reds pending a product/policy decision (not regressions)."
	@echo "         Re-verified 2026-12-06 on origin/dev @ 56d2436 (fresh worktree): 9/12 pass,"
	@echo "         these 3 still exit 1 — the 24330 diagnosis '12/12 pass' claim did not reproduce:"
	@echo "     - test-documentation-location : 38 misplaced docs in root/docs/ (policy vs DOCUMENTATION_MAP)"
	@echo "     - test-inventory-make-commands : BLUEPRINT D-41 — inventory-* targets never implemented"
	@echo "     - test-parnas-principle        : BLUEPRINT D-29 — ahab.conf absent (M1 prerequisite)"
	@fail=0; \
	for t in tests/property/test-*.sh; do \
		case "$$t" in *.example) continue;; esac; \
		echo "  → $$t"; \
		bash "$$t" || fail=1; \
	done; \
	if [ $$fail -eq 0 ]; then \
		echo "✅ Property suite passed"; \
	else \
		echo "❌ Property suite: failures above (3 are documented reds — see NOTE)"; exit 1; \
	fi

test-os-journey: ## Run the OS install-journey integration test (VM-based; needs a running VM)
	$(call SHOW_SECTION,Running OS Install Journey Test)
	@echo "→ Running: bash tests/integration/test-os-install-journey.sh"
	@echo "   Purpose: Verify the complete install journey across Fedora/Debian/Ubuntu"
	@if ! vagrant status 2>/dev/null | grep -q "running"; then \
		echo "❌ VM not running - run: make install first"; exit 1; \
	fi
	@bash tests/integration/test-os-install-journey.sh || exit 1
	@echo "✅ OS install journey test passed"

test-apache-docker: ## Run the apache+docker integration test (VM-based; needs a running VM)
	$(call SHOW_SECTION,Running Apache+Docker Integration Test)
	@echo "→ Running: bash tests/integration/test-apache-docker.sh"
	@echo "   Purpose: Verify apache serves a containerized app in the VM"
	@if ! vagrant status 2>/dev/null | grep -q "running"; then \
		echo "❌ VM not running - run: make install first"; exit 1; \
	fi
	@bash tests/integration/test-apache-docker.sh || exit 1
	@echo "✅ Apache+docker integration test passed"

test-os-versions: ## Run the OS-versions integration test (VM-based; needs a running VM)
	$(call SHOW_SECTION,Running OS Versions Integration Test)
	@echo "→ Running: bash tests/integration/test-os-versions.sh"
	@echo "   Purpose: Verify OS version detection across the supported families"
	@if ! vagrant status 2>/dev/null | grep -q "running"; then \
		echo "❌ VM not running - run: make install first"; exit 1; \
	fi
	@bash tests/integration/test-os-versions.sh || exit 1
	@echo "✅ OS versions integration test passed"

test-e2e: ## Run the e2e test suite (VM-based; needs a running VM) — ticket 24330
	$(call SHOW_SECTION,Running E2E Test Suite)
	@echo "→ Running: tests/e2e/test-*.sh"
	@echo "   Purpose: End-to-end workstation + apache e2e tests inside the VM"
	@if ! vagrant status 2>/dev/null | grep -q "running"; then \
		echo "❌ VM not running - run: make install first"; exit 1; \
	fi
	@fail=0; \
	for t in tests/e2e/test-*.sh; do \
		echo "  → $$t"; \
		bash "$$t" || fail=1; \
	done; \
	if [ $$fail -eq 0 ]; then \
		echo "✅ E2E suite passed"; \
	else \
		echo "❌ E2E suite: one or more failures"; exit 1; \
	fi

shellcheck-baseline: ## Regenerate .shellcheck-baseline (ratchet style debt down; syntax errors are never baselined)
	@find . -name '*.sh' -type f -not -path './.git/*' -not -path './modules/*' -print0 | xargs -0 -n 1 shellcheck --severity=warning --format=gcc 2>/dev/null | grep -E '\.sh:[0-9]+:[0-9]+:' | awk -F: '{f=$$1; if (match($$0, /SC[0-9]+/)) print f":SC" substr($$0, RSTART+2, RLENGTH-2)}' | sort -u > .shellcheck-baseline
	@echo "✅ .shellcheck-baseline regenerated: $$(wc -l < .shellcheck-baseline | tr -d ' ') file:code pairs (syntax errors excluded — they always fail)"

verify-install: ## Verify a built install: VM running + core components answer (fails loudly)
	$(call SHOW_SECTION,Verifying Installation)
	@if ! vagrant status 2>/dev/null | grep -q "running"; then \
		echo "❌ VM not running - run: make install first"; exit 1; \
	fi
	@vagrant ssh -c 'docker info >/dev/null 2>&1 && echo "✅ docker answers in VM" || { echo "❌ docker not answering in VM"; exit 1; }'
	@echo "✅ verify-install: core checks passed"

test-refs: ## Fail if the Makefile or playbooks point at missing files or targets
	$(call SHOW_SECTION,Reference Integrity Check)
	@echo "→ Running: bash scripts/ci/check-file-refs.sh"
	@echo "   Purpose: Fail if the Makefile or playbooks reference missing files or make targets"
	@if [ -f "scripts/ci/check-file-refs.sh" ]; then \
		bash scripts/ci/check-file-refs.sh; \
	else \
		echo "❌ Reference check script not found"; \
		exit 1; \
	fi

ctx-audit:
	$(call SHOW_SECTION,Context Consumption Audit)
	@echo "→ Running: node scripts/ctx-audit.mjs summary --sessions 10"
	@echo "   Purpose: Report where recent pi session context is being spent"
	@if [ -f "scripts/ctx-audit.mjs" ]; then \
		node scripts/ctx-audit.mjs summary --sessions 10; \
	else \
		echo "❌ Context audit script not found"; \
		exit 1; \
	fi

ctx-audit-check:
	$(call SHOW_SECTION,Context Budget Check)
	@echo "→ Running: node scripts/ctx-audit.mjs summary --sessions 10 --fail-over 150000"
	@echo "   Purpose: Fail if any recent session peaks above 150k context tokens"
	@if [ -f "scripts/ctx-audit.mjs" ]; then \
		node scripts/ctx-audit.mjs summary --sessions 10 --fail-over 150000; \
	else \
		echo "❌ Context audit script not found"; \
		exit 1; \
	fi

test-nasa: ## Validate code against the NASA Power of 10 standards
	$(call SHOW_SECTION,Validating NASA Power of 10 Standards)
	@echo "→ Running: bash scripts/validate-nasa-standards.sh"
	@echo "   Purpose: Validate code compliance with NASA safety-critical standards"
	@if [ -f "scripts/validate-nasa-standards.sh" ]; then \
		bash scripts/validate-nasa-standards.sh || exit 1; \
		echo "✅ NASA Power of 10 standards validation passed"; \
	else \
		echo "❌ NASA validation script not found"; \
		exit 1; \
	fi

test-workstation: ## Run the in-VM suite from the host (needs a running VM)
	$(call SHOW_SECTION,Testing Workstation VM Environment)
	@echo "→ Running: vagrant ssh -c 'cd /home/vagrant/ahab && make test-on-workstation'"
	@echo "   Purpose: Validate workstation environment before physical deployment"
	@if ! vagrant status 2>/dev/null | grep -q "running"; then \
		echo "❌ Workstation not running - Run: make install"; \
		exit 1; \
	fi
	@vagrant ssh -c "cd /home/vagrant/ahab && make test-on-workstation"
	@echo "✅ Workstation validation complete"

test-on-workstation: ## Run the suite inside the workstation VM
	$(call SHOW_SECTION,Running Tests ON Workstation VM)
	@echo "This validates the actual deployment environment:"
	@echo "  1. Fedora 43 environment validation"
	@echo "  2. Docker functionality testing"
	@echo "  3. Service deployment testing"
	@echo "  4. Ansible execution testing"
	@echo "  5. Security validation"
	@echo ""
	@if [ -f "tests/workstation/test-environment.sh" ]; then \
		bash tests/workstation/test-environment.sh || exit 1; \
	else \
		echo "⚠ Workstation environment tests not found"; \
	fi
	@if [ -f "tests/workstation/test-docker.sh" ]; then \
		bash tests/workstation/test-docker.sh || exit 1; \
	else \
		echo "⚠ Workstation Docker tests not found"; \
	fi
	@echo "✅ All workstation tests passed"

# ==============================================================================
# Milestone Commands - 8-Step Deployment Pipeline
# ==============================================================================

milestone-1: ## Verify the workstation installation (pipeline step 1)
	$(call SHOW_SECTION,Milestone 1 - Workstation Installation Verification)
	@echo "→ Running: ./scripts/milestone-1-verify-workstation.sh"
	@echo "   Purpose: Verify workstation is properly installed and configured"
	@./scripts/milestone-1-verify-workstation.sh

# Milestones 2-8 are part of the 8-step pipeline (see milestone-status.sh)
# but are not yet implemented. They fail LOUDLY via a shared helper instead of
# pointing at scripts that do not exist (D-39: no fabricated success).
milestone-2: ## Step 2: define the target server (not built yet; exits non-zero)
	$(call SHOW_SECTION,Milestone 2 - Target Server Definition)
	@./scripts/lib/milestone-not-implemented.sh 2 "Target Server Definition"

milestone-3: ## Step 3: verify connectivity (not built yet; exits non-zero)
	$(call SHOW_SECTION,Milestone 3 - Connectivity Verification)
	@./scripts/lib/milestone-not-implemented.sh 3 "Connectivity Verification"

milestone-4: ## Step 4: deploy to a Vagrant test host (not built yet; exits non-zero)
	$(call SHOW_SECTION,Milestone 4 - Vagrant Test Deployment)
	@./scripts/lib/milestone-not-implemented.sh 4 "Vagrant Test Deployment"

milestone-5: ## Step 5: verify the playbooks (not built yet; exits non-zero)
	$(call SHOW_SECTION,Milestone 5 - Playbook Verification)
	@./scripts/lib/milestone-not-implemented.sh 5 "Playbook Verification"

milestone-6: ## Step 6: deploy to a real server (not built yet; exits non-zero)
	$(call SHOW_SECTION,Milestone 6 - Real Server Deployment)
	@./scripts/lib/milestone-not-implemented.sh 6 "Real Server Deployment"

milestone-7: ## Step 7: verify the final system (not built yet; exits non-zero)
	$(call SHOW_SECTION,Milestone 7 - Final System Verification)
	@./scripts/lib/milestone-not-implemented.sh 7 "Final System Verification"

milestone-8: ## Step 8: declare production readiness (not built yet; exits non-zero)
	$(call SHOW_SECTION,Milestone 8 - Production Readiness)
	@./scripts/lib/milestone-not-implemented.sh 8 "Production Readiness"

milestone-status: ## Show progress through the 8 deployment steps
	$(call SHOW_SECTION,Milestone Progress Status)
	@echo "→ Running: ./scripts/milestone-status.sh"
	@echo "   Purpose: Show current progress through deployment pipeline"
	@./scripts/milestone-status.sh

milestone-reset: ## Reset milestone progress (not built yet; exits non-zero)
	$(call SHOW_SECTION,Reset Milestone Progress)
	@./scripts/lib/milestone-not-implemented.sh reset "Reset Milestone Progress"

# ==============================================================================
# Audit Commands
# ==============================================================================

audit: ## Run the accountability and empathy audit over the code
	$(call SHOW_SECTION,Running Accountability Audit)
	@echo "→ Running: bash scripts/audit-accountability.sh"
	@echo "   Purpose: Audit code for accountability and empathy standards"
	@bash scripts/audit-accountability.sh

.PHONY: audit-deps
audit-deps:
	$(call SHOW_SECTION,Running Dependency Minimization Audit)
	@echo "→ Running: bash scripts/audit-dependencies.sh"
	@echo "   Purpose: Verify the Make-only, minimal-dependencies principle (NASA Rule 4)"
	@bash scripts/audit-dependencies.sh

# ==============================================================================
# Secrets Management Commands
# ==============================================================================

.PHONY: setup-secrets check-secrets-access test-security-real test-security-sanitized

setup-secrets: ## Set up the private secrets repository integration
	@echo "→ Running: ./scripts/setup-secrets-repo.sh"
	@echo "   Purpose: Set up private secrets repository integration"
	@./scripts/setup-secrets-repo.sh

check-secrets-access: ## Check access to the private secrets repository
	@echo "→ Running: ./scripts/setup-secrets-repo.sh check"
	@echo "   Purpose: Check if private secrets repository is accessible"
	@./scripts/setup-secrets-repo.sh check

test-security-real: ## Run secret-detection tests against real patterns (private repo)
	@echo "→ Running: ./tests/property/test-secret-detection.sh"
	@echo "   Purpose: Run security tests with real patterns (requires private repo)"
	@if [ -f tests/property/test-secret-detection.sh ]; then \
		./tests/property/test-secret-detection.sh; \
	else \
		echo "Real patterns not available. Run 'make setup-secrets' first."; \
		exit 1; \
	fi

test-security-sanitized: ## Run secret-detection tests against sanitized example patterns
	@echo "→ Running: ./tests/property/test-secret-detection.sh.example"
	@echo "   Purpose: Run security tests with sanitized patterns (public)"
	@if [ -f tests/property/test-secret-detection.sh.example ]; then \
		./tests/property/test-secret-detection.sh.example; \
	else \
		echo "Example file not found. Run 'make setup-secrets' to create it."; \
		exit 1; \
	fi

# ==============================================================================
# Inventory Commands (BLUEPRINT D-41 / inventory-management-gui Property 18)
# ==============================================================================
# Inventory operations run through make with ansible directly — never wrapped
# in `vagrant ssh` (the control node runs ansible against the inventory).

.PHONY: inventory-list inventory-test inventory-validate

inventory-list: ## List inventory environments and their hosts-file status
	@echo "Inventory environments:"
	@for env in dev prod workstation; do \
		if [ -f "inventory/$$env/hosts.yml" ]; then \
			echo "  $$env: hosts.yml present"; \
		elif [ -f "inventory/$$env/hosts.yml.example" ]; then \
			echo "  $$env: example only — cp inventory/$$env/hosts.yml.example inventory/$$env/hosts.yml"; \
		else \
			echo "  $$env: no inventory committed"; \
		fi; \
	done

inventory-test: ## Test connectivity to inventory hosts: make inventory-test ENV=dev [HOST=name]
	@if [ -z "$(ENV)" ]; then \
		echo "❌ ENV parameter required — usage: make inventory-test ENV=<dev|prod|workstation> [HOST=<hostname>]"; \
		exit 1; \
	fi
	@if [ ! -f "inventory/$(ENV)/hosts.yml" ]; then \
		echo "❌ Inventory file not found: inventory/$(ENV)/hosts.yml"; \
		echo "   Fix: cp inventory/$(ENV)/hosts.yml.example inventory/$(ENV)/hosts.yml"; \
		exit 1; \
	fi
	@echo "→ Running: ansible all -i inventory/$(ENV)/hosts.yml -m ping $(if $(HOST),--limit $(HOST),)"
	@ansible all -i "inventory/$(ENV)/hosts.yml" -m ping $(if $(HOST),--limit $(HOST),)

inventory-validate: ## Validate an inventory environment: make inventory-validate ENV=dev
	@if [ -z "$(ENV)" ]; then \
		echo "❌ ENV parameter required — usage: make inventory-validate ENV=<dev|prod|workstation>"; \
		exit 1; \
	fi
	@if [ ! -f "inventory/$(ENV)/hosts.yml" ]; then \
		echo "❌ Inventory file not found: inventory/$(ENV)/hosts.yml"; \
		echo "   Fix: cp inventory/$(ENV)/hosts.yml.example inventory/$(ENV)/hosts.yml"; \
		exit 1; \
	fi
	@echo "→ Running: ansible-inventory -i inventory/$(ENV)/hosts.yml --list"
	@ansible-inventory -i "inventory/$(ENV)/hosts.yml" --list

# ==============================================================================
# Pre-Release Validators (ticket 24311-d)
# ==============================================================================
# NOT wired into `make test`: both validators fail on a clean tree
# (validate-documentation: 314 errors; validate-code-compliance: 26 errors —
# measured 2026 on branch fix/property-tests-consensus). Wire in only after
# the underlying doc/code debt is paid down; do not suppress or force-wire.

.PHONY: test-validators

test-validators: ## Run the pre-release validators (documentation + code compliance)
	@echo "→ Running: bash scripts/validators/validate-documentation.sh"
	@bash scripts/validators/validate-documentation.sh
	@echo "→ Running: bash scripts/validators/validate-code-compliance.sh"
	@bash scripts/validators/validate-code-compliance.sh

# D-39 / BLUEPRINT law 11: loud-failing catch-all (replaces the two silent
# `%: @:` no-ops that once let ANY unknown target "succeed" — a cheat vector:
# a model ran `make <anything>` and reported fabricated success). One
# authoritative rule, at the END of the file; real targets above always win.
# Module installs dispatch via `make install MODULES=<names>`, never via
# positional target words — a bare word here is a typo and must exit non-zero.
%: ; @echo "make: no such target: $@ — run 'make help' for real targets" >&2; exit 2