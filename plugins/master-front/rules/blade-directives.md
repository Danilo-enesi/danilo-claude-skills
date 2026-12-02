# Regola: direttive Blade, non PHP crudo

Nelle Blade usa le direttive del framework. Il PHP crudo è l'ultima scelta.

| Invece di | Usa |
|---|---|
| `<?php if (...): ?>` / `<?php foreach ...` | `@if` / `@foreach` / `@forelse ... @empty` |
| `<?php echo $x; ?>` | `{{ $x }}` (`{!! !!}` solo per HTML fidato) |
| `class="a <?php if ($on) echo 'b'; ?>"` | `@class(['a', 'b' => $on])` |
| `class="a {{ $icon }}"`, `class="a {{ $on ? 'b' : '' }}"` | `@class(['a', $icon])`, `@class(['a', 'b' => $on])` |
| `class="a @error('email') b @enderror"` | `@class(['a', 'b' => $errors->has('email')])` |
| `style` composto a mano | `@style([...])` |
| `selected` / `checked` / `disabled` a mano | `@selected($x)` / `@checked($x)` / `@disabled($x)` |
| `{!! json_encode($x) !!}` | `@json($x)` o `{{ Js::from($x) }}` |
| `<?php if (isset($x)) ?>` / `empty` | `@isset($x)` / `@empty($x)` |
| controllo di ambiente | `@env('local')` / `@production` |
| utente loggato | `@auth` / `@guest` |
| `<?php $x = ...; ?>` | il dato arriva pronto dal controller o dal composer |

## No
- Niente `<?php ?>` nelle Blade (FAIL).
- `@php ... @endphp` solo per una variabile locale banale; logica e query no (WARN).
- Niente classe intera stampata con `{{ }}` dentro `class="..."` (WARN): `@class`. Un prefisso con il valore attaccato (`lang-{{ $iso }}`) va bene.
- Niente `@error` dentro `class="..."` (WARN): si legge male e lascia uno spazio in coda. La classe d'errore va in `@class` con `$errors->has('campo')`; `aria-invalid`, `aria-describedby` e il messaggio restano con `@error` (non c'è una direttiva per gli attributi aria). `$attributes` non serve: esiste solo dentro un componente e contiene ciò che si passa al suo tag, non agli input interni.
  ```blade
  <input id="email" name="email" type="email" @class(['hp-control', 'hp-invalid' => $errors->has('email')])
         @error('email') aria-invalid="true" aria-describedby="email-error" @enderror>
  @error('email') <p id="email-error" class="hp-error">{{ $message }}</p> @enderror
  ```
- Niente `@class` che mappa un valore su più classi (`'x' => $v === 'a', 'y' => $v === 'b'`): la mappa va nella classe del componente (`blade-logic.md`, WARN).

Verifica: `scripts/check-views.sh`
