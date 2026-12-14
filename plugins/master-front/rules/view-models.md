# Regola: ViewModel, i dati delle viste di un controller in una classe (skill `front-view-models`)

**Un ViewModel è una classe che prepara i dati delle viste di un controller, perché il controller e la Blade restino puliti.** Uno per controller, con un metodo per vista che restituisce **un oggetto**: il controller lo passa alla vista come unica variabile `$page` e la Blade legge `$page->title`, `$page->products`. I blocchi complessi e riusabili (form di prenotazione, filtri con molti parametri, registrazione) hanno la loro classe in `ViewModels/Shared/`. Niente pacchetti: classi PHP del progetto.

## Quando sì, quando no

| Situazione | Dove vanno i dati |
|---|---|
| una vista vuole dati da cercare o preparare: query, formattazione, fallback, liste | **il metodo della vista nel ViewModel del controller** |
| la stessa vista è resa da più action (`create` ed `edit` con `pages/<entità>/form`) | **un solo metodo** del ViewModel, chiamato da tutte e due |
| l'array di `return view()` supera le **5 chiavi** o contiene closure, `->map()`, `array_filter()` | **ViewModel** |
| un blocco con logica sua (form con default e opzioni, filtri con molti parametri) o usato da più viste, controller o endpoint | **classe in `ViewModels/Shared/`** |
| fino a 5 valori già pronti (pagina quasi statica, privacy, landing) | il controller, array nel `return view()` (senza `$page`) |
| un dato che serve a più viste di controller diversi (header, footer, menu) | view composer (`shared-data.md`) |
| la logica di un componente (valore → classe o icona, dati vuoti da scartare) | class based component (`blade-logic.md`, `components-reuse.md`) |
| un dato del record valido in ogni contesto (`$product->name`) | accessor o metodo del model |

Le action semplici di un controller che ha un ViewModel restano con il loro array nel controller: il ViewModel ha solo i metodi delle viste che ne hanno bisogno. Le viste con ViewModel ricevono sempre `$page`; le altre, le loro variabili.

## Dove sta e come si chiama

**Uno per controller**, come specchio del controller:

| Controller | ViewModel |
|---|---|
| `Controllers/ProductsController.php` | `private/front/Main/ViewModels/ProductsViewModel.php` |
| `Controllers/AccountController.php` | `ViewModels/AccountViewModel.php` |
| blocco riusabile (form di prenotazione, filtri, registrazione) | `ViewModels/Shared/BookingForm.php`, `Shared/ProductFilters.php` |
| elemento di una lista (Item) | `ViewModels/Shared/AccessoryItem.php` |

- Namespace `Front\Main\ViewModels` (ViewModel) e `Front\Main\ViewModels\Shared` (Item e blocchi).
- Un **metodo per vista**, con il nome dell'action (`index()`, `show()`, `form()` per create + edit).
- Solo per le viste di `pages/`: i componenti hanno già la loro classe (class based component).

## Com'è fatto

```php
<?php

namespace Front\Main\ViewModels;

use Front\Main\ViewModels\Shared\AccessoryItem;
use Front\Main\ViewModels\Shared\ProductFilters;
use Front\Main\ViewModels\Shared\QuoteForm;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Collection;

final class ProductsViewModel
{
    /**
     * @return object{products: LengthAwarePaginator<Product>, categories: Collection<int, Category>, brands: list<object{brand: Brand, href: string, current: bool}>, filters: ProductFilters}
     */
    public function index(ProductFilters $filters, ?Brand $current): object
    {
        return (object) [
            'products'   => Product::query()->with('translation')->filter($filters)->paginate(12),
            'categories' => $this->categories(),
            'brands'     => Brand::query()->with('translation')->orderBy('position')->get()
                ->map(fn (Brand $brand) => (object) ['brand' => $brand, 'href' => $brand->url, 'current' => $brand->is($current)])->all(),
            'filters'    => $filters,
        ];
    }

    /**
     * @return object{product: Product, title: string, categories: Collection<int, Category>, accessories: list<AccessoryItem>, breadcrumb: array<string, ?string>, quoteForm: QuoteForm}
     */
    public function show(Product $product, ?User $user, array $draft = []): object
    {
        $title = (string) $product->translation?->title;

        return (object) [
            'product'     => $product,
            'title'       => $title,
            'categories'  => $this->categories(),
            'accessories' => $product->accessories->map(fn ($row) => AccessoryItem::fromModel($row, $product->currency_id))->all(),
            'breadcrumb'  => [__('front::products.title') => Front::route('products'), $title => null],
            'quoteForm'   => QuoteForm::for($user, $draft),
        ];
    }

    /** Usato da più viste: il guadagno di un ViewModel per controller */
    private function categories(): Collection
    {
        return Category::query()->with('translation')->orderBy('position')->get();
    }
}
```

La Blade legge l'oggetto, non variabili sciolte:

```blade
<x-page-title :title="$page->title" :breadcrumb="$page->breadcrumb" />
@foreach($page->accessories as $accessory)
    <li>{{ $accessory->name }}@if($accessory->price) · {{ $accessory->price }}@endif</li>
@endforeach
<x-products.quote-form :form="$page->quoteForm" />
```

- `final class <Entità>ViewModel`, senza `Arrayable`: ogni metodo restituisce un `object`, costruito con `(object) [...]`.
- **Un metodo pubblico per vista**, con argomenti tipizzati: i model già trovati dal controller e i valori della richiesta come dati semplici (utente, filtri, bozza della sessione). **Mai la `Request`**: così si prova senza HTTP.
- **Il tipo dell'oggetto nel docblock**: `@return object{chiave: Tipo, ...}` con tutte le proprietà. L'IDE completa `$page->title` e PHPStan controlla le proprietà, senza una classe per vista. Dentro, gli oggetti restano quello che sono (model, collezioni, Item, blocchi di `Shared/`, gruppi anonimi).
- **Un gruppo di campi collegati** della vista (riepilogo della ricerca, stima, un elemento di lista con pochi campi) è a sua volta `(object) [...]` tipizzato `object{...}` nel docblock: la Blade lo legge come `$page->searchSummary->pickup`. Se serve in più metodi, lo costruisce un metodo privato.
- **Dati d'ingresso composti** (ricerca, bozza della sessione) entrano come `array` documentato con `@param array{...}`, già letti dal controller.
- Le proprietà sono **tutto ciò che la Blade legge**, sotto `$page`: niente variabili sciolte accanto. Nomi in camelCase, stessi in docblock e in vista.
- Ciò che più viste dello stesso controller condividono (categorie, breadcrumb di base, opzioni) sta in **metodi privati**.
- **Query ammesse**, con `->with()` per le relazioni, senza N+1. Ogni metodo carica solo ciò che la sua vista usa.
- **Freno contro la classe gigante**: un blocco con logica sua (più campi con default, opzioni da cercare, calcoli) non cresce dentro il metodo della vista; diventa una classe di `Shared/`.

## Liste

Le liste stanno dentro il ViewModel, come proprietà dell'oggetto della vista:

| La vista… | Il ViewModel restituisce |
|---|---|
| legge solo campi del model (`$category->name`) | la collezione di model |
| vuole ogni elemento preparato (prezzo con valuta, traduzione con fallback, etichetta) | una lista di **Item**, se rispetta il freno (sezione «Quando una classe a parte»); altrimenti oggetti in linea o una mappa |
| riceve una mappa semplice (breadcrumb, opzioni di una select, etichetta → valore, anche già formattato) | `array<string, string>` |
| ogni elemento ha pochi campi con un nome (marca + link + corrente), senza riuso né logica vera | `list<object{...}>`: `(object) [...]` in linea, tipizzato nel docblock |
| legge il model più uno o due dati calcolati (url, attivo) | la collezione di model + una mappa `id → valore` e l'id corrente |
| riceve una lista di testi | `list<string>` |

Un elemento con campi con un nome non resta un array con forma (`['name' => ..., 'price' => ...]`): è un **Item** se rispetta il freno, altrimenti un `(object) [...]` in linea, una mappa o la collezione di model:

```php
namespace Front\Main\ViewModels\Shared;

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

## Blocchi di `Shared/` (form, filtri, riepiloghi)

Un blocco con identità propria (il form di prenotazione, i filtri di una ricerca con molti parametri, la registrazione, un riepilogo prezzi) è una classe di `Shared/`: `final`, proprietà `public readonly`, costruttore con nome (`for(...)`, `from<Cosa>(...)`), con i valori di default già messi. Può leggere dal database le sue opzioni (sedi, marche, fasce orarie) con `->with()`; non scrive. Si scrive per essere riusato: la stessa classe serve a ogni vista, controller o endpoint (AJAX, mail) che mostra quel blocco.

Il ViewModel la mette fra le proprietà e la Blade la passa intera al componente:

```blade
<x-products.quote-form :form="$page->quoteForm" />
{{-- nel componente --}}
<input id="last_name" name="last_name" type="text" autocomplete="family-name" value="{{ old('last_name', $form->lastName) }}">
```

## Quando una classe a parte (il freno)

Un Item o un blocco di `Shared/` ha **il suo file solo se** vale almeno una di queste:

1. **si riusa**: la disegna un componente, la usano 2+ ViewModel, o un controller / endpoint (AJAX, mail);
2. **ha logica vera**: formattazione, fallback o calcolo su **3 o più campi**, o opzioni da cercare.

Altrimenti resta nel ViewModel:

| Caso | Come resta |
|---|---|
| etichetta → valore (tariffe, specifiche) | mappa `array<string, string>`, calcolata nel metodo della vista o in un metodo privato |
| gruppo di 2-4 campi collegati usato da una sola vista | `(object) [...]` in linea, tipizzato `object{...}` |
| dati già pronti che si passano soltanto (dalla sessione, da un altro servizio) | proprietà dell'oggetto della vista, o proprietà del blocco che già li mostra |
| model + uno o due dati calcolati (url, voce corrente) | la collezione di model + una mappa `id → valore` e l'id corrente |

Prima di chiudere conta le classi di `Shared/`: ognuna deve passare il freno.

## Il controller

Resta nel controller:

- trovare il record, 404 e redirect (`controllers.md`), policy e autorizzazioni;
- validazione (FormRequest) e lettura/scrittura della sessione;
- `Meta::set` e gli alternates (`meta.md`, `alternates.md`): se servono valori del ViewModel, li legge da `$page`.

```php
public function show(Request $request, ProductsViewModel $vm, string $rewurl_product)
{
    $product = Products::getByRewurlWithProgId($rewurl_product);
    abort_if(!$product?->published, 404);

    $page = $vm->show($product, $request->user(), (array) $request->session()->get("quote.{$product->id}", []));

    Meta::set('title', $page->title);
    Meta::set('description', ...);
    Meta::set('canonical', $product->url);

    return view('pages.products.show', ['page' => $page]);
}
```

Create ed edit con la stessa vista:

```php
public function create(ProductsViewModel $vm) { /* Meta::set... */ return view('pages.products.form', ['page' => $vm->form()]); }
public function edit(ProductsViewModel $vm, Product $product) { /* Meta::set... */ return view('pages.products.form', ['page' => $vm->form($product)]); }
```

## Test

Un test per ViewModel in `private/tests/Feature/ViewModels/<Entità>ViewModelTest.php`, uno o più casi per metodo: chiama il metodo con dei model di prova e controlla le proprietà dell'oggetto (quelle del docblock), i default (bozza vuota, utente ospite) e la formattazione (prezzo, fallback della traduzione). I blocchi di `Shared/` con logica hanno il loro test in `ViewModels/Shared/`.

## No

- Niente `request()`, `session()`, `auth()`, `old()` nel ViewModel, negli Item o nei blocchi di `Shared/`: i valori della richiesta li passa il controller (FAIL).
- Niente `Meta::` nel ViewModel: il meta lo imposta il controller (FAIL).
- Niente scritture (`save`, `update`, `delete`, `create`...) nel ViewModel: prepara dati, non li cambia (FAIL).
- Niente HTML costruito nel ViewModel: il markup è della Blade.
- Niente un ViewModel per vista (`ViewModels/<Entità>/<Vista>ViewModel.php`): uno per controller, un metodo per vista (WARN).
- Niente metodo pubblico che restituisce `object` senza `@return object{...}` nel docblock (WARN).
- Niente parametro `array $params` generico, né metodo `handle()` che riempie proprietà: argomenti tipizzati e l'array restituito.
- Niente array con forma (`[['name' => ..., 'price' => ...], ...]`) per gruppi ed elementi di lista: Item, `(object) [...]` in linea tipizzato, mappa o collezione di model.
- Niente metodo di vista che restituisce `array` né variabili sciolte accanto a `$page`: un solo oggetto, `view('pages...', ['page' => $page])` (WARN).
- Niente classi a parte che non passano il freno: un Item da due campi usato una volta è una mappa o un oggetto in linea; un `fromSession($a)` che fa solo `new self($a['x'], $a['y'])` copia dati, non li prepara (WARN).
- Niente un ViewModel che serve viste di controller diversi: ciò che si condivide fra controller è un blocco di `Shared/` o un view composer.

Verifica: `scripts/check-view-models.sh` (controller: array di `return view('pages...')` con più di 5 chiavi o con closure/`->map()`/`array_filter()`, stessa vista resa con un array da più action, almeno uno con 2+ chiavi (i rami della stessa action non contano): WARN; ViewModel, Item o blocco con `request()`/`session()`/`auth()`/`old()`/`Meta::`/scritture: FAIL; `*ViewModel` in una sottocartella (uno per vista) o senza il suo controller, metodo pubblico `: object` senza `@return object{` o che restituisce `: array`, `view('pages…', $vm->metodo())` senza `['page' => …]`: WARN; classe di `Shared/` usata in un solo file, senza componente né endpoint, con 2 proprietà o meno o con un `from...()` che copia soltanto: WARN). Il resto (Item invece di array con forma, fallback nell'Item, freno contro la classe gigante, test) lo controlla l'agente.
