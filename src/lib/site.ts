export const SITE_URL = import.meta.env.PUBLIC_SITE_URL ?? 'example.com';
export const SITE_ORIGIN = `https://${SITE_URL}`;
export const SITE_NAME = 'Made by Human';
export const SITE_TAGLINE = 'The attribution standard for human-created work.';
export const STANDARD_VERSION = 'v1.0';

export const absoluteUrl = (path: string): string =>
{
  const normalized = path.startsWith('/') ? path : `/${path}`;

  return new URL(normalized, SITE_ORIGIN).href;
};

export const canonicalUrl = (path: string): string => absoluteUrl(path);
