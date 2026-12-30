import type { APIRoute, GetStaticPaths } from "astro";
import { getExamples } from "../../lib/examples";

export const getStaticPaths = (() => {
	return getExamples().map((example) => ({
		params: { slug: example.slug },
		props: { code: example.code, slug: example.slug },
	}));
}) satisfies GetStaticPaths;

export const GET: APIRoute = ({ props }) => {
	const { code, slug } = props as { code: string; slug: string };
	return new Response(code + "\n", {
		headers: {
			"Content-Type": "text/plain; charset=utf-8",
			"Content-Disposition": `attachment; filename="${slug}.odin"`,
		},
	});
};
