import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UsersService } from './users.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../../common/decorators/current-user.decorator';

@ApiTags('users')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('users')
export class UsersController {
  constructor(private readonly users: UsersService) {}

  @Get('me')
  me(@CurrentUser() user: AuthUser) {
    return this.users.me(user.id);
  }

  @Get(':id')
  publicProfile(@Param('id') id: string) {
    return this.users.publicProfile(id);
  }

  @Post('report')
  report(
    @CurrentUser() user: AuthUser,
    @Body('reportedUserId') reportedUserId: string,
    @Body('reason') reason: string,
  ) {
    return this.users.report(user.id, reportedUserId, reason);
  }
}
