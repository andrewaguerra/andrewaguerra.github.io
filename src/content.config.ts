import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

const projects = defineCollection({
	loader: glob({ base: './src/content/projects', pattern: '**/index.md' }),
	schema: ({ image }) =>
		z.object({
			title: z.string(),
			summary: z.string(),
			cover: image(),
			coverAlt: z.string(),
			tags: z.array(z.string()).default([]),
			status: z.enum(['complete', 'in progress']).default('complete'),
			featured: z.boolean().default(false),
			team: z.boolean().default(false),
			// Lower numbers show first.
			order: z.number().default(100),
			repo: z.url().optional(),
			demo: z.url().optional(),
		}),
});

export const collections = { projects };
