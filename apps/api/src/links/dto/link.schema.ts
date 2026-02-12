import { z } from 'zod';

// ─── Create ────────────────────────────────────────────────
export const CreateLinkSchema = z.object({
  targetUrl: z
    .string()
    .url('Must be a valid URL')
    .refine(
      (url) => url.startsWith('http://') || url.startsWith('https://'),
      { message: 'Only http and https protocols are allowed' },
    ),
  slug: z
    .string()
    .min(3, 'Slug must be at least 3 characters')
    .max(32, 'Slug must be at most 32 characters')
    .regex(/^[a-zA-Z0-9_-]+$/, 'Slug can only contain letters, numbers, hyphens and underscores')
    .optional(),
  expiresAt: z
    .string()
    .datetime()
    .optional()
    .refine(
      (val) => !val || new Date(val) > new Date(),
      { message: 'Expiration date must be in the future' },
    ),
});

export type CreateLinkDto = z.infer<typeof CreateLinkSchema>;

// ─── Update ────────────────────────────────────────────────
export const UpdateLinkSchema = z.object({
  targetUrl: z
    .string()
    .url('Must be a valid URL')
    .refine(
      (url) => url.startsWith('http://') || url.startsWith('https://'),
      { message: 'Only http and https protocols are allowed' },
    )
    .optional(),
  isActive: z.boolean().optional(),
  expiresAt: z
    .string()
    .datetime()
    .nullable()
    .optional(),
});

export type UpdateLinkDto = z.infer<typeof UpdateLinkSchema>;

// ─── Query ─────────────────────────────────────────────────
export const ListLinksQuerySchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  active: z
    .enum(['true', 'false'])
    .transform((val) => val === 'true')
    .optional(),
});

export type ListLinksQuery = z.infer<typeof ListLinksQuerySchema>;
