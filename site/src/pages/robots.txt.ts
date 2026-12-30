import type { APIRoute } from "astro";

const ORIGIN = "https://odinbyexample.com";

export const GET: APIRoute = () => {
	return new Response(`User-agent: *\nAllow: /\n\nSitemap: ${ORIGIN}/sitemap.xml\n`, {
		headers: { "Content-Type": "text/plain; charset=utf-8" },
	});
};
