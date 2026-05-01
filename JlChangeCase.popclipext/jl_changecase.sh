#!/bin/bash
# ============================================================================
# JL Change Case - PopClip shell action
# Shows a native macOS list dialog and applies one of 21 case transformations
# to $POPCLIP_TEXT. Stdout is pasted back by PopClip (after: paste-result).
# ============================================================================
set -u

# 1) Ask the user which transformation to apply via AppleScript.
#    We capture the frontmost app BEFORE showing the dialog and restore it
#    AFTER, so PopClip's paste-result lands in the original window (otherwise
#    System Events stays frontmost and the paste fails with a "pop" sound).
choice=$(/usr/bin/osascript <<'JL_AS_EOF'
set jl_options to {"camelCase", "Capital Case", "CONSTANT_CASE", "dot.case", "Header-Case", "lower case", "lower First", "no case", "kebab-case", "KEBAB-UPPER-CASE", "PascalCase", "Pascal_Snake_Case", "path/case", "AlTeRnAtInG cAsE", "rAndOm cAsE", "Sentence case", "snake_case", "sWAP cASE", "Title Case", "UPPER CASE", "Upper first"}

tell application "System Events"
    set jl_frontApp to name of first application process whose frontmost is true
end tell

tell application "System Events"
    activate
    set jl_choice to choose from list jl_options with title "JL Change Case" with prompt "Select a transformation:" default items {"camelCase"}
end tell

try
    tell application "System Events"
        set frontmost of (first application process whose name is jl_frontApp) to true
    end tell
end try
delay 0.15

if jl_choice is false then
    return ""
else
    return item 1 of jl_choice
end if
JL_AS_EOF
)

# 2) If user cancelled (empty), exit silently so PopClip pastes nothing
if [ -z "${choice}" ]; then
    exit 0
fi

# 3) Run the transformation in Python. POPCLIP_TEXT comes from the environment.
export JL_CASE_CHOICE="${choice}"
exec /usr/bin/python3 <<'JL_PY_EOF'
import os
import re
import random
import sys

text = os.environ.get("POPCLIP_TEXT", "")
choice = os.environ.get("JL_CASE_CHOICE", "")

# --- Word splitter (mirrors blakeembrey/change-case logic) ----------------
SPLIT_LOWER_UPPER = re.compile(r"([\W_]|(?<=[a-z0-9])(?=[A-Z]))")
# Use a robust two-pass split similar to the JS reference implementation.
RE_LU = re.compile(r"([a-z0-9ß-ÿ])([A-ZÀ-Þ])")
RE_UU = re.compile(r"([A-ZÀ-Þ])([A-ZÀ-Þ][a-zß-ÿ])")
RE_STRIP = re.compile(r"[^A-Za-z0-9À-ɏ]+")
NUL = "\x00"

def split_words(s: str):
    s = (s or "").strip()
    if not s:
        return []
    s = RE_LU.sub(r"\1" + NUL + r"\2", s)
    s = RE_UU.sub(r"\1" + NUL + r"\2", s)
    s = RE_STRIP.sub(NUL, s)
    s = s.strip(NUL)
    if not s:
        return []
    return s.split(NUL)

def cap(w: str) -> str:
    return (w[:1].upper() + w[1:].lower()) if w else w

def lower(w: str) -> str:
    return w.lower()

def upper(w: str) -> str:
    return w.upper()

ALPHA_RE = re.compile(r"[A-Za-zÀ-ɏ]")

def first_alpha_idx(s: str):
    m = ALPHA_RE.search(s)
    return m.start() if m else -1

# --- 21 transformations ----------------------------------------------------
def t_camel(s):
    w = split_words(s)
    if not w:
        return ""
    return lower(w[0]) + "".join(cap(x) for x in w[1:])

def t_capital(s):
    return " ".join(cap(x) for x in split_words(s))

def t_constant(s):
    return "_".join(upper(x) for x in split_words(s))

def t_dot(s):
    return ".".join(lower(x) for x in split_words(s))

def t_header(s):
    return "-".join(cap(x) for x in split_words(s))

def t_lower(s):
    return " ".join(lower(x) for x in split_words(s))

def t_lower_first(s):
    i = first_alpha_idx(s)
    if i < 0:
        return s.lower()
    return s[:i] + s[i].lower() + s[i+1:]

def t_no(s):
    return " ".join(lower(x) for x in split_words(s))

def t_kebab(s):
    return "-".join(lower(x) for x in split_words(s))

def t_kebab_upper(s):
    return "-".join(upper(x) for x in split_words(s))

def t_pascal(s):
    return "".join(cap(x) for x in split_words(s))

def t_pascal_snake(s):
    return "_".join(cap(x) for x in split_words(s))

def t_path(s):
    return "/".join(lower(x) for x in split_words(s))

def t_alternating(s):
    out = []
    count = 0
    for ch in s:
        if not ALPHA_RE.match(ch):
            out.append(ch)
            continue
        count += 1
        out.append(ch.upper() if count % 2 == 1 else ch.lower())
    return "".join(out)

def t_random(s):
    out = []
    for ch in s:
        if not ALPHA_RE.match(ch):
            out.append(ch)
            continue
        out.append(ch.upper() if random.random() > 0.5 else ch.lower())
    return "".join(out)

def t_sentence(s):
    w = split_words(s)
    if not w:
        return ""
    return " ".join([cap(w[0])] + [lower(x) for x in w[1:]])

def t_snake(s):
    return "_".join(lower(x) for x in split_words(s))

def t_swap(s):
    out = []
    for ch in s:
        u = ch.upper()
        l = ch.lower()
        if ch == u and ch != l:
            out.append(l)
        elif ch == l and ch != u:
            out.append(u)
        else:
            out.append(ch)
    return "".join(out)

def t_title(s):
    return " ".join(cap(x) for x in split_words(s))

def t_upper(s):
    return " ".join(upper(x) for x in split_words(s))

def t_upper_first(s):
    i = first_alpha_idx(s)
    if i < 0:
        return s.upper()
    return s[:i] + s[i].upper() + s[i+1:]

TRANSFORMATIONS = {
    "camelCase":            t_camel,
    "Capital Case":         t_capital,
    "CONSTANT_CASE":        t_constant,
    "dot.case":             t_dot,
    "Header-Case":          t_header,
    "lower case":           t_lower,
    "lower First":          t_lower_first,
    "no case":              t_no,
    "kebab-case":           t_kebab,
    "KEBAB-UPPER-CASE":     t_kebab_upper,
    "PascalCase":           t_pascal,
    "Pascal_Snake_Case":    t_pascal_snake,
    "path/case":            t_path,
    "AlTeRnAtInG cAsE":     t_alternating,
    "rAndOm cAsE":          t_random,
    "Sentence case":        t_sentence,
    "snake_case":           t_snake,
    "sWAP cASE":            t_swap,
    "Title Case":           t_title,
    "UPPER CASE":           t_upper,
    "Upper first":          t_upper_first,
}

fn = TRANSFORMATIONS.get(choice)
if not fn:
    sys.exit(0)

sys.stdout.write(fn(text))
JL_PY_EOF
