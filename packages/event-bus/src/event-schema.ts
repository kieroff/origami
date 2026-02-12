import { z } from 'zod';

export const EventSchema = z.object({
  id: z.string().uuid(),
  type: z.string(),
  source: z.string(),
  timestamp: z.string().datetime(),
  data: z.record(z.unknown()),
  metadata: z
    .object({
      correlationId: z.string().uuid().optional(),
      userId: z.string().uuid().optional(),
    })
    .optional(),
});

export type HarpiaEvent = z.infer<typeof EventSchema>;
