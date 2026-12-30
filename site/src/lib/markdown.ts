/** Minimal markdown for the prose in the example files: paragraphs, inline code, bold, italic, links. */

function escapeHtml(s: string): string {
	return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

export function inlineMarkdown(text: string): string {
	let s = escapeHtml(text);
	// inline code first so its contents are not touched again
	const codes: string[] = [];
	s = s.replace(/`([^`]+)`/g, (_m, code) => {
		codes.push(`<code>${code}</code>`);
		return `\u0000${codes.length - 1}\u0000`;
	});
	s = s.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (_m, label, href) => {
		const external = /^https?:\/\//.test(href);
		return `<a href="${href}"${external ? ' rel="noopener"' : ""}>${label}</a>`;
	});
	s = s.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
	s = s.replace(/(^|[\s(])\*([^*\s][^*]*)\*/g, "$1<em>$2</em>");
	s = s.replace(/\u0000(\d+)\u0000/g, (_m, i) => codes[Number(i)]);
	return s;
}

export function paragraphs(markdown: string): string[] {
	return markdown
		.split(/\r?\n\s*\r?\n/)
		.map((p) => p.replace(/\s*\n\s*/g, " ").trim())
		.filter(Boolean);
}

export function markdownToHtml(markdown: string): string {
	return paragraphs(markdown)
		.map((p) => `<p>${inlineMarkdown(p)}</p>`)
		.join("\n");
}
