import tailwindcss from '@tailwindcss/vite';
import react from '@vitejs/plugin-react';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vite';

const here = path.dirname(fileURLToPath(import.meta.url));

export default defineConfig({
  base: './',
  plugins: [react(), tailwindcss()],
  build: {
    outDir: path.resolve(here, '../../focustrail_flutter/web/globe_webview'),
    emptyOutDir: true,
    target: 'es2022',
  },
  server: {
    port: 3110,
    host: '127.0.0.1',
  },
});
