# Wolfram Mathematical & Optical Verification Receipt (`math-check`)

- **Scope:** `omega-verdant` Frontier Graphics Showcase (`om/frontier/frontier_gen.om`, `showcase/index.html`)
- **Date:** 2026-11-30
- **Verification Engine:** Hosted Wolfram MCP (`WolframLanguageEvaluator` + `WolframAlpha`, zero hand arithmetic)
- **Status:** `PASS` (symbolic & numeric model constants verified; hardware/browser execution reported separately)

---

## 1. Snell's Law, Schlick Fresnel & Cauchy Dispersion (Frontier 1 & 2)

| Quantity | Wolfram Query | Exact / Numeric Result | Unit / Domain |
| --- | --- | --- | --- |
| Water refractive index (fact check) | `WolframAlpha: index of refraction of water` | `1.333` (`1.33346` at `0 °C`, `590 nm`) | dimensionless |
| Air-to-water Snell ratio ($n_1=1.000293, n_2=1.333$) | `Solve[1.000293 * Sin[thetaI] == 1.333 * Sin[thetaT], Sin[thetaT]][[1]]` | `Sin[thetaT] -> 0.7504073518379596 * Sin[thetaI]` | dimensionless |
| Water Schlick Fresnel $R_0$ ($n=1.333$) | `N[((1.0 - 1.333)/(1.0 + 1.333))^2, 10]` | `0.02037318784` | reflectance |
| Flint glass Schlick Fresnel $R_0$ ($n=1.52$) | `N[((1.0 - 1.52)/(1.0 + 1.52))^2, 10]` | `0.04257999496` | reflectance |
| Human cornea Schlick Fresnel $R_0$ ($n=1.376$) | `N[((1.0 - 1.376)/(1.0 + 1.376))^2, 10]` | `0.02504279609` | reflectance |
| Epidermis Schlick Fresnel $R_0$ ($n=1.40$) | `N[((1.0 - 1.40)/(1.0 + 1.40))^2, 10]` | `0.02777777778` | reflectance |

## 2. Volumetric Scattering & Marschner Anisotropic Hair (Frontier 1 & 2)

| Quantity | Wolfram Query | Exact / Numeric Result | Unit / Domain |
| --- | --- | --- | --- |
| Henyey-Greenstein phase normalization | `Assuming[-1 < g && g < 1, Integrate[(1/2) * (1 - g^2) / (1 + g^2 - 2*g*mu)^(3/2), {mu, -1, 1}]]` | `1` (exact symbolic proof) | sr$^{-1}$ normalized |
| Hair primary cuticle shift $\sin(6^\circ)$ | `N[Sin[6 Degree], 8]` | `0.10452846` | dimensionless |
| Hair secondary TRT shift $\sin(-9^\circ)$ | `N[Sin[-9 Degree], 8]` | `-0.15643447` | dimensionless |

## 3. Deep-Water Gravity Wave Dispersion (Frontier 4)

| Quantity | Wolfram Query | Exact / Numeric Result | Unit / Domain |
| --- | --- | --- | --- |
| Angular frequency $\omega(k)$ ($\lambda = 4.0\text{ m}$, $g = 9.80665\text{ m/s}^2$) | `N[Sqrt[9.80665 * (2 * Pi / 4.0)], 8]` | `3.9248248` | rad/s |

## 4. Vast-Scale Precision: IEEE-754 `binary32` vs. Omega `Q32.32` (Frontier 5)

| Quantity | Wolfram Query | Exact / Numeric Result | Unit / Domain |
| --- | --- | --- | --- |
| `binary32` ULP at Earth radius $6,371,000\text{ m}$ | `2^(Floor[Log2[6371000]] - 23)` | `1/2` (`500.0 mm` exact) | meters / millimeters |
| Omega `Q32.32` LSB ($2^{-32}\text{ m}$) | `UnitConvert[Quantity[1/2^32, "Meters"], "Nanometers"]` / `N[10^9 / 2^32, 10]` | `1953125/8388608 nm` = `0.2328306437 nm` | nanometers |
| Omega `Q32.32` signed span ($\pm(2^{31}-1)\text{ m}$) | `N[(2^31 - 1) / 1000.0, 12]` | `2,147,483.647 km` | kilometers |
| Span ratio vs. Earth–Moon distance ($384,400\text{ km}$) | `N[((2^31 - 1) / 1000.0) / 384400.0, 8]` | `5.5865860×` | dimensionless |
| Smoke-test sanity integral | `Integrate[x^2, {x, 0, 1}]` | `1/3` | dimensionless |

## 5. Model-to-Code Binding
- `showcase/index.html` embeds these exact constants in its WebGL2 fragment/vertex shaders (`R0_WATER = 0.02037319`, `R0_GLASS = 0.04258000`, `R0_CORNEA = 0.02504280`, `R0_SKIN = 0.02777778`, `HAIR_SIN_R = 0.10452846`, `HAIR_SIN_TRT = -0.15643447`, `EARTH_R_M = 6371000.0`).
- `om/frontier/frontier_gen.om` encodes `anchor = 6371000 * 2^32 = 27363237986304000`, `snap500mm = 2147483648` (`0.5 m`), and `0.8 mm` tooth offset `3435974` (`round(0.0008 * 2^32)`).
