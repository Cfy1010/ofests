# Relevé de clôture du Product Goal — 2026-12-08

Relevé de clôture du Product Goal de l'ADR
[0034](../decisions/0034-product-goal-couverture-annuelle.md) (cadence de
`docs/vision.md`), selon la méthode de la base du 2026-11-25
([`2026-11-25-base-audience.md`](2026-11-25-base-audience.md)) : mêmes
sources, mêmes filtres, même durée de fenêtre. Sa fenêtre se termine la
veille de la mise en ligne du lot #158, ce qui en fait aussi le point juste
avant ; la base de l'hypothèse de #158 reste le relevé du 2026-11-25.

## Fenêtre

Du 2026-12-01 00:00 au 2026-12-07 23:59 (UTC+1), soit 7 jours. Relevé figé
le 2026-12-08 (exports conservés hors du dépôt).

## Résultats

| Mesure | Source | Valeur | Base du 2026-11-25 |
| --- | --- | --- | --- |
| Visites, borne basse | Cloudflare Web Analytics | 2 visites, 3 pages vues | 16 visites, 31 pages vues |
| Visites, borne haute | Analytique du domaine | 468 visites | 403 visites |
| Découverte | Search Console | 235 impressions, 0 clic, CTR 0 %, position moyenne ≈ 22,0 | 112 impressions, 1 clic, CTR 0,9 %, position moyenne ≈ 21,9 |
| Arrivées sur une fiche festival | Cloudflare Web Analytics | 0 visite sur 2 | 7 visites sur 16 |
| Requêtes d'infos pratiques | Search Console | 0 impression | 0 impression |

Les 2 visites de la borne basse sont arrivées sur `/en/festivals/`.
Search Console : 42 requêtes visibles ; 142 des 235 impressions sont
rattachées à une requête visible.

## Indicateur de #158

Liste figée des requêtes (commentaire de sourcing de #158, 2026-12-08) :
0 impression pour chacun des 9 festivals, comme dans l'export du
2026-11-25, qui reste la valeur de départ de l'hypothèse.

## Lecture

Volumes trop faibles pour conclure sur une semaine.

## Méthode et limites

Celles de la base du 2026-11-25, sans changement : filtres de la borne
basse et de la borne haute (liste fixe des 16 navigateurs exclus),
arrivées sur une fiche (total de l'onglet « All » moins les listes),
export Search Console « Web », position moyenne pondérée par les
impressions, liste fixe des termes d'infos pratiques.
