import { defineConfig } from 'vitest/config';

export default defineConfig({
  // Usa los alias de tsconfig.json (`@/*`), sin repetirlos aquí.
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    include: ['src/**/*.test.{ts,tsx}'],
  },
});
