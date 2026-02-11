import { router, publicProcedure } from './trpc';
import { CreateUserSchema, UpdateUserSchema } from '@harpia/trpc-contracts';
import { z } from 'zod';

export const userRouter = router({
  list: publicProcedure
    .input(z.object({ orderBy: z.string().default('created_at') }))
    .query(({ input }) => {
      // TODO: Wire to UsersService
      return { users: [], orderBy: input.orderBy };
    }),

  getById: publicProcedure
    .input(z.object({ id: z.string().uuid() }))
    .query(({ input }) => {
      return { id: input.id };
    }),

  create: publicProcedure
    .input(CreateUserSchema)
    .mutation(({ input }) => {
      return { id: 'uuid', email: input.email };
    }),

  update: publicProcedure
    .input(z.object({ id: z.string().uuid(), data: UpdateUserSchema }))
    .mutation(({ input }) => {
      return { id: input.id };
    }),
});

export type UserRouter = typeof userRouter;
