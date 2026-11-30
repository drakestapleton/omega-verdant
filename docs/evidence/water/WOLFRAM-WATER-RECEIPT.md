# Wolfram Hydraulic & Optical Constants Receipt — Omega Water Flow

- **Date:** 2026-11-30
- **Evaluator:** Wolfram Language Kernel (`WolframLanguageEvaluator`)
- **Scope:** Shallow-water gravity celerity, Bélanger hydraulic-jump conjugate depth, Snell air-to-water refraction window, Beer-Lambert spectral absorption, and `Q32.32` river-kilometer precision constants used by `om/water/water_flow_gen.om` and `showcase-water/water-flow.js`.

## Verified Physical Constants

| Quantity | Formula | Wolfram Evaluated Value |
|---|---|---|
| Gravity wave celerity ($h = 0.15\text{ m}$) | $c = \sqrt{9.80665 \cdot 0.15}$ | `1.21284686 m/s` |
| Gravity wave celerity ($h = 0.50\text{ m}$) | $c = \sqrt{9.80665 \cdot 0.50}$ | `2.21434528 m/s` |
| Gravity wave celerity ($h = 1.80\text{ m}$) | $c = \sqrt{9.80665 \cdot 1.80}$ | `4.20142476 m/s` |
| Bélanger jump ratio ($\text{Fr}_1 = 2.5$) | $\frac{h_2}{h_1} = \frac{1}{2}(\sqrt{1 + 8\text{Fr}_1^2} - 1)$ | `3.070714214` |
| Conjugate depth ($h_1 = 0.25\text{ m}$) | $h_2 = 0.25 \cdot 3.070714214$ | `0.76767855 m` |
| Jump energy dissipation ($\Delta E$) | $\frac{(h_2 - h_1)^3}{4 h_1 h_2}$ | `0.18071788 m` |
| Air-into-water index ratio ($\eta$) | $n_{\text{air}} / n_{\text{water}} = 1.000293 / 1.333$ | `0.7504073518` |
| Underwater Snell window half-angle | $\arcsin(n_{\text{air}} / n_{\text{water}})$ | `48.625676 deg` |
| Beer-Lambert transmittance ($0.25\text{ m}$) | $\exp(-(0.42, 0.065, 0.018)\cdot 0.25)$ | `(0.900325, 0.983881, 0.995510)` |
| Beer-Lambert transmittance ($1.00\text{ m}$) | $\exp(-(0.42, 0.065, 0.018)\cdot 1.00)$ | `(0.657047, 0.937067, 0.982161)` |
| Beer-Lambert transmittance ($3.00\text{ m}$) | $\exp(-(0.42, 0.065, 0.018)\cdot 3.00)$ | `(0.283654, 0.822835, 0.947432)` |
| IEEE-754 `float32` ULP at `1,000 km` | $2^{\lfloor\log_2(10^6)\rfloor - 23}$ | `0.0625 m` (`62.5 mm`) |
| `Q32.32` exact fixed-point quantum | $2^{-32}\text{ m}$ | `2.32830643654e-10 m` |
| `Q32.32` `1,000 km` anchor integer | $10^6 \cdot 2^{32}$ | `4294967296000000` |
| `Q32.32` `0.5 mm` ripple delta integer | $\text{round}(0.0005 \cdot 2^{32})$ | `2147484` |
| `Q32.32` `62.5 mm` `f32` snap integer | $\text{round}(0.0625 \cdot 2^{32})$ | `268435456` |

## Status
- `WOLFRAM_WATER_MATH_VERIFIED`: All 16 hydraulic, refractive, absorption, and fixed-point constants confirmed directly by the Wolfram Language kernel.
