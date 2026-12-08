-- #158 — Lot février à mai 2027 : Raptor Metalcore Festival, Mead & Greed
-- Festival, Up The Hammers, Full Metal Mayrhofen, Taunus Metal Festival, SWR
-- Barroselas Metalfest et Metal Power Open Air, avec leur édition 2027 et
-- ses infos pratiques (ADR 0033).
-- À lancer à la main dans l'SQL Editor de Supabase (production), puis :
-- gh workflow run daily-rebuild.yml. Ce dossier n'est lu par le CLI ni comme
-- migration ni comme seed.
--
-- Une seule transaction : si l'un des festivals existe déjà, le premier bloc
-- lève une exception ; si une édition ou une source attendue manque à la fin,
-- le bloc final en lève une ; « pas de publication sans source » (ADR 0007)
-- est vérifiée en fin de transaction. Dans tous ces cas, rien n'est écrit.
-- Script non rejouable.
-- submitted_by reste à sa valeur par défaut (auth.uid(), null dans l'éditeur).
--
-- Données relevées et sources consultées le 2026-12-08, sur les sites et
-- billetteries officiels des festivals ou de leur organisateur. Aucun
-- annuaire.
-- Raptor : la page d'accueil donne la date (13 février 2027), la salle
-- (MatriX, Alter Postweg 2, 86343 Königsbrunn), les prix et la FAQ.
-- Mead & Greed : la billetterie pretix donne les dates (26 et 27 février
-- 2027) et la salle (Resonanzwerk, Annemarie-Renger-Weg 5, 46047
-- Oberhausen) ; le site officiel désigne le Resonanzwerk Oberhausen.
-- Up The Hammers XXI : billetterie de l'organisateur (UTH Productions
-- désigné comme producteur ; décision du PO dans #158), plus sa copie
-- archivée, la page devant disparaître après l'événement. Du 4 au 6 mars
-- 2027 au Gagarin 205 (Liosion 205, 104 45 Athènes, code postal du site
-- officiel de la salle), puis l'« Aftermath » du 7 mars au Kyttaro Live
-- (Athènes), compté dans l'édition : la billetterie le vend sous le même
-- événement. Site du festival : sa page Facebook officielle (« The ultimate
-- underground heavy metal festival in Greece since 2006 »), trouvée par
-- recherche, la billetterie n'en donnant aucun (validé par le PO le
-- 2026-12-08).
-- Full Metal Mayrhofen : le site officiel donne les dates (29 mars au 3 avril
-- 2027) et deux lieux, l'Europahaus Mayrhofen (Durster Str. 225, 6290
-- Mayrhofen ; concerts du lundi au mercredi) puis le Waldfestplatz (du jeudi
-- au samedi). Aucun n'étant désigné comme lieu principal, le nom de salle
-- reste vide (décision du PO, 2026-12-08) ; code postal de Mayrhofen.
-- Taunus Metal Festival : la page d'accueil donne les dates (2 et 3 avril
-- 2027), la billetterie pretix du festival la salle (Burgwiesenhalle, Im
-- Himmrich 9, 61440 Oberursel).
-- SWR Barroselas Metalfest : les actualités du site officiel donnent les
-- dates (29 avril au 2 mai 2027), la page d'informations l'adresse (Avenida
-- São Paulo da Cruz, 4905-335 Barroselas), sans nom de salle.
-- Metal Power Open Air : la page d'accueil donne les dates (6 au 8 mai
-- 2027), la salle (EventArena Wittstock, Bauhofweg 2b, 16909
-- Wittstock/Dosse), les prix et le camping.
--
-- Genre principal (ADR 0017), chacun validé par le PO le 2026-12-08. Aucun
-- sous-genre.
-- - Raptor : « metalcore ». Le site présente un seul genre (« 1 Tag, 8 Bands,
--   und 100% Metalcore! », « Metalcore-Festival ») : règle 1.
-- - Mead & Greed : « folk-pagan ». Le site et la billetterie le présentent
--   comme festival de folk et pagan metal : règle 1, au niveau tendance.
-- - Up The Hammers : « heavy-metal ». La billetterie le présente comme
--   festival de heavy metal traditionnel, épique et underground, et sa page
--   Facebook comme festival de heavy metal underground : règle 1.
-- - Full Metal Mayrhofen : « all-styles ». Affiche annoncée variée (death :
--   Hypocrisy ; heavy et power : U.D.O., Grave Digger, Rhapsody Of Fire ;
--   metalcore : Annisokay, Callejon ; folk : Feuerschwanz ; symphonique :
--   Visions Of Atlantis…), sans tendance majoritaire : règle 3.
-- - Taunus Metal Festival : « heavy-classic ». Le site ne le classe pas ; sur
--   les 15 groupes annoncés (18 prévus), environ 8 en heavy, speed et power,
--   7 en thrash, black et death : plus de la moitié pour la tendance, règle 2
--   (décision du PO, à revoir quand l'affiche sera complète).
-- - SWR Barroselas Metalfest : « extreme ». Le site le présente comme l'un
--   des plus anciens festivals de musique extrême d'Europe : règle 1, au
--   niveau tendance.
-- - Metal Power Open Air : « all-styles ». Le site affiche « Death · Black ·
--   Thrash · Doom · Heavy » ; l'affiche mêle thrash, death, speed et power,
--   sans tendance majoritaire : règle 3.
--
-- Lieu : nom du site et code postal repris des sources officielles (Up The
-- Hammers : site officiel de la salle). Villes géocodées une fois avec
-- Nominatim le 2026-12-08 (ADR 0011), User-Agent « O-Fests
-- (https://ofests.com) » ; seuls noms, codes ISO 3166-2 et coordonnées du
-- centre de la commune sont stockés. © les contributeurs d'OpenStreetMap.
-- Nominatim ne renvoie pas de county pour Oberhausen ni de région pour
-- Barroselas.
--
-- Infos pratiques : une seule source par édition (ADR 0033), avec sa propre
-- ligne même quand l'URL sert déjà ailleurs ; ce qu'elle ne dit pas reste
-- « non précisé ». Prix : plus bas plein tarif, hors réductions, hors
-- prévente limitée et hors frais détaillés par la page.
-- - Raptor : billet festival à 20 EUR (réduit à 15 EUR exclu ; envoi postal
--   de 2 EUR par commande, frais exclus). Camping « non » : la FAQ dit qu'il
--   n'y a pas de camping et que le camping sauvage est interdit.
--   Accessibilité « oui » : la FAQ dit la MatriX entièrement sans obstacle.
-- - Mead & Greed : billetterie, billet week-end à 79 EUR TVA comprise, sans
--   frais détaillés. Elle ne dit rien du camping ni de l'accessibilité.
-- - Up The Hammers : billetterie, billet journée à 63 EUR (décision du PO,
--   2026-12-08). La page affiche aussi un pass 3 jours à 140 EUR et
--   l'Aftermath à 35 EUR, soirée annexe dans une autre salle ; frais de 5 %
--   détaillés, donc exclus. Les billets journée des 5 et 6 mars sont
--   complets à la consultation. Rien sur le camping ni l'accessibilité.
-- - Full Metal Mayrhofen : page de réservation du site officiel, billet
--   3 jours à 199 EUR (le billet semaine est à 299 EUR), sans frais
--   détaillés. Rien sur le camping ni l'accessibilité.
-- - Taunus Metal Festival : billetterie pretix, billet journée à 38 EUR
--   (frais de 2 EUR par billet détaillés, donc exclus). Camping « oui » : le
--   billet week-end donne accès aux aires de camping. Rien sur
--   l'accessibilité.
-- - SWR Barroselas Metalfest : page des billets, billet journée à 50 EUR
--   (45 EUR en promotion jusqu'au 22 mars 2027, prévente limitée exclue ;
--   frais non compris, non chiffrés). Le camping gratuit est décrit sur une
--   autre page (/info), non retenue comme source (décision du PO,
--   2026-12-08) : camping « non précisé ». Rien sur l'accessibilité.
-- - Metal Power Open Air : page d'accueil, billet journée du jeudi à 35 EUR
--   (remise de 10 % par code exclue). Camping « oui » : camping à
--   l'EventArena, compris dans le billet week-end. Rien sur l'accessibilité.

begin;

-- Avant toute écriture : aucun des sept festivals ne doit exister, quel que
-- soit son statut.
do $$
begin
  if exists (
    select 1 from public.festivals
    where slug in ('raptor-metalcore-festival', 'mead-and-greed', 'up-the-hammers',
                   'full-metal-mayrhofen', 'taunus-metal-festival',
                   'swr-barroselas-metalfest', 'metal-power-open-air')
  ) then
    raise exception 'Un festival du lot existe déjà : rien n''est écrit';
  end if;
end
$$;

insert into public.festivals (name, slug, website, main_genre, status) values
  ('Raptor Metalcore Festival', 'raptor-metalcore-festival', 'https://www.raptor-festival.de/',                   'metalcore',   'published'),
  ('Mead & Greed Festival',     'mead-and-greed',            'https://meadandgreed.de/',                          'folk-pagan',  'published'),
  ('Up The Hammers',            'up-the-hammers',            'https://www.facebook.com/upthehammersfestival',     'heavy-metal', 'published'),
  ('Full Metal Mayrhofen',      'full-metal-mayrhofen',      'https://www.full-metal-mayrhofen.com/',             'all-styles',  'published'),
  ('Taunus Metal Festival',     'taunus-metal-festival',     'https://www.taunus-metal.de/',                      'heavy-classic', 'published'),
  ('SWR Barroselas Metalfest',  'swr-barroselas-metalfest',  'https://swr-fest.com/',                             'extreme',     'published'),
  ('Metal Power Open Air',      'metal-power-open-air',      'https://mpoa.de/',                                  'all-styles',  'published');

insert into public.editions
  (festival_id, year, start_date, end_date, venue_name, city, county, region, postcode, country_code,
   subdivision_codes, latitude, longitude, status)
select f.id, v.year, v.start_date, v.end_date, v.venue_name, v.city, v.county, v.region, v.postcode, v.country_code,
       v.subdivision_codes, v.latitude, v.longitude, 'published'
from (values
  ('raptor-metalcore-festival', 2027, date '2027-02-13', date '2027-02-13', 'MatriX',              'Königsbrunn',        'Augsburg (district)',             'Bavaria',                '86343',    'DE',
     array['DE-BY'], 48.2679546::double precision, 10.8883816::double precision),
  ('mead-and-greed',            2027, date '2027-02-26', date '2027-02-27', 'Resonanzwerk',        'Oberhausen',         null,                              'North Rhine-Westphalia', '46047',    'DE',
     array['DE-NW'], 51.4696137::double precision,  6.8514435::double precision),
  ('up-the-hammers',            2027, date '2027-03-04', date '2027-03-07', 'Gagarin 205',         'Athens',             'Regional Unit of Central Athens', 'Attica',                 '104 45',   'GR',
     array['GR-I'],  37.9755648::double precision, 23.7348324::double precision),
  ('full-metal-mayrhofen',      2027, date '2027-03-29', date '2027-04-03', null,                  'Mayrhofen',          'Bezirk Schwaz',                   'Tyrol',                  '6290',     'AT',
     array['AT-7'],  47.1671149::double precision, 11.8641909::double precision),
  ('taunus-metal-festival',     2027, date '2027-04-02', date '2027-04-03', 'Burgwiesenhalle',     'Oberursel (Taunus)', 'Hochtaunuskreis',                 'Hesse',                  '61440',    'DE',
     array['DE-HE'], 50.2032927::double precision,  8.5833676::double precision),
  ('swr-barroselas-metalfest',  2027, date '2027-04-29', date '2027-05-02', null,                  'Barroselas',         'Viana do Castelo',                null,                     '4905-335', 'PT',
     array['PT-16'], 41.6471968::double precision, -8.7014513::double precision),
  ('metal-power-open-air',      2027, date '2027-05-06', date '2027-05-08', 'EventArena Wittstock', 'Wittstock/Dosse',   'Ostprignitz-Ruppin',              'Brandenburg',            '16909',    'DE',
     array['DE-BB'], 53.1629990::double precision, 12.4868962::double precision)
) as v (slug, year, start_date, end_date, venue_name, city, county, region, postcode, country_code,
        subdivision_codes, latitude, longitude)
join public.festivals f on f.slug = v.slug;

-- Sources attendues, hors infos pratiques : une ligne par source, rattachée
-- au festival ou à son édition 2027. Quand la même page source plusieurs
-- choses, une ligne par usage (une source n'a qu'un parent). La table
-- disparaît à la fin de la transaction.
create temporary table lot_sources (
  slug   text,
  parent text check (parent in ('festival', 'edition')),
  url    text,
  kind   text
) on commit drop;

insert into lot_sources values
  ('raptor-metalcore-festival', 'festival', 'https://www.raptor-festival.de/', 'official'),
  ('raptor-metalcore-festival', 'edition',  'https://www.raptor-festival.de/', 'official'),
  ('mead-and-greed',            'festival', 'https://meadandgreed.de/', 'official'),
  ('mead-and-greed',            'edition',  'https://tickets.meadandgreed.de/MAG/2027/', 'ticketing'),
  ('mead-and-greed',            'edition',  'https://meadandgreed.de/', 'official'),
  ('up-the-hammers',            'festival', 'https://www.ticketservices.gr/event/up-the-hammers-xxi', 'ticketing'),
  ('up-the-hammers',            'festival', 'https://web.archive.org/web/20261208140214/https://www.ticketservices.gr/event/up-the-hammers-xxi/', 'other'),
  ('up-the-hammers',            'edition',  'https://www.ticketservices.gr/event/up-the-hammers-xxi', 'ticketing'),
  ('up-the-hammers',            'edition',  'https://web.archive.org/web/20261208140214/https://www.ticketservices.gr/event/up-the-hammers-xxi/', 'other'),
  ('full-metal-mayrhofen',      'festival', 'https://www.full-metal-mayrhofen.com/', 'official'),
  ('full-metal-mayrhofen',      'edition',  'https://www.full-metal-mayrhofen.com/', 'official'),
  ('taunus-metal-festival',     'festival', 'https://www.taunus-metal.de/', 'official'),
  ('taunus-metal-festival',     'edition',  'https://www.taunus-metal.de/', 'official'),
  ('swr-barroselas-metalfest',  'festival', 'https://swr-fest.com/', 'official'),
  ('swr-barroselas-metalfest',  'edition',  'https://swr-fest.com/', 'official'),
  ('metal-power-open-air',      'festival', 'https://mpoa.de/', 'official'),
  ('metal-power-open-air',      'edition',  'https://mpoa.de/', 'official');

-- Infos pratiques attendues : source dédiée et valeurs, une ligne par édition.
create temporary table lot_practical (
  slug           text,
  url            text,
  kind           text,
  price_kind     text,
  price_amount   numeric(8, 2),
  price_currency text,
  camping        text,
  accessibility  text
) on commit drop;

insert into lot_practical values
  ('raptor-metalcore-festival', 'https://www.raptor-festival.de/', 'official',
   'from',  20.00, 'EUR', 'no',          'yes'),
  ('mead-and-greed',            'https://tickets.meadandgreed.de/MAG/2027/', 'ticketing',
   'from',  79.00, 'EUR', 'unspecified', 'unspecified'),
  ('up-the-hammers',            'https://www.ticketservices.gr/event/up-the-hammers-xxi', 'ticketing',
   'from',  63.00, 'EUR', 'unspecified', 'unspecified'),
  ('full-metal-mayrhofen',      'https://www.full-metal-mayrhofen.com/de/buchung/', 'official',
   'from', 199.00, 'EUR', 'unspecified', 'unspecified'),
  ('taunus-metal-festival',     'https://tickets.taunus-metal.de/TMF2027/', 'ticketing',
   'from',  38.00, 'EUR', 'yes',         'unspecified'),
  ('swr-barroselas-metalfest',  'https://swr-fest.com/tickets', 'official',
   'from',  50.00, 'EUR', 'unspecified', 'unspecified'),
  ('metal-power-open-air',      'https://mpoa.de/', 'official',
   'from',  35.00, 'EUR', 'yes',         'unspecified');

-- Sources des festivals
insert into public.sources (festival_id, url, kind, consulted_on)
select f.id, l.url, l.kind, date '2026-12-08'
from lot_sources l
join public.festivals f on f.slug = l.slug
where l.parent = 'festival';

-- Sources des éditions
insert into public.sources (edition_id, url, kind, consulted_on)
select e.id, l.url, l.kind, date '2026-12-08'
from lot_sources l
join public.festivals f on f.slug = l.slug
join public.editions e on e.festival_id = f.id and e.year = 2027
where l.parent = 'edition';

-- Infos pratiques et leur source dédiée, en une seule instruction (la clé
-- étrangère composée vers sources est vérifiée en fin d'instruction). Les
-- sources dédiées sont les lignes renvoyées par l'insertion.
with ed as (
  select e.id, p.*
  from lot_practical p
  join public.festivals f on f.slug = p.slug
  join public.editions e on e.festival_id = f.id and e.year = 2027
), src as (
  insert into public.sources (edition_id, url, kind, consulted_on)
  select ed.id, ed.url, ed.kind, date '2026-12-08' from ed
  returning id, edition_id
)
update public.editions e
set price_kind = ed.price_kind, price_amount = ed.price_amount,
    price_currency = ed.price_currency,
    camping = ed.camping, accessibility = ed.accessibility,
    practical_source_id = src.id, revised_at = now()
from src
join ed on ed.id = src.edition_id
where e.id = src.edition_id;

-- Contrôle final. Toute anomalie annule la transaction.
-- 1. Chaque source attendue existe, une par une (URL, type, date, parent),
--    hors source des infos pratiques.
-- 2. Chaque édition 2027 a exactement le nombre de sources d'édition attendu,
--    en plus de la source des infos pratiques.
-- 3. Chaque édition a sa source dédiée et les valeurs attendues.
do $$
declare
  found_sources int;
  expected_sources int;
  editions_ok int;
begin
  select count(*) into expected_sources from lot_sources;

  select count(*) into found_sources
  from lot_sources l
  join public.festivals f on f.slug = l.slug
  join public.editions e on e.festival_id = f.id and e.year = 2027
  where exists (
    select 1 from public.sources s
    where s.url = l.url
      and s.kind = l.kind
      and s.consulted_on = date '2026-12-08'
      and s.id is distinct from e.practical_source_id
      and case l.parent
            when 'festival' then s.festival_id = f.id
            else s.edition_id = e.id
          end
  );

  if found_sources <> expected_sources then
    raise exception '% source(s) trouvée(s) au lieu de % : rien n''est écrit',
      found_sources, expected_sources;
  end if;

  select count(*) into editions_ok
  from lot_practical p
  join public.festivals f on f.slug = p.slug
  join public.editions e on e.festival_id = f.id and e.year = 2027
  join public.sources ps on ps.id = e.practical_source_id
  where ps.url = p.url
    and ps.kind = p.kind
    and ps.consulted_on = date '2026-12-08'
    and e.price_kind = p.price_kind
    and e.price_amount is not distinct from p.price_amount
    and e.price_currency is not distinct from p.price_currency
    and e.camping = p.camping
    and e.accessibility = p.accessibility
    and (select count(*) from public.sources s
         where s.edition_id = e.id and s.id <> ps.id)
      = (select count(*) from lot_sources l
         where l.slug = p.slug and l.parent = 'edition');

  if editions_ok <> 7 then
    raise exception '% édition(s) complète(s) au lieu de 7 : rien n''est écrit', editions_ok;
  end if;
end
$$;

commit;

-- Contrôle après exécution (hors transaction). Attendu : 16 lignes, deux
-- sources d'édition par festival et trois pour Mead & Greed et Up The
-- Hammers, avec practical = true pour la seule source des infos pratiques.
select f.slug, f.main_genre, e.year, e.status, e.start_date, e.end_date,
       e.venue_name, e.city, e.county, e.region, e.postcode, e.country_code,
       e.price_kind, e.price_amount, e.price_currency,
       e.camping, e.accessibility,
       s.url, s.kind, s.consulted_on,
       s.id is not distinct from e.practical_source_id as practical
from public.editions e
join public.festivals f on f.id = e.festival_id
left join public.sources s on s.edition_id = e.id
where f.slug in ('raptor-metalcore-festival', 'mead-and-greed', 'up-the-hammers',
                 'full-metal-mayrhofen', 'taunus-metal-festival',
                 'swr-barroselas-metalfest', 'metal-power-open-air')
  and e.year = 2027
order by f.slug, practical;
