// Site that renders ../docs/functional in place. Written by peerdoc.
// The documentation stays plain Markdown: nothing here requires a change in the sheets.

/** @type {import('@docusaurus/types').Config} */
const config = {
  title: __PROJECT_NAME__,
  url: 'http://localhost',
  baseUrl: '/',
  onBrokenLinks: 'throw',
  i18n: { defaultLocale: __LOCALE__, locales: [__LOCALE__] },
  markdown: {
    // Plain Markdown, not MDX: "<" and "{" in a sheet are text.
    format: 'md',
    mermaid: true,
    hooks: { onBrokenMarkdownLinks: 'throw' },
  },
  themes: ['@docusaurus/theme-mermaid'],
  presets: [
    [
      'classic',
      {
        docs: { path: '../docs/functional', routeBasePath: '/', sidebarPath: './sidebars.js' },
        blog: false,
      },
    ],
  ],
  themeConfig: { navbar: { title: __PROJECT_NAME__ } },
};

export default config;
