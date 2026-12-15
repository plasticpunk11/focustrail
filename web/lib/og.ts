import { existsSync } from 'node:fs';
import { resolve } from 'node:path';

export function ogCardExists(name: string): boolean {
  return existsSync(resolve(process.cwd(), 'public', 'og', `${name}.png`));
}

export function ogCardUrl(name: string): string | null {
  return ogCardExists(name) ? `/og/${name}.png` : null;
}

export const OG_CARD_SIZE = { width: 1200, height: 630 } as const;