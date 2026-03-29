# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Nerves firmware project (`trellis_example`) targeting a custom hardware platform called **Trellis** via the `nerves_system_trellis` system (located at `../nerves_system_trellis`). It also includes an ESP32 dependency for co-processor communication.

## Build Commands

```bash
# Host development (default when MIX_TARGET is unset)
mix deps.get
mix compile
mix test

# Run a single test file or line
mix test test/trellis_example_test.exs
mix test test/trellis_example_test.exs:5

# Target firmware build
export MIX_TARGET=trellis
mix deps.get
mix firmware

# Burn firmware to SD card
mix burn

# Upload firmware over SSH
mix firmware && mix upload nerves.local

# Format code
mix format
```

## Architecture

- **Nerves firmware app** — OTP application supervised by `TrellisExample.Application`
- **Single custom target**: `:trellis` — the only hardware target (no rpi, bbb, etc.)
- **Custom system**: `nerves_system_trellis` is a sibling path dependency (`../nerves_system_trellis`), not a Hex package
- **ESP32 co-processor**: `{:esp32, github: "gworkman/esp32"}` dependency for communicating with an ESP32

## Target vs Host

The application distinguishes between host and target at both config and runtime levels:
- **Config**: `config/host.exs` (development) vs `config/target.exs` (device) — loaded conditionally in `config/config.exs`
- **Runtime**: `Application.start/2` dispatches child processes via `children(:host)` vs `children(_target)` using `Nerves.Runtime.mix_target()`

## Key Details

- Erlang 28.1.1 / Elixir 1.19.2 (managed via `.tool-versions`)
- `rootfs_overlay/` contains files baked into the firmware filesystem (e.g., `etc/iex.exs`)
- SSH access to device requires public keys in `~/.ssh/` (enforced in `config/target.exs`)
- Networking configured via `vintage_net`: USB gadget on `usb0`, Ethernet DHCP on `eth0`, WiFi on `wlan0`
- mDNS advertises the device as `nerves.local` and `<hostname>.local`
