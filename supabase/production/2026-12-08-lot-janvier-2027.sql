-- #158 — Lot janvier 2027 : No Sleep After X-Mas et Evil New Year, avec leur
-- édition 2027 et ses infos pratiques (ADR 0033).
-- À lancer à la main dans l'SQL Editor de Supabase (production), puis :
-- gh workflow run daily-rebuild.yml. Ce dossier n'est lu par le CLI ni comme
-- migration ni comme seed.
--
-- Une seule transaction : si l'un des festivals existe déjà, le premier bloc
-- lève une exception ; si une édition ou une source manque à la fin, le bloc
-- final en lève une ; « pas de publication sans source » (ADR 0007) est
-- vérifiée en fin de transaction. Dans tous ces cas, rien n'est écrit.
-- Script non rejouable.
-- submitted_by reste à sa valeur par défaut (auth.uid(), null dans l'éditeur).
--
-- Données relevées et sources consultées le 2026-12-08, sur le site et la
-- billetterie officiels de No Sleep After X-Mas, le site, le compte
-- Instagram et la billetterie Reservix de l'organisateur d'Evil New Year (New
-- Evil Music). Aucun annuaire.
-- No Sleep After X-Mas : la page du festival donne les dates (2 et 3 janvier
-- 2027), la salle et son adresse (Stadthalle Runkel, 65594 Runkel), et mène
-- à la billetterie pretix.
-- Evil New Year : le site de New Evil Music affiche le festival dans son menu
-- (« Evil New Year Festival 2026 »), sans l'édition 2027. Celle-ci est
-- sourcée par la publication Instagram du compte de l'organisateur
-- (newevil.music, 2026-12-03) : samedi 2 janvier 2027 à 15 h, halle02,
-- 69115 Heidelberg, billets Reservix. Décision du PO dans #158 ; précédent :
-- Hell over Valhalla (2026-11-19-sources-sans-annuaire.sql).
-- Genre principal (ADR 0017) : « heavy-classic » pour No Sleep After X-Mas
-- (power, symphonic et folk metal), validé par le PO le 2026-12-08 ;
-- « extreme » pour Evil New Year (black et post-black metal), validé par le
-- PO le 2026-12-08. Aucun sous-genre.
-- Site du festival : la page du festival pour No Sleep After X-Mas, le site
-- de l'organisateur pour Evil New Year (validé par le PO le 2026-12-08).
-- Lieu : nom du site et code postal repris des sources officielles. Ville
-- géocodée une fois avec Nominatim le 2026-12-08 (ADR 0011), seuls noms,
-- codes ISO 3166-2 et coordonnées du centre de la commune sont stockés.
-- © les contributeurs d'OpenStreetMap. Nominatim ne renvoie pas de county
-- pour Heidelberg.
--
-- Infos pratiques : une seule source par édition (ADR 0033) ; ce qu'elle ne
-- dit pas reste « non précisé ».
-- No Sleep After X-Mas : billetterie pretix. Billet festival à 92,00 EUR,
-- dont 3,00 EUR de frais de traitement détaillés par la billetterie ; prix
-- retenu hors frais : 89,00 EUR (ADR 0033). Camping « non précisé »
-- (décision du PO, 2026-12-08) : la billetterie vend une place en salle de
-- couchage (35 EUR) et une place camping-car (10 EUR), 30 places chacune,
-- mais ne parle pas de camping sous tente. L'ADR 0033 ne définit pas le sens de « oui » pour le
-- camping. La billetterie ne dit rien de l'accessibilité.
-- Evil New Year : billetterie Reservix de l'organisateur, seule billetterie
-- indiquée par l'affiche. Elle affiche 66,60 EUR (plein tarif, hors frais de
-- service de 2 EUR par commande) ; selon l'ADR 0033, on retient le prix
-- affiché (prix vérifié par le PO le 2026-12-08). Accessibilité « oui »
-- (décision du PO, 2026-12-08, sens de l'ADR 0033) : les personnes en
-- fauteuil et les personnes handicapées (mention « B ») paient le plein
-- tarif, leur accompagnateur entre gratuitement, et les personnes en
-- fauteuil sont invitées à s'annoncer par e-mail. Elle ne dit rien du
-- camping.

begin;

-- Avant toute écriture : aucun des deux festivals ne doit exister, quel que
-- soit son statut.
do $$
begin
  if exists (
    select 1 from public.festivals
    where slug in ('no-sleep-after-x-mas', 'evil-new-year')
  ) then
    raise exception 'Un festival du lot existe déjà : rien n''est écrit';
  end if;
end
$$;

insert into public.festivals (name, slug, website, main_genre, status) values
  ('No Sleep After X-Mas', 'no-sleep-after-x-mas', 'https://www.no-sax.de/no-sleep-after-x-mas', 'heavy-classic', 'published'),
  ('Evil New Year',        'evil-new-year',        'https://www.newevilmusic.de/',               'extreme',       'published');

insert into public.editions
  (festival_id, year, start_date, end_date, venue_name, city, county, region, postcode, country_code,
   subdivision_codes, latitude, longitude, status)
select f.id, v.year, v.start_date, v.end_date, v.venue_name, v.city, v.county, v.region, v.postcode, v.country_code,
       v.subdivision_codes, v.latitude, v.longitude, 'published'
from (values
  ('no-sleep-after-x-mas', 2027, date '2027-01-02', date '2027-01-03', 'Stadthalle Runkel', 'Runkel',     'Landkreis Limburg-Weilburg', 'Hessen',            '65594', 'DE',
     array['DE-HE'], 50.4249700::double precision, 8.1670300::double precision),
  ('evil-new-year',        2027, date '2027-01-02', date '2027-01-02', 'halle02',           'Heidelberg', null,                         'Baden-Württemberg', '69115', 'DE',
     array['DE-BW'], 49.4093582::double precision, 8.6947240::double precision)
) as v (slug, year, start_date, end_date, venue_name, city, county, region, postcode, country_code,
        subdivision_codes, latitude, longitude)
join public.festivals f on f.slug = v.slug;

-- Sources des festivals
insert into public.sources (festival_id, url, kind, consulted_on)
select f.id, v.url, 'official', date '2026-12-08'
from (values
  ('no-sleep-after-x-mas', 'https://www.no-sax.de/no-sleep-after-x-mas'),
  ('evil-new-year',        'https://www.newevilmusic.de/')
) as v (slug, url)
join public.festivals f on f.slug = v.slug;

-- Sources des éditions. No Sleep After X-Mas : la page du festival source
-- aussi l'édition, d'où deux lignes (une source n'a qu'un parent). Evil New
-- Year : la publication Instagram de l'organisateur.
insert into public.sources (edition_id, url, kind, consulted_on)
select e.id, v.url, v.kind, date '2026-12-08'
from (values
  ('no-sleep-after-x-mas', 'https://www.no-sax.de/no-sleep-after-x-mas', 'official'),
  ('evil-new-year',        'https://www.instagram.com/p/Dgfq5pDDSsF/',   'social')
) as v (slug, url, kind)
join public.festivals f on f.slug = v.slug
join public.editions e on e.festival_id = f.id and e.year = 2027;

-- Infos pratiques et leur source dédiée, une instruction par édition (la clé
-- étrangère composée vers sources est vérifiée en fin d'instruction)

-- no-sleep-after-x-mas 2027
with ed as (
  select e.id
  from public.editions e
  join public.festivals f on f.id = e.festival_id
  where f.slug = 'no-sleep-after-x-mas' and e.year = 2027
), src as (
  insert into public.sources (edition_id, url, kind, consulted_on)
  select ed.id, 'https://pretix.eu/no-sax/no-sax2026/', 'ticketing', date '2026-12-08' from ed
  returning id, edition_id
)
update public.editions e
set price_kind = 'from', price_amount = 89.00, price_currency = 'EUR',
    camping = 'unspecified', accessibility = 'unspecified',
    practical_source_id = src.id, revised_at = now()
from src
where e.id = src.edition_id;

-- evil-new-year 2027
with ed as (
  select e.id
  from public.editions e
  join public.festivals f on f.id = e.festival_id
  where f.slug = 'evil-new-year' and e.year = 2027
), src as (
  insert into public.sources (edition_id, url, kind, consulted_on)
  select ed.id, 'https://newevilmusic.reservix.de/tickets-evil-new-year-festival-2027-in-heidelberg-halle02-am-2-1-2027/e2582791', 'ticketing', date '2026-12-08' from ed
  returning id, edition_id
)
update public.editions e
set price_kind = 'from', price_amount = 66.60, price_currency = 'EUR',
    camping = 'unspecified', accessibility = 'yes',
    practical_source_id = src.id, revised_at = now()
from src
where e.id = src.edition_id;

-- Contrôle final : pour chaque festival, sa source, son édition 2027, la
-- source de l'édition et la source dédiée aux infos pratiques. Toute anomalie
-- annule la transaction.
do $$
declare
  complete int;
begin
  select count(*) into complete
  from (values
    ('no-sleep-after-x-mas',
     'https://www.no-sax.de/no-sleep-after-x-mas',
     'https://www.no-sax.de/no-sleep-after-x-mas',
     'https://pretix.eu/no-sax/no-sax2026/',
     'ticketing'),
    ('evil-new-year',
     'https://www.newevilmusic.de/',
     'https://www.instagram.com/p/Dgfq5pDDSsF/',
     'https://newevilmusic.reservix.de/tickets-evil-new-year-festival-2027-in-heidelberg-halle02-am-2-1-2027/e2582791',
     'ticketing')
  ) as v (slug, festival_url, edition_url, practical_url, practical_kind)
  join public.festivals f on f.slug = v.slug
  join public.editions e on e.festival_id = f.id and e.year = 2027
  join public.sources p on p.id = e.practical_source_id
  where p.url = v.practical_url
    and p.kind = v.practical_kind
    and p.consulted_on = date '2026-12-08'
    and exists (
      select 1 from public.sources s
      where s.festival_id = f.id and s.url = v.festival_url
    )
    and exists (
      select 1 from public.sources s
      where s.edition_id = e.id and s.url = v.edition_url and s.id <> p.id
    );

  if complete <> 2 then
    raise exception '% édition(s) complète(s) au lieu de 2 : rien n''est écrit', complete;
  end if;
end
$$;

commit;

-- Contrôle après exécution (hors transaction). Attendu : 4 lignes, deux
-- sources d'édition par festival, avec practical = true pour la seule source
-- des infos pratiques.
select f.slug, f.main_genre, e.year, e.status, e.start_date, e.end_date,
       e.venue_name, e.city, e.county, e.region, e.postcode, e.country_code,
       e.price_kind, e.price_amount, e.price_currency,
       e.camping, e.accessibility,
       s.url, s.kind, s.consulted_on,
       s.id is not distinct from e.practical_source_id as practical
from public.editions e
join public.festivals f on f.id = e.festival_id
left join public.sources s on s.edition_id = e.id
where f.slug in ('no-sleep-after-x-mas', 'evil-new-year')
  and e.year = 2027
order by f.slug, practical;
