import { Body, Controller, Get, Param, Post, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ChatService } from './chat.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../../common/decorators/current-user.decorator';
import { PaginationDto } from '../../common/dto/pagination.dto';

@ApiTags('chat')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('chats')
export class ChatController {
  constructor(private readonly chat: ChatService) {}

  @Get()
  list(@CurrentUser() user: AuthUser) {
    return this.chat.listForUser(user.id);
  }

  @Get(':id/messages')
  messages(
    @Param('id') id: string,
    @CurrentUser() user: AuthUser,
    @Query() page: PaginationDto,
  ) {
    return this.chat.messages(id, user.id, page.offset, page.limit);
  }

  @Post(':id/messages')
  send(
    @Param('id') id: string,
    @CurrentUser() user: AuthUser,
    @Body('text') text: string,
    @Body('mediaUrl') mediaUrl?: string,
  ) {
    return this.chat.send(id, user.id, text, mediaUrl);
  }
}
