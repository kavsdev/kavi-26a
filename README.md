![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# Sanity Bouncing Box - Tiny Tapeout 26a Demoscene Entry

A minimal [Tiny Tapeout](https://tinytapeout.com) demoscene entry that
generates a 640x480 @ 60 Hz VGA signal and draws a white square bouncing
around a dark-blue background.

- Top module: `tt_um_sanity_bouncing_box`
- Pixel clock: 25.175 MHz
- Output: [TinyVGA Pmod](https://github.com/mole99/tiny-vga) (6-bit RGB + HSYNC + VSYNC)
- VGA timing comes from the standard `hvsync_generator` module taken from the
  [TinyTapeout vga-playground](https://github.com/TinyTapeout/vga-playground/blob/main/src/examples/common/hvsync_generator.v).

See [docs/info.md](docs/info.md) for a longer description and testing
instructions.

## How to run the simulation locally

```sh
cd test
make -B
```

This runs the cocotb smoke test against the RTL with Icarus Verilog. The
test checks that the design comes out of reset and that the VGA HSYNC
output pulses, which proves the pixel/line counters are running.

## What is Tiny Tapeout?

Tiny Tapeout is an educational project that aims to make it easier and
cheaper than ever to get your digital and analog designs manufactured on
a real chip. To learn more and get started, visit
[tinytapeout.com](https://tinytapeout.com).

## Resources

- [FAQ](https://tinytapeout.com/faq/)
- [Digital design lessons](https://tinytapeout.com/digital_design/)
- [TinyVGA Pmod](https://github.com/mole99/tiny-vga)
- [Demoscene competition](https://tinytapeout.com/competitions/demoscene)
- [Join the community](https://tinytapeout.com/discord)
