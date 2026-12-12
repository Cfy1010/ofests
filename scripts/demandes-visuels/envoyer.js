#!/usr/bin/env node
// Demandes d'autorisation des visuels officiels (ADR 0030).
//
// Lit le CSV des contacts (hors dépôt), repère les festivals dont la fiche
// est en ligne sur ofests.com sans visuel ni demande envoyée, puis les
// demandes sans réponse depuis 21 jours. Pour chacune : affiche l'e-mail,
// l'envoie depuis contact@ofests.com seulement si le PO tape « o », et
// date l'envoi dans le CSV.
//
//   npm run demandes-visuels            essai à blanc : liste et aperçus, rien n'est envoyé
//   npm run demandes-visuels -- --envoyer
//
// Variables dans .env (jamais commité) :
//   OFESTS_CONTACTS_CSV  chemin du CSV, dans le dossier Proton « Ofests 2026 »
//   OFESTS_SMTP_USER     contact@ofests.com
//   OFESTS_SMTP_TOKEN    jeton SMTP Proton créé pour cette adresse
//   OFESTS_SIGNATURE     signature et nom d'expéditeur (« O-Fests » si absente)

import { readFile, writeFile, copyFile, access } from 'node:fs/promises';
import { createInterface } from 'node:readline/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { parseCsv, toCsv, decide, markSent, fill } from './lib.js';
import { MODELES, ficheUrl } from './modeles.js';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const POSTERS = path.join(ROOT, 'src/assets/posters');
const SEND = process.argv.includes('--envoyer');

try {
  process.loadEnvFile(path.join(ROOT, '.env'));
} catch {
  // pas de .env : les variables peuvent venir de l'environnement
}

const csvPath = process.env.OFESTS_CONTACTS_CSV;
if (!csvPath) {
  console.error('OFESTS_CONTACTS_CSV manquant dans .env (chemin du CSV des contacts).');
  process.exit(1);
}

// nom affiché en signature et en expéditeur, jamais écrit dans le dépôt
const signature = process.env.OFESTS_SIGNATURE?.trim() || 'O-Fests';

const today = new Date().toLocaleDateString('sv-SE', { timeZone: 'Europe/Paris' });

async function exists(file) {
  try {
    await access(file);
    return true;
  } catch {
    return false;
  }
}

async function isOnline(slug) {
  try {
    const res = await fetch(ficheUrl(slug, 'FR'), { method: 'HEAD', redirect: 'follow' });
    return res.ok;
  } catch {
    return false;
  }
}

async function transport() {
  const { OFESTS_SMTP_USER: user, OFESTS_SMTP_TOKEN: pass } = process.env;
  if (!user || !pass) {
    console.error('OFESTS_SMTP_USER et OFESTS_SMTP_TOKEN sont nécessaires avec --envoyer.');
    process.exit(1);
  }
  const { default: nodemailer } = await import('nodemailer');
  const t = nodemailer.createTransport({
    host: 'smtp.protonmail.ch',
    port: 587,
    secure: false,
    requireTLS: true,
    auth: { user, pass },
  });
  await t.verify();
  return { t, from: { name: signature, address: user } };
}

const rows = parseCsv(await readFile(csvPath, 'utf8'));
const plan = [];

for (const [i, row] of rows.entries()) {
  const hasPoster = await exists(path.join(POSTERS, `${row.slug}-${row.annee}.webp`));
  const online = row.slug && !row.envoye_le ? await isOnline(row.slug) : false;
  const d = decide(row, { today, isOnline: online, hasPoster });
  if (d.action === 'ignorer') {
    console.log(`  · ${row.festival || row.slug || `ligne ${i + 2}`} : ${d.raison}`);
  } else {
    plan.push({ i, row, action: d.action });
  }
}

if (!plan.length) {
  console.log('\nAucune demande ni relance à envoyer.');
  process.exit(0);
}

console.log(`\n${plan.length} e-mail(s) à envoyer${SEND ? '' : ' (essai à blanc : rien ne part)'}.\n`);

const smtp = SEND ? await transport() : null;
if (SEND) {
  // copie du CSV avant toute écriture, une par jour, à côté de lui
  const backup = csvPath.replace(/\.csv$/i, `.avant-${today}.csv`);
  if (!(await exists(backup))) await copyFile(csvPath, backup);
}
const rl = SEND ? createInterface({ input: process.stdin, output: process.stdout }) : null;
let sent = 0;

for (const { i, row, action } of plan) {
  const modele = MODELES[row.langue.toUpperCase()][action];
  const values = {
    festival: row.festival,
    annee: row.annee,
    url_fiche: ficheUrl(row.slug, row.langue),
    signature,
  };
  const subject = fill(modele.objet, values);
  const text = fill(modele.corps, values);

  console.log('─'.repeat(72));
  console.log(`${action === 'demande' ? 'DEMANDE' : 'RELANCE'} · ${row.festival} · ${row.langue}`);
  console.log(`À : ${row.email}\nObjet : ${subject}\n\n${text}`);

  if (!SEND) continue;
  const answer = (await rl.question('Envoyer cet e-mail ? (o / n) ')).trim().toLowerCase();
  if (answer !== 'o') {
    console.log('→ pas envoyé.\n');
    continue;
  }
  await smtp.t.sendMail({ from: smtp.from, to: row.email, subject, text });
  rows[i] = markSent(row, action, today);
  sent++;
  // enregistrement après chaque envoi : un arrêt en cours de route ne perd rien
  await writeFile(csvPath, '\uFEFF' + toCsv(rows), 'utf8'); // BOM : Excel lit l'UTF-8
  console.log(`→ envoyé, CSV mis à jour (${action === 'demande' ? 'envoye_le' : 'relance_le'} = ${today}).\n`);
}

rl?.close();
if (SEND) console.log(`${sent} e-mail(s) envoyé(s). Copie dans le dossier Envoyés de Proton Mail.`);
