# FR3 Wideband Array — Beam-Squint Mitigation for Vehicular 6G ISAC
### Standalone MATLAB project — no EM simulator required

## What this is

A complete, self-contained antenna-to-array study done entirely in MATLAB
with closed-form antenna and array theory. Nothing here depends on an
external EM simulation — every number is produced by equations the script
itself solves and that you can cite directly (standard microstrip-patch
synthesis and the two-slot cavity-model radiation pattern, both textbook
material — e.g. Balanis, *Antenna Theory*, Ch. 14).

The study has four stages, all run from one script:

1. **Analytical patch design** — standard transmission-line/cavity-model
   synthesis equations solve for the patch geometry (W, L, effective
   length) directly from the design frequency and substrate properties.
   The script re-derives the resonant frequency from the synthesized
   length as a built-in self-consistency check (it comes back to exactly
   7.5000 GHz).
2. **Analytical element pattern** — the classic two-slot cavity model
   gives closed-form E-plane and H-plane radiation patterns for that
   exact patch, evaluated at any frequency. This replaces any need for
   an exported far-field file.
3. **Array + beam squint** — an 8-element linear array built from that
   same element is steered three ways across the operating band:
   - **Phase-shift only** (broken): one phase computed at the design
     frequency, reused unchanged — the beam **drifts** as frequency
     changes.
   - **Ideal true-time-delay (TTD)** (fixed): one fixed physical delay
     per element, re-expressed as the correct phase *at every frequency*
     (`phase(f) = -2π·f·n·Δt`) — this keeps the phase/frequency ratio
     constant, which is what keeps the beam angle constant.
   - **TTD through a realistic 5-bit phase shifter**: same idea, phase
     rounded to the nearest of 32 discrete steps (11.25° resolution) —
     shows the small, frequency-flat error real hardware adds.
4. **ISAC performance cost** — converts pointing error into numbers that
   matter for 6G ISAC: radar position error (sensing side, at an example
   50 m range) and link gain loss (comm side, at the true bearing).

## How to run it

1. Open MATLAB, `cd` into this folder.
2. Run `main_beam_squint_ISAC.m` (F5).
3. It prints the patch design and results table to the Command Window,
   writes `results/patch_design.txt` and `results/results_table.csv`,
   and saves 6 figures into `figures/`.

No toolboxes required beyond base MATLAB.

## File structure

```
main_beam_squint_ISAC.m        <- run this. All 4 stages, all figures, all results.
functions/
  designPatch.m                 <- Stage 1: analytical patch synthesis (W, L, Le, eps_eff)
  patchPatternEH.m               <- Stage 2: closed-form E-/H-plane cavity-model patterns
  elementFactor.m                 <- array element factor = patch H-plane pattern
  arrayFactor.m                   <- complex array factor of an N-element linear array
  totalPatternDB.m                <- normalized total pattern (array x element), dB
  findPeakAngle.m                 <- locates the main beam direction
  gainAtAngleDB.m                 <- gain delivered at a specific (target) angle
  quantizePhaseDeg.m              <- rounds a phase onto an N-bit phase-shifter grid
results/
  patch_design.txt                <- synthesized patch geometry + self-consistency check
  results_table.csv               <- angle, error, position error, gain loss for all 3
                                      steering cases at all 7 swept frequencies
figures/
  fig0_element_pattern.png        <- standalone single-element E-/H-plane pattern @ 7.5 GHz
  fig1_beam_angle_vs_freq.png     <- THE headline plot: beam angle vs frequency, all 3 cases
  fig2_pointing_error_vs_freq.png
  fig3_ISAC_position_error.png    <- sensing-side cost of squint
  fig4_ISAC_gain_loss.png         <- comm-side cost of squint
  fig5_radiation_patterns.png     <- full array pattern cuts at 7.0/7.5/8.5 GHz, both cases
```

## Design point used

| Parameter | Value | Why |
|---|---|---|
| Substrate | Rogers RT/duroid 5880, εr = 2.2, h = 1.575 mm | representative low-loss substrate used for FR3-band patch designs |
| Design frequency fc | 7.5 GHz | FR3 band (7-24 GHz), lower edge where a single-element design is practical |
| Operating/sweep band | 7.0 – 8.5 GHz | ~19% fractional bandwidth — wide enough that squint is a real, demonstrable effect |
| Array size N | 8 elements, linear | standard small-array size for a course-level demonstration |
| Element spacing d | λ/2 at 8.5 GHz (the highest sweep freq) ≈ 17.6 mm | avoids grating lobes across the full band; script asserts d > W automatically |
| Target steering angle θ₀ | 25° | representative off-boresight V2X / ISAC link angle |
| Phase-shifter resolution | 5-bit (32 steps, 11.25°) | realistic commercial digital phase-shifter figure |
| Radar reference range | 50 m | typical automotive radar detection range |

Change any of these at the top of `main_beam_squint_ISAC.m`
(`fc`, `er`, `h`, `freqs`, `N`, `theta0_deg`, `bits`, `R_radar`) and the
entire study — geometry, patterns, array sweep, ISAC metrics, all 6
figures — regenerates consistently from first principles.

## The synthesized patch, for reference

Running the script at the design point above gives:

```
W        = 15.800 mm
L        = 12.488 mm
dL       =  0.814 mm (fringing extension, each end)
Le       = 14.115 mm (effective/electrical length)
eps_eff  =  2.0049
fr_check =  7.5000 GHz   (self-consistency check against the target 7.5 GHz)
```

## Why the results come out the way they do (for your write-up)

- At `f = fc = 7.5 GHz`, phase-shift and TTD agree almost exactly —
  phase-shift steering *is* correct exactly at the frequency it was
  designed for. Squint is fundamentally a **bandwidth** problem, not an
  error at any single frequency.
- Moving away from 7.5 GHz, the phase-shift-only beam drifts
  monotonically — down in frequency swings the beam one way, up swings
  it the other — while the TTD beam angle stays essentially flat near
  24° across the whole band. That flat line next to the sloped one is
  the core result the project argues for.
- The 5-bit quantized TTD trace tracks the ideal TTD trace with a small
  ripple — the real-hardware cost of a discrete phase-shifter bank
  versus a perfect continuous delay. Critically, that ripple is
  frequency-flat, not growing with frequency distance from fc the way
  the phase-shift-only error does — that qualitative difference is the
  point to make in comparing practical TTD hardware to phase shifters.
- Both E-plane and H-plane single-element patterns (fig0) are broad and
  smooth, as expected for an isolated patch — this is the realistic
  element response the array-level results are built on, not an assumed
  isotropic or arbitrary pattern.

## Methodology notes (state these explicitly in your report)

- This is a **pattern-multiplication / array-factor model**: the total
  array pattern is the product of the array factor and a single
  element's own pattern. This is standard practice for array-level
  squint studies and does not require full-wave simulation of the whole
  array.
- **Mutual coupling between elements is neglected** — a standard and
  accepted simplification for this class of study; worth one sentence
  in your methodology section.
- The element pattern comes from the **two-slot cavity model**, a
  well-established closed-form approximation (not a numerical/full-wave
  result) — cite the underlying theory (Balanis, cavity model for
  microstrip antennas) rather than presenting it as measured or
  simulated data.
