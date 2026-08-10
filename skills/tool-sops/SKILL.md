---
name: tool-sops
description: >
  Mechanics for handling SOPS-encrypted secrets safely. Use when encrypting from stdin, round-trip
  verifying an encrypted file, or enumerating keys in a sops file. Encrypt-from-stdin needs
  --filename-override (else "no matching creation rules found"); round-trip verify ONLY with
  `sops decrypt --output-type binary` (the default JSON wrapper {"data":"..."} breaks a byte compare);
  enumerate keys with yq, check presence with wc — never cat the decrypted value (see tool-secrets-no-eyes).
metadata: { axis: tool, origin: "operator working agreement (sops)" }
---

# SOPS mechanics

Pairs with `tool-secrets-no-eyes` (the discipline); this is the SOPS-specific *how*.

## Encrypt from stdin → needs `--filename-override`

SOPS picks its creation rule (recipients, encrypted-regex) by **filename**. Piping from `/dev/stdin`
has no filename, so the rule doesn't match and you get `no matching creation rules found`. Tell SOPS the
logical path:

```bash
generate-value | sops encrypt --filename-override "secrets/app/key" --input-type binary \
  --output-type binary /dev/stdin > secrets/app/key
```

## Round-trip verify ONLY with `--output-type binary`

To confirm an encrypted file decrypts to the exact bytes you put in, decrypt with **binary** output —
the default output may wrap the payload as JSON (`{"data":"..."}`), so a naive `cmp` fails on the wrapper,
not the content:

```bash
# correct round-trip check (no value printed — compare exit status only)
generate-value | sops decrypt --output-type binary secrets/app/key | cmp -s - <(generate-value) \
  && echo OK || echo MISMATCH
```

Prefer comparing to the sink, or check non-empty with `wc -c`; never `cat` the decrypted output.

## Enumerate keys without leaking values

- Keys present in a sops file: `sops decrypt --output-type json file | yq -r 'keys'` (or `yq '... | keys'`).
- Presence / non-empty of one key: pipe to `wc -c` — **never** `grep`/`cat` the decrypted value
  (`grep` prints the whole matching line incl. the value). See `tool-secrets-no-eyes`.
- No `bash -x` / `set -x` around any sops call.
