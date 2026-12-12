// Modèles des e-mails de demande d'autorisation (ADR 0030). Clés :
// {festival}, {annee}, {url_fiche}, {signature} (OFESTS_SIGNATURE dans .env,
// repli « O-Fests »). Brouillons à relire par le PO avant le premier envoi ;
// la version allemande en particulier.

export const MODELES = {
  FR: {
    demande: {
      objet: 'Demande d’autorisation – visuel officiel de {festival} {annee} sur O-Fests',
      corps: `Bonjour,

Je m’occupe d’O-Fests (https://ofests.com), un annuaire bilingue et non commercial des festivals de metal en Europe. {festival} y a sa fiche :
{url_fiche}

Je souhaiterais y afficher l’affiche officielle de l’édition {annee} (ou, à défaut, un visuel officiel de cette édition), avec le crédit « Visuel officiel de {festival} ». Le visuel serait affiché tel quel, sans modification, et retiré sur simple demande de votre part.

M’autorisez-vous cet usage ? Si vous avez des conditions (crédit, taille, durée), je les respecterai. Plus tard, j’aimerais aussi pouvoir afficher les affiches de vos éditions passées : n’hésitez pas à me dire si l’autorisation peut les couvrir.

Merci d’avance et bon festival,

{signature}
`,
    },
    relance: {
      objet: 'Relance – visuel officiel de {festival} {annee} sur O-Fests',
      corps: `Bonjour,

Je me permets de revenir vers vous au sujet de ma demande d’autorisation pour afficher l’affiche officielle de {festival} {annee} sur sa fiche O-Fests :
{url_fiche}

Le visuel serait affiché tel quel, avec le crédit « Visuel officiel de {festival} », et retiré sur simple demande. Une réponse courte par retour de mail me suffit.

Merci beaucoup,

{signature}
`,
    },
  },
  EN: {
    demande: {
      objet: 'Permission request – official {festival} {annee} artwork on O-Fests',
      corps: `Hello,

I run O-Fests (https://ofests.com), a bilingual, non-commercial directory of metal festivals in Europe. {festival} has a page there:
{url_fiche}

I would like to display the official poster of the {annee} edition (or, failing that, an official visual for this edition), credited as “Official visual of {festival}”. It would be shown as is, unaltered, and removed at your request.

Would you allow this use? If you have any conditions (credit, size, duration), I will follow them. Later on, I would also like to show the posters of your past editions: please let me know if your permission can cover them too.

Thank you in advance, and have a great festival,

{signature}
`,
    },
    relance: {
      objet: 'Follow-up – official {festival} {annee} artwork on O-Fests',
      corps: `Hello,

I am following up on my request to display the official {festival} {annee} poster on its O-Fests page:
{url_fiche}

It would be shown as is, credited as “Official visual of {festival}”, and removed at your request. A short reply to this email is all I need.

Many thanks,

{signature}
`,
    },
  },
  DE: {
    demande: {
      objet: 'Anfrage – offizielles Plakat von {festival} {annee} auf O-Fests',
      corps: `Hallo,

ich betreibe O-Fests (https://ofests.com), ein zweisprachiges, nicht kommerzielles Verzeichnis von Metal-Festivals in Europa. {festival} hat dort eine eigene Seite:
{url_fiche}

Ich würde dort gern das offizielle Plakat der Ausgabe {annee} zeigen (oder ersatzweise ein offizielles Motiv dieser Ausgabe), mit dem Hinweis „Offizielles Motiv von {festival}“. Es würde unverändert gezeigt und auf Ihren Wunsch jederzeit entfernt.

Erlauben Sie diese Nutzung? Falls Sie Bedingungen haben (Nennung, Größe, Dauer), halte ich mich daran. Später würde ich auch gern die Plakate früherer Ausgaben zeigen: Sagen Sie mir gern, ob Ihre Erlaubnis diese einschließt.

Vielen Dank im Voraus und ein tolles Festival,

{signature}
`,
    },
    relance: {
      objet: 'Nachfrage – offizielles Plakat von {festival} {annee} auf O-Fests',
      corps: `Hallo,

ich möchte kurz an meine Anfrage erinnern: Darf ich das offizielle Plakat von {festival} {annee} auf der O-Fests-Seite des Festivals zeigen?
{url_fiche}

Es würde unverändert gezeigt, mit dem Hinweis „Offizielles Motiv von {festival}“, und auf Wunsch entfernt. Eine kurze Antwort auf diese E-Mail genügt mir.

Vielen Dank,

{signature}
`,
    },
  },
};

/** Page de la fiche dans la langue de l'e-mail (DE renvoie vers l'anglais). */
export function ficheUrl(slug, langue) {
  const lang = langue.toUpperCase() === 'FR' ? 'fr' : 'en';
  return `https://ofests.com/${lang}/festivals/${slug}/`;
}
