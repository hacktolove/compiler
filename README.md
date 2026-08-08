# The Universal Lexical Analyzer

A single Flex (Lex) program that performs all 10 tasks from the project
spec in one pass over an input file: email extraction, comment removal,
integer/float classification, identifier validation, URL extraction,
password strength checking, HTML tag recognition, duplicate-word
detection, international phone number recognition, and special
character/whitespace counting.

## Build

Requires `flex` and `gcc` (on Ubuntu/Debian: `sudo apt-get install flex`).

```bash
make          # generates lex.yy.c and builds ./analyzer
```

## Run

```bash
./analyzer sample_input.txt
# or
make run
```

The program prints a labeled token stream (`[EMAIL]`, `[URL]`,
`[PHONE]`, `[HTML-TAG]`, `[FLOAT]`, `[INTEGER]`, `[IDENTIFIER]`,
`[PASSWORD]`) followed by a summary report with counts for every
category, including comments removed and special characters/spaces/
tabs/newlines.

## How each task maps to a rule in `analyzer.l`

| # | Task | Pattern strategy |
|---|------|-------------------|
| 1 | Email extractor | `user@domain.tld` regex |
| 2 | Comment cleaner | `//...` and `/* ... */` matched and silently dropped (not echoed) |
| 3 | Float vs Integer | `[0-9]+\.[0-9]+` checked before plain `[0-9]+` |
| 4 | Identifier validator | `[A-Za-z_][A-Za-z0-9_]*` — by construction only valid names match; anything starting with a digit falls through to the INTEGER rule instead, so e.g. `9invalid` is reported as `INTEGER 9` + `IDENTIFIER invalid` |
| 5 | URL extractor | `https?://...` or `www....` up to the next whitespace/quote |
| 6 | Password strength checker | Any `"quoted string"` is scored on 4 categories (upper/lower/digit/special) and length, and classified STRONG / MEDIUM / WEAK |
| 7 | HTML tag recognizer | `<tag ...>` / `</tag>` matched as a single token, separate from the plain-text `IDENTIFIER` tokens between tags |
| 8 | Word redundancy detector | Case-insensitive comparison against the previous identifier (whitespace/newlines don't break the comparison, so `the\nthe` is still caught) |
| 9 | International phone numbers | `+` followed by 7–15 digits, with the digit count printed for validation |
| 10 | Special char / whitespace counter | Separate counters for symbols, spaces, tabs, and newlines, reported in the summary |

`sample_input.txt` exercises every rule; `sample_output.txt` is the
recorded output from running the analyzer on it, for reference.
