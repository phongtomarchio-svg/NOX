import { ForbiddenException, Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

@Injectable()
export class ChatService {
  constructor(private readonly prisma: PrismaService) {}

  /** Chat di cui l'utente è membro, con l'ultimo messaggio. */
  listForUser(userId: string) {
    return this.prisma.chat.findMany({
      where: { members: { some: { userId } } },
      include: {
        messages: { orderBy: { createdAt: 'desc' }, take: 1 },
        _count: { select: { members: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  private async assertMember(chatId: string, userId: string): Promise<void> {
    const member = await this.prisma.chatMember.findUnique({
      where: { chatId_userId: { chatId, userId } },
    });
    if (!member) throw new ForbiddenException('Non fai parte di questa chat');
  }

  async messages(chatId: string, userId: string, offset = 0, limit = 30) {
    await this.assertMember(chatId, userId);
    return this.prisma.message.findMany({
      where: { chatId, deletedAt: null },
      include: { sender: { select: { id: true, name: true, profilePhoto: true } } },
      orderBy: { createdAt: 'desc' },
      skip: offset,
      take: limit,
    });
  }

  async send(chatId: string, userId: string, text: string, mediaUrl?: string) {
    await this.assertMember(chatId, userId);
    // TODO (sicurezza): moderazione AI del testo + rate-limit messaggi a sconosciuti.
    return this.prisma.message.create({
      data: { chatId, senderUserId: userId, messageText: text, mediaUrl },
    });
  }
}
