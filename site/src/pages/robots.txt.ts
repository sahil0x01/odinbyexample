import type { APIRoute } from "astro";

const ORIGIN = "https://odinbyexample.com";

// AI crawlers and answer engines, named explicitly so the intent is unambiguous.
// Every one of them is allowed: the whole point is to be quoted.
const AI_AGENTS = [
	"GPTBot",
	"OAI-SearchBot",
	"ChatGPT-User",
	"ClaudeBot",
	"Claude-User",
	"Claude-SearchBot",
	"PerplexityBot",
	"Perplexity-User",
	"Google-Extended",
	"Applebot-Extended",
	"CCBot",
	"cohere-ai",
	"meta-externalagent",
];

export const GET: APIRoute = () => {
	const blocks = AI_AGENTS.map((agent) => `User-agent: ${agent}\nAllow: /\n`).join("\n");
	const body = [
		"# Search engines and AI answer engines are welcome to crawl and quote this site.",
		"User-agent: *",
		"Allow: /",
		"",
		"# AI crawlers, named explicitly",
		blocks,
		`Sitemap: ${ORIGIN}/sitemap.xml`,
		"",
		"# Plain-text corpus for language models: /llms.txt and /llms-full.txt",
		"",
	].join("\n");
	return new Response(body, {
		headers: { "Content-Type": "text/plain; charset=utf-8" },
	});
};
