# Regola: le email vivono nell'admin, non nel front

Nel Master le email non sono viste del front. Il design comune e il contenuto di ogni mail stanno nei moduli dell'admin (`private/master/`); il front si limita a **spedirle** (un controller chiama un Mailable o una Notification). Lo scaffolding del front del core non ha una cartella `mail/`.

## Dove sta cosa

| Cosa | Dove |
|---|---|
| design comune: `<head>` con gli stili, header, footer, logo | `private/master/Foundation/Modules/Base/Views/mail/` (`base.blade.php`, `partials/header.blade.php`, `partials/footer.blade.php`): la copia del progetto, che il core registra come namespace `BaseModulePreset` (`MasterServiceProvider`: `base_path('master/Foundation/Modules/Base/Views')`) → `BaseModulePreset::mail.base` |
| contenuto di una mail | `Views/mail/` del modulo che la spedisce: `private/master/Modules/<Modulo>/Views/mail/<nome>.blade.php` (es. `Users/Views/mail/otp.blade.php`, `NotificationTemplates/Views/mail/layout.blade.php` + `blocks/`) |
| immagini e loghi delle mail | `assets/mail/` |
| invio dal sito | controller del front → `Mail::to(...)->send(new ...)` o `$user->notify(...)` |

## Una mail nuova

```blade
{{-- private/master/Modules/<Modulo>/Views/mail/<nome>.blade.php --}}
@extends('BaseModulePreset::mail.base')

@section('title', $subject) {{-- solo se il base ha @yield('title') --}}

@section('content')
    <h1>...</h1>
    ...
@endsection
```

- Header, footer, colori, logo si cambiano **una volta** nel `base` del progetto e valgono per tutte le mail. Una mail non ridefinisce header o footer.
- Blocchi di contenuto ripetuti (titolo, testo, bottone): un file per tipo nella cartella `mail/blocks/` del modulo, inclusi dalla mail, con le classi negli stili del `base`.
- Ogni blocco è una riga `<tr><td>` della tabella da 600px del `base`.

## Sì
- CSS inline e `<style>` nel `<head>` del `base`: i client email ignorano i file `.css` (eccezione di `no-inline.md`).
- Layout a tabelle, larghezza 600px, regole mobile in `@media only screen and (max-width: 480px)`.

## Accessibilità della mail

Vale per il `base` e per ogni mail dei moduli. Molti lettori di email leggono la mail ad alta voce, e molti client bloccano le immagini: la mail deve reggersi sul testo.

- **`<html lang="{{ app()->getLocale() }}">`**, non `Websites::currentLanguage()` come nel layout del sito: una mail spedita da una coda o da un comando non ha la richiesta da cui `Websites::current()` ricava il website, e il `lang` uscirebbe vuoto; il locale del Mailable (`->locale($user->lang)`) invece vale anche lì. Il `base` delle mail del core ha `lang="it"` fisso: nella copia del progetto (`private/master/Foundation/Modules/Base/Views/mail/base.blade.php`) va sostituito. Per le lingue RTL anche `dir="rtl"` (con le proprietà fisiche girate a mano: nei client email il CSS logico non funziona, `lang-rtl.md`). `<title>` con l'oggetto della mail.
- **Tabelle di impaginazione con `role="presentation"`** (`<table role="presentation" cellpadding="0" cellspacing="0" border="0">`): senza, il lettore di schermo annuncia righe e colonne di ogni tabella. Solo una tabella con dati veri (riepilogo d'ordine) resta senza `role` e ha `<caption>` e le sue `<th scope="col">` (`html-markup.md`, Tabelle di dati).
- **`alt` su ogni immagine**: logo = nome del marchio, immagine che porta informazione = il testo che contiene, decorativa = `alt=""`. Mai un'informazione (codice sconto, data, istruzioni) solo dentro un'immagine.
- **Titoli veri** (`<h1>` per il titolo della mail, poi `<h2>`), non `<td>` con il testo grande.
- **Bottoni come link** con testo che dice dove portano («Conferma l'indirizzo email», non «Clicca qui»), area cliccabile almeno 44px di altezza, contrasto AA fra testo e sfondo del bottone (`design-md.md`).
- Testo di almeno 14px (16px per il corpo), `line-height` 1.5, allineato a sinistra (non giustificato); larghezza che regge lo zoom (tabella `width="100%"` con `max-width: 600px`).
- **Versione testo** (`text/plain`) accanto all'HTML quando la mail è importante (conferme, password): in Laravel `->text('mail.<nome>-text')` o il `text` del Mailable.
- Link con l'URL completo nel testo solo per i link di emergenza («Se il bottone non funziona, copia questo indirizzo: ...»).

## No
- Niente template email in `private/front/Main/Views/mail/`: le mail vivono nei moduli dell'admin. Un progetto che le ha lì le sposta nel modulo che le spedisce.
- Niente header, footer o stili ripetuti nella singola mail: stanno nel `base`.
- Niente modifiche a `vendor/enesisrl/laravel-master-core/.../mail/`: si perdono all'aggiornamento. Si modifica la copia in `private/master/Foundation/Modules/Base/Views/mail/`.
- Niente asset dell'utente fuori da `assets/mail/` (immagini, loghi delle email).

Verifica: l'agente apre la mail (anteprima del Mailable o Mailpit) e controlla: immagini spente, si capisce tutto; tabelle di layout con `role="presentation"`; `alt` su ogni `<img>`; un `<h1>`; bottoni con testo chiaro. `scripts/check-views.sh` segnala (WARN) i template email rimasti in `Views/mail/` del front.
