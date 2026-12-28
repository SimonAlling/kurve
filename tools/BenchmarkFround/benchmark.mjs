// Compares CPU and memory usage of the game logic with and without fround. See README.md.

import { execFileSync, spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { parseArgs } from "node:util";

const HERE = import.meta.dirname;
const REPO_ROOT = path.resolve(HERE, "..", "..");
const BUILD_DIR = path.join(HERE, ".build");

const KURVES = 6;
const TICKS_PER_ROUND = 480;
const TICKS_PER_SECOND = 60;
const ALLOCATION_ROUNDS = 2; // Few enough not to fill the (huge) young generation.

const USAGE = `Usage: npm run benchmark-fround -- [options]

Options:
  --samples N   CPU measurements per variant (default: 10)
  --rounds N    Rounds of ${TICKS_PER_ROUND} ticks per CPU measurement (default: 100)
  --help`;

function main() {
    const { values: options } = parseArgs({
        options: {
            samples: { type: "string", default: "10" },
            rounds: { type: "string", default: "100" },
            help: { type: "boolean", default: false },
        },
    });
    if (options.help) {
        console.log(USAGE);
        return;
    }
    const samples = parsePositiveInt(options.samples, "--samples");
    const rounds = parsePositiveInt(options.rounds, "--rounds");

    const variants = build();
    console.log(`Node ${process.version}, ${os.cpus()[0]?.model ?? "unknown CPU"}`);
    console.log(`${samples} samples per variant, each ${rounds} rounds × ${TICKS_PER_ROUND} ticks × ${KURVES} Kurves\n`);

    // One at a time, since concurrent measurements would disturb each other.
    // The order alternates so that e.g. a CPU that gets warmer doesn't favor one variant.
    const cpu = { with: [], without: [] };
    for (let i = 0; i < samples; i++) {
        for (const name of i % 2 === 0 ? ["with", "without"] : ["without", "with"]) {
            cpu[name].push(measure(variants[name], { warmupRounds: Math.ceil(rounds / 4), rounds }));
        }
        process.stderr.write(`\rSample ${i + 1}/${samples} …`);
    }
    process.stderr.write("\n\n");

    const allocation = { with: [], without: [] };
    for (let i = 0; i < 3; i++) {
        for (const name of ["with", "without"]) {
            const result = measure(variants[name], { warmupRounds: 50, rounds: ALLOCATION_ROUNDS }, ["--min-semi-space-size=256", "--max-semi-space-size=256"]);
            if (result.gcCount > 0) fail("Garbage was collected while measuring allocation, so the result would be wrong.");
            allocation[name].push(result);
        }
    }

    verifyOutputs(cpu, rounds);
    verifyOutputs(allocation, ALLOCATION_ROUNDS);

    const ticks = rounds * TICKS_PER_ROUND;
    const allocationTicks = ALLOCATION_ROUNDS * TICKS_PER_ROUND;
    const rows = [
        row("CPU time per tick (µs)", cpu, (r) => (r.cpuMs * 1000) / ticks),
        row("Wall time per tick (µs)", cpu, (r) => (r.wallMs * 1000) / ticks),
        row("GC time per tick (µs)", cpu, (r) => (r.gcMs * 1000) / ticks),
        row("GC runs per 1000 ticks", cpu, (r) => (r.gcCount * 1000) / ticks),
        row("Allocated JS heap per tick (kB)", allocation, (r) => r.heapBytes / 1000 / allocationTicks),
        row("Allocated ArrayBuffers per tick (B)", allocation, (r) => r.arrayBufferBytes / allocationTicks),
        row("Peak memory of process (MB)", cpu, (r) => r.peakRssBytes / 1e6),
    ];
    printTable([["Median (min–max)", "without fround", "with fround", "difference"], ...rows]);

    const perTick = (name) => median(cpu[name].map((r) => (r.cpuMs * 1000) / ticks));
    const share = (us) => `${((us * TICKS_PER_SECOND) / 1e4).toFixed(3)} %`;
    console.log(`\nAt ${TICKS_PER_SECOND} ticks per second, the game logic uses ${share(perTick("without"))} of a CPU core without fround and ${share(perTick("with"))} with it.`);
}

// ---- Building ----

/**
 * Compiles the benchmark once and derives the variant without fround from the compiled code, so that everything else is guaranteed to be the same.
 */
function build() {
    fs.mkdirSync(BUILD_DIR, { recursive: true });
    const withFround = path.join(BUILD_DIR, "with-fround.js");
    const withoutFround = path.join(BUILD_DIR, "without-fround.js");
    const { status } = spawnSync("npx", ["--no-install", "elm", "make", "--optimize", path.join(HERE, "FroundBenchmark.elm"), "--output", withFround], {
        cwd: REPO_ROOT,
        stdio: ["ignore", "ignore", "inherit"],
    });
    if (status !== 0) fail("Compilation failed. (If elm-stuff is said to be corrupt, elm-watch or an editor was probably compiling at the same time; just try again.)");

    const code = fs.readFileSync(withFround, "utf-8");
    const definition = /^var \$author\$project\$\w+\$fround = function \((\w+)\) \{\n[^]*?\n\};$/gm;
    const count = [...code.matchAll(definition)].length;
    if (count !== 1) fail(`Expected 1 definition of fround in the compiled code but found ${count}. Please update the regex in benchmark.mjs.`);
    fs.writeFileSync(
        withoutFround,
        code.replace(definition, (whole, x) => whole.slice(0, whole.indexOf("{")) + `{ return ${x}; };`),
    );
    return { with: withFround, without: withoutFround };
}

// ---- Measuring ----

function measure(file, { warmupRounds, rounds }, nodeFlags = []) {
    const args = ["--expose-gc", ...nodeFlags, path.join(HERE, "measure.mjs"), JSON.stringify({ file, warmupRounds, rounds })];
    return JSON.parse(execFileSync(process.execPath, args, { encoding: "utf-8", stdio: ["ignore", "pipe", "inherit"] }));
}

/**
 * Makes sure that both variants did the same amount of work, and that fround is really what differs between them.
 */
function verifyOutputs(results, rounds) {
    for (const { output } of [...results.with, ...results.without]) {
        if (output.roundsPlayed !== rounds) fail(`Expected ${rounds} rounds to be played, but it was ${output.roundsPlayed}.`);
        if (output.ticksPerRound !== TICKS_PER_ROUND || output.kurvesAlive !== KURVES) {
            fail(`Expected ${KURVES} Kurves to survive ${TICKS_PER_ROUND} ticks, but ${output.kurvesAlive} were alive after ${output.ticksPerRound}.`);
        }
    }
    const isFloat32 = (x) => Math.fround(x) === x;
    if (!results.with[0].output.finalPositions.flat().every(isFloat32)) fail("Positions aren't rounded to float32 with fround.");
    if (results.without[0].output.finalPositions.flat().every(isFloat32)) fail("Positions are rounded to float32 even without fround.");
}

// ---- Reporting ----

function row(label, results, f) {
    const without = results.without.map(f);
    const with_ = results.with.map(f);
    const difference = median(with_) - median(without);
    const relative = median(without) < 0.05 ? "" : ` (${signed((100 * difference) / median(without), 1)} %)`;
    return [label, summarize(without), summarize(with_), signed(difference) + relative];
}

function summarize(values) {
    return `${format(median(values))} (${format(Math.min(...values))}–${format(Math.max(...values))})`;
}

function format(x, decimals = 2) {
    const s = x.toFixed(decimals);
    return Number(s) === 0 ? s.replace("-", "") : s;
}

function signed(x, decimals) {
    const s = format(x, decimals);
    return Number(s) > 0 ? `+${s}` : s;
}

function median(values) {
    const sorted = [...values].sort((a, b) => a - b);
    const middle = sorted.length >> 1;
    return sorted.length % 2 === 1 ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2;
}

function printTable(rows) {
    const widths = rows[0].map((_, i) => Math.max(...rows.map((r) => r[i].length)));
    for (const r of rows) console.log(r.map((cell, i) => (i === 0 ? cell.padEnd(widths[i]) : cell.padStart(widths[i]))).join("   "));
}

function parsePositiveInt(s, name) {
    if (!/^[1-9]\d*$/.test(s)) fail(`${name} must be a positive integer, not "${s}".`);
    return Number(s);
}

function fail(message) {
    console.error(`❌ ${message}`);
    process.exit(1);
}

main();
