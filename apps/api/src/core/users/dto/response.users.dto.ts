import { Role } from '../../common/enums.js';

export class ResponseUsersDto {
  id: string;
  email: string;
  role: Role;
  username?: string;
  first_name?: string;
  last_name?: string;
  active?: boolean;
  created_at?: string;
  updated_at?: string;
}
