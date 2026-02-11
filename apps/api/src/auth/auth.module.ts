import { Module, Global } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { UsersModule } from '../core/users/users.module';
import { SessionService, TokenService } from '@harpia/auth';
import { RedisModule } from '../redis/redis.module';
import { RedisService } from '../redis/redis.service';

export const API_TOKEN_SERVICE = 'API_TOKEN_SERVICE';
export const API_SESSION_SERVICE = 'API_SESSION_SERVICE';

@Global()
@Module({
  imports: [UsersModule, ConfigModule, RedisModule],
  controllers: [AuthController],
  providers: [
    AuthService,
    {
      provide: API_TOKEN_SERVICE,
      useFactory: async (redis: RedisService, config: ConfigService) => {
        const privateKey = config.get<string>('JWT_PRIVATE_KEY', '');
        const publicKey = config.get<string>('JWT_PUBLIC_KEY', '');

        if (privateKey && publicKey) {
          return new TokenService(redis.getClient(), {
            privateKeyPem: privateKey,
            publicKeyPem: publicKey,
            keyId: config.get<string>('JWT_KEY_ID', 'harpia-key-1'),
          });
        }

        // Em dev sem chaves, retornar null (proxy para auth-server)
        return null;
      },
      inject: [RedisService, ConfigService],
    },
    {
      provide: API_SESSION_SERVICE,
      useFactory: (redis: RedisService, config: ConfigService) => {
        return new SessionService(redis.getClient(), {
          sessionTtl: config.get<number>('SESSION_TTL', 86400),
          maxSessionsPerUser: config.get<number>('MAX_SESSIONS_PER_USER', 5),
        });
      },
      inject: [RedisService, ConfigService],
    },
    // Prover TokenService e SessionService para o JwtAuthGuard via DI
    {
      provide: TokenService,
      useFactory: (tokenService: TokenService | null) => tokenService,
      inject: [API_TOKEN_SERVICE],
    },
    {
      provide: SessionService,
      useFactory: (sessionService: SessionService) => sessionService,
      inject: [API_SESSION_SERVICE],
    },
  ],
  exports: [
    AuthService,
    API_TOKEN_SERVICE,
    API_SESSION_SERVICE,
    TokenService,
    SessionService,
  ],
})
export class AuthModule {}