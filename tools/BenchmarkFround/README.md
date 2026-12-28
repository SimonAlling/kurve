# Benchmarking `fround`

Compares CPU and memory usage of the game logic with and without rounding to float32 (see [why we round](../CompareWithOriginal/README.md#float32-precision)).

```bash
npm run benchmark-fround                               # takes about a minute
npm run benchmark-fround -- --samples 30 --rounds 200  # slower, but less noisy
```

Requirements: Node and Elm (`npm ci`). For reliable results, close other programs (including `npm start`), and plug in your laptop.

## How it works

`FroundBenchmark.elm` plays out rounds with the real `Game.reactToTick`: six Kurves wiggle across the canvas for 480 ticks without crashing.
It's compiled once with `--optimize`. The variant without `fround` is the same JavaScript code, but with the body of `fround` replaced by `return x`, so nothing else differs.

Every measurement runs in a Node process of its own, after a warm-up. The two variants take turns, and never run at the same time.
The tool checks that all Kurves survive in both variants (same amount of work), and that positions are float32 values in one variant but not in the other.

## Reading the results

  * Each cell shows the median, and the lowest and highest value. **If the ranges overlap a lot, the difference may just be noise.**
  * **CPU time** includes helper threads (e.g. for garbage collection); **wall time** doesn't add them up.
  * **Allocated** is how much memory is requested per tick, not how much is in use. It's measured separately, with so much memory available that no garbage collection happens. It should barely vary between runs.
  * **Peak memory** is for the entire Node process, most of which is Node itself.

## Limitations

  * Only the game logic is measured: no rendering, input handling or spawning.
  * Ticks are run back to back, so the code is as optimized as it gets. In the real game, there are only 60 ticks per second.
  * Node uses V8, like Chrome. Firefox and Safari may behave differently.
