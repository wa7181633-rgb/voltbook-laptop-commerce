import type { Config } from 'tailwindcss';

export default {
  darkMode: 'class',
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        brand: {
          500: '#6366F1',
          600: '#4F46E5',
          400: '#818CF8',
        },
      },
    },
  },
  plugins: [],
} satisfies Config;
