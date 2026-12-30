import { defineConfig, fontProviders } from "astro/config";

export default defineConfig({
	site: "https://odinbyexample.com",
	output: "static",
	fonts: [
		{
			provider: fontProviders.google(),
			name: "Inter",
			cssVariable: "--font-inter",
			weights: [400, 500, 600],
			fallbacks: ["ui-sans-serif", "system-ui", "-apple-system", "sans-serif"],
		},
		{
			provider: fontProviders.google(),
			name: "JetBrains Mono",
			cssVariable: "--font-jetbrains",
			weights: [400, 500],
			fallbacks: ["ui-monospace", "SFMono-Regular", "Menlo", "monospace"],
		},
	],
	devToolbar: { enabled: false },
});
