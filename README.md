# Go Ent User gRPC Tutorial

Ent schema for a `User` entity (`ent/schema/user.go`) plus the client code
generated from it.

## Requirements

- Go 1.27+
- `protoc` (only needed for protobuf/gRPC code generation)
- The Ent code generator, registered as a module tool in `go.mod`

## Make targets

Run `make` (or `make help`) to list them:

| Target | Description |
| --- | --- |
| `make tidy` | `go mod tidy` |
| `make tools` | Install the protoc plugins used by `go generate` |
| `make generate` | Run all `go:generate` directives (Ent + protobuf) |
| `make generate-ent` | Regenerate only the Ent client code |
| `make generate-proto` | Regenerate only the protobuf/gRPC code |
| `make build` | `go build ./...` |
| `make run` | Start the gRPC server on `:5000` |
| `make run-client` | Run the gRPC client against the server on `:5000` |
| `make test` | `go test ./...` |
| `make vet` | `go vet ./...` |
| `make fmt` | `gofmt -w` over the tree |
| `make check` | `vet` + `build` + `test` |
| `make all` | `tidy` + `generate` + `check` |

Install the protoc plugins once:

```sh
make tools
```

## Setup

Dependencies are already pinned in `go.mod`. To recreate the tooling from
scratch:

```sh
go get -tool entgo.io/ent/cmd/ent@v0.14.6
go get golang.org/x/tools@v0.54.0
go mod tidy
```

`golang.org/x/tools` is pinned deliberately. ent v0.14.6's own `go.mod`
requests v0.30.0, which cannot read the type/export data produced by Go 1.27.
The `tool` directive keeps the newer version from being dropped by
`go mod tidy`.

## Generate Ent code

```sh
go generate ./...
```

`ent/generate.go` runs:

```sh
go tool ent generate ./schema
```

This writes the client into `ent/` (`client.go`, `user*.go`, `mutation.go`,
`hook/`, `migrate/`, `predicate/`, `runtime/`, `user/`, ...). The command is
idempotent — rerunning it only rewrites generated files.

## External gRPC service

Not every RPC comes from the schema. `ent/proto/entpb/ext.proto` declares an
extra `ExtService` whose `TopUser` method returns the user with the highest ID.
It is implemented by hand in `ent/proto/entpb/ext.go`, reusing the generated
`toProtoUser` helper, and registered next to `UserService` in
`cmd/server/main.go`.

Since `ext.proto` is hand-written, it is passed explicitly to `protoc` in
`ent/proto/entpb/generate.go`, alongside the schema-generated
`entpb/entpb.proto`. `make generate` produces `ext.pb.go` and
`ext_grpc.pb.go`; `TestExtServiceTopUser` in `service_test.go` covers the
implementation without opening a port.

## Build

```sh
go build ./...
```

## Troubleshooting

If generation fails with:

```text
internal error: package "context" without types was imported from "entgo.io/ent"
```

the `golang.org/x/tools` version resolved from `ent`'s `go.mod` is too old for
your Go toolchain. Confirm `go.mod` still contains:

```text
tool entgo.io/ent/cmd/ent
```

and a current `golang.org/x/tools` requirement, then rerun `go mod tidy` and
`go generate ./...`.
