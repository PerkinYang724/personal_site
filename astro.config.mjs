import { defineConfig } from 'astro/config';

export default defineConfig({
  // The live domain (used for RSS links).
  site: 'https://shotbyperkin.com',
  // The floating dev toolbar sits on top of the design, so it stays off.
  devToolbar: { enabled: false },
  // Start loading a page as soon as its link is hovered or touched, so the click feels instant.
  prefetch: { prefetchAll: true, defaultStrategy: 'hover' },
});
