---
name: front-view-models
description: ViewModel del front Master Laravel Enesi - una classe per vista di `pages/` (`private/front/Main/ViewModels/<Entità>/<Vista>ViewModel.php`, `implements Arrayable`, `return view('pages...', $vm)`) che prepara e incapsula i dati della vista; liste come model, Item (`fromModel()`) o mappe semplici; parti come oggetti con i default; il controller tiene 404, sessione, validazione e Meta. Quando conviene e quando no. Attivala quando il controller costruisce l'array della vista o lo stai per scrivere: «il controller è pieno di array», «prepara i dati per la vista», «stessa vista in create ed edit», «?? null nella vista», «form precompilato», «ViewModel», «sposta questa logica fuori dal controller», o quando check-view-models dà WARN.
---

# ViewModel

**Regola d'oro:** un ViewModel è una classe che prepara e incapsula i dati di cui una vista ha bisogno, perché il controller e la Blade restino puliti. Una vista, un ViewModel.

Percorsi relativi alla radice del plugin (`../../` da questa skill). La regola completa, con gli esempi: `rules/view-models.md`.

## Passi

1. **Decidi se serve** (tabella «Quando sì, quando no» di `rules/view-models.md`):
   - dati da cercare o preparare (query, formattazione, fallback, liste), la stessa vista resa da più action, o più di 5 chiavi o closure nell'array di `return view()` → ViewModel;
   - fino a 5 valori già pronti → resta nel controller;
   - dato di più viste → view composer (skill `front-shared-data`); logica di un componente → class based component (skill `front-views`); dato del record valido ovunque → accessor del model.
2. **Nome e posto dalla vista**: `pages/<entità>/<vista>.blade.php` → `private/front/Main/ViewModels/<Entità>/<Vista>ViewModel.php`, namespace `Front\Main\ViewModels\<Entità>` (StudlyCase: `pages/account/forgot-password` → `Account\ForgotPasswordViewModel`). Una vista resa da `create` ed `edit` ha un solo ViewModel.
3. **Copia il template** `templates/view-models/ViewModel.php.stub`, rinomina namespace e classe, tieni solo ciò che la vista usa.
4. **Sposta dal controller al ViewModel** ciò che prepara i dati: query (con `->with()`), formattazione, fallback, traduzioni, URL per la vista. Un metodo pubblico con tipo di ritorno per ogni variabile; `toArray()` li chiama una volta e usa **gli stessi nomi di variabile** che la Blade già usa.
5. **Liste**: la vista legge solo campi del model → la collezione di model; ogni elemento va preparato → un **Item** da `templates/view-models/Item.php.stub` (`final`, `public readonly`, `fromModel()`) **solo se passa il freno** (sotto); mappa semplice, anche di valori già formattati → `array<string, string>`; model più uno o due dati calcolati → collezione + mappa `id → valore`. Mai array con forma (`[['name' => ..., 'price' => ...]]`).
6. **Parti**: un blocco con identità propria (form con i suoi default, riepilogo prezzi) è un oggetto con la forma dell'Item, nella stessa cartella; la Blade lo passa intero al componente (`:form="$quoteForm"`), senza `?? null`. Solo se passa il freno.
   - **Il freno** (`rules/view-models.md`, «Quando una classe a parte»): file a parte solo se si riusa (componente, 2+ ViewModel, endpoint) o ha logica vera su 3+ campi; altrimenti mappa o variabile del ViewModel.
7. **Il controller** resta con: trovare il record, 404 e redirect, policy, validazione, sessione (la legge e passa i valori al costruttore), `Meta::set` e alternates (skill `front-meta`, `front-alternates`), poi `return view('pages.<entità>.<vista>', $vm)`. Mai la `Request` al ViewModel.
8. **La vista** non cambia se i nomi delle variabili restano quelli: controlla solo che nessun `?? null` resti per dati che ora arrivano sempre.
9. **Test**: `private/tests/Feature/ViewModels/<Entità>/<Vista>ViewModelTest.php`, con model di prova: chiavi di `toArray()`, default (ospite, bozza vuota), formattazione e fallback.
10. **Conta le classi** della cartella dell'entità: ognuna che non è un `*ViewModel` deve passare il freno.
11. **Verifica**: `bash scripts/check-view-models.sh <root>` (o `check-all.sh`): nessun FAIL, e i WARN sui controller toccati e sulle classi di supporto spariti.

## No

- Niente `request()`, `session()`, `auth()`, `old()`, `Meta::` né scritture sul database nel ViewModel (FAIL).
- Niente HTML nel ViewModel, niente array con forma per le liste, niente ViewModel generico per più viste.
- Niente `['vm' => $vm]`: si passa il ViewModel stesso, `view('...', $vm)`.
