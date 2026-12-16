# Riordinare commit locali non pushati

Solo se l'utente lo chiede (es. ridurne il numero). Mai su commit già pushati senza richiesta esplicita.

1. Backup: `git branch backup/<nome>` (ed eventualmente un tag).
2. Riscrivi accorpando secondo `grouping.md`. Il rebase interattivo non funziona qui: usa un todo scritto da script (`GIT_SEQUENCE_EDITOR`) o `git reset --soft` più commit ordinati, ognuno coerente. Un file che serve a due commit si divide (`partial-staging.md`).
3. Verifica che `git diff backup/<nome> HEAD` sia **vuoto** (stesso albero). Se non lo è, torna al backup.
