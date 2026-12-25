# The minimum supported Rust version, as a rustup toolchain name.
MSRV = $(shell sed -n 's/^rust-version = "\([0-9]*\.[0-9]*\)"$$/\1.0/p' Cargo.toml)

.PHONY: build release test lint fmt check msrv ci-tools conformance clean install release-patch release-minor release-major update-deps

build:
	cargo build

release:
	cargo build --release

test:
	cargo nextest run

lint:
	cargo fmt -- --check
	cargo clippy --all-targets -- -D warnings

fmt:
	cargo fmt

check: lint test

# Install the Rust toolchain and the pinned test runner on a bare runner.
ci-tools:
	rustup toolchain install
	cargo install cargo-nextest --version 0.9.143 --locked

# Score the binary against The CLI Spec (clispec.dev). Requires `clispec`
# (cargo install clispec). The schema's conformance to clispec v0.2 is also
# verified hermetically by `make test`.
conformance: release
	clispec score ./target/release/whatport

clean:
	cargo clean

install: release
	mkdir -p ~/.local/bin
	cp target/release/whatport ~/.local/bin/whatport

update-deps:
	upd --apply --max-bump minor --lang rust,actions

release-patch:
	vership bump patch

release-minor:
	vership bump minor

release-major:
	vership bump major

# Check that the crate builds on the declared minimum supported Rust version.
msrv:
	cargo +$(MSRV) check --locked --all-targets
