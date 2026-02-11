import { Role } from '../../common/enums';

export class User {
  id: string;
  email: string;
  password: string;
  role: Role;
  username?: string;
  first_name?: string;
  last_name?: string;
  default_language?: string;
  active: boolean;
  created_at: Date;
  updated_at: Date;
  created_by?: string;
  updated_by?: string;
}
