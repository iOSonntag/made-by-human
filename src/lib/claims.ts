import { SITE_ORIGIN, STANDARD_VERSION } from './site';

export const CLAIM_IDS = {
  madeByHuman: 'made-by-human',
  shapedByHuman: 'shaped-by-human',
} as const;

export type ClaimId = (typeof CLAIM_IDS)[keyof typeof CLAIM_IDS];

export const claimUrl = (claimId: ClaimId): string =>
  `${SITE_ORIGIN}/standard/${STANDARD_VERSION}#${claimId}`;

export const metaAttributionContent = (claimId: ClaimId): string =>
  claimUrl(claimId);

export const jsonLdStandard = () =>
{
  return {
    '@context': 'https://schema.org',
    '@type': 'DefinedTermSet',
    name: 'Made by Human Attribution Standard',
    url: `${SITE_ORIGIN}/standard/${STANDARD_VERSION}`,
    version: STANDARD_VERSION,
    hasDefinedTerm: [
      {
        '@type': 'DefinedTerm',
        name: 'Made by Human',
        termCode: CLAIM_IDS.madeByHuman,
        url: claimUrl(CLAIM_IDS.madeByHuman),
        description: 'No AI-generated or AI-transformed content appears in the artifact.',
      },
      {
        '@type': 'DefinedTerm',
        name: 'Shaped by Human',
        termCode: CLAIM_IDS.shapedByHuman,
        url: claimUrl(CLAIM_IDS.shapedByHuman),
        description:
          'The artifact reflects the spirit, intent, and creative decisions' +
          ' of its human author — AI executed, the human directed.',
      },
    ],
  };
};
