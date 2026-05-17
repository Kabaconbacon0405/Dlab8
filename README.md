# Digital Lab 08 — FPGA Experiments

Three Verilog experiments targeting a Xilinx FPGA board (100 MHz `sys_clk` on
pin E3). All designs are written in behavioral style.

| # | Experiment | Folder |
|---|---|---|
| 801 | Tri-color LED light show (6-color gradient) | [tricolor_LED/](tricolor_LED/) |
| 802 | Traffic light with countdown timer | [trafficLight/](trafficLight/) |
| 803 | 8-bit sequence detector (`10101101`) | [sequence_detector/](sequence_detector/) |

Each folder contains the Verilog sources, a testbench, and the Xilinx XDC
constraints file. The Vivado project directories themselves are gitignored.

---

## 801 — Tri-color LED Light Show

A smooth 6-color gradient (Red → Yellow → Green → Cyan → Blue → Purple → Red)
driven by PWM. Duty cycles are capped at 50% to avoid uncomfortable brightness.

**Modules**
- [tricolor_LED/top_module.v](tricolor_LED/top_module.v) — top level; generates
  the 10 ms `fade_tick` (100 MHz × 10 ms = 1,000,000 cycles) that paces the
  gradient.
- [tricolor_LED/gradient_fsm.v](tricolor_LED/gradient_fsm.v) — 6-state FSM. On
  each `fade_tick`, the active state decrements one channel's duty threshold by
  1 and increments another by 1; when the target color (e.g. `R=25, G=25` for
  yellow) is reached, it advances to the next state.
- [tricolor_LED/pwm_engine.v](tricolor_LED/pwm_engine.v) — three-channel PWM.
  A 10-bit prescaler (÷1000) feeds a 0–99 counter; each channel drives high
  while the counter is below its duty threshold, giving a 1 kHz PWM.

**Pins**: built-in tri-color LED (`LED_R`, `LED_G`, `LED_B`).

Demo: <https://youtube.com/shorts/6rnmpdeuoJU>

---

## 802 — Traffic Light with Countdown

Red → Yellow → Green cycle with a 7-segment countdown.

| State | Duration | Tens / Ones load |
|---|---|---|
| Red | 10 s | 1 / 0 |
| Yellow | 5 s | 0 / 5 |
| Green | 10 s | 1 / 0 |

**Modules**
- [trafficLight/top_module.v](trafficLight/top_module.v) — generates the 1 Hz
  `sec_tick` and 1 kHz `mux_tick`; also contains the simplified 2-bit PWM that
  drives the LED (0 = 0%, 1 = 25%, 2 = 50%).
- [trafficLight/traffic_fsm.v](trafficLight/traffic_fsm.v) — 3-state FSM that
  tracks the current light, decrements the BCD countdown each second, and
  transitions when the countdown reaches 1.
- [trafficLight/seg_scan.v](trafficLight/seg_scan.v) — alternates `AN0` /
  `AN1` on each `mux_tick` to multiplex the tens and ones digits.
- [trafficLight/svn_dcdr.v](trafficLight/svn_dcdr.v) — 4-bit hex to 7-segment
  decoder (active-low).

**Pins**: tri-color LED, 2-digit 7-segment display (`AN[7:0]`, `seg[6:0]`, `DP`).

Demo: <https://youtube.com/shorts/rHSoNhzqvnI>

---

## 803 — Sequence Detector

Detects the bit pattern `10101101` on a Pmod input fed by an AD2 Pattern
Generator. Eight on-board LEDs display the most recent 8 sampled bits; the
tri-color LED turns **red** when the pattern is matched and **green**
otherwise.

**Modules**
- [sequence_detector/top_module.v](sequence_detector/top_module.v) — generates
  a 2 Hz `sample_tick` (matching the AD2 baud rate, 0.5 s/bit) and wires the
  sampler, detector, and RGB output.
- [sequence_detector/data_sampler.v](sequence_detector/data_sampler.v) — 8-bit
  shift register; on each `sample_tick`, shifts in the current Pmod bit.
- [sequence_detector/seq_detector.v](sequence_detector/seq_detector.v) —
  combinational comparator against `8'b10101101`. The file also contains a
  commented-out FSM implementation (9 states, one-bit-at-a-time) for
  reference.

**Pins**: Pmod input (`seq_in`), 8 LEDs (`LED[7:0]`), tri-color LED.

Demo: <https://youtube.com/shorts/-0yjJxHXUMo>

---

## Building

Each experiment is an independent Vivado project. To rebuild a project from
the sources here, create a new Vivado project, add the `.v` files and the
`top_module.xdc` constraint file from that folder, then synthesize and
program.
