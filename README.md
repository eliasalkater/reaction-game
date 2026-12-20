# FPGA Reaction Game (Tang Nano 9K)

A reaction-time game written in Verilog for the Tang Nano 9K FPGA. An LED lights up after a random delay, you press the button as fast as you can, and the board measures your reaction time in milliseconds and sends it to a PC over UART.

I'm building it step by step to learn digital design. Every step is simulated with a testbench before it goes on the board.

## Status
- [x] Step 1: Button to LED
- [x] Step 2: 1 Hz blink (clock division)
- [x] Step 3: Reliable button (synchroniser, debounce, edge detect)
- [ ] Step 4: Game state machine
- [ ] Step 5: Random delay (LFSR)
- [ ] Step 6: Millisecond timer
- [ ] Step 7: Show result on LEDs
- [ ] Step 8: UART output to PC

## Step 1: Button to LED
Connects a button straight to an LED with combinational logic. Both are active-low on this board (0 = pressed / LED on).

## Step 2: 1 Hz blink
A counter divides the 27 MHz clock down. When it reaches `HALF_PERIOD - 1` (13.5 million cycles = 0.5 s), it resets and the LED toggles.
`HALF_PERIOD` is a parameter, so the testbench overrides it to 4 to keep the simulation short.

**Bugs I hit:**
- I first compared against `2*HALF_PERIOD`, which doesn't fit in the 24-bit counter, so it never reached the target and the LED never toggled.
- `led_n[5:1] = 1` lit four LEDs instead of turning them all off. An unsized `1` is 32 bits, and only the lowest bit was 1. Fixed with `5'b11111`.

## Step 3: Reliable button
A raw button is messy in two ways, so `step3_clean` cleans it up in three stages:

1. **Synchroniser:** the button isn't in step with the clock. If it changes right at a clock edge, a flip-flop can go metastable (stuck between 0 and 1). Two flip-flops in a row give the first one a full clock cycle to settle.
2. **Debounce:** the metal contacts bounce for a few ms when pressed. A counter only accepts a new value once it has stayed the same for 10 ms (270,000 cycles). Any bounce resets the counter.
3. **Edge detect:** compares the clean signal with its value one cycle earlier, so each press gives exactly one 1-cycle pulse on `btn_pressed`.

**Bugs I hit:**
- At first the debouncer only ever set `btn_stable` to 1, so it could never register a release.
- Then I reset `btn_stable` in the "no change" branch, which made it flip on and off every 10 ms while the button was held. A single long press would have counted as many presses. Fixed by only updating it with the new input value once the counter finishes.

**Testbench:** `tb_step3.vt` fakes a bouncy press and a bouncy release (with `DEBOUNCE_CYCLES` set to 10). The bounces are ignored, `btn_pressed` pulses exactly once for one cycle, and nothing happens on release.

## Tools
- Tang Nano 9K (Gowin GW1NR-9)
- OSS CAD Suite (Yosys, nextpnr, Apicula, openFPGALoader)
- Icarus Verilog for simulation
- Lushay Code (VS Code extension)

## Running the simulations
```
iverilog -o sim3 rtl/step3_clean.v sim/tb_step3.vt
vvp sim3
```
Builds and flashing are done with Lushay Code using `reaction.lushay.json`.
