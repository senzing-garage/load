# Makefile extensions for linux.

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

LD_LIBRARY_PATH ?= /opt/senzing/er/lib
SENZING_TOOLS_DATABASE_URL ?= sqlite3://na:na@nowhere/tmp/sqlite/G2C.db
# The SQLite file named by SENZING_TOOLS_DATABASE_URL; empty for other databases.
SENZING_TOOLS_DATABASE_FILE = $(firstword $(subst ?, ,$(patsubst sqlite3://na:na@nowhere%,%,$(filter sqlite3://na:na@nowhere%,$(SENZING_TOOLS_DATABASE_URL)))))
PATH := $(MAKEFILE_DIRECTORY)/bin:/$(HOME)/go/bin:$(PATH)

# -----------------------------------------------------------------------------
# OS specific targets
# -----------------------------------------------------------------------------

.PHONY: clean-osarch-specific
clean-osarch-specific:
	@docker rm  --force $(DOCKER_CONTAINER_NAME) 2> /dev/null || true
	@docker rmi --force $(DOCKER_IMAGE_NAME) $(DOCKER_BUILD_IMAGE_NAME) $(DOCKER_SUT_IMAGE_NAME) 2> /dev/null || true
	@rm -f  $(GOPATH)/bin/$(PROGRAM_NAME) || true
	@rm -f  $(MAKEFILE_DIRECTORY)/.coverage || true
	@rm -f  $(MAKEFILE_DIRECTORY)/coverage.html || true
	@rm -f  $(MAKEFILE_DIRECTORY)/coverage.out || true
	@rm -f  $(MAKEFILE_DIRECTORY)/cover.out || true
	@rm -fr $(TARGET_DIRECTORY) || true
	@rm -fr /tmp/sqlite || true
	@pkill godoc || true
	@docker-compose -f docker-compose.test.yaml down 2> /dev/null || true


.PHONY: check-coverage-osarch-specific
check-coverage-osarch-specific: export SENZING_LOG_LEVEL=TRACE
check-coverage-osarch-specific:
	$(if $(SENZING_TOOLS_DATABASE_FILE),@test -f '$(SENZING_TOOLS_DATABASE_FILE)' || { echo "$(SENZING_TOOLS_DATABASE_FILE) not found. Run 'make clean setup' first."; exit 1; })
	@go test -p 1 ./... -coverprofile=./cover.out -covermode=atomic -coverpkg=./...
	@$(GOBIN)/go-test-coverage --config=.github/coverage/testcoverage.yaml


.PHONY: lint-coverage-configs-osarch-specific
lint-coverage-configs-osarch-specific:
	@cmp -s .github/coverage/testcoverage.yaml .github/coverage/testcoverage-darwin.yaml || { echo ".github/coverage/testcoverage-darwin.yaml differs from testcoverage.yaml"; exit 1; }
	@cmp -s .github/coverage/testcoverage.yaml .github/coverage/testcoverage-windows.yaml || { echo ".github/coverage/testcoverage-windows.yaml differs from testcoverage.yaml"; exit 1; }
	@echo "Coverage configs are identical."


.PHONY: coverage-osarch-specific
coverage-osarch-specific: export SENZING_LOG_LEVEL=TRACE
coverage-osarch-specific:
	@go test -v -coverprofile=coverage.out -p 1 ./...
	@go tool cover -html="coverage.out" -o coverage.html
	@xdg-open $(MAKEFILE_DIRECTORY)/coverage.html


# GOLANGCI_LINT_VERSION comes from makefiles/versions.mk. The installer is
# fetched at the SAME tag it installs -- it used to come from `main`, a moving
# branch piped into `sh`.
.PHONY: dependencies-for-development-osarch-specific
dependencies-for-development-osarch-specific:
	@curl -sSfL https://raw.githubusercontent.com/golangci/golangci-lint/$(GOLANGCI_LINT_VERSION)/install.sh | sh -s -- -b $(shell go env GOPATH)/bin $(GOLANGCI_LINT_VERSION)


.PHONY: documentation-osarch-specific
documentation-osarch-specific:
	@pkill godoc || true
	@godoc &
	@xdg-open http://localhost:6060


.PHONY: hello-world-osarch-specific
hello-world-osarch-specific:
	$(info Hello World, from linux.)


.PHONY: package-osarch-specific
package-osarch-specific: docker-build-package
	@mkdir -p $(TARGET_DIRECTORY) || true
	@CONTAINER_ID=$$(docker create $(DOCKER_BUILD_IMAGE_NAME)); \
	docker cp $$CONTAINER_ID:/output/. $(TARGET_DIRECTORY)/; \
	docker rm -v $$CONTAINER_ID


.PHONY: run-osarch-specific
run-osarch-specific:
	@go run main.go


.PHONY: setup-osarch-specific
setup-osarch-specific:
	@mkdir -p /tmp/sqlite
	@cp testdata/sqlite/G2C.db /tmp/sqlite/G2C.db
	@mkdir -p $(TARGET_DIRECTORY)/$(GO_HOST_OSARCH)


.PHONY: test-osarch-specific
test-osarch-specific:
	@go test -json -v -p 1 ./... 2>&1 | tee /tmp/gotest.log | gotestfmt


.PHONY: test-verbose-osarch-specific
test-verbose-osarch-specific:
	@go test -v -p 1 ./...

# -----------------------------------------------------------------------------
# Makefile targets supported only by this platform.
# -----------------------------------------------------------------------------

.PHONY: only-linux
only-linux:
	$(info Only linux has this Makefile target.)
