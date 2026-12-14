# Convolutional codes and Viterbi decoding in MATLAB

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=illanseghir0/viterbi-decoder&file=main.m)

This project is a convolutional encoder plus a Viterbi decoder, both written from scratch, and an error-rate study over a noisy channel (BPSK modulation, AWGN).
The decoder works with hard or soft decisions.
It also includes the *impulse method*, which predicts a code's error rate from its distance spectrum without a long simulation.

Channel coding course lab (TS226), ENSEIRB-MATMECA, 2nd year (fall 2025). Graded lab, done alone.

The button above opens the project in MATLAB Online, free with a MathWorks account. Press *Run* on `main.m` (under a minute).
Only base MATLAB is needed: no toolbox.

## Results

**Hard vs soft decision** for the (5,7)₈ code (rate 1/2, 4 states):

![Hard vs soft decision](figures/hard_vs_soft.png)

| At a bit error rate of 10⁻³ | E_b/N_0 needed | Gain over no coding |
|---|---|---|
| Uncoded BPSK (theory) | 6.8 dB | – |
| Viterbi, hard decision | 5.7 dB | 1.1 dB |
| Viterbi, soft decision | 3.7 dB | 3.1 dB |

Soft decision keeps the received amplitudes instead of rounding them to bits first, which gains about 2 dB here. That is the classic textbook result.

**Impulse method vs simulation** (soft decision). The dash-dot curve is the packet error rate predicted from the distance spectrum. The solid green curve is the simulated one:

![Impulse method and Monte Carlo simulation](figures/ber_soft.png)

The impulse method finds the code's free distance (5 for this code). Its prediction has the right shape but is optimistic: the simulation is 0.5 to 1 dB worse, and its last points rest on only a few errors.

**Impact of the code memory** on the packet error rate, from 2 to 64 states:

![Impact of the code memory](figures/per_memory.png)

The more memory the code has, the larger its free distance (3, 5, 6, 10) and the steeper its curve. The (133,171)₈ code, used in Wi-Fi and in many satellite links, is the best of the four. This figure uses the saved results of four runs.

## Code

| File | Content |
|---|---|
| `cc_encode.m` | Convolutional encoder, closing the trellis (back to state 0) |
| `viterbi_decode.m` | Viterbi decoder, hard decision (Hamming distance) |
| `viterbi_decode_soft.m` | Viterbi decoder, soft decision (Euclidean distance on the BPSK symbols) |
| `methode_impulsion.m` | Impulse method: distance spectrum of the code, by decoding one impulse per bit position |
| `main.m` | Monte Carlo simulation: BPSK over AWGN, bit and packet error rates, comparison with theory |
| `conv_trellis.m` | Builds the code trellis, with the same output as `poly2trellis` from the Communications Toolbox |
| `plot_hard_vs_soft.m`, `plot_TEP_impact_memoire.m` | The comparison figures, built from `results/*.mat` |

In `main.m`, set `decision = 'soft'` to switch decoders, or change the `conv_trellis(3, [5 7])` line to simulate another code.

For each Eb/N0 point, the simulation stops after 100 bit errors or 100,000 bits. Curves therefore stop around a bit error rate of 10⁻⁵, and the last points rest on only a few errors.

The [lab report (French, 12 pages)](report/report_fr.pdf) details the analysis. It also covers recursive codes, which are not reproduced here.

## Who did what

I wrote:
- the encoder;
- both Viterbi decoders;
- the impulse method;
- the plotting scripts;
- the analysis.

The Monte Carlo simulation loop in `main.m` (channel, error counting, console display) was provided by the course.

## Changes since the graded version

- **No toolbox needed.** `poly2trellis`, `de2bi`, `qfunc` and `distspec` were replaced with base MATLAB equivalents. I checked that they give identical trellises and identical encoder outputs (compared against `convenc`), and that noiseless decoding returns the message, for all 4 codes.
- **Decision switch**: hard or soft, set in `main.m`, plus the hard-vs-soft comparison figure.
- **Simulations rerun**: the (5,7)₈ results come from the version published here.
