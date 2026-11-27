GOPACKAGE=github.com/forceu/trackshare
BUILD_FLAGS=-ldflags="-s -w -X '$(GOPACKAGE)/internal/environment.Builder=Make Script' -X '$(GOPACKAGE)/internal/environment.BuildTime=$(shell date)'"
BUILD_FLAGS_DEBUG=-ldflags="-X '$(GOPACKAGE)/internal/environment.Builder=Make Script' -X '$(GOPACKAGE)/internal/environment.BuildTime=$(shell date)'"
DOCKER_IMAGE_NAME=trackshare

# Check for docker, then podman, otherwise use what the user provided
ifeq ($(origin CONTAINER_TOOL), undefined)
    CONTAINER_TOOL := $(shell command -v docker 2> /dev/null || command -v podman 2> /dev/null)
endif

# Fallback if neither is found and nothing was provided
CONTAINER_TOOL ?= docker


# Default target
.PHONY: all
all: build


.PHONY: build
# Build Trackshare binary
build : 
	@echo "Building binary..."
	@echo
	go generate ./...
	CGO_ENABLED=0 go build $(BUILD_FLAGS) -o ./trackshare $(GOPACKAGE)/cmd/trackshare
	
.PHONY: build-cli
# Build Trackshare-CLI binary
build-cli : 
	@echo "Building CLI binary..."
	@echo
	go generate ./...
	CGO_ENABLED=0 go build $(BUILD_FLAGS) -o ./trackshare-cli $(GOPACKAGE)/cmd/cli-uploader

.PHONY: build-debug
# Build Trackshare binary
build-debug : 
	@echo "Building binary with debug info..."
	@echo
	go generate ./...
	CGO_ENABLED=0 go build $(BUILD_FLAGS_DEBUG) -o ./trackshare $(GOPACKAGE)/cmd/trackshare

.PHONY: coverage
coverage:
	@echo Generating coverage
	@echo
	go generate ./...
	TRACKSHARE_AWS_BUCKET="trackshare" TRACKSHARE_AWS_REGION="eu-central-1" TRACKSHARE_AWS_KEY="keyid" TRACKSHARE_AWS_KEY_SECRET="secret" go test ./... -parallel 8 --tags=test,awstest -coverprofile=/tmp/coverage1.out && go tool cover -html=/tmp/coverage1.out

.PHONY: coverage-specific
coverage-specific:
	@echo Generating coverage for "$(TEST_PACKAGE)"
	@echo
	go generate ./...
	go test  $(GOPACKAGE)/$(TEST_PACKAGE)/... -parallel 8 --tags=test,awsmock -coverprofile=/tmp/coverage2.out && go tool cover -html=/tmp/coverage2.out	


.PHONY: coverage-all
coverage-all:
	@echo Generating coverage
	@echo
	go generate ./...
	TRACKSHARE_AWS_BUCKET="trackshare" TRACKSHARE_AWS_REGION="eu-central-1" TRACKSHARE_AWS_KEY="keyid" TRACKSHARE_AWS_KEY_SECRET="secret" go test ./... -parallel 8 --tags=test,awstest -coverprofile=/tmp/coverage1.out && go tool cover -html=/tmp/coverage1.out


.PHONY: test
test:
	@echo Testing with AWS mock 
	@echo
	go generate ./...
	go test ./... -parallel 8 --tags=test,awsmock


.PHONY: test-specific
test-specific:
	@echo Testing package "$(TEST_PACKAGE)"
	@echo
	go generate ./...
	go test $(GOPACKAGE)/$(TEST_PACKAGE)/... -parallel 8 -count=1 --tags=test,awsmock


.PHONY: test-all
test-all:
	@echo Testing all tags 
	@echo
	go generate ./...
	go test ./... -parallel 8 --tags=test,noaws
	go test ./... -parallel 8 --tags=test,awsmock
	TRACKSHARE_AWS_BUCKET="trackshare" TRACKSHARE_AWS_REGION="eu-central-1" TRACKSHARE_AWS_KEY="keyid" TRACKSHARE_AWS_KEY_SECRET="secret" go test ./... -parallel 8 --tags=test,awstest

.PHONY: update-changelog
update-changelog:
	@echo Updaing changelog
	@echo
	go run "./build/go-generate/updateChangelog.go"

.PHONY: clean
# Deletes binary
clean:
	@echo "Cleaning up..."
	rm -f $(OUTPUT_BIN)

.PHONY: docker-build
# Create a Docker image
# Use make docker-build CONTAINER_TOOL=podman for podman instead of Docker
docker-build: build
	@echo "Building container image..."
	$(CONTAINER_TOOL) build . -t $(DOCKER_IMAGE_NAME)
