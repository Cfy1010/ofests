# CLAUDE.md

@AGENTS.md

- Les décisions d'architecture sont dans `docs/decisions/` (ADR numérotés).
  Les lire avant toute proposition qui touche à l'architecture.
- Definition of Done : `docs/definition-of-done.md`.
- Le PO (Cyrille) décide : proposer, ne pas trancher seul.
- Commits : pas de ligne Co-Authored-By.
- Avant chaque commit : lancer `npm test`.
- Si le commit touche `supabase/migrations/` ou `supabase/tests/` : lancer
  `npx supabase db reset` puis `npx supabase test db` (base locale démarrée
  par `npx supabase start`). Si la base locale ne peut pas tourner, le
  signaler au PO au lieu de commiter sans les tests.
- Jamais de commit sur `main` : toujours une branche dédiée.
- PR : pas de mention Generated with Claude Code.
- Description de PR courte : pourquoi, contenu, vérifications faites et restantes. Pas de journal de travail (mesures intermédiaires, essais, détail des données de test) : il va dans la réponse au PO, pas dans la PR.
- Issues : une retouche sans impact fonctionnel (espacement, coquille,
  commentaire, documentation, dépendance mise à jour sans changement de
  comportement) peut passer par une PR seule, dont la description donne le
  pourquoi. Dès qu’il faut un critère d’acceptation, un arbitrage ou plus
  d’une PR, une issue d’abord. La Definition of Done s’applique dans les deux
  cas.
- Exception : une affiche ou un visuel officiel d'édition, autorisé par écrit
  (ADR 0030), passe par une PR seule, même s'il change la fiche. La
  Definition of Done s'applique.
