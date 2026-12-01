// Keep repo-only files out of the packaged extension.
export default {
  ignoreFiles: [
    "tmp",
    "native",
    "docs",
    "AGENTS.md",
    "CLAUDE.md",
    "README.md",
    ".env.sample",
    "web-ext-config.mjs",
  ],
};
