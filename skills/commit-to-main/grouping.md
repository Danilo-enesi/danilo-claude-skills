# Criterio di raggruppamento — dimensione, non ticket

**Un commit = un cambiamento che si spiega in una frase e che lascia il progetto funzionante.** Il ticket Jira (se c'è) non decide i confini: un ticket grande può avere 2-3 commit, uno piccolo 1, e più ticket possono stare in un solo commit se sono lo stesso cambiamento.

**Unisci** (stesso commit):
- il codice con i suoi test, le etichette/traduzioni, il seeder e la migration di cui ha bisogno;
- le correzioni di revisione di un commit tuo non ancora pubblicato (se è già pushato, non riscriverlo: commit nuovo);
- il ritocco di una riga, un commento o un test che dipende da un cambiamento più grande.

**Dividi** solo se la parte può stare da sola e i test restano verdi:
- schema o dati (migration, comando) da schermate e logica;
- back-office da front, quando si possono rivedere separatamente;
- rimozione di codice morto da aggiunta di funzionalità nuova;
- un refactor da un cambio di comportamento.

**Taglia:** se il commit non si descrive senza «e inoltre…», dividilo. Se tocca solo un commento o una riga di un altro cambiamento, uniscilo a quello. Mai un commit-monolite di una giornata né una raffica di micro-commit.

**Senza ticket Jira** raggruppa per motivo logico (feature, fix, refactor, documentazione, configurazione), mai per cartella o per ordine di modifica.
