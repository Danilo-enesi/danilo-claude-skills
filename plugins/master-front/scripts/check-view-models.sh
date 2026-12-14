#!/usr/bin/env bash
# The data of the page views of a controller lives in its ViewModel, one method per view returning one object read as
# $page->x (rules/view-models.md):
# controllers don't build big or logic-filled arrays for pages/ views, ViewModels don't touch the request, the session,
# Meta or the database writes.
# Usage: check-view-models.sh [project-root]
source "$(dirname "$0")/lib.sh" "$@"
C="$ROOT/private/front/Main/Controllers"
VM="$ROOT/private/front/Main/ViewModels"
MAX_KEYS=5

# Controllers: one line per view('pages.…', [ … ]) call: "<line>\t<view>\t<top-level keys>\t<logic 0|1>\t<method>"
if [ -d "$C" ]; then
  seen=$(mktemp)
  while IFS= read -r file; do
    while IFS=$'\t' read -r line name keys logic method; do
      [ -n "$line" ] || continue
      printf '%s\t%s\t%s\t%s\n' "$name" "$(rel "$file"):$method" "$keys" "$(rel "$file"):$line" >> "$seen"
      why=()
      [ "$keys" -gt "$MAX_KEYS" ] && why+=("$keys chiavi")
      [ "$logic" = 1 ] && why+=("closure/->map()/array_filter() nell'array")
      if [ ${#why[@]} -gt 0 ]; then
        warn view-models "$(rel "$file"):$line view('$name') con $(IFS='|'; echo "${why[*]}" | sed 's/|/, /g'): i dati della vista vanno in un metodo del ViewModel del controller"
      fi
    # shortcut: strings are skipped, comments are not; a quote inside a PHP comment can skew the count of that call
    done < <(perl -0777 -ne '
      my $s = $_;
      while ($s =~ /\bview\(\s*([\x27"])(pages\.[^\x27"]+)\1\s*,\s*\[/g) {
        my ($name, $start, $open) = ($2, $-[0], pos($s) - 1);
        my ($depth, $i, $keys, $q) = (0, $open, 0, "");
        for (; $i < length $s; $i++) {
          my $c = substr($s, $i, 1);
          if ($q) { if ($c eq "\\") { $i++; next } $q = "" if $c eq $q; next }
          if ($c eq "\x27" || $c eq "\"") { $q = $c; next }
          if ($c =~ /[\[\(\{]/) { $depth++; next }
          if ($c =~ /[\]\)\}]/) { $depth--; last if $depth == 0; next }
          $keys++ if $depth == 1 && substr($s, $i, 2) eq "=>";
        }
        my $body = substr($s, $open, $i - $open + 1);
        my $logic = $body =~ /\bfn\s*\(|\bfunction\s*\(|->map\(|->filter\(|array_filter\(|array_map\(/ ? 1 : 0;
        my $line = 1 + (substr($s, 0, $start) =~ tr/\n//);
        my ($method) = substr($s, 0, $start) =~ /.*\bfunction\s+(\w+)/s;
        print "$line\t$name\t$keys\t$logic\t", ($method // "?"), "\n";
        pos($s) = $i;
      }' "$file")
  done < <(find "$C" -name '*.php')

  # The same page view built with an array by two or more actions (create/edit), one of them with 2+ keys: one
  # ViewModel prepares it once. Branches of the same action (error/ok) don't count.
  while IFS= read -r name; do
    where=$(awk -F'\t' -v n="$name" '$1 == n { print $4 }' "$seen" | paste -sd, - | sed 's/,/, /g')
    warn view-models "view('$name') resa con un array da più action ($where): un solo metodo del ViewModel del controller per la vista"
  done < <(awk -F'\t' '{ if (!(($1, $2) in m)) { m[$1, $2] = 1; n[$1]++ } if ($3 > k[$1]) k[$1] = $3 }
                       END { for (v in n) if (n[v] > 1 && k[v] >= 2) print v }' "$seen")
  rm -f "$seen"

  # A ViewModel method passed straight to the view (old shape): the view gets one object, view('pages…', ['page' => $page])
  while IFS=$'\t' read -r file line; do
    [ -n "$line" ] && warn view-models "$(rel "$file"):$line view('pages…') riceve direttamente il risultato di un ViewModel: un solo oggetto, view('pages…', ['page' => \$page]) e la Blade legge \$page->x"
  done < <(find "$C" -name '*.php' | while IFS= read -r file; do
    perl -ne 'print "$ARGV\t$.\n" if /\bview\(\s*[\x27"]pages\.[^\x27"]+[\x27"]\s*,\s*\$\w*(?:vm|ViewModel)\w*->\w+\(/i' "$file"
  done)
fi

# ViewModels, Items and Shared blocks
if [ -d "$VM" ]; then
  while IFS= read -r file; do
    # code only: PHP comments may name what is forbidden
    code=$(perl -0777 -pe 's{/\*.*?\*/}{}gs; s{//[^\n]*}{}g' "$file")
    bad=()
    grep -qE '(^|[^>:$A-Za-z_])(request|session|auth|old)\(' <<< "$code" && bad+=("request()/session()/auth()/old()")
    grep -qE '\bMeta::' <<< "$code" && bad+=("Meta::")
    grep -qE -- '->(save|update|delete|forceDelete|increment|decrement)\(|::(create|insert|updateOrCreate|firstOrCreate)\(' <<< "$code" && bad+=("scritture sul database")
    if [ ${#bad[@]} -gt 0 ]; then
      fail view-models "$(rel "$file"): $(IFS='|'; echo "${bad[*]}" | sed 's/|/, /g') nel ViewModel: i valori della richiesta e il meta li gestisce il controller, il ViewModel non scrive"
    fi

    case "$file" in
      *ViewModel.php)
        # ViewModels/<Entity>ViewModel.php <-> Controllers/<Entity>Controller.php; a subfolder is the old one-per-view layout
        sub="${file#"$VM"/}"; entity="${sub%ViewModel.php}"
        if [[ "$sub" == */* ]]; then
          warn view-models "$(rel "$file"): un ViewModel per vista; uno per controller, ViewModels/<Entità>ViewModel.php con un metodo per vista"
        elif [ -f "$C/${entity}Controller.php" ]; then
          [ ${#bad[@]} -eq 0 ] && ok view-models "$(rel "$file") -> Controllers/${entity}Controller.php"
        else
          warn view-models "$(rel "$file"): manca il suo controller Controllers/${entity}Controller.php (un ViewModel per controller, stesso nome)"
        fi
        # every public method returns one object that documents its properties: @return object{...} (the view reads $page->x)
        while IFS= read -r m; do
          [ -n "$m" ] && warn view-models "$(rel "$file"): $m(): object senza @return object{...} nel docblock (le proprietà sono ciò che la vista legge da \$page)"
        done < <(perl -0777 -ne 'while (/(\/\*\*(?:(?!\*\/).)*\*\/\s*)?public\s+function\s+(\w+)\s*\([^)]*\)\s*:\s*object\b/gs) { my ($doc, $m) = ($1 // "", $2); print "$m\n" unless $doc =~ /\@return\s+object\{/ }' "$file")
        while IFS= read -r m; do
          [ -n "$m" ] && warn view-models "$(rel "$file"): $m(): restituisce array; il metodo di una vista restituisce un object (@return object{...}), la Blade legge \$page->x"
        done < <(perl -0777 -ne 'while (/public\s+function\s+(\w+)\s*\([^)]*\)\s*:\s*array\b/g) { print "$1\n" }' "$file")
        ;;
      *)
        # The brake (rules/view-models.md, «Quando una classe a parte»): an Item or a Shared block has its own file only when it
        # is reused (a controller/endpoint, a Blade or class component, or 2+ ViewModels) or has real logic.
        # shortcut: «real logic» is guessed (3+ properties and a from…() that does more than copy); the agent judges the rest
        class=$(basename "$file" .php)
        users=$(grep -rlw --include='*.php' -- "$class" "$ROOT/private/front/Main" | grep -v "^$file$")
        vms=$(grep -c 'ViewModel\.php$' <<< "$users")
        outside=$(grep -vE '/ViewModels/' <<< "$users" | grep -c .)
        if [ "$outside" -eq 0 ] && [ "$vms" -lt 2 ]; then
          props=$(grep -oE 'public readonly' <<< "$code" | wc -l)
          copy=$(perl -0777 -ne 'while (/static function from\w*\([^)]*\)[^{]*\{(.*?)\n    \}/gs) { my $b = $1; $b =~ s/new (self|static)\(//g; print "1\n" unless $b =~ /[\w>]\s*\(|\?/ }' <<< "$code" | head -1)
          if [ "$props" -le 2 ]; then
            warn view-models "$(rel "$file"): classe di Shared/ usata da un solo ViewModel (o da nessuno), con $props proprietà: una mappa o una chiave dell'array della vista basta"
          elif [ "$copy" = 1 ]; then
            warn view-models "$(rel "$file"): classe di Shared/ usata da un solo ViewModel (o da nessuno), il suo from…() copia soltanto: i dati pronti restano una chiave dell'array della vista"
          fi
        fi
        ;;
    esac
  done < <(find "$VM" -name '*.php')
fi

done_checks check-view-models
