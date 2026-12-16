import { defineConfig } from 'astro/config';
import tailwindcss from '@tailwindcss/vite';

export default defineConfig({
  site: 'https://lazinWolf.github.io',
  base: '/genpact-learner',
  vite: {
    plugins: [tailwindcss()],
  },
});
