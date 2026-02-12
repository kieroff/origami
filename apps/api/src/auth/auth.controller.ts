import {
  Body,
  Controller,
  Get,
  Post,
  Req,
  Headers,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { AuthService } from './auth.service';
import { Public, CurrentUser } from '@origami/auth';
import type { AuthenticatedUser } from '@origami/auth';
import type { Request } from 'express';

class LoginDto {
  email: string;
  password: string;
}

class RefreshDto {
  refresh_token: string;
}

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Public()
  @Post('login')
  async login(
    @Body() dto: LoginDto,
    @Req() req: Request,
    @Headers('x-forwarded-for') forwardedFor?: string,
    @Headers('x-channel') channel?: string,
  ) {
    const ip = forwardedFor ?? req.ip ?? 'unknown';
    const userAgent = req.headers['user-agent'] ?? 'unknown';

    return this.authService.login(dto.email, dto.password, {
      ip,
      userAgent,
      channel,
    });
  }

  @Public()
  @Post('refresh')
  async refresh(
    @Body() dto: RefreshDto,
    @Req() req: Request,
    @Headers('x-forwarded-for') forwardedFor?: string,
    @Headers('x-channel') channel?: string,
  ) {
    const ip = forwardedFor ?? req.ip ?? 'unknown';
    const userAgent = req.headers['user-agent'] ?? 'unknown';

    return this.authService.refresh(dto.refresh_token, {
      ip,
      userAgent,
      channel,
    });
  }

  @Post('logout')
  @HttpCode(HttpStatus.OK)
  async logout(@CurrentUser() user: AuthenticatedUser) {
    await this.authService.logout(user.sessionId);
    return { success: true };
  }

  @Get('me')
  async me(@CurrentUser() user: AuthenticatedUser) {
    return this.authService.me(user.id);
  }
}
