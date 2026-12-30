import type { APIRoute } from "astro";
import { chapterOf, getExamples, getOdinVersion } from "../lib/examples";

const ORIGIN = "https://odinbyexample.com";

export const GET: APIRoute = () => {
	const examples = getExamples();
	const out: string[] = [
		"# Odin by Example — full corpus",
		"",
		`Pinned Odin release: ${getOdinVersion()}`,
		`Examples: ${examples.length}`,
		"",
		"This document contains every example on the site: its code, its real output and its gotcha.",
	];

	for (const e of examples) {
		const chapter = chapterOf(e.chapter);
		out.push(
			"",
			"---",
			"",
			`# ${e.title}`,
			"",
			`URL: ${ORIGIN}/${e.slug}/`,
			`Chapter: ${chapter ? `${chapter.number}. ${chapter.title}` : e.chapter}`,
			`Odin: ${e.odin || getOdinVersion()}`,
			`Run: ${e.run}`,
			"",
			e.lead,
			"",
			"```odin",
			e.code,
			"```",
			"",
			"## Output",
			"",
			"```text",
			e.output,
			"```",
			"",
			"## Gotcha",
			"",
			e.gotcha,
		);
		if (e.explanation) {
			out.push("", "## Explanation", "", e.explanation);
		}
	}

	return new Response(out.join("\n") + "\n", {
		headers: { "Content-Type": "text/plain; charset=utf-8" },
	});
};
