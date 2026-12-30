import type { APIRoute } from "astro";
import { getExamples } from "../lib/examples";

const ORIGIN = "https://odinbyexample.com";

export const GET: APIRoute = () => {
	const urls = [
		{ loc: `${ORIGIN}/`, priority: "1.0" },
		...getExamples().map((e) => ({ loc: `${ORIGIN}/${e.slug}/`, priority: "0.8" })),
		{ loc: `${ORIGIN}/about/`, priority: "0.3" },
	];
	const body = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${urls.map((u) => `  <url><loc>${u.loc}</loc><priority>${u.priority}</priority></url>`).join("\n")}
</urlset>
`;
	return new Response(body, {
		headers: { "Content-Type": "application/xml; charset=utf-8" },
	});
};
