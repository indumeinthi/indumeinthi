#!/usr/bin/env bash
# md-format.sh - compact an Obsidian / Markdown note by removing blank lines
# WITHOUT changing how it renders.
#
# Usage: md-format.sh [-n] [-p] <file.md> [more.md ...]
#   -n  dry run: print the result to stdout, leave the file untouched
#   -p  keep ONE blank line between plain paragraphs (use this if Obsidian's
#       "Strict line breaks" option is ON, otherwise paragraphs would merge)
#
# What it does
#   - removes blank AND whitespace-only lines (this is why lists were not
#     compacted before: Obsidian leaves "  " / tab-only lines inside lists)
#   - keeps a blank line only where removing it would change the rendering:
#       * before a table, and after a table (also before a ^block-id line)
#       * after a list / quote / callout when plain text follows (lazy continuation)
#       * between two blockquotes / callouts (they would merge)
#       * before "---" / "===" under text (it would become a setext heading)
#       * before an ordered list that does not start at 1
#       * around $$ math $$, %% comments %%, <html>, footnotes, [ref]: defs
#   - leaves YAML frontmatter, fenced code (``` / ~~~), $$ math, %% comments %%
#     and <!-- comments --> byte-for-byte untouched
#   - keeps your two original rules:
#       line 1 "# ..."          -> "### latest"
#       line starting with "["  -> "+ [..."   (not footnotes / [ref]: defs,
#                                              not inside tables/code/frontmatter)
#   - keeps CRLF files CRLF, never strips trailing spaces (they are hard breaks)

keep_para=0
dry=0

usage() { echo "Usage: ${0##*/} [-n] [-p] <markdown-file>..." >&2; exit 1; }

while getopts ":np" opt; do
    case $opt in
        n) dry=1 ;;
        p) keep_para=1 ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))
(($#)) || usage

read -r -d '' AWK_PROG <<'AWK' || true
# Decide whether a skipped blank line must be kept between the previous
# emitted line (type pt) and the current one (type ct).
#   H heading  P paragraph  L list item  I indented text  Q quote/callout
#   TH/TR table header/row  R thematic break  F fenced code  X special block
function keep() {
    if (pt == "X" || ct == "X" || pt == "TH" || pt == "TR") return 1
    if (ct == "TH") return (pt != "H")
    if (pt == "Q") return !(ct == "H" || ct == "R" || ct == "F")
    if (isU && (pt == "P" || pt == "L" || pt == "I")) return 1
    if ((pt == "L" || pt == "I") && (ct == "P" || ct == "I")) return 1
    if (pt == "P") {
        if (ct == "P") return (para + 0)
        if (ct == "I" && ind >= 4) return 1
        if (ct == "L" && num >= 0 && num != 1) return 1
    }
    return 0
}

{ L[++n] = $0 }

END {
    if (n == 0) exit
    eol = (L[1] ~ /\r$/) ? "\r" : ""
    pt = ""; pend = 0; intable = 0
    i = 1

    # YAML frontmatter: copy as-is
    s = L[1]; sub(/\r$/, "", s)
    if (s ~ /^---[ \t]*$/) {
        for (j = 2; j <= n; j++) {
            t = L[j]; sub(/\r$/, "", t)
            if (t ~ /^(---|\.\.\.)[ \t]*$/) break
        }
        if (j <= n) {
            for (k = 1; k <= j; k++) print L[k]
            i = j + 1
            pt = "F"
        }
    }

    for (; i <= n; i++) {
        r = L[i]
        s = r; sub(/\r$/, "", s)

        # blank or whitespace-only line: drop for now, decide later
        if (s ~ /^[ \t]*$/) { pend = 1; intable = 0; continue }

        match(s, /^[ \t]*/)
        pre = substr(s, 1, RLENGTH)
        body = substr(s, RLENGTH + 1)
        ind = length(pre)
        if (index(pre, "\t")) { t = pre; ind += 3 * gsub(/\t/, "", t) }

        ct = ""; isU = 0; num = -1

        # rule 1: first line heading -> "### latest"
        if (i == 1 && s ~ /^#/) { s = "### latest"; r = s eol; body = s; ind = 0 }

        # ---- verbatim regions: fenced code, $$ math, %% comment, <!-- -->
        reg = ""; flen = 0
        c = substr(body, 1, 1)
        if (c == "`" || c == "~") {
            fre = (c == "`") ? "^`+" : "^~+"
            if (match(body, fre)) {
                flen = RLENGTH
                if (flen >= 3 && (c == "~" || index(substr(body, flen + 1), "`") == 0)) reg = "fence"
            }
        }
        if (reg == "") {
            if (body ~ /^\$\$/)      { t = s; if (gsub(/\$\$/, "", t) % 2) reg = "$$" }
            else if (body ~ /^%%/)   { t = s; if (gsub(/%%/, "", t) % 2) reg = "%%" }
            if (reg == "" && (p = index(s, "<!--")) && index(substr(s, p), "-->") == 0) reg = "-->"
        }
        if (reg != "") {
            ct = (reg == "fence") ? "F" : "X"
            if (pend) { if (pt != "" && keep()) print eol; pend = 0 }
            print r
            if (reg == "fence") {
                for (i++; i <= n; i++) {
                    print L[i]
                    t = L[i]; sub(/\r$/, "", t); sub(/^[ \t]+/, "", t)
                    if (match(t, fre) && RLENGTH >= flen && substr(t, RLENGTH + 1) ~ /^[ \t]*$/) break
                }
                pt = "F"
            } else {
                for (i++; i <= n; i++) { print L[i]; if (index(L[i], reg)) break }
                pt = "X"
            }
            intable = 0
            continue
        }

        # ---- classify a normal line
        if (ind < 4 && (body ~ /^=+[ \t]*$/ || body ~ /^-+[ \t]*$/)) isU = 1

        if (ind < 4 && (body ~ /^-[ \t]*-[ \t]*-[ \t-]*$/ || body ~ /^\*[ \t]*\*[ \t]*\*[ \t*]*$/ || body ~ /^_[ \t]*_[ \t]*_[ \t_]*$/)) {
            ct = "R"
        } else if (ind < 4 && body ~ /^#+([ \t]|$)/ && match(body, /^#+/) && RLENGTH <= 6) {
            ct = "H"
        } else if (ind < 4 && substr(body, 1, 1) == ">") {
            ct = "Q"
        } else {
            # tables: a line with "|" followed by a delimiter row (---|---)
            if (intable && index(s, "|")) ct = "TR"
            if (ct == "" && index(s, "|") && i < n) {
                d = L[i + 1]; sub(/\r$/, "", d)
                if (index(d, "|") && d ~ /^[ \t]*\|?[ \t]*:?-+:?[ \t]*(\|[ \t]*:?-+:?[ \t]*)*\|?[ \t]*$/) ct = "TH"
            }
            if (ct == "") {
                if (body ~ /^\^[A-Za-z0-9-]+[ \t]*$/ || body ~ /^\[\^?[^]]+\]:/ || (ind < 4 && body ~ /^(<[A-Za-z\/!?]|\$\$|%%)/)) {
                    ct = "X"      # ^block-id, footnote / [ref]: def, html, one-line $$ / %%
                } else if (ind == 0 && substr(s, 1, 1) == "[") {
                    # rule 2: "[..." -> "+ [..."
                    r = "+ " r; s = "+ " s; body = s; ct = "L"
                } else if (body ~ /^([-+*]|[0-9]+[.)])([ \t]|$)/) {
                    ct = "L"
                    if (body ~ /^[0-9]/) num = body + 0
                } else if (ind > 0) {
                    ct = "I"
                } else {
                    ct = "P"
                }
            }
        }
        intable = (ct == "TH" || ct == "TR")

        if (pend) { if (pt != "" && keep()) print eol; pend = 0 }
        print r
        pt = ct
    }
}
AWK

tmp=$(mktemp) || exit 1
trap 'rm -f "$tmp"' EXIT
rc=0

for file in "$@"; do
    if [[ ! -f $file || ! -r $file ]]; then
        echo "skip: $file (not a readable file)" >&2
        rc=1
        continue
    fi
    if ! LC_ALL=C awk -v para="$keep_para" "$AWK_PROG" "$file" > "$tmp"; then
        echo "error: awk failed on $file" >&2
        rc=1
        continue
    fi
    if ((dry)); then
        cat "$tmp"
    elif ! cmp -s "$tmp" "$file"; then
        cat "$tmp" > "$file"      # in-place, keeps perms/symlinks; untouched if nothing changed
    fi
done

exit $rc
