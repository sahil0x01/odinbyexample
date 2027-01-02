import type { APIRoute } from "astro";
import { getExamples } from "../lib/examples";

const ORIGIN = "https://odinbyexample.com";

function xml(s: string): string {
	return s
		.replace(/&/g, "&amp;")
		.replace(/</g, "&lt;")
		.replace(/>/g, "&gt;")
		.replace(/"/g, "&quot;")
		.replace(/'/g, "&apos;");
}

function plain(s: string): string {
	return s
		.replace(/\s+/g, " ")
		.replace(/`([^`]+)`/g, "$1")
		.replace(/\[([^\]]+)\]\([^)]+\)/g, "$1")
		.replace(/\*\*([^*]+)\*\*/g, "$1")
		.replace(/\*([^*]+)\*/g, "$1")
		.trim();
}

export const GET: APIRoute = () => {
	const examples = [...getExamples()].sort(
		(a, b) => b.updated.localeCompare(a.updated) || a.title.localeCompare(b.title),
	);
	const latest = examples[0]?.updated ?? new Date().toISOString().slice(0, 10);

	const items = examples
		.map((e) => {
			const link = `${ORIGIN}/${e.slug}/`;
			const pub = new Date(`${e.updated}T00:00:00Z`).toUTCString();
			return [
				"    <item>",
				`      <title>${xml(e.title)}</title>`,
				`      <link>${link}</link>`,
				`      <guid isPermaLink="true">${link}</guid>`,
				`      <pubDate>${pub}</pubDate>`,
				`      <description>${xml(plain(e.lead))}</description>`,
				"    </item>",
			].join("\n");
		})
		.join("\n");

	const body = `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
  <channel>
    <title>Odin by Example</title>
    <link>${ORIGIN}/</link>
    <description>A hands-on introduction to the Odin programming language through annotated, runnable example programs.</description>
    <language>en</language>
    <lastBuildDate>${new Date(`${latest}T00:00:00Z`).toUTCString()}</lastBuildDate>
    <atom:link href="${ORIGIN}/feed.xml" rel="self" type="application/rss+xml" />
${items}
  </channel>
</rss>
`;
	return new Response(body, {
		headers: { "Content-Type": "application/rss+xml; charset=utf-8" },
	});
};
