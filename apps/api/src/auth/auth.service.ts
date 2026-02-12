import { Injectable, Inject, UnauthorizedException, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as bcrypt from 'bcrypt';
import { UsersService } from '../core/users/users.service';
import { TokenService, SessionService } from '@origami/auth';
import type { TokenResponse } from '@origami/auth';
import { API_TOKEN_SERVICE, API_SESSION_SERVICE } from './auth.constants';

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);
  private readonly authServerUrl: string;

  constructor(
    private readonly usersService: UsersService,
    private readonly config: ConfigService,
    @Inject(API_TOKEN_SERVICE) private readonly tokenService: TokenService | null,
    @Inject(API_SESSION_SERVICE) private readonly sessionService: SessionService,
  ) {
    this.authServerUrl = this.config.get<string>('AUTH_SERVER_URL', 'http://localhost:4000');
  }

  /**
   * Login via API direta (delega ao auth-server se disponível).
   * Se o TokenService está disponível (chaves compartilhadas), gera tokens localmente.
   * Caso contrário, faz proxy para o auth-server.
   */
  async login(
    email: string,
    password: string,
    context: { ip?: string; userAgent?: string; channel?: string } = {},
  ): Promise<TokenResponse> {
    // Se temos TokenService local, fazer login direto
    if (this.tokenService) {
      return this.loginLocal(email, password, context);
    }

    // Caso contrário, delegar ao auth-server via password grant
    return this.loginViaAuthServer(email, password, context);
  }

  private async loginLocal(
    email: string,
    password: string,
    context: { ip?: string; userAgent?: string; channel?: string },
  ): Promise<TokenResponse> {
    const user = await this.usersService.findByEmail(email);
    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }
    if (!user.active) {
      throw new UnauthorizedException('User account is deactivated');
    }
    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      throw new UnauthorizedException('Invalid credentials');
    }

    const audience = context.channel ?? 'origami-api';

    // Criar sessão
    const session = await this.sessionService.create({
      userId: user.id,
      email: user.email,
      role: user.role,
      ip: context.ip ?? 'unknown',
      userAgent: context.userAgent ?? 'unknown',
      channel: context.channel ?? 'api',
      refreshTokenHash: '', // será atualizado
    });

    // Gerar tokens
    const tokens = await this.tokenService!.generateTokenPair({
      userId: user.id,
      email: user.email,
      role: user.role,
      sessionId: session.id,
      audience,
      scopes: ['openid', 'profile', 'email'],
    });

    // Atualizar refresh token hash
    await this.sessionService.updateRefreshToken(
      session.id,
      this.tokenService!.hashToken(tokens.refresh_token),
    );

    return tokens;
  }

  private async loginViaAuthServer(
    email: string,
    password: string,
    context: { ip?: string; userAgent?: string; channel?: string },
  ): Promise<TokenResponse> {
    const clientId = this.config.get<string>('OAUTH2_CLIENT_ID', 'origami_web');
    const clientSecret = this.config.get<string>('OAUTH2_CLIENT_SECRET', 'origami-web-secret-dev-only');

    const response = await fetch(`${this.authServerUrl}/auth/oauth2/token`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-Forwarded-For': context.ip ?? '',
        'X-Channel': context.channel ?? 'api',
      },
      body: JSON.stringify({
        grant_type: 'password',
        client_id: clientId,
        client_secret: clientSecret,
        username: email,
        password,
        scope: 'openid profile email offline_access',
      }),
    });

    if (!response.ok) {
      const error = await response.json().catch(() => ({}));
      throw new UnauthorizedException(
        (error as Record<string, string>).message ?? 'Authentication failed',
      );
    }

    return response.json() as Promise<TokenResponse>;
  }

  async refresh(
    refreshToken: string,
    context: { ip?: string; userAgent?: string; channel?: string } = {},
  ): Promise<TokenResponse> {
    if (this.tokenService) {
      return this.refreshLocal(refreshToken, context);
    }
    return this.refreshViaAuthServer(refreshToken, context);
  }

  private async refreshLocal(
    refreshToken: string,
    context: { ip?: string; userAgent?: string; channel?: string },
  ): Promise<TokenResponse> {
    try {
      const payload = await this.tokenService!.verify(refreshToken);
      const user = await this.usersService.findByEmail(payload.email);
      if (!user || !user.active) {
        throw new UnauthorizedException('Invalid refresh token');
      }

      // Validar sessão
      const session = await this.sessionService.validate(payload.sid);

      // Revogar refresh antigo
      await this.tokenService!.revoke(payload.jti, 86400);

      // Gerar novos tokens
      const tokens = await this.tokenService!.generateTokenPair({
        userId: user.id,
        email: user.email,
        role: user.role,
        sessionId: session.id,
        audience: payload.aud,
        scopes: payload.scopes,
      });

      // Atualizar refresh hash na sessão
      await this.sessionService.updateRefreshToken(
        session.id,
        this.tokenService!.hashToken(tokens.refresh_token),
      );

      return tokens;
    } catch (error) {
      if (error instanceof UnauthorizedException) throw error;
      throw new UnauthorizedException('Invalid or expired refresh token');
    }
  }

  private async refreshViaAuthServer(
    refreshToken: string,
    context: { ip?: string; userAgent?: string; channel?: string },
  ): Promise<TokenResponse> {
    const clientId = this.config.get<string>('OAUTH2_CLIENT_ID', 'origami_web');
    const clientSecret = this.config.get<string>('OAUTH2_CLIENT_SECRET', 'origami-web-secret-dev-only');

    const response = await fetch(`${this.authServerUrl}/auth/oauth2/token`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-Forwarded-For': context.ip ?? '',
        'X-Channel': context.channel ?? 'api',
      },
      body: JSON.stringify({
        grant_type: 'refresh_token',
        client_id: clientId,
        client_secret: clientSecret,
        refresh_token: refreshToken,
      }),
    });

    if (!response.ok) {
      throw new UnauthorizedException('Invalid or expired refresh token');
    }

    return response.json() as Promise<TokenResponse>;
  }

  async logout(sessionId: string): Promise<void> {
    await this.sessionService.destroy(sessionId);
  }

  async me(userId: string) {
    return this.usersService.findById(userId);
  }
}