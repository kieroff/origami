import { Role } from '../../common/enums';

export class CreateUserDto {
  readonly email: string;
  readonly password: string;
  readonly role: Role;
  username: string;
  created_by: string;
  updated_by: string;
}
