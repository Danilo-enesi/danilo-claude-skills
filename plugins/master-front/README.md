# master-front

Plugin che imposta e descrive il **front** dei progetti Master Laravel Enesi (tema **Main**): scaffolding di Views e
assets, e un manuale d'uso per l'AI fatto di skill piccole, regole satellite e controlli automatici.

```
/plugin install master-front --marketplace Danilo-enesi/danilo-claude-skills
```

## Come è fatto

```
plugins/master-front/
├── commands/analysis.md   /master-front:analysis [root]: dry-run dello scaffold + controlli, non tocca nulla
├── commands/scaffold.md   /master-front:scaffold [root]: lista delle cartelle (views/*, assets/main/css|js, assets/mail marcate; assets/main/lib|icons|images|videos|documents da aggiungere); backup, poi sovrascrive dai template
├── commands/site-checklist.md /master-front:site-checklist [root]: verifica veloce (sola lettura) di sitemap, structured data, llms.txt, robots.txt, SEO, Core Web Vitals
├── skills/                skill atomiche (una per lavoro), entry point: front-manual
├── rules/                 regole satellite: una regola per file, l'id è il nome del file
├── data/cdn-plugins.md    plugin disponibili su cdn.ene.si (si consulta con scripts/cdn.sh, non si legge intero)
├── bots/front-master/    istruzioni del bot Orca Front Master (revisioni, domande, analisi; modifica il plugin quando glielo si chiede): il suo SOUL.md in Orca rimanda qui
├── templates/             layout, head, scripts, header, footer, home, errors, maintenance (+ maintenance.css), componenti picture-webp (+ classe) e lang-css (solo classe), main.css, responsive.css, main.js, Beers, DESIGN.md; `view-models/*.stub` (ViewModel e Item, li copia l'agente: lo scaffold non li installa)
└── scripts/               scaffold.sh + check-*.sh (OK / WARN / FAIL con il rimando alla regola) + design-tokens.py (DESIGN.md → variabili CSS)
```

- Le **skill** dicono *cosa fare*, in passi brevi, e rimandano alle regole.
- Le **regole** dicono *cosa è giusto e cosa no* (Sì / No) e quale script le verifica.
- Gli **script** controllano le regole al posto tuo: ogni riga `FAIL [id]` punta a `rules/<id>.md`.

## Skill

| Skill | Quando |
|---|---|
| `front-manual` | punto di ingresso: quale skill per quale lavoro, flusso, regole sempre valide |
| `front-views` | scrivere pagine, partial, componenti |
| `front-layout` | `layouts/main.blade.php` |
| `front-head` | `partials/base/head.blade.php`: meta, font, CSS, gtag |
| `front-scripts` | `partials/base/scripts.blade.php`: window.front, librerie, JS, callbacks Beers |
| `front-assets` | dove va un file in `assets/` |
| `front-cookie-consent` | risorse di terze parti e cookie banner EPP |
| `front-performance` | Core Web Vitals: immagine LCP con `priority`, dimensioni o `aspect-ratio`, `:srcset`/`sizes` e `:sources` in `<x-picture-webp>`, iframe lazy o con facciata, preconnect alla CDN, librerie solo dove servono con `pages/<entità>/scripts.blade.php` |
| `front-lang-css` | lingue difficili: RTL (`lang`/`dir`, Bootstrap RTL, proprietà logiche, icone specchiate), CJK (font di sistema, a capo, enfasi), testo lungo e alfabeti estesi (larghezze flessibili, hyphens, glifi); file `assets/main/css/lang/<iso_code2>.css` con le correzioni di una lingua; regole `lang-rtl`, `lang-cjk`, `lang-long-text` |
| `front-alternates` | siti multilingua: alternate hreflang + x-default con il trait `SetsAlternates` (salta i siti monolingua, scarta le URL vuote), `urlLang()` nel model, override di `Meta` se il core non li supporta |
| `front-meta` | title, description, canonical e og:tags in ogni action che rende una vista; pagina 1 = lista base; bug del canonical come `<meta>` |
| `front-shared-data` | dati condivisi fra più viste |
| `front-view-models` | i dati delle viste in una classe per controller: `ViewModels/<Entità>ViewModel` con un metodo per vista che restituisce un oggetto (`@return object{...}`, in vista `$page->x`), liste come model, Item, oggetti in linea o mappe, blocchi riusabili in `ViewModels/Shared/`, il controller tiene 404, sessione e Meta |
| `front-routes` | controller per entità (resource), PagesController, rotte per lingua tradotte, redirect della root |
| `front-design` | CSS e HTML da `DESIGN.md`: token in variabili CSS (`scripts/design-tokens.py`), componenti come classi, DESIGN.md sempre aggiornato |
| `front-cdn` | prima di installare una libreria: `scripts/cdn.sh <nome>` dà URL, versioni e blocco preventivo EPP su cdn.ene.si (lista in `data/cdn-plugins.md`, mai letta intera) |
| `front-error-pages` | `pages/errors.blade.php` (tutti i codici, solo `$exception`) e `pages/maintenance.blade.php` (senza dati, solo traduzioni): obbligatorie |
| `front-html` | semantica e accessibilità del markup: tag semantici, un h1, form (tipi, label, niente tabindex positivi), alt, rel noopener noreferrer |
| `front-mail` | email: design comune in `BaseModulePreset::mail.base`, contenuto nei moduli dell'admin; il front le spedisce |

## Controlli

```bash
bash plugins/master-front/scripts/check-all.sh <root-progetto>   # tutti
bash plugins/master-front/scripts/check-views.sh <root-progetto> # uno solo (views, layout, head, scripts, assets, meta, view-models, design)
```

Senza argomento usano la root git della cartella corrente. Exit code 1 se c'è almeno un `FAIL`.

## Convenzioni

- `Views/layouts/` solo layout; `Views/partials/base/` head e scripts; `components/<concetto>/`; `pages/<entità>/`; niente `mail/`: le email vivono nei moduli dell'admin (`rules/mail.md`).
- Accessibilità (skill `front-html`): modali e offcanvas, anche scritti a mano, con Esc e focus che torna al bottone; `prefers-reduced-motion`; slider con pausa; Beers con dialog, notifiche ed errori accessibili (`rules/beers-a11y.md`, patch funzione per funzione nei progetti); contrasto AA con `scripts/contrast.py` (`rules/design-md.md`); email accessibili (`rules/mail.md`).
- Ciò che si usa due volte è un componente (`rules/components-reuse.md`): stesso scheletro con dati diversi è lo stesso componente, i dati sono props.
- I dati per i componenti (breadcrumb, titolo...) li prepara e valida il controller, la vista riceve una variabile (`rules/blade-logic.md`); quando sono tanti o da preparare, il metodo della vista nel ViewModel del controller (`rules/view-models.md`).
- `assets/main/` = tema Main; Beers in `assets/common/beers/`; email utente in `assets/mail/`.
- CSS globale `main.css`, media query solo in `responsive.css`, in produzione `base.min.css` / `base.min.js`.
