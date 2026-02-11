import { Role } from '../../common/enums';
import { ApiHideProperty, ApiProperty } from '@nestjs/swagger';

export class CreateUserDto {
  @ApiProperty({
    example: 'johndoe@email.com',
    description: 'Email of the user',
  })
  readonly email: string;

  @ApiProperty({
    example: 'abracadabra',
    description: 'Password of the user',
  })
  readonly password: string;

  @ApiProperty({
    example: 'USER',
    description: 'Role of the user',
    enum: Role,
    default: Role.USER,
  })
  readonly role: Role;

  @ApiHideProperty()
  username: string;

  @ApiHideProperty()
  created_by: string;

  @ApiHideProperty()
  updated_by: string;
}
