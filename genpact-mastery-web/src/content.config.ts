import { defineCollection, z } from 'astro:content';
import { glob } from 'astro/loaders';

const modules = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/modules' }),
  schema: z.object({
    title: z.string(),
    moduleNumber: z.string(),
    track: z.enum(['Core', 'POS', 'CIP', 'Analytics', 'Interview']),
    readingMinutes: z.number(),
    summary: z.string(),
    prevSlug: z.string().nullable(),
    nextSlug: z.string().nullable(),
  }),
});

export const collections = { modules };
