import { Body, Controller, Post, UseGuards } from "@nestjs/common";
import { ApiBearerAuth, ApiTags } from "@nestjs/swagger";
import { AuthService } from "./auth.service";
import { RegisterDto } from "./dto/register.dto";
import { LoginDto } from "./dto/login.dto";
import { SendPhoneCodeDto } from "./dto/send-phone-code.dto";
import { VerifyPhoneCodeDto } from "./dto/verify-phone-code.dto";
import { JwtAuthGuard } from "../../common/guards/jwt-auth.guard";
import {
  CurrentUser,
  AuthUser,
} from "../../common/decorators/current-user.decorator";

@ApiTags("auth")
@Controller("auth")
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post("register")
  register(@Body() dto: RegisterDto) {
    return this.auth.register(dto);
  }

  @Post("login")
  login(@Body() dto: LoginDto) {
    return this.auth.login(dto);
  }

  @Post("phone/send-code")
  sendPhoneCode(@Body() dto: SendPhoneCodeDto) {
    return this.auth.sendPhoneCode(dto.phone);
  }

  @Post("phone/verify-code")
  verifyPhoneCode(@Body() dto: VerifyPhoneCodeDto) {
    return this.auth.verifyPhoneCode(dto.phone, dto.code);
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Post("verify-phone")
  verifyPhone(@CurrentUser() user: AuthUser, @Body("code") code: string) {
    return this.auth.verifyPhone(user.id, code);
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Post("logout")
  logout() {
    // Stateless JWT: il logout è lato client (scarta i token). Endpoint presente
    // per coerenza API e per futura revoca refresh-token (deny-list su Redis).
    return { success: true };
  }
}
