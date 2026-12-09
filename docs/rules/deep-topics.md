# Learner profile and deep-understanding topics

Some objectives are worth understanding deeply, not just passing. They are listed either in `AGENTS.md` ("Deep-understanding topics") or in `data/profile.md` ("Deep-understanding topics").

Ledger rows that cover them are tagged `deep` (optionally `deep:<tag>`, e.g. `deep:genai`) at the start of the misconception/confusable column, so sessions can find them with `grep deep`. For these rows:

- Teach to the "feels obviously true" standard. A miss in `/quiz` means "drill it now" (offer `/drill` right after the question concludes), not just "queue it".
- A row can only become `solid` if a generator (a base fact that explains it) exists for it. Passing questions alone isn't enough.
- Generators live in `data/shared/concepts.md`, once per concept, with the objective IDs in each track that tests it. `/drill` reads the matching section first (a concept learned for one track counts for the others) and writes there, not into a track's own `notes.md`. In another track, a row whose concept is already in the shared file starts from `holding` once a fresh-surface retest passes, and never needs re-teaching.

Topics that `data/profile.md` marks under `Held: probe and move on` (or that the learner already holds) stay in probe-and-move-on mode. Don't teach what is held.
