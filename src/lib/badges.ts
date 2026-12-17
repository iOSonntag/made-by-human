export const BADGES = {
  madeByHuman: {
    id: 'made-by-human',
    name: 'Made by Human',
    // narrowed to literal so the union type is not widened to string
    tier: 'gold' as const,
    tagline: 'No AI-generated or AI-transformed content in this work.',
    claimShort: 'No AI output embedded.',
    badgePage: '/badges/made-by-human',
    accentColor: '#C9A84C',
    accentLight: '#F5EDD3',
    label1: 'MADE BY',
    label2: 'HUMAN',
  },
  shapedByHuman: {
    id: 'shaped-by-human',
    name: 'Shaped by Human',
    // narrowed to literal so the union type is not widened to string
    tier: 'honored' as const,
    tagline: 'Human-directed. AI as a tool.',
    claimShort: 'Human creative direction throughout.',
    badgePage: '/badges/shaped-by-human',
    accentColor: '#4A6B41',
    accentLight: '#D6E8D0',
    label1: 'SHAPED BY',
    label2: 'HUMAN',
  },
} as const;

export type BadgeKey = keyof typeof BADGES;
export type BadgeVariant = 'light' | 'dark' | 'mono';

export const getBadge = (key: BadgeKey) => BADGES[key];

export const getBadgeSvg = (key: BadgeKey, variant: BadgeVariant = 'light'): string =>
{
  const badge = BADGES[key];
  const isDark = variant === 'dark';
  const isMono = variant === 'mono';
  const bg     = isDark ? '#1C1712' : '#FFFFFF';
  const fg     = isDark ? '#FAF8F4' : '#1C1712';
  const accent = isMono ? (isDark ? '#FAF8F4' : '#1C1712') : badge.accentColor;

  return [
    `<svg xmlns="http://www.w3.org/2000/svg" width="160" height="56"`,
    `     viewBox="0 0 160 56" role="img"`,
    `     aria-label="${badge.name} self-declaration mark">`,
    `  <rect x="0.75" y="0.75" width="158.5" height="54.5" rx="5"`,
    `        fill="${bg}" stroke="${fg}" stroke-width="1.5"/>`,
    `  <rect x="4.5" y="4.5" width="151" height="47" rx="3"`,
    `        fill="none" stroke="${accent}" stroke-width="0.75"/>`,
    `  <text x="80" y="19" text-anchor="middle"`,
    `        font-family="Georgia, serif" font-size="8" letter-spacing="3.5"`,
    `        fill="${fg}" opacity="0.75">${badge.label1}</text>`,
    `  <line x1="18" y1="23.5" x2="142" y2="23.5"`,
    `        stroke="${fg}" stroke-width="0.4" opacity="0.2"/>`,
    `  <text x="80" y="38" text-anchor="middle"`,
    `        font-family="Georgia, serif" font-size="18" font-weight="700"`,
    `        letter-spacing="2" fill="${fg}">${badge.label2}</text>`,
    `  <line x1="18" y1="42.5" x2="142" y2="42.5"`,
    `        stroke="${fg}" stroke-width="0.4" opacity="0.2"/>`,
    `  <text x="80" y="51" text-anchor="middle"`,
    `        font-family="Georgia, serif" font-size="6.5" letter-spacing="1.5"`,
    `        fill="${accent}">madebyhuman.world</text>`,
    `</svg>`,
  ].join('\n');
};
