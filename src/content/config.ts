import { defineCollection, z } from 'astro:content';

const badges = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    description: z.string(),
    tier: z.enum(['gold', 'honored']),
  }),
});

const standard = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    version: z.string().optional(),
    status: z.string().optional(),
  }),
});

const faq = defineCollection({
  type: 'content',
  schema: z.object({
    question: z.string(),
    order: z.number().optional(),
  }),
});

const about = defineCollection({
  type: 'content',
  schema: z.object({ title: z.string() }),
});

const legal = defineCollection({
  type: 'content',
  schema: z.object({ title: z.string() }),
});

export const collections = { badges, standard, faq, about, legal };
