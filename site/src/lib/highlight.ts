/**
 * Server-side Odin syntax highlighter for the build.
 * A small tokenizer that wraps tokens in <span class="..."> and escapes
 * everything else. Classes match the palette in styles/global.css.
 */

const KEYWORDS = new Set([
	"package", "import", "proc", "for", "if", "else", "switch", "case", "defer",
	"when", "return", "fallthrough", "break", "continue", "or_else", "or_return",
	"or_break", "or_continue", "using", "foreign", "where", "in", "not_in", "do",
	"struct", "enum", "union", "bit_field", "bit_set", "distinct", "matrix",
	"asm", "context", "cast", "transmute", "auto_cast", "size_of", "align_of",
	"offset_of", "type_of", "typeid_of", "typeid", "any", "map", "rawptr",
	"cstring", "string", "rune", "bool", "int", "uint", "uintptr",
	"i8", "i16", "i32", "i64", "i128", "u8", "u16", "u32", "u64", "u128",
	"f16", "f32", "f64", "complex32", "complex64", "complex128",
	"quaternion64", "quaternion128", "quaternion256",
	"true", "false", "nil",
]);

const BUILTINS = new Set([
	"len", "cap", "append", "append_soa", "delete", "delete_soa", "make", "new",
	"free", "free_all", "pop", "clear", "reserve", "resize", "copy", "min", "max",
	"abs", "clamp", "card", "soa_zip", "soa_unzip", "assert", "ensure", "panic",
	"unreachable", "swizzle", "simd", "println", "print", "printf", "tprintf",
	"sprintf", "aprintf", "error", "or_return",
]);

function esc(s: string): string {
	return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

function span(cls: string, text: string): string {
	return `<span class="${cls}">${esc(text)}</span>`;
}

export function highlightOdin(code: string): string {
	let out = "";
	let i = 0;
	const n = code.length;
	let inBlockComment = false;

	while (i < n) {
		const c = code[i];

		if (inBlockComment) {
			const end = code.indexOf("*/", i);
			if (end < 0) {
				out += span("c1", code.slice(i));
				break;
			}
			out += span("c1", code.slice(i, end + 2));
			i = end + 2;
			inBlockComment = false;
			continue;
		}

		// line comment
		if (c === "/" && code[i + 1] === "/") {
			const end = code.indexOf("\n", i);
			const stop = end < 0 ? n : end;
			out += span("c1", code.slice(i, stop));
			i = stop;
			continue;
		}

		// block comment
		if (c === "/" && code[i + 1] === "*") {
			inBlockComment = true;
			continue;
		}

		// strings: "..." and raw `...`
		if (c === '"' || c === "`") {
			const quote = c;
			let j = i + 1;
			while (j < n) {
				if (quote === '"' && code[j] === "\\") {
					j += 2;
					continue;
				}
				if (code[j] === quote) {
					j += 1;
					break;
				}
				j += 1;
			}
			out += span("s", code.slice(i, j));
			i = j;
			continue;
		}

		// rune literal
		if (c === "'") {
			let j = i + 1;
			while (j < n) {
				if (code[j] === "\\") {
					j += 2;
					continue;
				}
				if (code[j] === "'") {
					j += 1;
					break;
				}
				j += 1;
			}
			out += span("s", code.slice(i, j));
			i = j;
			continue;
		}

		// directive or attribute: #feature, #+feature, #soa, #packed
		if (c === "#") {
			const m = /^#[+]?[A-Za-z_][A-Za-z0-9_]*/.exec(code.slice(i));
			if (m) {
				out += span("nd", m[0]);
				i += m[0].length;
				continue;
			}
		}

		// numbers (hex, binary, octal, decimal, floats, separators)
		if (/[0-9]/.test(c)) {
			const m = /^(?:0[xX][0-9a-fA-F_]+|0[bB][01_]+|0[oO][0-7_]+|(?:\d[\d_]*)(?:\.\d[\d_]*)?(?:[eE][+-]?\d+)?)/.exec(
				code.slice(i),
			);
			if (m) {
				out += span("m", m[0]);
				i += m[0].length;
				continue;
			}
		}

		// identifiers / keywords
		if (/[A-Za-z_]/.test(c)) {
			const m = /^[A-Za-z_][A-Za-z0-9_]*/.exec(code.slice(i))!;
			const word = m[0];
			if (KEYWORDS.has(word)) out += span("k", word);
			else if (BUILTINS.has(word)) out += span("nb", word);
			else out += esc(word);
			i += word.length;
			continue;
		}

		// operators and punctuation stay default-coloured
		if ("+-*/%=<>!&|^~.,:;(){}[]@$".includes(c)) {
			out += esc(c);
			i += 1;
			continue;
		}

		out += esc(c);
		i += 1;
	}

	return out;
}
