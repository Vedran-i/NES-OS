# NES OS

![NES OS title](screenshot.png)

A small "operating system" for the Nintendo Entertainment System, programmed and designed by me in 6502 assembly (2026).

It includes:
- a word processor where you can write and save documents
- a timer
- a small game where you dodge asteroids

## How to run
Download `NES OS.nes` and open it in an NES emulator such as [Mesen](https://www.mesen.ca/) or [FCEUX](https://fceux.com/).

## Build from source
Built with the [cc65](https://cc65.github.io/) toolchain:

```
cl65 --target nes -o "NES OS.nes" NES-OS-Final.s
```

## Files
- `NES-OS-Final.s` – source code (6502 assembly)
- `Typeface.chr` – tile graphics (font and icons)
- `NES OS.nes` – playable ROM
