import { compatibility, MatchProfile } from './matching.service';

const base: MatchProfile = {
  age: 28,
  budgetMin: 30,
  budgetMax: 50,
  music: ['HOUSE', 'LATIN'],
  languages: ['it'],
  interests: ['cocktail'],
  trustScore: 80,
};

describe('compatibility', () => {
  it('è alta tra due profili quasi identici', () => {
    expect(compatibility(base, { ...base })).toBeGreaterThan(0.7);
  });

  it('è più bassa con musica e interessi diversi', () => {
    const other: MatchProfile = {
      ...base,
      music: ['TECHNO'],
      interests: ['sport'],
      age: 45,
    };
    expect(compatibility(base, other)).toBeLessThan(compatibility(base, base));
  });

  it('ritorna un valore nel range [0,1]', () => {
    const s = compatibility(base, { ...base, music: [], interests: [], languages: [] });
    expect(s).toBeGreaterThanOrEqual(0);
    expect(s).toBeLessThanOrEqual(1);
  });
});
