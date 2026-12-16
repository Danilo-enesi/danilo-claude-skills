# Stage parziale (un file diviso fra più commit)

Di norma un file va intero in un commit. Dividilo per blocchi (hunk) solo se **dentro lo stesso file** ci sono cambiamenti di motivi diversi (es. `ln_upd.php`, un seeder, `main.css`) e ogni commit risultante lascia il progetto funzionante.

`git add -p` non è interattivo qui. Procedura:
1. `git diff <file> > <patch>` (nello scratchpad) e tieni solo gli hunk del gruppo.
2. `git apply --cached <patch>`.
3. Controlla con `git diff --cached`.
4. Dopo l'ultimo commit `git diff` deve essere vuoto.

I file nuovi (non tracciati) non si dividono: vanno interi in un solo commit.
