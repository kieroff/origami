import { Role } from '../../common/enums.js';

export class UpdateUserDto {
  readonly email?: string;
  readonly password?: string;
  readonly role?: Role;
  readonly first_name?: string;
  readonly last_name?: string;
  readonly active?: boolean;
  readonly username?: string;
}
