GO    ?= go
GOFMT ?= gofmt
PKGS  ?= ./...

# Versions used by `make tools`.
PROTOC_GEN_GO_VERSION      ?= v1.36.12
PROTOC_GEN_GO_GRPC_VERSION ?= v1.5.1

.DEFAULT_GOAL := help

.PHONY: help tidy tools generate generate-ent generate-proto build run run-client test vet fmt check all

help: ## Show this help
	@grep -hE '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  %-16s %s\n", $$1, $$2}'

tidy: ## Tidy go.mod and go.sum
	$(GO) mod tidy

tools: ## Install protoc plugins used by go generate
	$(GO) install google.golang.org/protobuf/cmd/protoc-gen-go@$(PROTOC_GEN_GO_VERSION)
	$(GO) install google.golang.org/grpc/cmd/protoc-gen-go-grpc@$(PROTOC_GEN_GO_GRPC_VERSION)
	# No version: build from this module's graph so the plugin picks up the
	# Go-1.27-compatible golang.org/x/tools version pinned in go.mod.
	$(GO) install entgo.io/contrib/entproto/cmd/protoc-gen-entgrpc

generate: ## Run all go:generate directives (Ent + protobuf)
	$(GO) generate $(PKGS)

generate-ent: ## Regenerate only the Ent client code
	$(GO) generate ./ent

generate-proto: ## Regenerate only the protobuf/gRPC code
	$(GO) generate ./ent/proto/...

build: ## Compile all packages
	$(GO) build $(PKGS)

run: ## Start the gRPC server from cmd/server (blocks; Ctrl+C to stop)
	$(GO) run ./cmd/server

run-client: ## Run the gRPC client against localhost:5000 (server must be running)
	$(GO) run ./cmd/client

test: ## Run all tests
	$(GO) test $(PKGS)

vet: ## Run go vet
	$(GO) vet $(PKGS)

fmt: ## Format all Go files in place
	$(GOFMT) -l -w .

check: ## Run the full local check (vet + build + test)
	$(MAKE) vet
	$(MAKE) build
	$(MAKE) test

all: tidy generate check ## Tidy, regenerate and check everything
