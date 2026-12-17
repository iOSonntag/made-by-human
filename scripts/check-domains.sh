#!/usr/bin/env bash
#
# check-domains.sh — domain-availability sweep for the "Made by Human" initiative.
#
# WHAT THIS IS FOR (stated honestly):
#   "Made by Human" is a free, no-backend, self-declared *attribution standard* for genuinely
#   human-made work in the age of generative AI (see ../spec.md). It is human-centered, it is
#   NOT a certification/verification service, and it is NOT a product to sell. We just need a
#   credible, available domain to host the guidelines on.
#
# WHAT IT DOES:
#   - Brainstorms on-mission candidate names (descriptive + values + brandable).
#   - Combines the word parts WITH and WITHOUT a hyphen.
#   - Checks each name across a credibility-ranked set of TLDs (.org first).
#   - Reports ONLY the domains that are still free, best picks first, streaming as it goes.
#
# HOW AVAILABILITY IS DECIDED (authoritatively — DNS alone is unreliable):
#   RDAP (the modern WHOIS successor) queried against each TLD's OWN registry endpoint
#   (from the IANA bootstrap), so HTTP 404 = available and 200 = registered are trustworthy.
#   Hitting a generic router (e.g. rdap.org) instead is a trap: for a TLD it doesn't cover
#   (.io has no RDAP at all) it returns 404 = "I can't route this", which looks identical to
#   "available" — a false positive. TLDs with no RDAP fall back to `whois`. Querying each
#   registry directly also spreads load, so we don't get rate-limited. The only "purpose"
#   sent over the wire is an honest User-Agent.
#
# USAGE:
#   ./scripts/check-domains.sh                 # full sweep
#   ./scripts/check-domains.sh --limit 20      # smoke test: only the first 20 domains
#   ./scripts/check-domains.sh --out FILE      # where to write free domains (default below)
#   ./scripts/check-domains.sh --match humanity --out humanity.txt   # only names with "humanity"
#
# REQUIREMENTS: bash, curl. Optional: whois (used only as a fallback if installed).

set -uo pipefail

# ---------------------------------------------------------------------------
# Config / args
# ---------------------------------------------------------------------------
OUT="available-domains.txt"
UNCERTAIN_OUT="uncertain-domains.txt"
LIMIT=0                 # 0 = no limit
MATCH=""                # if set, only check generated domains containing this substring
MIN_BAND=400            # target request band (informational warning only)
MAX_BAND=800

while [[ $# -gt 0 ]]; do
  case "$1" in
    --limit) LIMIT="${2:-0}"; shift 2 ;;
    --out)   OUT="${2:?--out needs a path}"; shift 2 ;;
    --match) MATCH="${2:?--match needs a substring}"; shift 2 ;;
    -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

WHOIS="$(command -v whois || true)"

# ---------------------------------------------------------------------------
# 1. Candidate name parts. "|" marks a word boundary; the script emits both the
#    joined form (humanmade) and the hyphenated form (human-made). Single words
#    emit one form. Edit freely — this array is the single source of truth.
#    Ordered best-first (strongest / most brandable names at the top).
# ---------------------------------------------------------------------------
BASES=(
  # -- descriptive: human / made / craft / hand / real / true ----------------
  "human|made"
  "made|by|human"
  "by|human"
  "human|mark"
  "human|seal"
  "human|made|mark"
  "real|human"
  "true|human"
  "honest|human"
  "only|human"
  "human|craft"
  "hand|made"
  # -- standard / attribution vocabulary (from the spec) ---------------------
  "human|standard"
  "human|origin"
  "human|proof"
  "made|seal"
  # -- society & values: humanity / love / earth / life / beauty -------------
  "humanity"
  "human|kind"
  "human|life"
  "human|love"
  "for|humanity"
  "human|heart"
  "human|soul"
  "beautiful|human"
  "human|earth"
  "beautiful|earth"
  "human|world"
  "living|human"
  "be|human"
  "stay|human"
  "we|are|human"
  "human|kindness"
  # -- HUMANITY pairings (the word + everything around it) --------------------
  "our|humanity"
  "of|humanity"
  "all|humanity"
  "pro|humanity"
  "dear|humanity"
  "hello|humanity"
  "humanity|first"
  "humanity|mark"
  "humanity|seal"
  "humanity|made"
  "humanity|works"
  "humanity|lives"
  "humanity|matters"
  "humanity|rising"
  "humanity|forever"
  "humanity|proof"
  "humanity|standard"
  "true|humanity"
  "real|humanity"
  "pure|humanity"
  "living|humanity"
  "love|humanity"
  "humanity|and|love"
  "humanity|and|earth"
  "beautiful|humanity"
  "one|humanity"
  "keep|humanity"
  "humanity|club"
  "humanity|lab"
  # -- creative / "crazy" coined names (still honest, still on-mission) -------
  "made|by|us"
  "by|us|humans"
  "only|humans"
  "just|humans"
  "still|us"
  "proudly|human"
  "defiantly|human"
  "boldly|human"
  "human|touch"
  "human|voice"
  "human|spark"
  "human|pulse"
  "human|light"
  "human|grace"
  "human|wonder"
  "human|dignity"
  "human|spirit"
  "human|signal"
  "human|trace"
  "human|fingerprint"
  "the|human|mark"
  "proof|of|human"
  "proof|of|humanity"
  "stamp|of|human"
  "seal|of|human"
  "hands|of|human"
  "from|a|human"
  "yes|human"
  "so|human"
  "ever|human"
  "human|forever"
)

# ---------------------------------------------------------------------------
# 2. TLDs, credibility-ranked (best first). Easy to edit.
#    core credible -> mission-fit -> modern/brandable.
# ---------------------------------------------------------------------------
TLDS=( org io info net com  world earth life love  dev app one )

# ---------------------------------------------------------------------------
# 3. Generate the domain list: every name (joined + hyphenated) x every TLD,
#    iterating name-first so the strongest name is fully explored first, then
#    de-duplicated while preserving order.
# ---------------------------------------------------------------------------
gen_domains() {
  local base joined hyphen tld
  for base in "${BASES[@]}"; do
    joined="${base//|/}"
    if [[ "$base" == *"|"* ]]; then
      hyphen="${base//|/-}"
      for tld in "${TLDS[@]}"; do
        printf '%s.%s\n' "$joined" "$tld"
        printf '%s.%s\n' "$hyphen" "$tld"
      done
    else
      for tld in "${TLDS[@]}"; do
        printf '%s.%s\n' "$joined" "$tld"
      done
    fi
  done
}

# de-dup, preserve first-seen order (portable to bash 3.2 — no mapfile).
# --match keeps only domains containing the given substring (e.g. "humanity").
DOMAINS=()
while IFS= read -r line; do
  [[ -n "$MATCH" && "$line" != *"$MATCH"* ]] && continue
  DOMAINS+=("$line")
done < <(gen_domains | awk '!seen[$0]++')

if [[ "$LIMIT" -gt 0 && "$LIMIT" -lt "${#DOMAINS[@]}" ]]; then
  DOMAINS=( "${DOMAINS[@]:0:$LIMIT}" )
fi
TOTAL="${#DOMAINS[@]}"

# ---------------------------------------------------------------------------
# 4. Availability check — RDAP with service rotation + whois fallback.
# ---------------------------------------------------------------------------
UA='made-by-human domain availability sweep (https://github.com/, contact: site operator)'

# HTTP status code for an RDAP domain query.
http_status() {
  curl -sL -m 12 \
    -H 'Accept: application/rdap+json' \
    -A "$UA" \
    -o /dev/null -w '%{http_code}' "$1" 2>/dev/null
}

# Authoritative RDAP base URL per TLD, from the IANA bootstrap registry
# (https://data.iana.org/rdap/dns.json). Querying the registry DIRECTLY is what
# makes a 404 trustworthy: it means "this registry has no such domain" (free),
# never "no RDAP service for this TLD" — the ambiguity that a generic router like
# rdap.org silently turns into a false "available". Bases end with "/".
# Returns "" for TLDs with NO RDAP at all (e.g. .io) — those use whois instead.
rdap_base_for_tld() {
  case "$1" in
    com)               echo "https://rdap.verisign.com/com/v1/" ;;
    net)               echo "https://rdap.verisign.com/net/v1/" ;;
    org)               echo "https://rdap.publicinterestregistry.org/rdap/" ;;
    info|world|life)   echo "https://rdap.identitydigital.services/rdap/" ;;
    earth)             echo "https://rdap.nic.earth/" ;;
    love)              echo "https://rdap.registry.love/rdap/" ;;
    one)               echo "https://rdap.nic.one/" ;;
    dev|app)           echo "https://pubapi.registry.google/rdap/" ;;
    io)                echo "" ;;   # .io has no RDAP service -> whois
    *)                 echo "" ;;   # unknown -> whois
  esac
}

# Interpret an RDAP HTTP status -> FREE / TAKEN / RETRY / UNKNOWN.
# 404 = free is trusted ONLY because we always hit the authoritative registry.
rdap_verdict() {
  case "$(http_status "$1")" in
    404) echo FREE ;;
    200) echo TAKEN ;;
    429|500|502|503|504) echo RETRY ;;
    *)   echo UNKNOWN ;;
  esac
}

# whois lookup: echoes FREE/TAKEN and returns 0 when conclusive, else returns 1.
# Conservative — only an explicit "no match / not found / available" counts as free.
whois_verdict() {
  [[ -z "$WHOIS" ]] && return 1
  local out
  out="$("$WHOIS" "$1" 2>/dev/null)"
  local free_re='no match|not found|no data found|domain not found'
  free_re+='|status:[[:space:]]*(free|available)|not been registered|no entries found'
  local taken_re='domain name:|registry domain id|creation date'
  taken_re+='|registrar:|registry expiry|creation_date'
  if printf '%s' "$out" | grep -qiE "$free_re"; then
    echo FREE; return 0
  fi
  if printf '%s' "$out" | grep -qiE "$taken_re"; then
    echo TAKEN; return 0
  fi
  return 1
}

# Main per-domain check. Echoes FREE / TAKEN / UNKNOWN.
# Authoritative RDAP first (per registry); whois for RDAP-less TLDs and as the
# fallback whenever RDAP is rate-limited or inconclusive.
check_domain() {
  local domain="$1" tld="$2" base v attempt
  base="$(rdap_base_for_tld "$tld")"

  if [[ -n "$base" ]]; then
    for attempt in 1 2 3; do
      v="$(rdap_verdict "${base}domain/${domain}")"
      case "$v" in
        FREE)  echo FREE;  return ;;
        TAKEN) echo TAKEN; return ;;
        RETRY) sleep "$attempt" ;;   # registry rate-limit/5xx -> back off and retry
        *)     break ;;              # UNKNOWN -> stop, fall through to whois
      esac
    done
  fi

  # No RDAP for this TLD (.io), or RDAP was inconclusive: whois is authoritative.
  whois_verdict "$domain" && return
  echo UNKNOWN
}

# ---------------------------------------------------------------------------
# 5. Run
# ---------------------------------------------------------------------------
c_green=$'\033[32m'; c_yellow=$'\033[33m'; c_dim=$'\033[2m'; c_reset=$'\033[0m'; clr=$'\r\033[K'

echo "Made by Human — domain availability sweep"
echo "  names:   ${#BASES[@]} base words  ->  with/without hyphen"
echo "  tlds:    ${TLDS[*]}"
echo "  planned: $TOTAL requests"
if [[ "$TOTAL" -lt "$MIN_BAND" || "$TOTAL" -gt "$MAX_BAND" ]]; then
  echo "  ${c_yellow}note:${c_reset} ${TOTAL} is outside the ${MIN_BAND}-${MAX_BAND} band (tune BASES/TLDS)." >&2
fi
[[ -z "$WHOIS" ]] && echo "  ${c_dim}whois not installed — RDAP only (fallback disabled)${c_reset}"
echo "  writing free domains to: $OUT"
echo

: > "$OUT"
: > "$UNCERTAIN_OUT"

COUNT=0
FREE_COUNT=0
UNKNOWN_COUNT=0

for d in "${DOMAINS[@]}"; do
  COUNT=$((COUNT + 1))
  tld="${d##*.}"

  printf '%s%s  checking %d/%d  (free: %d)  %s%s' "$clr" "$c_dim" "$COUNT" "$TOTAL" "$FREE_COUNT" "$d" "$c_reset" >&2

  verdict="$(check_domain "$d" "$tld")"
  case "$verdict" in
    FREE)
      FREE_COUNT=$((FREE_COUNT + 1))
      printf '%s' "$clr" >&2
      printf '  %s✓ FREE%s  %s\n' "$c_green" "$c_reset" "$d"
      echo "$d" >> "$OUT"
      ;;
    UNKNOWN)
      UNKNOWN_COUNT=$((UNKNOWN_COUNT + 1))
      echo "$d" >> "$UNCERTAIN_OUT"
      ;;
  esac

  # polite, jittered delay (~0.2–0.4s) between requests
  sleep "0.$((1 + RANDOM % 2))"
done

printf '%s' "$clr" >&2
echo
echo "Done. ${c_green}$FREE_COUNT free${c_reset} of $TOTAL checked. ($UNKNOWN_COUNT uncertain)"
echo "  free      -> $OUT"
[[ "$UNKNOWN_COUNT" -gt 0 ]] && echo "  uncertain -> $UNCERTAIN_OUT (verify manually at a registrar)"
echo
echo "Reminder: DNS/RDAP results are indicative — always confirm at the registrar before buying."
