# Copyright 2026 Takashi Toyoshima <toyoshim@gmail.com>. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

AUN ?= ./third_party/aun/target/release/aun

.PHONY: test test-node test-host compiler

test: test-node test-host

test-node:
	$(AUN) test test/node/aun.toml

test-host:
	$(AUN) test test/host/aun.toml

compiler:
	cargo build --manifest-path third_party/aun/Cargo.toml --bin aun --release
