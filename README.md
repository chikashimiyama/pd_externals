# pd_externals

A collection of signal externals for [Pure Data](https://puredata.info) by Chikashi Miyama: chaotic-map oscillators, an interpolated random generator, signal comparison operators and a few utilities.

[![Build](https://github.com/chikashimiyama/pd_externals/actions/workflows/build.yml/badge.svg)](https://github.com/chikashimiyama/pd_externals/actions/workflows/build.yml)

Supported platforms: **macOS (Apple Silicon)** and **Windows (x64)**.

## Externals

### Chaotic map oscillators

Each object iterates a chaotic map at a rate set by the first inlet (Hz) and smoothly moves from one value to the next. The last inlet, **curve**, shapes the transition between successive values:

| curve | transition |
|---|---|
| `0` | step (sample and hold) |
| `1` | linear |
| other | power curve (`pow(phase, curve)`) |

All inlets are signal inlets.

| Object | Map | Inlets | Outlets |
|---|---|---|---|
| `logistic~` | Logistic map: x' = r·x·(1−x) | freq, r (clamped to 2–3.9999), curve | x |
| `tent~` | Tent map | freq, μ (clamped to 1–1.9999), curve | x |
| `dyadic~` | Dyadic (doubling) map: x' = 2x mod 1 | freq, seed (0–1; changing it restarts the orbit), curve | x |
| `cycle~` | Circle map: θ' = θ + Ω − K/2π·sin(2πθ), mod 2π | freq, K, Ω, curve | θ |
| `henon~` | Hénon map: x' = y + 1 − a·x², y' = b·x | freq, a, b, curve | x, y |
| `duffing~` | Duffing map: x' = y, y' = −b·x + a·y − y³ | freq, a, b, curve | x, y |
| `ikeda~` | Ikeda map | freq, u (clamped to 0–1), curve | x, y |
| `chirikov~` | Chirikov standard map (values wrapped to 0–2π) | freq, K, curve | x, y |
| `tinkerbell~` | Tinkerbell map: x' = x² − y² + a·x + b·y, y' = 2xy + c·x + d·y | freq, a, b, c, d, curve | x, y |

### Random

| Object | Description | Inlets | Outlets |
|---|---|---|---|
| `crand~` | Random values in 0–1 at a given rate, with the same curve-shaped transitions as the chaotic maps | freq, curve | signal |

### Signal comparison

Output `1` where the comparison is true, `0` otherwise. `bigger~`, `smaller~` and `equal~` take an optional creation argument: with it, the right inlet becomes a float inlet compared against every sample, and without it the right inlet is a signal.

| Object | Output |
|---|---|
| `bigger~` | left > right |
| `smaller~` | left < right |
| `equal~` | left == right |
| `greater~` | left > right (signal right inlet only) |

### Utilities

| Object | Description |
|---|---|
| `accum~` | Running sum of the input (signal, or a float as constant input), starting at 0. `set <float>` sets the accumulator. |
| `decay~` | Envelope follower with instant attack: follows rises immediately, and on falls moves toward the input by the right-inlet factor each sample (0 = hold, 1 = follow immediately). |
| `gate~ N` | Routes the right-inlet signal to one of N outlets, chosen by the left-inlet signal (1…N; 0 = all outlets silent). |

## Installation

### Prebuilt binaries

Every push to `main` builds the externals on GitHub Actions.

1. Open the latest successful run on the [Actions page](https://github.com/chikashimiyama/pd_externals/actions/workflows/build.yml).
2. Download the **`pd_externals`** artifact. It contains the binaries for both platforms (`.pd_darwin` for macOS, `.dll` for Windows), the help patches and the example sound files.
3. Unzip it into a folder on Pd's search path, for example `~/Documents/Pd/externals/pd_externals`, and add that folder under *Preferences → Path*.

On macOS, binaries downloaded from the internet may be quarantined. If Pd refuses to load them, run:

```sh
xattr -dr com.apple.quarantine path/to/pd_externals
```

### Building from source

The build uses [pd-lib-builder](https://github.com/pure-data/pd-lib-builder), included as a git submodule.

```sh
git clone --recursive https://github.com/chikashimiyama/pd_externals.git
cd pd_externals
make
```

The externals are written to `bin/`, next to the help patches. Other targets:

```sh
make clean                                  # remove build products
make install PDLIBDIR=/abs/path             # copy externals + help files to /abs/path/pd_externals
make PDINCLUDEDIR=/abs/path/to/pd/src       # use the headers of a specific Pd
```

Pass absolute paths: the actual build runs inside `bin/`.

**macOS:** needs the Xcode command line tools and an installed Pd (`/Applications/Pd-*.app` is found automatically).

**Windows:** build in an [MSYS2](https://www.msys2.org) MINGW64 shell with `make` and `mingw-w64-x86_64-gcc` installed, and point `PDDIR` to a Pd folder containing `src/` and `bin/pd.dll`:

```sh
make PDDIR=/c/Program\ Files/Pd
```

## Repository layout

```
src/              C sources
bin/              help patches, example patches and sounds; build output
pd-lib-builder/   build system (git submodule)
.github/          CI workflow
```

## License

BSD 2-Clause. See [license.txt](license.txt).
