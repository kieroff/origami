import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  Query,
  NotFoundException,
  BadRequestException,
  ParseUUIDPipe,
} from '@nestjs/common';
import { UsersService } from './users.service.js';
import { CreateUserDto } from './dto/create.users.dto.js';
import { UpdateUserDto } from './dto/update.users.dto.js';
import { ResponseUsersDto } from './dto/response.users.dto.js';
import { Role } from '../common/enums.js';
import * as bcrypt from 'bcrypt';
import { Roles } from '../../auth/decorators.js';
import type { User } from '@prisma/client';

@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Roles('ADMIN', 'MANAGER')
  @Post()
  async create(@Body() createUserDto: CreateUserDto): Promise<ResponseUsersDto> {
    const hashedPassword = await bcrypt.hash(createUserDto.password, 10);
    const newUserDto = { ...createUserDto, password: hashedPassword };

    const matchedUsers = await this.usersService.matchUserByData(
      newUserDto.email,
      newUserDto.username ?? newUserDto.email.split('@')[0],
    );

    if (matchedUsers.length > 0) {
      const existingUser = matchedUsers[0];
      if (!existingUser.active) {
        throw new BadRequestException(
          `User already exists but is not active. Activate and update it: ${JSON.stringify(existingUser)}`,
        );
      }
      throw new BadRequestException('User already exists. Try update it instead');
    }

    const createdUser = await this.usersService.create(newUserDto);
    return this.toResponseDto(createdUser);
  }

  @Get()
  async findAll(@Query('orderBy') orderBy: string = 'created_at'): Promise<ResponseUsersDto[]> {
    const validOrderFields = [
      'id',
      'username',
      'email',
      'first_name',
      'last_name',
      'role',
      'created_at',
      'updated_at',
    ];
    if (!validOrderFields.includes(orderBy)) {
      throw new BadRequestException(`Invalid order field: ${orderBy}`);
    }

    const users = await this.usersService.findAll(orderBy);
    return users.map((user) => this.toResponseDto(user));
  }

  @Get(':id')
  async findById(@Param('id', ParseUUIDPipe) id: string): Promise<ResponseUsersDto> {
    const user = await this.usersService.findById(id);
    return this.toResponseDto(user);
  }

  @Roles('ADMIN', 'MANAGER')
  @Patch(':id')
  async update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() updateUserDto: UpdateUserDto,
  ): Promise<ResponseUsersDto> {
    const existingUser = await this.usersService.findById(id);
    if (!existingUser) {
      throw new NotFoundException(`User with ID ${id} not found`);
    }

    const updatedUser = await this.usersService.update(id, updateUserDto);
    return this.toResponseDto(updatedUser);
  }

  @Roles('ADMIN', 'MANAGER')
  @Delete(':id')
  async remove(@Param('id', ParseUUIDPipe) id: string, @Query('softDelete') softDelete?: string) {
    const isPermanent = softDelete === 'false';
    await this.usersService.delete(id, isPermanent);
    return { message: `User ID ${id} deleted successfully` };
  }

  @Roles('ADMIN', 'MANAGER')
  @Post('activate/:id')
  async activate(@Param('id', ParseUUIDPipe) id: string) {
    await this.usersService.reactivateUser(id);
    return { message: `User ID ${id} activated successfully` };
  }

  private toResponseDto(
    user:
      | User
      | (Omit<User, 'created_at' | 'updated_at'> & { created_at: string; updated_at: string }),
  ): ResponseUsersDto {
    return {
      id: user.id,
      username: user.username ?? undefined,
      email: user.email,
      role: user.role as Role,
      first_name: user.first_name ?? undefined,
      last_name: user.last_name ?? undefined,
      created_at:
        typeof user.created_at === 'string' ? user.created_at : user.created_at.toISOString(),
      updated_at:
        typeof user.updated_at === 'string' ? user.updated_at : user.updated_at.toISOString(),
    };
  }
}
