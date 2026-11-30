#!/usr/bin/env bash
# Every front controller method that returns a view sets title, description and canonical (canonical not needed with noindex).
# Usage: check-meta.sh [project-root]
source "$(dirname "$0")/lib.sh" "$@"
C="$ROOT/private/front/Main/Controllers"
if [ ! -d "$C" ]; then
  warn meta "manca $(rel "$C"): nessun controller da controllare"
  done_checks check-meta; exit $?
fi

# Multilingual site = 2+ distinct 'locale' values in the route groups (rules/routes.md)
ROUTES="$ROOT/private/front/Main/Routes/web.php"
LANGS=0
[ -f "$ROUTES" ] && LANGS=$(grep -oE "['\"]locale['\"][[:space:]]*=>[[:space:]]*['\"][A-Za-z-]+" "$ROUTES" | grep -oE "[A-Za-z-]+$" | sort -u | wc -l)

while IFS= read -r file; do
  # One line per method that returns a view: "<line> <name> <title> <description> <canonical> <noindex> <alternates>"
  while read -r line name t d c n a; do
    missing=()
    [ "$t" = 1 ] || missing+=(title)
    [ "$d" = 1 ] || missing+=(description)
    [ "$c" = 1 ] || [ "$n" = 1 ] || missing+=(canonical)
    if [ ${#missing[@]} -eq 0 ]; then
      ok meta "$(rel "$file"):$line $name()"
    else
      fail meta "$(rel "$file"):$line $name(): manca Meta::set per ${missing[*]}"
    fi
    if [ "$LANGS" -ge 2 ] && [ "$n" != 1 ] && [ "$a" != 1 ]; then
      fail alternates "$(rel "$file"):$line $name(): sito multilingua senza \$this->setAlternates(...)"
    fi
  # Meta::set calls made by a helper of the same class ($this->setPageMeta(...), self::/static::) count for the caller.
  # shortcut: a helper that sets robots noindex only under a condition counts as always noindex; helpers in traits or
  # parent classes are not followed (the agent reads those).
  done < <(awk '
    /function[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*\(/ {
      match($0, /function[ \t]+[A-Za-z_][A-Za-z0-9_]*/)
      name = substr($0, RSTART, RLENGTH); sub(/function[ \t]+/, "", name)
      order[++nf] = name; start[name] = NR; calls[name] = ""
      next
    }
    name == "" { next }
    /return[ \t]+view\(/                             { f[name, "view"] = 1 }
    /Meta::set\([ \t]*["\x27]title["\x27]/           { f[name, "t"] = 1 }
    /Meta::set\([ \t]*["\x27]description["\x27]/     { f[name, "d"] = 1 }
    /Meta::set\([ \t]*["\x27]canonical["\x27]/       { f[name, "c"] = 1 }
    /Meta::set\([ \t]*["\x27]robots["\x27].*noindex/ { f[name, "n"] = 1 }
    /setAlternates\(/                                { f[name, "a"] = 1 }
    {
      s = $0
      while (match(s, /(\$this->|self::|static::)[A-Za-z_][A-Za-z0-9_]*[ \t]*\(/)) {
        c = substr(s, RSTART, RLENGTH); sub(/^(\$this->|self::|static::)/, "", c); sub(/[ \t]*\($/, "", c)
        calls[name] = calls[name] " " c; s = substr(s, RSTART + RLENGTH)
      }
    }
    END {
      split("t d c n a", keys, " ")
      for (pass = 1; pass <= 3; pass++)          # helpers calling helpers, up to 3 levels
        for (i = 1; i <= nf; i++) {
          m = order[i]; k = split(calls[m], cs, " ")
          for (j = 1; j <= k; j++) if (cs[j] in start) for (x = 1; x <= 5; x++) if (f[cs[j], keys[x]]) f[m, keys[x]] = 1
        }
      for (i = 1; i <= nf; i++) {
        m = order[i]
        if (f[m, "view"]) print start[m], m, f[m, "t"]+0, f[m, "d"]+0, f[m, "c"]+0, f[m, "n"]+0, f[m, "a"]+0
      }
    }
  ' "$file")
done < <(find "$C" -name '*.php')

# Core bug (several laravel-master-core versions): canonical printed as <meta name="canonical">. Fixed when the core
# or the local Meta (private/master/Foundation/Meta.php, the class the core binds as 'Meta') renders it as <link>.
CORE="$ROOT/private/vendor/enesisrl/laravel-master-core/src/Foundation/Meta.php"
LOCAL="$ROOT/private/master/Foundation/Meta.php"
# <link rel="canonical" ...> written out, or built from the name: '<link rel="' . e($name) (any spacing, Pint
# removes it), "<link rel=\"{$name}\"" or sprintf('<link rel="%s"', ...)
LINKED_RE='<link rel=\\?"(canonical|["'"'"'][[:space:]]*\.[[:space:]]*(e|htmlspecialchars|\$)|\{?\$name|%s)'
linked() { [ -f "$1" ] && grep -q 'canonical' "$1" && grep -qE "$LINKED_RE" "$1"; }
if [ ! -f "$CORE" ]; then
  warn meta "manca $(rel "$CORE") (composer install?): impossibile controllare il bug del canonical"
elif linked "$CORE"; then
  ok meta "il core stampa il canonical come <link>"
elif linked "$LOCAL"; then
  ok meta "bug del canonical corretto in $(rel "$LOCAL")"
else
  fail meta "il core stampa il canonical come <meta>: correggilo in $(rel "$LOCAL") (render_property)"
fi

# Core bug (< 13.8.1): canonical/og:url fallback is request()->fullUrl(), query string included. Fixed when the core
# no longer calls fullUrl(), or the local Meta overrides get() with url()->current().
if [ -f "$CORE" ]; then
  if ! grep -q 'fullUrl()' "$CORE"; then
    ok meta "il core usa il canonical di fallback senza query string"
  elif [ -f "$LOCAL" ] && grep -qE 'function[[:space:]]+get[[:space:]]*\(' "$LOCAL" && grep -q 'url()->current()' "$LOCAL"; then
    ok meta "canonical di fallback senza query string corretto in $(rel "$LOCAL")"
  else
    fail meta "il core usa request()->fullUrl() come canonical di fallback (query string inclusa): correggilo in $(rel "$LOCAL") (get)"
  fi
fi

# Alternates (rules/alternates.md): only through the SetsAlternates trait, which drops empty URLs; core or local Meta
# must know the alternate-<lang> keys, or Meta::set returns false silently.
if [ "$LANGS" -ge 2 ]; then
  while IFS= read -r file; do
    warn alternates "$(rel "$file"): Meta::set('alternate-...') fuori dal trait SetsAlternates (salta il controllo sulle URL vuote)"
  done < <(grep -rlE "Meta::set\([[:space:]]*[\"']alternate-" "$C" | grep -v '/Concerns/')
  if grep -q 'alternate-' "$CORE" 2>/dev/null; then
    ok alternates "il core supporta alternate-<lang>"
  elif grep -q 'alternate-' "$LOCAL" 2>/dev/null; then
    ok alternates "alternate-<lang> gestiti in $(rel "$LOCAL")"
  else
    fail alternates "né il core né $(rel "$LOCAL") gestiscono alternate-<lang>: aggiungi l'override di set/render"
  fi
fi

done_checks check-meta
