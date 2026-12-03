# Makefile extensions for windows.

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

SENZING_TOOLS_DATABASE_URL ?= sqlite3://na:na@nowhere/C:\Temp\sqlite\G2C.db
# The SQLite file named by SENZING_TOOLS_DATABASE_URL; empty for other databases.
SENZING_TOOLS_DATABASE_FILE = $(firstword $(subst ?, ,$(patsubst sqlite3://na:na@nowhere/%,%,$(filter sqlite3://na:na@nowhere/%,$(SENZING_TOOLS_DATABASE_URL)))))

# cgo settings for the Senzing SDK, matching .github/workflows/go-test-windows.yaml.
SENZING_PATH ?= $(USERPROFILE)\Senzing
CGO_CFLAGS ?= -g -I$(SENZING_PATH)\er\sdk\c
CGO_LDFLAGS ?= -L$(SENZING_PATH)\er\lib -lSz
export CGO_CFLAGS
export CGO_LDFLAGS
# Test binaries load Sz.dll at run time, as the workflow's PATH step allows.
PATH := $(SENZING_PATH)\er\lib;$(PATH)
export PATH

# cmd reads `/` as a switch, so paths given to cmd built-ins use `\`.
WIN_GOPATH = $(subst /,\,$(GOPATH))
WIN_MAKEFILE_DIRECTORY = $(subst /,\,$(MAKEFILE_DIRECTORY))
WIN_TARGET_DIRECTORY = $(subst /,\,$(TARGET_DIRECTORY))

# -----------------------------------------------------------------------------
# OS specific targets
# -----------------------------------------------------------------------------

.PHONY: clean-osarch-specific
clean-osarch-specific:
	-@del /F /Q "$(WIN_GOPATH)\bin\$(PROGRAM_NAME).exe"
	-@del /F /Q "$(WIN_MAKEFILE_DIRECTORY)\coverage.html"
	-@del /F /Q "$(WIN_MAKEFILE_DIRECTORY)\coverage.out"
	-@del /F /Q "$(WIN_MAKEFILE_DIRECTORY)\cover.out"
	-@if exist "$(WIN_TARGET_DIRECTORY)" rmdir /S /Q "$(WIN_TARGET_DIRECTORY)"
	@if exist C:\Temp\sqlite rmdir /S /Q C:\Temp\sqlite
	-@taskkill /f /t /im godoc
	-@docker-compose -f docker-compose.test.yaml down


.PHONY: check-coverage-osarch-specific
check-coverage-osarch-specific: export SENZING_LOG_LEVEL=TRACE
check-coverage-osarch-specific:
	$(if $(SENZING_TOOLS_DATABASE_FILE),@if not exist "$(SENZING_TOOLS_DATABASE_FILE)" (echo $(SENZING_TOOLS_DATABASE_FILE) not found. Run 'make clean setup' first. & exit 1))
	@go test -p 1 ./... -coverprofile=./cover.out -covermode=atomic -coverpkg=./...
	@$(GOBIN)/go-test-coverage --config=.github/coverage/testcoverage-windows.yaml


.PHONY: lint-coverage-configs-osarch-specific
lint-coverage-configs-osarch-specific:
	@fc /b .github\coverage\testcoverage.yaml .github\coverage\testcoverage-darwin.yaml > nul || (echo .github\coverage\testcoverage-darwin.yaml differs from testcoverage.yaml & exit 1)
	@fc /b .github\coverage\testcoverage.yaml .github\coverage\testcoverage-windows.yaml > nul || (echo .github\coverage\testcoverage-windows.yaml differs from testcoverage.yaml & exit 1)
	@echo Coverage configs are identical.


.PHONY: coverage-osarch-specific
coverage-osarch-specific:
	@go test -v -coverprofile=coverage.out -p 1 ./...
	@go tool cover -html="coverage.out" -o coverage.html
	@explorer file://$(MAKEFILE_DIRECTORY)/coverage.html


.PHONY: docker-build-osarch-specific
docker-build-osarch-specific:
	@docker build \
		--tag $(DOCKER_IMAGE_NAME) \
		--tag $(DOCKER_IMAGE_NAME):$(BUILD_VERSION) \
		.


.PHONY: documentation-osarch-specific
documentation-osarch-specific:
	-@taskkill /f /t /im godoc
	@start /b godoc
	@explorer http://localhost:6060


.PHONY: hello-world-osarch-specific
hello-world-osarch-specific:
	$(info Hello World, from windows.)


.PHONY: package-osarch-specific
package-osarch-specific:
	$(info No packaging for windows)


.PHONY: run-osarch-specific
run-osarch-specific:
	@go run main.go


.PHONY: setup-osarch-specific
setup-osarch-specific:
	@if not exist C:\Temp\sqlite mkdir C:\Temp\sqlite
	@copy /Y testdata\sqlite\G2C.db C:\Temp\sqlite\G2C.db
	@if not exist "$(WIN_TARGET_DIRECTORY)\$(GO_HOST_OSARCH)" mkdir "$(WIN_TARGET_DIRECTORY)\$(GO_HOST_OSARCH)"


.PHONY: test-osarch-specific
test-osarch-specific:
	@go test -json -v -p 1 ./... 2>&1 | tee /tmp/gotest.log | gotestfmt


.PHONY: test-verbose-osarch-specific
test-verbose-osarch-specific:
	@go test -v -p 1 ./...

# -----------------------------------------------------------------------------
# Makefile targets supported only by this platform.
# -----------------------------------------------------------------------------

.PHONY: only-windows
only-windows:
	$(info Only windows has this Makefile target.)
