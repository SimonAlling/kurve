// Takes one measurement of one variant, in a process of its own. Run by benchmark.mjs; not meant to be run directly.

import { createRequire } from "node:module";
import { PerformanceObserver } from "node:perf_hooks";
import { setImmediate } from "node:timers/promises";

const { file, warmupRounds, rounds } = JSON.parse(process.argv[2]);
const { Elm } = createRequire(import.meta.url)(file);

const gcs = [];
const observer = new PerformanceObserver((list) => gcs.push(...list.getEntries()));
observer.observe({ entryTypes: ["gc"] });

await play(warmupRounds); // Lets the JIT compiler do its thing.
globalThis.gc();
await flushObserver();
gcs.length = 0;

const memoryBefore = process.memoryUsage();
const cpuBefore = process.cpuUsage();
const startedAt = performance.now();
const finished = play(rounds); // The actual work is done synchronously, before this returns.
const wallMs = performance.now() - startedAt;
const cpu = process.cpuUsage(cpuBefore);
const memoryAfter = process.memoryUsage();
const output = await finished;
await flushObserver();

console.log(
    JSON.stringify({
        output,
        wallMs,
        cpuMs: (cpu.user + cpu.system) / 1000, // Includes helper threads, e.g. for garbage collection.
        gcCount: gcs.length,
        gcMs: gcs.reduce((sum, entry) => sum + entry.duration, 0),
        // These are only meaningful as "allocated bytes" if there was no garbage collection:
        heapBytes: memoryAfter.heapUsed - memoryBefore.heapUsed,
        arrayBufferBytes: memoryAfter.arrayBuffers - memoryBefore.arrayBuffers,
        peakRssBytes: process.resourceUsage().maxRSS * 1024,
    }),
);

function play(n) {
    const app = Elm.FroundBenchmark.init({ flags: { rounds: n } });
    return new Promise((resolve) => app.ports.outputPort.subscribe(resolve)); // The output is sent asynchronously.
}

async function flushObserver() {
    for (let i = 0; i < 5; i++) await setImmediate();
}
