# Regola: ViewModel, i dati di una vista in una classe (skill `front-view-models`)

**Un ViewModel è una classe che prepara e incapsula i dati di cui una vista ha bisogno, perché il controller e la Blade restino puliti.** Niente pacchetti: è una classe PHP del progetto che implementa `Arrayable`.

## Quando sì, quando no

| Situazione | Dove vanno i dati |
|---|---|
| la vista vuole dati da cercare o preparare: query, formattazione, fallback, liste | **ViewModel** |
| la stessa vista è resa da più action (`create` ed `edit` con `pages/<entità>/form`) | **ViewModel**, uno solo per le due |
| l'array di `return view()` supera le **5 chiavi** o contiene closure, `->map()`, `array_filter()` | **ViewModel** |
| fino a 5 valori già pronti (pagina quasi statica, privacy, landing) | il controller, array nel `return view()` |
| un dato che serve a più viste (header, footer, menu) | view composer (`shared-data.md`) |
| la logica di un componente (valore → classe o icona, dati vuoti da scartare) | class based component (`blade-logic.md`, `components-reuse.md`) |
| un dato del record valido in ogni contesto (`$product->name`) | accessor o metodo del model |

## Dove sta e come si chiama

**Uno per vista**, come specchio della vista: dalla vista si trova la classe e viceversa.

| Vista | ViewModel |
|---|---|
| `pages/products/show.blade.php` | `private/front/Main/ViewModels/Products/ShowViewModel.php` |
| `pages/products/form.blade.php` (create + edit) | `ViewModels/Products/FormViewModel.php` |
| `pages/account/forgot-password.blade.php` | `ViewModels/Account/ForgotPasswordViewModel.php` |

- Namespace `Front\Main\ViewModels\<Entità>`; cartella dell'entità in StudlyCase, vista in StudlyCase + `ViewModel`.
- Gli **Item** e le **parti** dell'entità stanno nella stessa cartella: `Products\AccessoryItem`, `Products\QuoteForm`.
- Solo per le viste di `pages/`: i componenti hanno già la loro classe (class based component).

## Com'è fatto

```php
<?php

namespace Front\Main\ViewModels\Products;

use Illuminate\Contracts\Support\Arrayable;
use Illuminate\Support\Collection;

final class ShowViewModel implements Arrayable
{
    public function __construct(
        private readonly Product $product,     // trovato e controllato dal controller (404, attivo, slug)
        private readonly ?User $user,          // valori della richiesta come dati semplici, mai la Request
        private readonly array $draft = [],    // bozza dalla sessione, letta dal controller
    ) {}

    public function title(): string
    {
        return (string) $this->product->translation?->title;
    }

    /** @return Collection<int, Category> model letti dalla vista così come sono */
    public function categories(): Collection
    {
        return Category::query()->with('translation')->orderBy('position')->get();
    }

    /** @return list<AccessoryItem> elementi preparati uno per uno */
    public function accessories(): array
    {
        return $this->product->accessories->map(fn ($row) => AccessoryItem::fromModel($row, $this->product->currency_id))->all();
    }

    /** @return array<string, ?string> testo => url (ultima voce senza link) */
    public function breadcrumb(): array
    {
        return [__('front::products.title') => Front::route('products'), $this->title() => null];
    }

    public function quoteForm(): QuoteForm
    {
        return QuoteForm::for($this->user, $this->draft);
    }

    /** Le variabili della Blade: ogni metodo chiamato una volta sola */
    public function toArray(): array
    {
        return [
            'product'     => $this->product,
            'title'       => $this->title(),
            'categories'  => $this->categories(),
            'accessories' => $this->accessories(),
            'breadcrumb'  => $this->breadcrumb(),
            'quoteForm'   => $this->quoteForm(),
        ];
    }
}
```

- `final class <Vista>ViewModel implements Arrayable` (`Illuminate\Contracts\Support\Arrayable`).
- **Costruttore**: i model già trovati dal controller e i valori della richiesta come dati semplici (utente, ricerca, bozza della sessione, input precedenti). **Mai la `Request`**: così si prova senza HTTP.
- **Un metodo pubblico con tipo di ritorno per ogni variabile della vista**. `toArray()` li chiama una volta ciascuno e restituisce le variabili con i nomi che usa la Blade: Laravel le distribuisce come variabili normali (`$title`, `$accessories`), la Blade non sa che esiste un ViewModel. I valori restano quello che sono (model, collezioni, oggetti): Laravel non li converte.
- **Query ammesse**, ed è il loro posto quando la vista serve a più action: con `->with()` per le relazioni, senza N+1. La Blade non riceve l'oggetto, quindi nessuno richiama un metodo (e la sua query) dalla vista.

## Liste

| La vista… | Il ViewModel restituisce |
|---|---|
| legge solo campi del model (`$category->name`) | la collezione di model |
| vuole ogni elemento preparato (prezzo con valuta, traduzione con fallback, etichetta) | una lista di **Item**, se rispetta il freno (sezione «Quando una classe a parte»); altrimenti una mappa |
| riceve una mappa semplice (breadcrumb, opzioni di una select, etichetta → valore, anche già formattato) | `array<string, string>` |
| legge il model più uno o due dati calcolati (url, attivo) | la collezione di model + una mappa `id → valore` e l'id corrente |
| riceve una lista di testi | `list<string>` |

Un elemento con campi con un nome (`['name' => ..., 'price' => ...]`) non resta un array con forma: è un **Item** se rispetta il freno, altrimenti diventa una mappa o la collezione di model:

```php
final class AccessoryItem
{
    public function __construct(
        public readonly string $name,
        public readonly ?string $price,       // null = gratis: la vista non deve indovinare
        public readonly ?Media $image,
    ) {}

    public static function fromModel(ProductAccessory $row, ?string $currencyId): self
    {
        return new self(
            name: (string) $row->accessory->translation?->description,
            price: (float) $row->price > 0 ? (string) Currencies::format((float) $row->price, $currencyId) : null,
            image: $row->accessory->getFirstMedia('image'),
        );
    }
}
```

- `final`, proprietà `public readonly` con tipo, costruttore con nome `fromModel(...)` (o `from<Cosa>(...)`): la logica di un elemento sta in un posto solo.
- Niente query in un Item: riceve il model con le relazioni già caricate.
- Il fallback (traduzione mancante, prezzo zero) si decide nell'Item: nella vista niente `?? null`.

## Parti

Un blocco con identità propria (il form di richiesta della scheda, un riepilogo prezzi) è una **parte**: stessa forma di un Item (`final`, `public readonly`, costruttore con nome), con i valori di default già messi. Il ViewModel la mette fra le variabili e la Blade la passa intera al componente:

```blade
<x-products.quote-form :form="$quoteForm" />
{{-- nel componente --}}
<input id="last_name" name="last_name" type="text" autocomplete="family-name" value="{{ old('last_name', $form->lastName) }}">
```

Se due pagine mostrano lo stesso blocco, usano la stessa parte.

## Quando una classe a parte (il freno)

Un Item o una parte ha **il suo file solo se** vale almeno una di queste:

1. **si riusa**: la disegna un componente, la usano 2+ ViewModel, o un endpoint (AJAX, mail);
2. **ha logica vera**: formattazione, fallback o calcolo su **3 o più campi**.

Altrimenti resta nel ViewModel:

| Caso | Come resta |
|---|---|
| etichetta → valore (tariffe, specifiche) | mappa `array<string, string>`, calcolata in un metodo del ViewModel |
| dati già pronti che si passano soltanto (dalla sessione, da un altro servizio) | variabile del ViewModel, o proprietà della parte che già li mostra |
| model + uno o due dati calcolati (url, voce corrente) | la collezione di model + una mappa `id → valore` e l'id corrente |

Prima di chiudere conta le classi della cartella dell'entità: ognuna che non è un `*ViewModel` deve passare il freno. Due ViewModel con quattro o cinque classi di supporto ben motivate sono normali; nove sono un segnale.

## Il controller

Resta nel controller:

- trovare il record, 404 e redirect (`controllers.md`), policy e autorizzazioni;
- validazione (FormRequest) e lettura/scrittura della sessione;
- `Meta::set` e gli alternates (`meta.md`, `alternates.md`): se servono valori del ViewModel, li chiede a lui.

```php
public function show(Request $request, string $rewurl_product)
{
    $product = Products::getByRewurlWithProgId($rewurl_product);
    abort_if(!$product?->published, 404);

    $vm = new ShowViewModel($product, $request->user(), (array) $request->session()->get("quote.{$product->id}", []));

    Meta::set('title', $vm->title());
    Meta::set('description', ...);
    Meta::set('canonical', $product->url);

    return view('pages.products.show', $vm);
}
```

Create ed edit con la stessa vista:

```php
public function create() { /* Meta::set... */ return view('pages.products.form', new FormViewModel()); }
public function edit(Product $product) { /* Meta::set... */ return view('pages.products.form', new FormViewModel($product)); }
```

## Test

Un test per ViewModel in `private/tests/Feature/ViewModels/<Entità>/<Vista>ViewModelTest.php`: costruisce il ViewModel con dei model di prova e controlla le chiavi di `toArray()`, i default (bozza vuota, utente ospite) e la formattazione (prezzo, fallback della traduzione).

## No

- Niente `request()`, `session()`, `auth()`, `old()` nel ViewModel, negli Item o nelle parti: i valori della richiesta li passa il controller (FAIL).
- Niente `Meta::` nel ViewModel: il meta lo imposta il controller (FAIL).
- Niente scritture (`save`, `update`, `delete`, `create`...) nel ViewModel: prepara dati, non li cambia (FAIL).
- Niente HTML costruito nel ViewModel: il markup è della Blade.
- Niente array con forma (`[['name' => ..., 'price' => ...], ...]`) per le liste: Item, mappa o collezione di model.
- Niente classi a parte che non passano il freno: un Item da due campi usato una volta è una mappa; un `fromSession($a)` che fa solo `new self($a['x'], $a['y'])` copia dati, non li prepara (WARN).
- Niente ViewModel generico per più viste diverse, né uno per action quando la vista è la stessa.
- Niente oggetto ViewModel passato alla vista come variabile (`['vm' => $vm]`): si passa il ViewModel stesso, `view('...', $vm)`.

Verifica: `scripts/check-view-models.sh` (controller: array di `return view('pages...')` con più di 5 chiavi o con closure/`->map()`/`array_filter()`, stessa vista resa con un array da più action, almeno uno con 2+ chiavi (i rami della stessa action non contano): WARN; ViewModel con `request()`/`session()`/`auth()`/`old()`/`Meta::`/scritture: FAIL; `*ViewModel` senza `Arrayable` o senza la sua vista in `pages/`: WARN; classe di supporto usata in un solo file, senza componente né endpoint, con 2 proprietà o meno o con un `from...()` che copia soltanto: WARN). Il resto (Item invece di array con forma, fallback nell'Item, test) lo controlla l'agente.
