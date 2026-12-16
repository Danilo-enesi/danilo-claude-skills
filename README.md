# danilo-claude-skills

Marketplace personale di Claude Code con le mie skill, comandi e sub-agenti.

Questo repo è al tempo stesso un **marketplace** e un **plugin** di Claude
Code: il marketplace punta a un unico plugin (`./`) che raggruppa tutto il
contenuto.

## Convenzione linguistica

- Documentazione del repo (README, commit, note): **italiano**.
- Definizione delle skill (`SKILL.md`: nome, `description`, contenuto e
  istruzioni): **inglese**, per convenzione standard di Claude Code — la
  `description` viene letta dal modello per decidere quando attivare la
  skill, e l'inglese garantisce coerenza col resto dell'ecosistema.

## Struttura

```
danilo-claude-skills/
├── .claude-plugin/
│   ├── marketplace.json   ← definisce il marketplace e lista il plugin
│   └── plugin.json        ← metadata del plugin
├── skills/                ← skill (SKILL.md + risorse, in inglese)
├── commands/               ← comandi slash (*.md)
├── agents/                 ← sub-agenti (*.md)
├── hooks/                  ← hook (hooks.json + script)
└── README.md
```

## Installazione

Da un progetto qualsiasi, in Claude Code:

```
/plugin marketplace add danilo/danilo-claude-skills
/plugin install danilo-claude-skills
```

Oppure in locale (percorso assoluto al repo clonato):

```
/plugin marketplace add C:\Users\danilo\Dev\danilo-claude-skills
/plugin install danilo-claude-skills
```

## Plugin `pdf-design`

Plugin separato nello stesso marketplace (`plugins/pdf-design/`): comprensione sistematica di un design
consegnato in PDF (estrazione, font anche anonimizzati, token, sezioni, brief per agenti AI, anteprima
del design in HTML con diff visivo, SVG→PNG con varianti dark). Skill e script in inglese, vedi
`plugins/pdf-design/README.md`.

```
/plugin install pdf-design --marketplace Danilo-enesi/danilo-claude-skills
```

Plugin separato `plugins/session-title/`: nome della sessione con il prefisso dell'utente (`DANILO-<PROGETTO>-CLAUDE` al primo prompt, `/user-title <nome>` a mano), da installare solo sul server di STAGING. Dettagli in `plugins/session-title/README.md`.

```
/plugin install session-title --marketplace Danilo-enesi/danilo-claude-skills
```

## Plugin `my-orca`

Plugin separato `plugins/my-orca/`: comando `/my-orca:plan` che progetta un lavoro con Opus (high), scrive
`tasks/plan.md` e `tasks/todo.md` con modello e sforzo per task e le istruzioni per l'orchestrator di Orca, si ferma
ad aspettare l'approvazione e poi lo esegue con la skill `orchestration`. Skill corte, regole, template e script di
controllo. Dettagli in `plugins/my-orca/README.md`.

```
/plugin install my-orca --marketplace Danilo-enesi/danilo-claude-skills
```

## Plugin `skill-author`

Plugin separato `plugins/skill-author/`: una skill per creare o revisionare una skill per agenti (una skill = un compito = un risultato), con una sola checklist, regole in `rules/`, template e `scripts/check-skill.sh`. Dettagli in `plugins/skill-author/README.md`.

```
/plugin install skill-author --marketplace Danilo-enesi/danilo-claude-skills
```

## Plugin `master-front`

Plugin separato `plugins/master-front/`: scaffolding e manuale del front Master Laravel Enesi (tema Main).
Comando `/master-front:scaffold`, skill atomiche in italiano (entry point `front-manual`), regole satellite in
`rules/`, template di layout/head/scripts/assets e controlli bash (`scripts/check-all.sh`). Sostituisce
`master-front-rules`. Dettagli in `plugins/master-front/README.md`.

```
/plugin install master-front --marketplace Danilo-enesi/danilo-claude-skills
```

## Skill disponibili

| Skill | Descrizione |
|---|---|
| `project-manager` | Comando `/project-manager`: modalità operativa per implementazioni complesse da capire e validare bene prima di eseguire. Un unico flusso a 5 fasi (Comprensione → Strategia/Esecuzione → Verifica → Validazione → Chiusura), con stato persistito su disco e delega ai worker. |
| `subagent-empowerment` | Checklist per decidere quanto "potere" dare a un sottoagente prima di delegargli lavoro: quale modello, quali skill fargli caricare, quali MCP autorizzargli, se può scrivere su CLAUDE.md, con tetti di concorrenza. |
| `master-core-fields` | Come creare, valorizzare e personalizzare i campi (Field) dei form admin del Master Laravel Enesi (`$form->addField(...)`). Guida concettuale + script dedicati (`scripts/`) che validano struttura del Field custom e regola "0 JS/CSS inline". |
| `master-page-content` | Sistema di blocchi di contenuto DB-driven (`Contents` field, `page_contents`/`blog_contents`/...): come installarlo su un modulo nuovo, estendere un tipo di blocco, scrivere il rendering frontend. |
| `template-to-blade` | Trasforma un HTML statico di prototipo (`template/*.html`) in una view Blade del front, replicando markup/classi 1:1 ed estraendo CSS/JS chirurgicamente (mai inline). |
| `master-code-review` | Revisione di qualità del codice PHP/Laravel del Master: esegue script deterministici (`scripts/`) per le convenzioni strutturali/comportamentali, poi valuta best practice Laravel e DRY/SOLID. Sola lettura, solo segnala. |
| `commit-to-main` | Come creare commit Git: sempre diretti sul branch corrente (niente branch/PR), un commit = un cambiamento completo e revisionabile (non uno per ticket), file divisibili per blocchi se serve, messaggio in italiano e conciso. Al termine restituisce una tabella file→motivo. |
| `keep-it-simple` | Criterio per i commenti nel codice: solo dove servono davvero, brevi (1-2 righe), mai una cronologia di modifiche — solo stato attuale o il perché di una decisione. |
| `merge-main` | Mergia su `main` (nel checkout principale) il branch di un worktree e allinea il checkout in base a cosa è cambiato: `composer install`, `migrate`, `ln:upd`, `optimize`. Mai test, mai push, mai `*:clear`; blocca il merge se il branch porta la cartella `tasks/`; si ferma al primo errore e chiude con una tabella degli esiti. |
| `worktrees` | Lavorare su un progetto Laravel da un git worktree (anche Orca) che condivide DB di sviluppo e vendor con il checkout principale: vendor con un link per pacchetto, `.env` copiato, PHP giusto, mai migrate sul DB condiviso, e `test-migration.php` per provare una migration (`up()` poi sempre `down()`, DB verificato identico). |

## Comandi disponibili

| Comando | Descrizione |
|---|---|
| `riepilogo-oggi` | Riepilogo di oggi in una sola frase in italiano (anche di poche parole), pronta per una textarea; usa la sessione e i commit del giorno. |
| `riepilogo-ticket <codice>` | Commento in italiano per un ticket Jira con quanto fatto, ricavato dai tuoi ultimi commit; pronto da incollare. |

I sub-agenti (`agents/`) sono al momento vuoti (solo `.gitkeep`).

## Mod (interfaccia di Claude Code)

`mods/` non è caricato da nessun plugin del marketplace: contiene mod per il terminale.

- `mods/repo-deck/` — pane `/repo-deck` in stile "Flightdeck": plugin del marketplace e skill, comandi, hook e agenti standalone del repo, con descrizione e pulsante USA NELLA CHAT / INSTALLA.
- `mods/mod-kit/` — template (`hooks/deck.tsx`: Header, Card richiudibile, Meter, Kv, palette) e script: `new-mod.sh <nome> "<Titolo>" [cartella]` crea un mod, `check.sh <cartella>` lo valida e testa.

`repo-deck` è anche un plugin del marketplace: `/plugin install repo-deck@danilo-claude-skills` (scope user). Fuori dal repo legge il marketplace dove Claude Code lo ha installato (`~/.claude/plugins/known_marketplaces.json`). Per svilupparlo: `claude --plugin-dir mods/repo-deck`.

Skill di manutenzione incluse nel plugin (`mods/repo-deck/skills/`), una per passo: `repo-deck-workflow` (mappa e ordine), `repo-deck-inspect` (script: palette, sezioni, atom, bottoni, hotkey liberi, incoerenze), `repo-deck-style` (regole grafiche), `repo-deck-edit-pane`, `repo-deck-edit-scan`, `repo-deck-check`, `repo-deck-release` (script di bump della versione).

## Hook disponibili

| Hook | Descrizione |
|---|---|
| `block-lang-edits` | `PreToolUse` su Edit/Write: blocca le modifiche dirette a `resources/lang/**` e rimanda a `app/Console/Commands/Utility/ln_upd.php` + `php artisan ln:upd`. Si attiva **solo** nei progetti che hanno `ln_upd.php` (Master Laravel Enesi): negli altri Laravel non fa nulla. Richiede `bash` (Git Bash su Windows). |

Gli hook sono attivi in ogni progetto dove il plugin è abilitato; per escluderlo
da un progetto, disabilitare il plugin in quel progetto (`enabledPlugins` nel suo
`.claude/settings.json`).

## Aggiungere una nuova skill

1. Creare `skills/<skill-name>/SKILL.md` con frontmatter `name` e
   `description` **in inglese**.
2. Aggiungere nella stessa cartella le risorse necessarie alla skill.
3. Aggiornare la versione in `.claude-plugin/plugin.json`.
4. Commit + push.

## Aggiungere un comando o un sub-agente

- Comandi: `commands/<nome>.md`
- Sub-agenti: `agents/<nome>.md`
