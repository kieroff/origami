import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { CreateUserDto } from './dto/create.users.dto';
import { UpdateUserDto } from './dto/update.users.dto';
import { UsersRepository } from './users.repository';
import { User } from '@prisma/client';
import { format } from 'date-fns';

@Injectable()
export class UsersService {
  constructor(private readonly usersRepository: UsersRepository) {}

  async create(createUserDto: CreateUserDto) {
    let { username } = createUserDto;
    const { email } = createUserDto;

    if (username) {
      username = username.toLowerCase();
    } else {
      username = email.split('@')[0].toLowerCase();
    }

    const existingUser = await this.usersRepository.userAlreadyExists(
      email,
      username,
    );
    if (existingUser) {
      throw new BadRequestException('User already exists with email or username.');
    }
    createUserDto.username = username;
    createUserDto.created_by = 'system';
    createUserDto.updated_by = 'system';

    const createdUser = await this.usersRepository.create(createUserDto);
    return this.formatUserDate(createdUser);
  }

  async findAll(orderBy: string) {
    const users = await this.usersRepository.findAll(orderBy);
    return users.map((user) => this.formatUserDate(user));
  }

  async findById(id: string) {
    const user = await this.isValid(id);
    return this.formatUserDate(user);
  }

  async findByEmail(email: string) {
    const user = await this.usersRepository.findByEmail(email);
    if (!user) {
      return null;
    }
    return user;
  }

  private formatUserDate(user: User) {
    return {
      ...user,
      created_at: format(new Date(user.created_at), 'dd/MM/yyyy HH:mm:ss'),
      updated_at: format(new Date(user.updated_at), 'dd/MM/yyyy HH:mm:ss'),
    };
  }

  async isValid(id: string) {
    const user = await this.usersRepository.findById(id);
    if (!user) {
      throw new NotFoundException(`User with ID ${id} not found`);
    }
    if (!user.active) {
      throw new BadRequestException(`User with ID ${id} is not active`);
    }
    return user;
  }

  async reactivateUser(id: string) {
    const user = await this.usersRepository.findById(id);
    if (!user) {
      throw new NotFoundException(`User with ID ${id} not found`);
    }
    if (user.active) {
      throw new BadRequestException(`User with ID ${id} is already active`);
    }

    const reactivatedUser = await this.usersRepository.update(id, {
      active: true,
      updated_at: new Date(),
      updated_by: 'system',
    });
    return this.formatUserDate(reactivatedUser);
  }

  async matchUserByData(email: string, username: string) {
    const matchedUsers = await this.usersRepository.matchUserByData(email, username);
    return matchedUsers.map((user) => this.formatUserDate(user));
  }

  async update(id: string, updateUserDto: UpdateUserDto) {
    const user = await this.isValid(id);
    if (!user) {
      throw new NotFoundException(`User with ID ${id} not found`);
    }

    const updatedUser = await this.usersRepository.update(id, {
      ...updateUserDto,
      updated_at: new Date(),
      updated_by: 'system',
    });
    return this.formatUserDate(updatedUser);
  }

  async delete(id: string, softDelete: boolean) {
    await this.isValid(id);
    await this.usersRepository.delete(id, softDelete, 'system');
  }
}
