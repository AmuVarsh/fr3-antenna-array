# FR3 Antenna Array with Beam-Squint Mitigation

A wideband antenna array study for vehicular 6G ISAC, using
Ansys HFSS and MATLAB.

## Problem
With fixed phase shifters, a phased array's beam direction drifts
as frequency changes (beam squint). This project compares fixed
phase shifting with true time delay (TTD).

## Design
- 8-element linear array of inset-fed patch antennas
- Substrate: Rogers RT/duroid 5880 (er = 2.2, h = 1.575 mm)
- Element spacing: 17.647 mm
- HFSS sweep: 7.0 to 8.5 GHz (31 points)

## Analysis
- HFSS: S-parameters and Active S-parameters of the array
- MATLAB: analytical beam-squint model at 25° steering, comparing
  fixed phase, ideal TTD and 5-bit TTD
- MATLAB: comparison using the HFSS single-patch pattern

## Key results
Analytical MATLAB model, 25° target steering angle, 7.0 to 8.5 GHz:

| Method | Beam angle range | Worst pointing error | Worst gain loss |
|---|---|---|---|
| Fixed phase shifters | 21.1° to 25.6° | 3.90° | 0.92 dB |
| Ideal TTD | 23.8° to 24.05° | 1.20° | 0.06 dB |
| 5-bit TTD | 23.6° to 24.15° | 1.40° | 0.08 dB |

TTD cuts beam drift across the band from 4.5° to 0.25°
(0.55° with 5-bit quantisation).

![<img width="912" height="624" alt="fig1_beam_angle_vs_freq" src="https://github.com/user-attachments/assets/765fa35f-e8b8-460a-8d46-29d87028ea9e" />
](matlab_project/figures/fig1_beam_angle_vs_freq.png)
![<img width="912" height="624" alt="fig2_pointing_error_vs_freq" src="https://github.com/user-attachments/assets/6ecd762a-0ae3-4e0a-b2e2-3168bdde3a16" />
](matlab_project/figures/fig2_pointing_error_vs_freq.png)

## Limitations
HFSS results are preliminary: the single-patch adaptive solution
did not fully converge, and nothing has been fabricated or measured.

## Repository
- `matlab_project/`: scripts, figures and result tables
- `hfss/`: HFSS design file and exported S-parameter data

Full HFSS archives with solved results: https://drive.google.com/drive/folders/10wuL3GfKNNvW-CH6FWNHBr7AKyBXDHot?usp=sharing

