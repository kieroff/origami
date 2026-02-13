import { Role } from '../../common/enums.js';
import * as z from 'zod';

export const CreateUserSchema = z.object({
  email: z.string().email('Email is required'),
  password: z.string().min(6, 'Password is required'),
  role: z.nativeEnum(Role).default(Role.USER).optional(),
});

export const UpdateUserSchema = z.object({
  username: z.string().min(3, 'Name is required').optional(),
  email: z.string().email('Email is required').optional(),
  password: z.string().min(6, 'Password is required').optional(),
  role: z.nativeEnum(Role).default(Role.USER).optional(),
  first_name: z.string().min(3, 'First name is required').optional(),
  last_name: z.string().min(3, 'Last name is required').optional(),
  active: z.boolean().default(true).optional(),
});
