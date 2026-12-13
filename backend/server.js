const express = require('express');
const cors = require('cors');
const { Pool } = require('pg');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

const useSsl =
  Boolean(process.env.DATABASE_URL) ||
  process.env.DB_SSL === 'true' ||
  (process.env.DB_HOST && process.env.DB_HOST.includes('neon.tech'));

const poolConfig = process.env.DATABASE_URL
  ? {
      connectionString: process.env.DATABASE_URL,
      ssl: useSsl ? { rejectUnauthorized: false } : false,
    }
  : {
      host: process.env.DB_HOST,
      port: Number(process.env.DB_PORT || 5432),
      database: process.env.DB_NAME,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      ssl: useSsl ? { rejectUnauthorized: false } : false,
    };

const pool = new Pool(poolConfig);

app.get('/api/recepciones', async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        r.id_recepcion,
        r.folio,
        r.fecha_recepcion,
        d.tipo_donante,
        d.nombre_donante,
        r.tipo_aparato,
        r.peso_kg,
        ra.nombre_responsable AS responsable_almacen,
        r.estado
      FROM recepciones r
      INNER JOIN donantes d ON r.id_donante = d.id_donante
      INNER JOIN responsables_almacen ra ON r.id_responsable = ra.id_responsable
      ORDER BY r.id_recepcion DESC
    `);
    res.json(result.rows);
  } catch (err) {
    console.error('Error en GET /api/recepciones:', err);
    res.status(500).json({ error: 'Error al consultar las recepciones.' });
  }
});

app.post('/api/recepciones', async (req, res) => {
  const { tipo_donante, nombre_donante, tipo_aparato, peso_kg, responsable_almacen } = req.body;

  if (!tipo_donante || !nombre_donante || !tipo_aparato || !peso_kg || !responsable_almacen) {
    return res.status(400).json({ error: 'Todos los campos son obligatorios.' });
  }

  const pesoNum = Number(peso_kg);
  if (Number.isNaN(pesoNum) || pesoNum <= 0) {
    return res.status(400).json({ error: 'El peso debe ser mayor a 0 kg.' });
  }

  const tipoDonanteLimpio = tipo_donante.trim();
  const nombreDonanteLimpio = nombre_donante.trim();
  const tipoAparatoLimpio = tipo_aparato.trim();
  const responsableLimpio = responsable_almacen.trim();

  if (!nombreDonanteLimpio || !tipoAparatoLimpio || !responsableLimpio) {
    return res.status(400).json({ error: 'Los campos de texto no pueden estar vacíos.' });
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    let donanteRes = await client.query(
      `SELECT id_donante FROM donantes WHERE tipo_donante = $1 AND nombre_donante = $2`,
      [tipoDonanteLimpio, nombreDonanteLimpio]
    );

    let idDonante;
    if (donanteRes.rows.length > 0) {
      idDonante = donanteRes.rows[0].id_donante;
    } else {
      const insertDonante = await client.query(
        `INSERT INTO donantes (tipo_donante, nombre_donante) VALUES ($1, $2) RETURNING id_donante`,
        [tipoDonanteLimpio, nombreDonanteLimpio]
      );
      idDonante = insertDonante.rows[0].id_donante;
    }

    let respRes = await client.query(
      `SELECT id_responsable FROM responsables_almacen WHERE nombre_responsable = $1`,
      [responsableLimpio]
    );

    let idResponsable;
    if (respRes.rows.length > 0) {
      idResponsable = respRes.rows[0].id_responsable;
    } else {
      const insertResp = await client.query(
        `INSERT INTO responsables_almacen (nombre_responsable) VALUES ($1) RETURNING id_responsable`,
        [responsableLimpio]
      );
      idResponsable = insertResp.rows[0].id_responsable;
    }

    const maxFolioRes = await client.query(`
      SELECT COALESCE(
        MAX(CAST(SUBSTRING(folio FROM '(\\d+)$') AS INTEGER)),
        89
      ) AS max_num
      FROM recepciones
      WHERE folio ~ '^REC-2026-\\d+$'
    `);
    const siguienteNum = Number(maxFolioRes.rows[0].max_num) + 1;
    const folio = `REC-2026-${String(siguienteNum).padStart(3, '0')}`;

    const insertRecepcion = await client.query(
      `INSERT INTO recepciones (folio, id_donante, tipo_aparato, peso_kg, id_responsable, estado)
       VALUES ($1, $2, $3, $4, $5, 'En Desensamble')
       RETURNING *`,
      [folio, idDonante, tipoAparatoLimpio, pesoNum, idResponsable]
    );

    await client.query('COMMIT');

    res.status(201).json({
      mensaje: 'Recepción registrada en PostgreSQL.',
      recepcion: {
        ...insertRecepcion.rows[0],
        tipo_donante: tipoDonanteLimpio,
        nombre_donante: nombreDonanteLimpio,
        responsable_almacen: responsableLimpio,
      },
    });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('Error en POST /api/recepciones:', err);
    res.status(500).json({ error: 'Error al guardar la recepción en la base de datos.' });
  } finally {
    client.release();
  }
});

app.listen(PORT, () => {
  console.log(`Servidor EcoTrace escuchando en http://localhost:${PORT}`);
});