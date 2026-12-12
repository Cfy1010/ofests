import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseCsv, toCsv, decide, markSent, fill, shiftDate, normalizeDate } from './lib.js';
import { MODELES } from './modeles.js';

const base = {
  slug: 'mystic-festival',
  festival: 'Mystic Festival',
  email: 'info@example.org',
  langue: 'EN',
  annee: '2027',
};
const ctx = { today: '2026-12-11', isOnline: true, hasPoster: false };

test('parseCsv lit le point-virgule, les guillemets et le BOM', () => {
  const rows = parseCsv('﻿slug;notes\r\nhellfest;"a; b ""c"""\r\n\r\n');
  assert.deepEqual(rows, [{ slug: 'hellfest', notes: 'a; b "c"' }]);
});

test('toCsv relit ce qu’il écrit', () => {
  const rows = [{ ...base, notes: 'ticket "123"; voir mail' }];
  const back = parseCsv(toCsv(rows));
  assert.equal(back[0].notes, rows[0].notes);
  assert.equal(back[0].email, base.email);
});

test('demande quand la fiche est en ligne et rien n’est envoyé', () => {
  assert.equal(decide(base, ctx).action, 'demande');
});

test('rien tant que la fiche n’est pas en ligne', () => {
  assert.equal(decide(base, { ...ctx, isOnline: false }).raison, 'fiche pas encore en ligne');
});

test('rien si le visuel est déjà intégré ou la réponse reçue', () => {
  assert.equal(decide(base, { ...ctx, hasPoster: true }).action, 'ignorer');
  assert.equal(decide({ ...base, reponse_le: '2026-11-19' }, ctx).action, 'ignorer');
});

test('langue à préciser : ignorée', () => {
  assert.equal(decide({ ...base, langue: 'à préciser' }, ctx).action, 'ignorer');
});

test('relance à partir de J+21, une seule fois', () => {
  assert.equal(decide({ ...base, envoye_le: '2026-11-20' }, ctx).action, 'relance');
  assert.equal(decide({ ...base, envoye_le: '2026-11-21' }, ctx).action, 'ignorer');
  assert.equal(decide({ ...base, envoye_le: '2026-11-01', relance_le: '2026-11-25' }, ctx).action, 'ignorer');
});

test('markSent date l’envoi et recalcule la suppression à 3 ans', () => {
  const row = markSent(base, 'demande', '2026-12-11');
  assert.equal(row.envoye_le, '2026-12-11');
  assert.equal(row.a_supprimer_le, '2029-12-11');
  assert.equal(markSent(row, 'relance', '2027-01-02').a_supprimer_le, '2030-01-02');
});

test('shiftDate gère le 29 février', () => {
  assert.equal(shiftDate('2028-02-29', { years: 3 }), '2031-03-01');
});

test('fill refuse une clé manquante', () => {
  assert.throws(() => fill('{festival} {annee}', { festival: 'X' }), /annee/);
});

test('chaque modèle se remplit sans trou', () => {
  const values = { festival: 'X', annee: '2027', url_fiche: 'https://ofests.com/', signature: 'O-Fests' };
  for (const langue of Object.values(MODELES)) {
    for (const modele of Object.values(langue)) {
      assert.doesNotMatch(fill(modele.objet, values) + fill(modele.corps, values), /\{\w+\}/);
    }
  }
});

test('normalizeDate accepte AAAA-MM-JJ et JJ/MM/AAAA', () => {
  assert.equal(normalizeDate('2026-11-20'), '2026-11-20');
  assert.equal(normalizeDate('20/11/2026'), '2026-11-20');
});

test('normalizeDate refuse une date impossible', () => {
  assert.equal(normalizeDate('31/02/2026'), '31/02/2026');
  assert.equal(normalizeDate('2026-02-31'), '2026-02-31');
  assert.equal(decide({ ...base, envoye_le: '31/02/2026' }, ctx).action, 'ignorer');
});

test('normalizeDate laisse « à dater » et le vide tels quels', () => {
  assert.equal(normalizeDate('à dater'), 'à dater');
  assert.equal(normalizeDate(''), '');
});

test('relance proposée avec envoye_le en JJ/MM/AAAA', () => {
  assert.equal(decide({ ...base, envoye_le: '20/11/2026' }, ctx).action, 'relance');
  assert.equal(decide({ ...base, envoye_le: '21/11/2026' }, ctx).action, 'ignorer');
});

test('toCsv réécrit les dates en AAAA-MM-JJ', () => {
  const rows = [
    {
      ...base,
      envoye_le: '20/11/2026',
      relance_le: '11/12/2026',
      reponse_le: 'à dater',
      a_supprimer_le: '11/12/2029',
    },
  ];
  const [back] = parseCsv(toCsv(rows));
  assert.equal(back.envoye_le, '2026-11-20');
  assert.equal(back.relance_le, '2026-12-11');
  assert.equal(back.reponse_le, 'à dater');
  assert.equal(back.a_supprimer_le, '2029-12-11');
});
