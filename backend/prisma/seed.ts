import { PrismaClient, VenueType, EventType, MusicType } from '@prisma/client';
import * as argon2 from 'argon2';

const prisma = new PrismaClient();

/** Dati demo per sviluppo: utente di test + locali/eventi a Catania. */
async function main(): Promise<void> {
  const passwordHash = await argon2.hash('password123');
  const user = await prisma.user.upsert({
    where: { email: 'demo@nightlife.app' },
    update: {},
    create: {
      name: 'Demo User',
      email: 'demo@nightlife.app',
      passwordHash,
      city: 'Catania',
      interests: ['cocktail', 'live music'],
      musicPreferences: [MusicType.HOUSE, MusicType.LATIN],
      budgetMin: 20,
      budgetMax: 60,
      languages: ['it', 'en'],
      emailVerified: true,
    },
  });

  const venuesSeed = [
    { name: 'Rooftop Etna', type: VenueType.ROOFTOP, lat: 37.5079, lng: 15.083, music: [MusicType.HOUSE] },
    { name: 'Marina Beach Club', type: VenueType.BEACH_CLUB, lat: 37.4655, lng: 15.0884, music: [MusicType.COMMERCIAL, MusicType.LATIN] },
    { name: 'Underground Techno', type: VenueType.CLUB, lat: 37.5021, lng: 15.0876, music: [MusicType.TECHNO] },
    { name: 'Aperitivo Centrale', type: VenueType.LOUNGE, lat: 37.5024, lng: 15.0873, music: [MusicType.MIXED] },
  ];

  const tonight = new Date();
  tonight.setHours(22, 0, 0, 0);

  for (const v of venuesSeed) {
    const venue = await prisma.venue.create({
      data: {
        name: v.name,
        type: v.type,
        city: 'Catania',
        country: 'IT',
        latitude: v.lat,
        longitude: v.lng,
        musicTypes: v.music,
        verificationStatus: 'VERIFIED',
      },
    });
    await prisma.event.create({
      data: {
        venueId: venue.id,
        title: `Serata ${v.name}`,
        startDatetime: tonight,
        eventType: EventType.PARTY,
        musicType: v.music[0],
        priceMin: 10,
        priceMax: 20,
        tableAvailable: true,
        prConfirmed: true,
        venueConfirmed: true,
        nightScore: 60 + Math.floor(Math.random() * 30),
      },
    });
  }

  console.log(`Seed completato. Utente demo: ${user.email} / password123`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
