# JVSIO

JVS (JAMMA Video Standard) Bus v3 and JVS Dash protocol library written in [Aun](https://github.com/toyoshim-i/aun).

![Aun CI](https://github.com/toyoshim/jvsio/actions/workflows/aun.yml/badge.svg)

> **Note (Legacy versions)**:
> - The previous C / SDCC implementation is preserved on the [`c`](https://github.com/toyoshim/jvsio/tree/c) branch.
> - The original C++ / Arduino implementation is preserved on the [`legacy`](https://github.com/toyoshim/jvsio/tree/legacy) branch.

## About Aun

[Aun](https://github.com/toyoshim-i/aun) is a systems programming language and whole-program optimizing toolchain designed for 8-bit microcontrollers and retro CPUs (such as MCS-51 / CH559 and Z80). Key features used in `jvsio` include:

- **8-bit-first type system**: explicit integer widths (`u8`, `u16`, `u32`, `bool`) with no implicit promotion and explicit wrapping arithmetic (`+%`, `-%`, `*%`).
- **Static memory layout (*Uchiguri*)**: whole-program static RAM frame allocation without runtime stack frames, avoiding C `--stack-auto` / `--model-large` overhead.
- **Integrated host unit testing (`aun test`)**: full Node and Host protocol test suites run directly on the Aun host interpreter without external test frameworks.

### Why Aun? (ROM Size & Speed vs Legacy C / SDCC 4.5.0 on CH559)

Compiled for CH559 (MCS-51) with identical minimal harnesses (`aun build --release` vs SDCC 4.5.0 `--model-large --stack-auto --opt-code-speed`) and measured on the cycle-accurate CH559 simulator [`sim559`](https://github.com/toyoshim-i/sim559):

#### ROM Size

| Target | C (SDCC 4.5.0) | Aun | Delta |
| :--- | ---: | ---: | ---: |
| `jvsio_node` (linked `.bin`) | 3,877 B | 3,382 B | **-495 B (-12.8%)** |
| `jvsio_host` (linked `.bin`) | 6,272 B | 5,209 B | **-1,063 B (-16.9%)** |

#### CPU Performance (`sim559` cycles)

| Workload | C (SDCC 4.5.0) | Aun | Speedup |
| :--- | ---: | ---: | ---: |
| `jvsio_node`: AddressSet + 100× speculative frames (`SW` + `Coin` + `Analog`) | 1,024,692 cycles | 999,072 cycles | **1.03x faster (-2.5%)** |
| `jvsio_host`: Full enumeration + 50× `sync` (`SW` + `Coin` + `CoinSub`) | 538,338 cycles | 467,461 cycles | **1.15x faster (-13.2%)** |

## Build & Test

### Prerequisites

- Rust toolchain (`cargo`) for building `third_party/aun`
- Submodules initialized:

```sh
git submodule update --init --recursive
```

### Build the Aun Compiler CLI

```sh
make compiler
# or directly:
cargo build --manifest-path third_party/aun/Cargo.toml --bin aun --release
```

### Run Host Unit Tests (`aun test`)

Both Node (23 tests) and Host (6 tests) suites run on the Aun host interpreter:

```sh
make test
# or individually:
make test-node
make test-host
```

## Module Overview (`src/`)

- **`src/jvsio_types.aun`**: JVS command, report, and framing constants, `JvsCommSupMode`, TX report buffer, and `jvsio_node_push_report`.
- **`src/jvsio_common.aun`**: Shared packet framing, escaping, checksum verification, command length parsing (`jvsio_get_command_size`), and speculative receiver (`jvsio_receive`).
- **`src/jvsio_node.aun`**: JVS node (I/O board) protocol handler (`jvsio_node_init`, `jvsio_node_run`, `jvsio_node_is_busy`).
- **`src/jvsio_host.aun`**: JVS host protocol state machine (`jvsio_host_init`, `jvsio_host_run`, `jvsio_host_sync`).

Applications provide a `jvsio_client` module implementing the physical bus and callback functions required by node or host mode (see `test/node/jvsio_client.aun` and `test/host/jvsio_client.aun` for reference).

## Applications that use this library

- [iona](https://github.com/toyoshim/iona) for Arduino
- [iona-346](https://github.com/toyoshim/iona-346) for Arduino + SEGA Saturn Pad
- [iona-js](https://github.com/toyoshim/iona-js) for the original ATMEGA32A based board + JAMMA
- [iona-us](https://github.com/toyoshim/iona-us) for CH559 + JAMMA / USB
- [JvsIoTester](https://github.com/toyoshim/JvsIoTester) that supports the host mode to test JVS I/O boards
- (more ... let me know!)
