import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

export interface Chapter {
	slug: string;
	number: number;
	title: string;
	blurb: string;
}

export const CHAPTERS: Chapter[] = [
	{ slug: "getting-started", number: 1, title: "Getting started", blurb: "The smallest complete programs: packages, values, constants and procedures." },
	{ slug: "control-flow", number: 2, title: "Control flow", blurb: "Branching, looping, iteration over collections, and deferred cleanup." },
	{ slug: "basic-types", number: 3, title: "Basic types", blurb: "Numbers, booleans, strings and runes, arrays, slices, maps and enums." },
	{ slug: "composite-types", number: 4, title: "Composite types", blurb: "Structs, unions, pointers, bit sets, distinct types and generic procedures." },
	{ slug: "memory-and-context", number: 5, title: "Memory and context", blurb: "The implicit context, arenas, tracking and custom allocators, SOA and SIMD." },
	{ slug: "errors-and-handling", number: 6, title: "Errors and handling", blurb: "or_return, or_else and Maybe, assertions, panics and allocator errors." },
	{ slug: "packages-and-tooling", number: 7, title: "Packages and tooling", blurb: "Imports, formatting, arguments, files, containers and the test runner." },
	{ slug: "concurrency", number: 8, title: "Concurrency", blurb: "Threads, wait groups, mutexes, atomics, channels and per-thread context." },
	{ slug: "bits-bindings-and-images", number: 9, title: "Bits, bindings, and images", blurb: "Bit twiddling, raw memory, foreign imports, vendor libraries, PNGs and benchmarks." },
];

export interface Example {
	slug: string;
	title: string;
	chapter: string;
	order: number;
	run: string;
	gotcha: string;
	glossary: string[];
	related: string[];
	odin: string;
	nondeterministic: boolean;
	display: boolean;
	exit: number;
	lead: string;
	explanation: string;
	code: string;
	output: string;
	dir: string;
	published: string;
	updated: string;
}

const ROOT = path.resolve(process.cwd(), "..");
const EXAMPLES_DIR = path.join(ROOT, "examples");

/** Latest and earliest commit dates per file under examples/, from git history. */
function gitDates(): Map<string, { published: string; updated: string }> {
	const dates = new Map<string, { published: string; updated: string }>();
	try {
		const log = execFileSync(
			"git",
			["log", "--format=%cI", "--name-only", "--", "examples"],
			{ cwd: ROOT, encoding: "utf8", stdio: ["ignore", "pipe", "ignore"], maxBuffer: 16 * 1024 * 1024 },
		);
		let current = "";
		for (const line of log.split(/\r?\n/)) {
			const t = line.trim();
			if (!t) continue;
			if (/^\d{4}-\d{2}-\d{2}T/.test(t)) {
				current = t.slice(0, 10);
				continue;
			}
			if (!current || !t.startsWith("examples/")) continue;
			const seen = dates.get(t);
			// git log is newest first: the first hit is the latest, every next hit is the earliest.
			if (!seen) dates.set(t, { published: current, updated: current });
			else seen.published = current;
		}
	} catch {
		// no git or shallow history: fall back to file mtimes below
	}
	return dates;
}

function unquote(value: string): string {
	const t = value.trim();
	if (t.startsWith('"') && t.endsWith('"')) {
		try {
			return JSON.parse(t);
		} catch {
			return t.slice(1, -1);
		}
	}
	return t;
}

function parseFrontmatter(raw: string): { fm: Record<string, any>; body: string } {
	const m = raw.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n?/);
	if (!m) return { fm: {}, body: raw };
	const fm: Record<string, any> = {};
	for (const line of m[1].split(/\r?\n/)) {
		const i = line.indexOf(":");
		if (i < 0) continue;
		const key = line.slice(0, i).trim();
		let val = line.slice(i + 1).trim();
		if (val.startsWith('"') && val.endsWith('"')) {
			fm[key] = unquote(val);
		} else if (val.startsWith("[") && val.endsWith("]")) {
			fm[key] = val
				.slice(1, -1)
				.split(",")
				.map((s) => s.trim())
				.filter(Boolean);
		} else if (val === "true") {
			fm[key] = true;
		} else if (val === "false") {
			fm[key] = false;
		} else if (/^\d+$/.test(val)) {
			fm[key] = Number(val);
		} else {
			fm[key] = val;
		}
	}
	return { fm, body: raw.slice(m[0].length) };
}

/** Split the md body into lead and explanation around the code/output markers. */
function splitBody(body: string): { lead: string; explanation: string } {
	const codeMarker = body.search(/<!--\s*code:/);
	const outputMarker = body.search(/<!--\s*output:/);
	if (codeMarker < 0) return { lead: body.trim(), explanation: "" };
	const lead = body.slice(0, codeMarker).trim();
	let rest = body;
	if (outputMarker >= 0) {
		const after = rest.indexOf("-->", outputMarker);
		rest = after >= 0 ? rest.slice(after + 3) : "";
	} else {
		const after = rest.indexOf("-->", codeMarker);
		rest = after >= 0 ? rest.slice(after + 3) : "";
	}
	return { lead, explanation: rest.trim() };
}

function readExamples(): Example[] {
	const out: Example[] = [];
	if (!fs.existsSync(EXAMPLES_DIR)) return out;
	const git = gitDates();
	for (const chapterDir of fs.readdirSync(EXAMPLES_DIR)) {
		const chapterPath = path.join(EXAMPLES_DIR, chapterDir);
		if (!fs.statSync(chapterPath).isDirectory()) continue;
		for (const dir of fs.readdirSync(chapterPath)) {
			const dirPath = path.join(chapterPath, dir);
			if (!fs.statSync(dirPath).isDirectory()) continue;
			const slug = dir.replace(/^\d+-/, "");
			const mdPath = path.join(dirPath, `${slug}.md`);
			const codePath = path.join(dirPath, `${slug}.odin`);
			const outputPath = path.join(dirPath, "output.txt");
			if (!fs.existsSync(mdPath) || !fs.existsSync(codePath)) continue;

			const raw = fs.readFileSync(mdPath, "utf8");
			const { fm, body } = parseFrontmatter(raw);
			const { lead, explanation } = splitBody(body);
			const relMd = path.relative(ROOT, mdPath).split(path.sep).join("/");
			const relCode = path.relative(ROOT, codePath).split(path.sep).join("/");
			const dates = git.get(relCode) ?? git.get(relMd);
			const fallback = fs.statSync(mdPath).mtime.toISOString().slice(0, 10);

			out.push({
				slug,
				title: fm.title ?? slug,
				chapter: fm.chapter ?? chapterDir.replace(/^\d+-/, ""),
				order: fm.order ?? 0,
				run: fm.run ?? `odin run ${slug}.odin -file`,
				gotcha: fm.gotcha ?? "",
				glossary: Array.isArray(fm.glossary) ? fm.glossary : [],
				related: Array.isArray(fm.related) ? fm.related : [],
				odin: fm.odin ?? "",
				nondeterministic: fm.nondeterministic === true,
				display: fm.display === true,
				exit: typeof fm.exit === "number" ? fm.exit : 0,
				lead,
				explanation,
				code: fs.readFileSync(codePath, "utf8").trimEnd(),
				output: fs.existsSync(outputPath) ? fs.readFileSync(outputPath, "utf8").trimEnd() : "",
				dir: path.relative(ROOT, dirPath).split(path.sep).join("/"),
				published: dates?.published ?? fallback,
				updated: dates?.updated ?? fallback,
			});
		}
	}

	const chapterIndex = new Map(CHAPTERS.map((c, i) => [c.slug, i]));
	out.sort((a, b) => {
		const ca = chapterIndex.get(a.chapter) ?? 99;
		const cb = chapterIndex.get(b.chapter) ?? 99;
		return ca - cb || a.order - b.order;
	});
	return out;
}

let cache: Example[] | null = null;

export function getExamples(): Example[] {
	if (!cache) cache = readExamples();
	return cache;
}

export function getExample(slug: string): Example | undefined {
	return getExamples().find((e) => e.slug === slug);
}

export function getNeighbours(slug: string): { prev?: Example; next?: Example } {
	const list = getExamples();
	const i = list.findIndex((e) => e.slug === slug);
	if (i < 0) return {};
	return { prev: list[i - 1], next: list[i + 1] };
}

export function chapterOf(slug: string): Chapter | undefined {
	return CHAPTERS.find((c) => c.slug === slug);
}

export function getOdinVersion(): string {
	try {
		return fs.readFileSync(path.join(ROOT, "odin-version.txt"), "utf8").trim();
	} catch {
		return "";
	}
}

export function githubSourceUrl(ex: Example): string {
	return `https://github.com/sahil0x01/odinbyexample/blob/main/${ex.dir}/${ex.slug}.odin`;
}

export function firstExample(): Example | undefined {
	return getExamples()[0];
}
