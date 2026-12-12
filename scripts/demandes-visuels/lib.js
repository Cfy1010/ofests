// Demandes d'autorisation des visuels officiels (ADR 0030) : logique pure,
// testée par `npm test`. Le script `envoyer.js` s'occupe des fichiers, du
// réseau et de la confirmation.
//
// Les contacts des organisateurs ne sont jamais dans le dépôt (dépôt public,
// règle RGPD des 3 ans) : ils viennent d'un CSV hors dépôt, sur Proton.

export const COLUMNS = [
  'slug',
  'festival',
  'email',
  'langue',
  'annee',
  'envoye_le',
  'relance_le',
  'reponse_le',
  'accord',
  'a_supprimer_le',
  'notes',
];

export const LANGUAGES = ['FR', 'EN', 'DE'];

/** Délai, en jours, avant de proposer une relance. */
export const RELANCE_APRES_JOURS = 21;

/** Durée de conservation d'une adresse, en années (règle RGPD du suivi). */
export const CONSERVATION_ANS = 3;

/**
 * Lit un CSV séparé par des points-virgules (format d'Excel en français),
 * avec champs entre guillemets possibles. La première ligne donne les colonnes.
 * @param {string} text
 * @returns {Record<string, string>[]}
 */
export function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  const src = text.replace(/^﻿/, '');

  for (let i = 0; i < src.length; i++) {
    const c = src[i];
    if (quoted) {
      if (c === '"' && src[i + 1] === '"') {
        field += '"';
        i++;
      } else if (c === '"') {
        quoted = false;
      } else {
        field += c;
      }
    } else if (c === '"') {
      quoted = true;
    } else if (c === ';') {
      row.push(field);
      field = '';
    } else if (c === '\n' || c === '\r') {
      if (c === '\r' && src[i + 1] === '\n') i++;
      row.push(field);
      rows.push(row);
      row = [];
      field = '';
    } else {
      field += c;
    }
  }
  if (field !== '' || row.length) {
    row.push(field);
    rows.push(row);
  }

  const [header, ...lines] = rows.filter((r) => r.some((cell) => cell.trim() !== ''));
  if (!header) return [];
  const names = header.map((h) => h.trim());
  return lines.map((cells) =>
    Object.fromEntries(names.map((name, i) => [name, (cells[i] ?? '').trim()])),
  );
}

/**
 * Écrit les lignes au même format, colonnes dans l'ordre de COLUMNS puis
 * les colonnes en plus éventuelles.
 * @param {Record<string, string>[]} rows
 * @returns {string}
 */
export function toCsv(rows) {
  const extra = [...new Set(rows.flatMap(Object.keys))].filter((k) => !COLUMNS.includes(k));
  const names = [...COLUMNS, ...extra];
  const cell = (v = '') => (/[;"\n\r]/.test(v) ? `"${v.replaceAll('"', '""')}"` : v);
  const value = (r, n) => (DATE_COLUMNS.includes(n) ? normalizeDate(r[n] ?? '') : (r[n] ?? ''));
  return [names, ...rows.map((r) => names.map((n) => value(r, n)))]
    .map((line) => line.map(cell).join(';'))
    .join('\r\n')
    .concat('\r\n');
}

/**
 * Date ISO (AAAA-MM-JJ) décalée d'un nombre d'années ou de jours.
 * @param {string} iso
 * @param {{ years?: number, days?: number }} delta
 */
export function shiftDate(iso, { years = 0, days = 0 }) {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCFullYear(d.getUTCFullYear() + years);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

/** Colonnes de dates, réécrites en AAAA-MM-JJ par toCsv. */
const DATE_COLUMNS = ['envoye_le', 'relance_le', 'reponse_le', 'a_supprimer_le'];

/**
 * Date réelle en AAAA-MM-JJ ou JJ/MM/AAAA (format d'Excel en français),
 * rendue en AAAA-MM-JJ ; null sinon (date impossible, texte, vide).
 * @param {string} value
 * @returns {string | null}
 */
function parseDate(value) {
  const s = String(value ?? '').trim();
  const iso = /^(\d{4})-(\d{2})-(\d{2})$/.exec(s);
  const fr = /^(\d{2})\/(\d{2})\/(\d{4})$/.exec(s);
  if (!iso && !fr) return null;
  const date = iso ? s : `${fr[3]}-${fr[2]}-${fr[1]}`;
  const d = new Date(`${date}T00:00:00Z`);
  return !Number.isNaN(d.getTime()) && d.toISOString().slice(0, 10) === date ? date : null;
}

/**
 * Date du CSV en AAAA-MM-JJ si elle est en AAAA-MM-JJ ou JJ/MM/AAAA et
 * réelle ; sinon la valeur inchangée (« à dater », vide…).
 * @param {string} value
 * @returns {string}
 */
export function normalizeDate(value) {
  return parseDate(value) ?? value;
}

/**
 * Ce que le script propose pour une ligne du CSV, sans lire le réseau ni le
 * disque : `isOnline` et `hasPoster` sont fournis par l'appelant.
 *
 * - `demande` : contact renseigné, rien envoyé, fiche en ligne, pas de visuel ;
 * - `relance` : envoyé il y a au moins RELANCE_APRES_JOURS jours, ni relance
 *   ni réponse ;
 * - `ignorer` avec une raison sinon.
 *
 * @param {Record<string, string>} row
 * @param {{ today: string, isOnline: boolean, hasPoster: boolean }} ctx
 * @returns {{ action: 'demande' | 'relance' | 'ignorer', raison?: string }}
 */
export function decide(row, { today, isOnline, hasPoster }) {
  row = {
    ...row,
    envoye_le: normalizeDate(row.envoye_le ?? ''),
    relance_le: normalizeDate(row.relance_le ?? ''),
    reponse_le: normalizeDate(row.reponse_le ?? ''),
  };
  if (!row.slug || !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(row.slug)) {
    return { action: 'ignorer', raison: 'slug absent ou invalide' };
  }
  if (!/^\S+@\S+\.\S+$/.test(row.email ?? '')) {
    return { action: 'ignorer', raison: 'pas d’adresse e-mail' };
  }
  if (!LANGUAGES.includes((row.langue ?? '').toUpperCase())) {
    return { action: 'ignorer', raison: `langue « ${row.langue || '—'} » à préciser (FR, EN ou DE)` };
  }
  if (!/^\d{4}$/.test(row.annee ?? '')) {
    return { action: 'ignorer', raison: 'année de l’édition absente' };
  }
  if (row.reponse_le || row.accord) {
    return { action: 'ignorer', raison: 'réponse déjà reçue' };
  }
  if (hasPoster) {
    return { action: 'ignorer', raison: 'visuel déjà intégré' };
  }
  if (!row.envoye_le) {
    return isOnline
      ? { action: 'demande' }
      : { action: 'ignorer', raison: 'fiche pas encore en ligne' };
  }
  if (!parseDate(row.envoye_le)) {
    return {
      action: 'ignorer',
      raison: `date d’envoi « ${row.envoye_le} » à mettre au format AAAA-MM-JJ ou JJ/MM/AAAA`,
    };
  }
  if (row.relance_le) {
    return { action: 'ignorer', raison: 'déjà relancé, en attente' };
  }
  if (shiftDate(row.envoye_le, { days: RELANCE_APRES_JOURS }) <= today) {
    return { action: 'relance' };
  }
  return { action: 'ignorer', raison: 'demande envoyée, trop tôt pour relancer' };
}

/**
 * Ligne mise à jour après un envoi réussi : date d'envoi ou de relance, et
 * date de suppression recalculée depuis la date la plus récente.
 * @param {Record<string, string>} row
 * @param {'demande' | 'relance'} action
 * @param {string} today
 */
export function markSent(row, action, today) {
  const field = action === 'demande' ? 'envoye_le' : 'relance_le';
  return {
    ...row,
    [field]: today,
    a_supprimer_le: shiftDate(today, { years: CONSERVATION_ANS }),
  };
}

/**
 * Remplace les {clés} d'un modèle. Une clé inconnue fait échouer, pour ne
 * jamais envoyer un e-mail avec un trou.
 * @param {string} template
 * @param {Record<string, string>} values
 */
export function fill(template, values) {
  return template.replace(/\{(\w+)\}/g, (_, key) => {
    if (!(key in values)) throw new Error(`Valeur manquante pour {${key}}`);
    return values[key];
  });
}
