import { computeNightScore, NightScoreSignals } from './night-score.service';

describe('computeNightScore', () => {
  const zero: NightScoreSignals = {
    social: 0,
    bookings: 0,
    confirmations: 0,
    userActivity: 0,
    historical: 0,
    priceValue: 0,
    weather: 0,
  };

  it('ritorna 0 quando tutti i segnali sono 0', () => {
    expect(computeNightScore(zero)).toBe(0);
  });

  it('ritorna 100 quando tutti i segnali sono al massimo', () => {
    const full = Object.fromEntries(
      Object.keys(zero).map((k) => [k, 1]),
    ) as unknown as NightScoreSignals;
    expect(computeNightScore(full)).toBe(100);
  });

  it('clampa i valori fuori range [0,1]', () => {
    const out = { ...zero, social: 5, weather: -3 };
    // social=1 * 0.20 = 20
    expect(computeNightScore(out)).toBe(20);
  });

  it('applica i pesi corretti', () => {
    // solo confirmations al massimo → peso 0.20 → 20
    expect(computeNightScore({ ...zero, confirmations: 1 })).toBe(20);
  });
});
