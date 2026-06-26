import {
  BadRequestException,
  ConflictException,
  HttpException,
  HttpStatus,
  InternalServerErrorException,
  Injectable,
  ServiceUnavailableException,
  UnauthorizedException,
} from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { JwtService } from "@nestjs/jwt";
import * as argon2 from "argon2";
import twilio from "twilio";
import { PrismaService } from "../../prisma/prisma.service";
import { RegisterDto } from "./dto/register.dto";
import { LoginDto } from "./dto/login.dto";

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}

interface TwilioConfig {
  accountSid: string;
  authToken: string;
  verifyServiceSid: string;
}

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
  ) {}

  async register(dto: RegisterDto): Promise<AuthTokens> {
    const existing = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });
    if (existing) throw new ConflictException("Email già registrata");

    const passwordHash = await argon2.hash(dto.password);
    const user = await this.prisma.user.create({
      data: {
        name: dto.name,
        email: dto.email,
        phone: dto.phone,
        city: dto.city,
        passwordHash,
      },
      select: { id: true, role: true },
    });

    return this.issueTokens(user.id, user.role);
  }

  async login(dto: LoginDto): Promise<AuthTokens> {
    const user = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });
    if (!user || !user.passwordHash)
      throw new UnauthorizedException("Credenziali non valide");

    const ok = await argon2.verify(user.passwordHash, dto.password);
    if (!ok) throw new UnauthorizedException("Credenziali non valide");

    return this.issueTokens(user.id, user.role);
  }

  async sendPhoneCode(
    phone: string,
  ): Promise<{ ok: boolean; resendAfterSeconds: number }> {
    const { accountSid, authToken, verifyServiceSid } = this.getTwilioConfig();
    const client = twilio(accountSid, authToken);
    try {
      await client.verify.v2.services(verifyServiceSid).verifications.create({
        to: phone,
        channel: "sms",
      });
      return { ok: true, resendAfterSeconds: 30 };
    } catch (error: unknown) {
      this.throwTwilioError(error);
    }
  }

  async verifyPhoneCode(
    phone: string,
    code: string,
  ): Promise<{ ok: boolean; error?: string }> {
    const { accountSid, authToken, verifyServiceSid } = this.getTwilioConfig();
    const client = twilio(accountSid, authToken);
    try {
      const check = await client.verify.v2
        .services(verifyServiceSid)
        .verificationChecks.create({
          to: phone,
          code,
        });

      if (check.status === "approved" || check.valid === true) {
        return { ok: true };
      }
      return { ok: false, error: "Codice non valido o scaduto." };
    } catch (error: unknown) {
      const twilioError = this.toTwilioError(error);
      if (
        twilioError.code === 60200 ||
        twilioError.code === 60202 ||
        twilioError.code === 20404
      ) {
        return { ok: false, error: "Codice non valido o scaduto." };
      }
      this.throwTwilioError(error);
    }
  }

  /**
   * Flusso legacy autenticato: mantiene compatibilità con endpoint esistente.
   */
  async verifyPhone(
    userId: string,
    _code: string,
  ): Promise<{ verified: boolean }> {
    await this.prisma.user.update({
      where: { id: userId },
      data: { phoneVerified: true },
    });
    return { verified: true };
  }

  private getTwilioConfig(): TwilioConfig {
    const accountSid = this.config.get<string>("TWILIO_ACCOUNT_SID", "").trim();
    const authToken = this.config.get<string>("TWILIO_AUTH_TOKEN", "").trim();
    const verifyServiceSid = this.config
      .get<string>("TWILIO_VERIFY_SERVICE_SID", "")
      .trim();
    if (!accountSid || !authToken || !verifyServiceSid) {
      throw new ServiceUnavailableException(
        "Servizio OTP non configurato sul backend.",
      );
    }
    return { accountSid, authToken, verifyServiceSid };
  }

  private toTwilioError(error: unknown): {
    status: number;
    code: number;
    message: string;
  } {
    if (typeof error === "object" && error !== null) {
      const status = Number((error as { status?: unknown }).status ?? 0);
      const code = Number((error as { code?: unknown }).code ?? 0);
      const message = String(
        (error as { message?: unknown }).message ?? "Errore Twilio",
      );
      return { status, code, message };
    }
    return { status: 0, code: 0, message: "Errore Twilio" };
  }

  private throwTwilioError(error: unknown): never {
    const twilioError = this.toTwilioError(error);

    if (twilioError.status === 429 || twilioError.code === 20429) {
      throw new HttpException(
        "Troppi tentativi OTP. Riprova tra poco.",
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
    if (twilioError.code === 60203) {
      throw new HttpException(
        "Troppi tentativi di verifica. Richiedi un nuovo codice.",
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
    if (twilioError.code === 60200 || twilioError.code === 60202) {
      throw new BadRequestException("Numero o codice OTP non valido.");
    }
    if (twilioError.status >= 500) {
      throw new ServiceUnavailableException(
        "Servizio OTP temporaneamente non disponibile.",
      );
    }
    if (twilioError.status > 0) {
      throw new BadRequestException(twilioError.message);
    }
    throw new InternalServerErrorException(
      "Errore interno durante verifica OTP.",
    );
  }

  private async issueTokens(userId: string, role: string): Promise<AuthTokens> {
    const payload = { sub: userId, role };
    const accessToken = await this.jwt.signAsync(payload, {
      secret: this.config.getOrThrow("JWT_ACCESS_SECRET"),
      expiresIn: this.config.get("JWT_ACCESS_TTL", "15m"),
    });
    const refreshToken = await this.jwt.signAsync(payload, {
      secret: this.config.getOrThrow("JWT_REFRESH_SECRET"),
      expiresIn: this.config.get("JWT_REFRESH_TTL", "30d"),
    });
    return { accessToken, refreshToken };
  }
}
