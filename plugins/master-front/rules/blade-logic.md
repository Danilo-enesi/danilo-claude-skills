# Regola: niente logica complessa nelle Blade

Elaborazione dei dati e logica PHP **complessa** solo nel **controller** o nel suo **ViewModel** (`view-models.md`). La Blade riceve i dati già pronti.

## Sì, nella Blade
- `@if` / `@unless` / `@isset` semplici.
- `@foreach` / `@forelse`, anche con un `@if` dentro.
- Lettura di proprietà e relazioni già caricate: `$tour->translation->title`.
- Formattazione banale di un valore: `{{ $date->format('d/m/Y') }}`.

## No, nella Blade
- Query: `Model::where(...)`, `->get()`, `DB::...` (FAIL).
- Trasformazioni di collezioni: `->map()`, `->filter()`, `->groupBy()`, `->sortBy()`, `collect(...)` (WARN: spostale nel controller).
- Calcoli su più passaggi, `@php` con logica, funzioni definite nella vista.
- Relazioni caricate in lazy-load dentro un `@foreach` (N+1): `->with()` nel controller.

- Campi di un form generati con un `@foreach` su un array di tuple scritto nella vista (`[['email', 'email', 'email', __('...')], ...]`) per due o tre input: si scrivono uno per uno in HTML esplicito, si leggono a colpo d'occhio. Se lo stesso campo si ripete in più viste è un componente (`components-reuse.md`).
- Strutture dati costruite nella vista per passarle a un componente: array letterali con traduzioni, rotte, catene `?->`, cast (WARN).

## Dati per i componenti: una variabile dal controller

Breadcrumb, titolo, immagine, link... che una vista passa a un componente si preparano **nel controller** e arrivano alla vista come variabile. La vista passa solo quella.

```blade
{{-- No: la vista costruisce il breadcrumb, nessuno controlla che i pezzi esistano --}}
<x-page-title :breadcrumb="[__('front::brands.title') => Front::route('brands'), (string) $brand->translation?->description => null]" />

{{-- Sì --}}
<x-page-title :title="$title" :breadcrumb="$breadcrumb" />
```

```php
// Controller: qui si valida. Senza traduzione nella lingua corrente il record non si mostra (o usa un fallback deciso, mai una stringa vuota).
$name = $brand->translation?->description;
abort_if(blank($name), 404);

$breadcrumb = [
    __('front::brands.title') => Front::route('brands'),
    $name                     => null,                        // ultima voce: pagina corrente, senza link
];

return view('pages.brands.show', [
    'brand'      => $brand,
    'title'      => $name,
    'breadcrumb' => $breadcrumb,
]);
```

Quando i dati della pagina sono tanti (più di 5 chiavi, liste da preparare, la stessa vista in più action) non si accumulano nel controller: vanno nel ViewModel del controller, un metodo per vista (`view-models.md`).

Perché: la vista si legge senza decifrare PHP, e il controller è l'unico posto dove un valore mancante diventa una decisione (404, fallback, redirect) invece di un `(string) null` che stampa una voce vuota. Lo stesso array serve anche ai dati strutturati (`BreadcrumbList`) senza ricostruirlo.

Se più action costruiscono lo stesso breadcrumb, un metodo privato del controller (o del model, se dipende solo dal record) lo prepara una volta.

Prova: se per capire la Blade devi leggere PHP per più di una riga, quella riga va nel controller.

## Componenti con logica: la classe prepara, la Blade disegna

Un componente che deve **scartare dati vuoti, trasformare un valore in un'icona o in una classe, o preparare etichette tradotte** è un class based component (`components-reuse.md`): la classe costruisce una lista già pronta da stampare, la Blade fa un `@foreach` con output semplice.

```blade
{{-- No: la mappa rete → icona è nella vista, dentro @class --}}
<a href="{{ $url }}" aria-label="{{ __('front::layout.social_'.$network) }}">
  <i @class(['fa-brands', 'fa-facebook' => $network === 'facebook', 'fa-youtube' => $network === 'youtube', 'fa-instagram' => $network === 'instagram']) aria-hidden="true"></i>
</a>
```

```php
// private/front/Main/Components/Layout/Social.php — registrato con Blade::component('layout.social', Social::class)
namespace Front\Main\Components\Layout;

use Illuminate\View\Component;

class Social extends Component
{
    private const ICONS = ['facebook' => 'fa-facebook', 'instagram' => 'fa-instagram', 'youtube' => 'fa-youtube'];

    public array $links = [];

    public function __construct(array $urls = [])   // ['facebook' => 'https://...', ...]
    {
        foreach ($urls as $network => $url) {
            if (blank($url) || ! isset(self::ICONS[$network])) {
                continue;                             // rete senza URL o sconosciuta: niente link vuoto
            }
            $this->links[] = [
                'url'   => $url,
                'label' => __('front::layout.social_'.$network),
                'icon'  => self::ICONS[$network],
            ];
        }
    }

    public function render()
    {
        return view('components.layout.social');
    }
}
```

```blade
{{-- components/layout/social.blade.php --}}
@foreach ($links as $link)
  <a href="{{ $link['url'] }}" aria-label="{{ $link['label'] }}" target="_blank" rel="noopener noreferrer">
    <i @class(['fa-brands', $link['icon']]) aria-hidden="true"></i>
  </a>
@endforeach
```

- Niente catene di condizioni dentro `@class` né mappe chiave → classe nella vista: la mappa è una costante della classe.
- `@class` resta per una o due classi accese da un booleano (`'active' => $active`) o per una classe già pronta (`$link['icon']`).
- Passando un componente da anonimo a class based con lo stesso nome, **`php artisan view:clear`**: le viste compilate chiamano ancora l'anonimo e la pagina va in 500 (`Undefined variable $links`).

Verifica: `scripts/check-views.sh` trova query, pipeline di collezioni, array letterali nelle props e `@class` con due o più confronti o più lungo di 120 caratteri (WARN); il resto (logica nascosta in una riga lunga, dati non validati) lo verifica l'agente rileggendo vista e controller.
