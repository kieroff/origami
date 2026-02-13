import { Role } from '../../common/enums.js';

export class CreateUserDto {
  readonly email: string;
  readonly password: string;
  readonly role: Role;
  username: string;
  created_by: string;
  updated_by: string;
}
