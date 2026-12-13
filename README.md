# netlink-ng

`netlink-ng` is a Rust workspace fork of the `rust-netlink` crates for Linux
and Android Netlink APIs. The fork publishes renamed crates with an `-ng`
suffix on crates.io while preserving the original Rust library names, so
existing source imports continue to work.

## Crates

| Crate                                          | Package                   | Description                                               |
| ---------------------------------------------- | ------------------------- | --------------------------------------------------------- |
| [`netlink-packet-core`](netlink-packet-core)   | `netlink-packet-core-ng`  | Shared Netlink message types and encoding/decoding traits |
| [`netlink-packet-audit`](netlink-packet-audit) | `netlink-packet-audit-ng` | Audit protocol packet parsing                             |
| [`netlink-packet-route`](netlink-packet-route) | `netlink-packet-route-ng` | Route protocol packet types                               |
| [`netlink-sys`](netlink-sys)                   | `netlink-sys-ng`          | Netlink sockets and async runtime integrations            |
| [`netlink-proto`](netlink-proto)               | `netlink-proto-ng`        | Async Netlink protocol implementation                     |
| [`rtnetlink`](rtnetlink)                       | `rtnetlink-ng`            | High-level Linux networking resource API                  |

The Rust import names remain `netlink_packet_core`, `netlink_packet_audit`,
`netlink_packet_route`, `netlink_sys`, `netlink_proto`, and `rtnetlink`.

## Usage

Add the published package names to `Cargo.toml`:

```toml
[dependencies]
rtnetlink-ng = "0.25"
```

Import the crate using its original library name:

```rust
use rtnetlink::new_connection;
```

## Development

Run all workspace checks:

```sh
cargo check --workspace --all-targets --all-features
cargo test --workspace --all-features
```
