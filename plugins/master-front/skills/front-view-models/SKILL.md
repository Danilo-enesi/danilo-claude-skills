---
name: front-view-models
description: ViewModel del front Master Laravel Enesi - una classe per controller (`private/front/Main/ViewModels/<Entità>ViewModel.php`) con un metodo per vista di `pages/` che restituisce un oggetto tipizzato con `@return object{...}`, passato alla vista come `$page` (`return view('pages...', ['page' => $vm->show($product)])`, la Blade legge `$page->title`); liste dentro il ViewModel come model, Item (`fromModel()`), oggetti in linea o mappe semplici; blocchi complessi e riusabili (form di prenotazione, filtri con molti parametri, registrazione) in `ViewModels/Shared/`; il controller tiene 404, sessione, validazione e Meta. Quando conviene e quando no. Attivala quando il controller costruisce l'array della vista o lo stai per scrivere: «il controller è pieno di array», «prepara i dati per la vista», «stessa vista in create ed edit», «?? null nella vista», «form precompilato», «filtri», «form di prenotazione», «ViewModel», «sposta questa logica fuori dal controller», o quando check-view-models dà WARN.
---

# ViewModel

**Regola d'oro:** un ViewModel per controller, un metodo per vista che restituisce un oggetto, la Blade lo legge come `$page->x`; i blocchi complessi e riusabili hanno la loro classe in `Shared/`.

Percorsi relativi alla radice del plugin (`../../` da questa skill). La regola completa, con gli esempi: `rules/view-models.md`.

## Passi

1. **Decidi se serve** (tabella «Quando sì, quando no» di `rules/view-models.md`):
   - dati da cercare o preparare (query, formattazione, fallback, liste), la stessa vista resa da più action, o più di 5 chiavi o closure nell'array di `return view()` → metodo nel ViewModel del controller;
   - fino a 5 valori già pronti → resta nel controller (anche se il controller ha già un ViewModel per altre viste);
   - dato di più controller → view composer (skill `front-shared-data`) o blocco di `Shared/`; logica di un componente → class based component (skill `front-views`); dato del record valido ovunque → accessor del model.
2. **Nome e posto dal controller**: `Controllers/<Entità>Controller.php` → `private/front/Main/ViewModels/<Entità>ViewModel.php`, namespace `Front\Main\ViewModels`. Se esiste già, aggiungi il metodo lì.
3. **Copia il template** `templates/view-models/ViewModel.php.stub`, rinomina la classe, tieni solo i metodi delle viste che ne hanno bisogno.
4. **Un metodo pubblico per vista**, con il nome dell'action (`index()`, `show()`, `form()` per create + edit) e argomenti tipizzati (model già trovati, utente, filtri, bozza della sessione; mai la `Request`, mai `array $params`). Restituisce `(object) [...]` con **tutto ciò che la Blade legge**, con il tipo nel docblock: `@return object{product: Product, title: string, ...}`. Un gruppo di campi collegati è a sua volta `(object) [...]` tipizzato `object{...}`. Dati d'ingresso composti (ricerca, bozza) entrano come `array` con `@param array{...}`.
5. **Sposta dal controller al metodo** ciò che prepara i dati: query (con `->with()`), formattazione, fallback, traduzioni, URL per la vista. Ciò che più viste condividono va in un metodo privato.
6. **Liste**, dentro l'array: la vista legge solo campi del model → la collezione di model; ogni elemento va preparato → un **Item** in `Shared/` da `templates/view-models/Item.php.stub` (`final`, `public readonly`, `fromModel()`) **solo se passa il freno** (sotto); pochi campi con un nome, senza riuso né logica → `(object) [...]` in linea tipizzato, `list<object{...}>`; mappa semplice, anche di valori già formattati → `array<string, string>`; model più uno o due dati calcolati → collezione + mappa `id → valore`. Mai array con forma (`[['name' => ..., 'price' => ...]]`).
7. **Blocchi di `Shared/`**: un blocco con identità propria (form di prenotazione con i suoi default e opzioni, filtri con molti parametri, registrazione, riepilogo prezzi) è una classe in `ViewModels/Shared/`, namespace `Front\Main\ViewModels\Shared`, con la forma dell'Item e un costruttore con nome (`for(...)`); può leggere le sue opzioni dal database, non scrive. La Blade la passa intera al componente (`:form="$page->bookingForm"`), senza `?? null`. Scrivila per riusarla: prima di crearne una, cerca in `Shared/` se esiste già.
   - **Il freno** (`rules/view-models.md`, «Quando una classe a parte»): file a parte solo se si riusa (componente, 2+ ViewModel, controller o endpoint) o ha logica vera su 3+ campi; altrimenti oggetto in linea, mappa o proprietà dell'oggetto della vista.
   - **Freno contro la classe gigante**: quando il metodo di una vista cresce per un blocco con logica sua, quel blocco passa a `Shared/`.
8. **Il controller** resta con: trovare il record, 404 e redirect, policy, validazione, sessione (la legge e passa i valori al metodo), `Meta::set` e alternates (skill `front-meta`, `front-alternates`, leggendo da `$page` se servono valori del ViewModel), poi `$page = $vm->show(...)` e `return view('pages.<entità>.<vista>', ['page' => $page])`. Il ViewModel arriva per injection nell'action o con `new`.
9. **La vista** legge `$page->x` al posto delle variabili sciolte (`$title` → `$page->title`); togli i `?? null` per dati che ora arrivano sempre.
10. **Test**: `private/tests/Feature/ViewModels/<Entità>ViewModelTest.php`, uno o più casi per metodo, con model di prova: proprietà del docblock, default (ospite, bozza vuota), formattazione e fallback.
11. **Verifica**: `bash scripts/check-view-models.sh <root>` (o `check-all.sh`): nessun FAIL, e i WARN sui controller toccati e sulle classi di `Shared/` spariti.

## No

- Niente `request()`, `session()`, `auth()`, `old()`, `Meta::` né scritture sul database nel ViewModel, negli Item o nei blocchi (FAIL).
- Niente un ViewModel per vista, niente metodo pubblico `: object` senza `@return object{...}`, metodo di vista che restituisce `array` o `view('pages…', $vm->metodo())` senza `['page' => …]` (WARN).
- Niente `handle(array $params)` che riempie proprietà pubbliche: argomenti tipizzati e l'array restituito.
- Niente HTML nel ViewModel, niente array con forma per liste e gruppi, niente variabili sciolte accanto a `$page`, niente ViewModel che serve controller diversi.
