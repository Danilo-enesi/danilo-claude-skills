---
name: commit-to-main
author: Danilo-enesi
description: Come creare commit Git in questo flusso di lavoro: diretti sul branch corrente, in italiano, uno per cambiamento completo, con o senza ticket Jira. Attivala quando senti «fai il commit», «committa queste modifiche», «crea i commit», «salva il lavoro su git», o quando un task di codice va concluso con un commit. Restituisce SEMPRE una tabella file→motivo. Non fa push, branch né PR.
---

# Commit diretti su main

**Regola d'oro:** commit diretti sul branch corrente, uno per cambiamento completo, e tutto ciò che mostra `git status` finisce in un commit (salvo segreti).

I percorsi dei file citati sono relativi a questa cartella.

## Quando

- Usala: per concludere un lavoro con uno o più commit, o su richiesta di commit.
- Non usarla: per push, branch, PR (mai senza richiesta), né per riordinare commit già fatti (`reorder.md`, solo su richiesta).

## Ambito

Tutto ciò che `git status` mostra come modificato/nuovo/eliminato, anche se fatto prima o fuori da questa conversazione. `git status` è la fonte di verità, non la tua memoria della sessione.

## Procedura

1. `git status`. Se compare un file sospetto (`.env`, credenziali, chiavi, token), leggilo prima di stagearlo: se contiene segreti avvisa l'utente, non committarlo e scrivilo in tabella ("escluso, contiene segreti").
2. Raggruppa i file in cambiamenti secondo `grouping.md`. Un file con modifiche di motivi diversi si divide per blocchi (`partial-staging.md`).
3. Per ogni gruppo: `git add <file1> <file2> ...` elencando i file per nome, poi commit.
4. Messaggio **in italiano**: soggetto imperativo sotto i 70 caratteri; corpo solo se dà una motivazione reale (il "perché", non il "cosa"); niente elenco di file. Usa un HEREDOC.
   - Con un ticket Jira (citato nella sessione o letto da Jira) la chiave va all'inizio del soggetto (`ESP-123 Aggiungi ricerca nei select multipli`); più ticket nello stesso commit: tutti (`HMR-89 HMR-94 …`); ticket diversi: ogni commit la sua. Se il progetto prescrive un altro formato, vale quello. Senza ticket non nominare Jira.
   - Se le istruzioni di sistema richiedono una riga di attribuzione (`Co-Authored-By: ...`), aggiungila in fondo a ogni messaggio.
5. Dopo l'ultimo commit controlla che `git status` mostri solo ciò che hai escluso di proposito e `git diff` sia vuoto. Poi fermati: nessun push.

## Regole

Do:
- Più commit in una sola esecuzione, se i cambiamenti sono diversi.
- Un commit nuovo per correggere un commit già pushato.

Don't:
- Creare branch o PR.
- `git add -A` / `git add .`.
- `git push`, `--no-verify`, `--no-gpg-sign`, `push --force` senza richiesta esplicita.
- Messaggi in inglese, prolissi o che elencano i file.

## Formato di output

Sempre questa tabella, mai un semplice «fatto»:

| File | Motivo |
|---|---|
| `path/al/file.ext` | frase breve e concreta sul perché di quel file (non il messaggio di commit) |

Una riga per ogni file toccato in qualsiasi commit di questa esecuzione. Dopo la tabella, una riga che dice che i commit sono solo locali (non pushati).
