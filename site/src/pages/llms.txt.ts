import type { APIRoute } from "astro";
import { CHAPTERS, getExamples, getOdinVersion } from "../lib/examples";

const ORIGIN = "https://odinbyexample.com";

export const GET: APIRoute = () => {
	const examples = getExamples();
	const lines: string[] = [
		"# Odin by Example",
		"",
		"> A hands-on introduction to the Odin programming language through annotated, runnable example programs. Every page is one complete program, its real output, a short explanation, and the one thing that usually bites people.",
		"",
		`Pinned Odin release: ${getOdinVersion()}`,
		`Examples: ${examples.length}`,
		"",
		"## Core Pages",
		"",
		`- [Home](${ORIGIN}/): Table of contents and how to run an example.`,
		`- [About](${ORIGIN}/about/): What the site is, which Odin release it tracks, license.`,
		`- [Full corpus](${ORIGIN}/llms-full.txt): Every example's code, output and gotcha in one plain-text document.`,
		`- [Sitemap](${ORIGIN}/sitemap.xml)`,
		"",
		"## Examples",
	];

	for (const chapter of CHAPTERS) {
		const list = examples.filter((e) => e.chapter === chapter.slug);
		if (list.length === 0) continue;
		lines.push("", `### ${chapter.number}. ${chapter.title}`, "");
		for (const e of list) {
			const lead = e.lead.replace(/\s+/g, " ").replace(/`([^`]+)`/g, "$1").replace(/\[([^\]]+)\]\([^)]+\)/g, "$1");
			lines.push(`- [${e.title}](${ORIGIN}/${e.slug}/): ${lead}`);
		}
	}

	return new Response(lines.join("\n") + "\n", {
		headers: { "Content-Type": "text/plain; charset=utf-8" },
	});
};
