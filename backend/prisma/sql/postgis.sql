-- ────────────────────────────────────────────────────────────────────────────
-- PostGIS: estensione, indici spaziali GIST e trigger di sincronizzazione.
-- Eseguire DOPO `prisma migrate deploy` (Prisma non gestisce i tipi geography
-- né gli indici GIST). Idempotente.
-- ────────────────────────────────────────────────────────────────────────────

CREATE EXTENSION IF NOT EXISTS postgis;

-- Indici spaziali per le query "nearby" (ST_DWithin usa l'indice GIST).
CREATE INDEX IF NOT EXISTS venues_location_gix ON venues USING GIST (location);
CREATE INDEX IF NOT EXISTS users_location_gix  ON users  USING GIST (location);

-- Mantiene `location` allineata a latitude/longitude su INSERT/UPDATE,
-- così l'app scrive solo lat/lng e PostGIS riceve un geography(Point,4326).
CREATE OR REPLACE FUNCTION sync_location_from_latlng()
RETURNS trigger AS $$
BEGIN
  IF NEW.latitude IS NOT NULL AND NEW.longitude IS NOT NULL THEN
    NEW.location := ST_SetSRID(ST_MakePoint(NEW.longitude, NEW.latitude), 4326)::geography;
  ELSE
    NEW.location := NULL;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS venues_sync_location ON venues;
CREATE TRIGGER venues_sync_location
  BEFORE INSERT OR UPDATE OF latitude, longitude ON venues
  FOR EACH ROW EXECUTE FUNCTION sync_location_from_latlng();

-- Per gli utenti la posizione usa colonne last_lat/last_lng.
CREATE OR REPLACE FUNCTION sync_user_location()
RETURNS trigger AS $$
BEGIN
  IF NEW.last_lat IS NOT NULL AND NEW.last_lng IS NOT NULL THEN
    NEW.location := ST_SetSRID(ST_MakePoint(NEW.last_lng, NEW.last_lat), 4326)::geography;
  ELSE
    NEW.location := NULL;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS users_sync_location ON users;
CREATE TRIGGER users_sync_location
  BEFORE INSERT OR UPDATE OF last_lat, last_lng ON users
  FOR EACH ROW EXECUTE FUNCTION sync_user_location();
