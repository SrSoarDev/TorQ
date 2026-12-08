// Datos ficticios para desarrollo local. Viven en el esquema "demo", fuera de las
// migraciones, para que nunca lleguen a un entorno desplegado.
import pg from 'pg';

const url = process.env.DATABASE_URL;
if (!url || !['localhost', '127.0.0.1'].includes(new URL(url).hostname)) {
  throw new Error(
    'El seed solo se ejecuta contra una base de datos local (DATABASE_URL).',
  );
}

const client = new pg.Client({ connectionString: url });
await client.connect();
try {
  await client.query(`
    BEGIN;
    DROP SCHEMA IF EXISTS demo CASCADE;
    CREATE SCHEMA demo;
    CREATE TABLE demo.puntos_encuentro (
      nombre text PRIMARY KEY,
      ubicacion geography(Point, 4326) NOT NULL
    );
    INSERT INTO demo.puntos_encuentro (nombre, ubicacion) VALUES
      ('Parqueo Ficticio Santo Domingo', ST_MakePoint(-69.93, 18.47)),
      ('Explanada Inventada Santiago', ST_MakePoint(-70.69, 19.45)),
      ('Pista Imaginaria La Romana', ST_MakePoint(-68.97, 18.43));
    COMMIT;
  `);
  console.log(
    'Seed aplicado: 3 puntos de encuentro ficticios en demo.puntos_encuentro.',
  );
} finally {
  await client.end();
}
