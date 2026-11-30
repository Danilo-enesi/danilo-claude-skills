---
name: front-mail
description: Email del Master Laravel Enesi - il design comune è `BaseModulePreset::mail.base` (copia del progetto in `private/master/Foundation/Modules/Base/Views/mail/`: base, header, footer), il contenuto di ogni mail sta in `Views/mail/` del modulo che la spedisce (`private/master/Modules/<Modulo>/Views/mail/`); il front non ha template email, le spedisce soltanto. Accessibilità delle mail. Attivala quando crei o modifichi una email: «template email», «mail di conferma», «blocco della mail», «header/footer della mail», «logo nella mail», «nuovo tipo di blocco email», «email accessibile».
---

# Email

**Regola d'oro:** le email vivono nell'admin: il design comune nel `base` di `BaseModulePreset`, il contenuto nel modulo che spedisce la mail. Il front le spedisce e basta.

Percorsi relativi alla radice del plugin (`../../` da questa skill).

## Passi

1. Apri il design comune, `private/master/Foundation/Modules/Base/Views/mail/` (`base.blade.php`, `partials/header`, `partials/footer`: stili, header, footer), e la cartella `Views/mail/` del modulo che spedisce la mail (`private/master/Modules/<Modulo>/Views/mail/`). Regola: `rules/mail.md`.
2. Modifica nel posto giusto:
   - header, footer, colori, logo, stili → nel `base` del progetto (vale per tutte le mail), mai in `vendor/`;
   - testo e struttura di una mail → la sua vista nel modulo.
3. Mail nuova: `private/master/Modules/<Modulo>/Views/mail/<nome>.blade.php` con `@extends('BaseModulePreset::mail.base')` e `@section('content')`, più `@section('title', $subject)` se il `base` ha `@yield('title')`. Il front la spedisce dal controller (Mailable o Notification).
4. Immagini e loghi delle email in `assets/mail/`.
5. CSS inline e `<style>` sono ammessi solo qui (`rules/no-inline.md`).
6. **Accessibilità** (`rules/mail.md`, sezione Accessibilità): `lang="{{ app()->getLocale() }}"` (e `dir="rtl"` per le lingue RTL), `<title>`, tabelle di layout con `role="presentation"` (quelle di dati con `<caption>` e `<th scope>`), `alt` su ogni immagine, un `<h1>`, bottoni con testo che dice cosa fanno e alti almeno 44px, testo leggibile anche con le immagini bloccate, versione `text/plain` per le mail importanti.
7. Verifica: apri la mail con le immagini spente e controlla che si capisca tutto.

## No
- Niente template email in `private/front/Main/Views/mail/`.
- Niente header, footer o stili ripetuti nella singola mail: stanno nel `base`.
- Niente informazione solo dentro un'immagine, niente tabella di layout senza `role="presentation"`.
