# my-orca

Plugin che **pianifica** un lavoro, scrive il piano in `tasks/plan.md` e `tasks/todo.md` con un modello e uno sforzo per
ogni task e le istruzioni per l'orchestrator di Orca, **si ferma ad aspettare l'approvazione** e poi lo esegue con la
skill `orchestration` di Orca. Alla fine scrive nel terminale un riassunto per te: cosa ha fatto, ogni task con modello ed
esito, i file toccati, cosa non è verificato e cosa resta da fare a te.

```
/plugin install my-orca --marketplace Danilo-enesi/danilo-claude-skills
```

## Uso

```
/my-orca:plan <cosa pianificare>
```

Il prefisso `my-orca:` lo distingue da `agent-skills:plan`, di cui ricalca il risultato (piano con decisioni, task con
criteri di accettazione, checkpoint, `todo.md` come checklist) e a cui aggiunge la tabella modello/sforzo e le istruzioni
per l'orchestrator.

1. **Progetta**: un sub-agente Plan con **Opus, sforzo high**, in sola lettura, restituisce l'intero piano.
2. **Scrive**: un secondo sub-agente trascrive il piano, **Haiku fino a 5 task, Sonnet low da 6 in su**.
3. **Valida** con `scripts/check-plan.sh` e **si ferma**: nessun worker parte prima del via.
4. Dopo *aprobado, dale, empeza, mandale, inicia, continua, adelante, comienza* (o la richiesta di implementare)
   esegue il piano con `orchestration`, seguendo la sezione «Orchestrator instructions» del piano.

La sessione che lancia il comando non cambia modello: il ragionamento sta nel sub-agente Opus e la scrittura in quello
economico.

## Come è fatto

```
plugins/my-orca/
├── commands/plan.md      /my-orca:plan: le due fasi, in breve
├── skills/               skill corte, solo il come: plan-design, plan-write, plan-run
├── rules/                regole satellite (limiti): plan-files, writer, models-effort, task-cutting, orchestrator-instructions, approval
├── templates/            plan.md, todo.md, designer-brief.md, writer-brief.md: forma uniforme e brief dei sub-agenti
├── scripts/              prepare.sh (stato del piano precedente), status.sh (riga Status), check-plan.sh (OK / WARN / FAIL con rimando alla regola)
└── data/                 orchestrator-playbook.md (libro: come si esegue un piano con Orca), example-plan.md (piano d'esempio che passa il controllo)
```

- Le **skill** dicono *cosa fare*, in passi brevi, e rimandano alle regole.
- Le **regole** fissano i limiti: dove si scrive e quando si sovrascrive, quale modello scrive, come si assegnano modello e
  sforzo, come si taglia il lavoro, cosa contiene la parte per l'orchestrator, cosa è (e cosa no) un'approvazione.
- Gli **script** controllano al posto tuo: ogni `FAIL [id]` punta a `rules/<id>.md`.

## Regole da ricordare

- Sempre e solo `tasks/plan.md` e `tasks/todo.md`; mai altri file nuovi, mai toccati gli altri file di `tasks/`.
- Piano precedente con task non spuntati e lavoro diverso: **si chiede**, non si sovrascrive (come `agent-skills:plan`).
- Modello per task: Opus se bisogna pensare, Sonnet se si decide la struttura, Haiku se un file fratello mostra già come.

## Controlli

```bash
bash plugins/my-orca/scripts/prepare.sh [root]      # NEW / DONE / PENDING (exit 2)
bash plugins/my-orca/scripts/check-plan.sh [root]   # exit 1 se c'è almeno un FAIL
bash plugins/my-orca/scripts/status.sh "approved" [root]
```
