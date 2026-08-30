# Rachel - Acorn Electron Client

A render-only client for the Rachel card game, written in 6502 assembly for the Acorn Electron.

## Requirements

- Acorn Electron (or emulator like ElectrEm)
- Standard Plus 1 (or Minus One) and the real Electron WiFi cartridge by
  Roland Leurs (ESP8266 + 16C2552 UART)
- Rachel iOS host application

## Building

```bash
make
```

Requires BeebAsm cross-assembler.

## Features

- Mode 6: 40x25 text display
- Subset of BBC Micro MOS API
- TCP/IP networking via the Electron WiFi cartridge at 115200 baud
- RUBP binary protocol (64-byte messages)

## Architecture

The Electron is a cost-reduced BBC Micro:
- Same 6502 CPU at 2MHz (with ULA contention)
- Reduced MOS but same API calls
- Mode 6 for efficient text display

Memory map:
- $0000-$7FFF: RAM (32K)
- $8000-$BFFF: Paged ROM
- $C000-$FFFF: MOS ROM

## Controls

- Left/Right: Move cursor (cursor keys)
- Space: Select/deselect card
- Return: Play selected cards
- D: Draw card
- Escape: Quit

## Network Protocol

Uses RUBP (Rachel Unified Binary Protocol) over TCP:
- 64-byte fixed-size messages
- 16-byte header + 48-byte payload
- Big-endian byte order

Full specification: [rachel-multiverse/protocol](https://github.com/rachel-multiverse/protocol) — also rendered at <https://rachel.stevehill.xyz/protocol>.

The driver talks directly to UART B at `&FC30-&FC37` and uses ESP-AT
`CIPSTART`/`CIPSEND` commands. It has not yet been verified on a physical
cartridge; emulator/build checks cannot substitute for that test.

## License

MIT License - See LICENSE file
