#!/usr/bin/env bash
# sanitize.sh: normalize and redact text before anyone else sees it.
#
# Usage:
#   sanitize.sh < raw.txt > clean.txt     filter mode: read stdin, write sanitized text to stdout
#   sanitize.sh --check FILE              list the lines of FILE that the filter would still
#                                         change and exit 1; exit 0 if there are none
#   sanitize.sh --selftest                try the rules on made-up examples; exit 0 on pass
#
# Every capture script must run --check on its own output as a final step and delete the
# file (and report) if the check fails. When in doubt, this script redacts.
#
# Deliberately does NOT read the hostname, the user name, or any machine identifier. From the
# environment it only uses $HOME, to replace it.

set -u
export LC_ALL=C

readonly REDACT='[REDACTED]'

# Anything that matches one of these is redacted. Each entry is an ERE. They run in this order:
# the IPv6 rules are rough and come last, so that they don't take a bite out of something else.
PATTERNS=(
  '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'   # email addresses
  '76561[0-9]{12}'                                   # SteamID64
  '\[?U:[0-9]:[0-9]+\]?'                             # SteamID3
  'STEAM_[0-9]:[0-9]:[0-9]+'                         # the older SteamID format
  '/(home|[Uu]sers)/[^/[:space:]]+'                  # home directories
  '\\+(home|[Uu]sers)\\+[^\\/]+'                     # home directories in Windows form
  'sk-[A-Za-z0-9_-]{8,}'                             # API key shape
  'ghp_[A-Za-z0-9]{20,}'                             # GitHub token shape
  'AKIA[0-9A-Z]{16}'                                 # AWS access key shape
  '([0-9]{1,3}\.){3}[0-9]{1,3}'                      # IPv4 literals
  '([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}'            # MAC addresses
  '[0-9A-Fa-f:]*::[0-9A-Fa-f:]*'                     # IPv6 literals, shortened with ::
  '([0-9A-Fa-f]{1,4}:){2,7}[0-9A-Fa-f]{0,4}'         # IPv6 literals
)

# Long keys and tokens have no fixed shape, so any 32 or more characters in a row that could
# be one are redacted, together with whatever is joined to them by a dot. The only exceptions
# are names that end like a game file, and paths inside a Steam library.
readonly LONG_TOKENS='
  function clean(token,    parts, n, i) {
    if (tolower(token) ~ /\.(bp|cfg|dds|dll|exe|fx|ini|json|log|lua|md|ods|png|sca|scd|scm|scmap|tga|txt|xsb|xwb|zip)$/)
      return token
    if (token ~ /\/steamapps\//)
      return token
    n = split(token, parts, ".")
    for (i = 1; i <= n; i++)
      if (length(parts[i]) >= 32)
        return redact
    return token
  }
  {
    out = ""
    rest = $0
    while (match(rest, /[A-Za-z0-9+\/=_.-]+/)) {
      out = out substr(rest, 1, RSTART - 1) clean(substr(rest, RSTART, RLENGTH))
      rest = substr(rest, RSTART + RLENGTH)
    }
    print out rest
  }
'

# Literal expanded home directory -> the token $HOME. Escape sed-special characters.
home_escaped() {
  printf '%s' "${HOME:-}" | sed 's/[][\.*^$|#&/]/\\&/g'
}

sanitize_stream() {
  local p sed_args=()
  if [ -n "${HOME:-}" ] && [ "$HOME" != "/" ]; then
    sed_args+=(-e "s#$(home_escaped)#\$HOME#g")
  fi
  for p in "${PATTERNS[@]}"; do
    sed_args+=(-e "s#${p}#${REDACT}#g")
  done
  sed -E "${sed_args[@]}" | awk -v redact="$REDACT" "$LONG_TOKENS"
}

# Prints the numbers of the lines of standard input that sanitize_stream would change. Both
# modes use the same rules this way, so --check can't miss what the filter would redact.
lines_to_redact() {
  local text
  text=$(cat)
  awk 'NR == FNR { clean[FNR] = $0; next } $0 != clean[FNR] { printf "%d ", FNR }' \
    <(printf '%s\n' "$text" | sanitize_stream) <(printf '%s\n' "$text")
}

check_file() {
  local f=$1 lines
  if [ ! -r "$f" ]; then
    echo "sanitize: cannot read '$f'" >&2
    return 2
  fi
  lines=$(lines_to_redact < "$f")
  if [ -n "$lines" ]; then
    echo "sanitize: CHECK FAILED for '$f'. Offending line numbers: $lines" >&2
    echo "sanitize: do not share this file. Delete it and re-run the capture." >&2
    return 1
  fi
  echo "sanitize: check passed for '$f'"
  return 0
}

selftest() {
  local fail=0 key='QUJDREVGR0hJSktMTU5PUFFSU1RVVldYWVphYmNkZWY'

  # hides WHAT TEXT PART...: every PART must be gone from the sanitized TEXT. The check must
  # fail on TEXT and pass on the sanitized version.
  hides() {
    local what=$1 text=$2 out part
    shift 2
    out=$(printf '%s\n' "$text" | sanitize_stream)
    for part in "$@"; do
      case "$out" in *"$part"*) echo "FAIL (still shows $part): $what" >&2; fail=1 ;; esac
    done
    if [ -z "$(printf '%s\n' "$text" | lines_to_redact)" ]; then
      echo "FAIL (--check misses it): $what" >&2; fail=1
    fi
    if [ -n "$(printf '%s\n' "$out" | lines_to_redact)" ]; then
      echo "FAIL (--check rejects the sanitized text): $what" >&2; fail=1
    fi
  }

  # keeps WHAT TEXT: TEXT must come out unchanged.
  keeps() {
    local out
    out=$(printf '%s\n' "$2" | sanitize_stream)
    if [ "$out" != "$2" ]; then echo "FAIL (changed): $1: $out" >&2; fail=1; fi
  }

  hides 'email'                     'contact someone+x@example.com now' someone example
  hides 'SteamID64'                 'id 76561198012345678 here' 76561 5678
  hides 'SteamID3'                  'id [U:1:12345678] here' 1234 5678
  hides 'older SteamID'             'id STEAM_0:1:12345678 here' 1234 5678
  hides 'home directory'            'path /home/alice/games/x' alice
  hides 'home directory at the end' 'path /home/alice' alice
  hides 'macOS home directory'      'path /Users/bob/x' bob
  hides 'home directory in Wine'    'path Z:\home\alice\LOUD.log' alice
  hides 'Windows home directory'    'path C:\Users\Bob Smith\x' Bob Smith
  hides 'API key'                   'key sk-abcdef123456' abcdef 3456
  hides 'GitHub token'              'tok ghp_abcdefghijklmnopqrstuv' abcdef qrstuv
  hides 'AWS key'                   'key AKIAABCDEFGHIJKLMNOP' ABCDEF KLMNOP
  hides 'IPv4'                      'host 192.168.1.20:6112 up' 192.168 1.20
  hides 'MAC'                       'mac 00:1A:2B:3C:4D:5E seen' 00:1A 4D:5E
  hides 'MAC with dashes'           'mac 00-1A-2B-3C-4D-5E seen' 00-1A 4D-5E
  hides 'IPv6'                      'host 2001:db8:0:1:2:3:4:beef up' 2001 beef
  hides 'short IPv6'                'host fe80::1:2:beef up' fe80 beef
  hides 'long key'                  "key $key end" QUJD NkZWY
  hides 'two long keys'             "$key $key" QUJD NkZWY
  hides 'long key before a period'  "the key is $key." QUJD NkZWY
  hides 'long key after a dot'      "session.$key" QUJD NkZWY
  hides 'web token'                 "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0In0.$key" eyJh eyJz NkZWY
  hides 'long hex'                  'sum d41d8cd98f00b204e9800998ecf8427e' d41d8 8427e

  keeps 'ordinary text'            'an ordinary line, with some punctuation.'
  keeps 'a long LOUD file name'    'lua.scd.d/lua/AI/AIBuilders/Loud_AI_Engineer_Experimental_Builders.lua  L50  Priority = 740'
  keeps 'the game folder'          '$HOME/.steam/steam/steamapps/common/Supreme Commander Forged Alliance/LOUD'

  if [ -n "${HOME:-}" ] && [ "$HOME" != "/" ]; then
    if [ "$(printf '%s/.steam/x\n' "$HOME" | sanitize_stream)" != '$HOME/.steam/x' ]; then
      echo 'FAIL (your home directory is not replaced by $HOME)' >&2; fail=1
    fi
  fi

  if [ "$fail" -eq 0 ]; then echo "sanitize: selftest passed"; return 0; fi
  echo "sanitize: selftest FAILED" >&2
  return 1
}

case "${1:-}" in
  --check)
    [ $# -eq 2 ] || { echo "usage: sanitize.sh --check FILE" >&2; exit 2; }
    check_file "$2"
    exit $?
    ;;
  --selftest)
    selftest
    exit $?
    ;;
  -h|--help)
    sed -n '2,14p' "$0"
    exit 0
    ;;
  "")
    if [ -t 0 ]; then
      cat >&2 <<'USAGE'
sanitize.sh: no input given. It reads text from standard input and writes sanitized text to standard output.

  tools/sanitize.sh < raw.txt > clean.txt        sanitize a file
  printf 'text\n' | tools/sanitize.sh            sanitize piped text
  tools/sanitize.sh --check FILE                 list what would still be redacted; exit 1 if anything
  tools/sanitize.sh --selftest                   try the rules on made-up examples
USAGE
      exit 2
    fi
    sanitize_stream
    ;;
  *)
    echo "usage: sanitize.sh [--check FILE | --selftest] < input" >&2
    exit 2
    ;;
esac
