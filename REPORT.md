# Hash Identifier: Lab Report

A command-line tool that guesses which algorithm produced a hash from its **prefix**, **length** and **character set**. It does not crack anything.

**Credit:** the tool is by [CarterPerez-dev](https://github.com/CarterPerez-dev/Cybersecurity-Projects/tree/main/PROJECTS/foundations/hash-identifier) (AGPL-3.0). The original README is kept as `UPSTREAM_README.md`.

**Added on top of the original:** a `Dockerfile`, a `--json` output option (challenge 1.3) and two tests for it.

## Run it

```bash
docker build -t hashid-lab .
docker run --rm hashid-lab                      # tests
docker run --rm -t hashid-lab hashid <hash>     # identify
```

Put hashes that start with `$` in single quotes so the shell does not rewrite them.

## How it decides

1. Known prefix (`$2b$`, `$argon2id$`, ...): **high** confidence.
2. Special shapes (NetNTLM, MySQL5, DES crypt).
3. Hex string: look up its length. First match is **medium**, the rest **low**.
4. Otherwise: generic `$name$` string, JWT or base64 hint, or no answer.

## Results

All tests pass (46 original, 2 new).

![Tests passing](screenshots/01-tests.png)

A 32-character hex string cannot be pinned to one algorithm, so the tool ranks several:

![MD5 candidates](screenshots/02-md5.png)

A bcrypt hash names itself in its prefix:

![bcrypt](screenshots/03-bcrypt.png)

The new `--json` option, for use by other programs:

![JSON output](screenshots/04-json.png)

No match gives exit code 1. The "What's next" lines are Docker's own tip, not part of the tool:

![No match](screenshots/05-nomatch.png)

## The change I added

I wrote the two tests first and watched them fail (`unrecognized arguments: --json`). Then I added the flag and all 48 passed. JSON is printed with `print()` rather than the table library, because color codes and line wrapping can break a JSON parser.

## Limitations found

- `administrator` is reported as **DES crypt** (medium), because any 13 letters fit that shape.
- MD5, NTLM and MD4 look identical. Context (where the hash came from) has to decide.

## Why it matters for security work

Identifying the format is the first step in an authorized password audit. It also shows risk: fast hashes such as MD5 are far weaker for password storage than bcrypt or Argon2id.

## What I learned

A hash often gives away its algorithm through its shape. A prefix like `$2b$` is strong evidence, while length alone is weak: 32 hex characters could be MD5, NTLM or MD4, so the tool ranks guesses instead of claiming certainty. Writing a test before the `--json` code shows that the test can fail, so a later pass means something. The DES crypt false match on `administrator` is a reminder to check a tool's answer against where the data came from.
