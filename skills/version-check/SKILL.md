---
name: version-check
description: Compares the versions we run with an advisory's fixed versions, branch by branch, so "3.3.9 is older than 3.3.14" is computed, never guessed. Use for every version comparison.
---

# Version check

Give it the fixed versions the advisory lists, one a branch, and the
versions we run, one a line on standard input as `<system> <version>`:

```sh
printf 'storefront 3.3.10\nadmin 3.4.13\nworker 3.3\n' |
  SKILL_DIR/affected.py --fixed 3.3.14 3.4.13 4.0.10
```

`SKILL_DIR` is this skill's base directory, which the harness names when
the skill loads.

```text
storefront  3.3.10  AFFECTED  fixed in 3.3.14 on branch 3.3
admin       3.4.13  fixed     at or past 3.4.13 on branch 3.4
worker      3.3     UNKNOWN   3.3 does not say its patch level; the fix is 3.3.14 on branch 3.3
```

Add `--introduced 3.3.0` when the advisory says the flaw began in a
version: anything older is `not affected`.

- A fixed version's branch is all its parts but the last (`3.3` for
  `3.3.14`). Our version is compared with the fix on its branch.
- On no listed branch: older than every fix is `AFFECTED`, and worth
  saying whether the advisory still supports that branch; anything else
  is `UNKNOWN`. Read the advisory for that branch.
- A version without its patch level (`8.4` against `8.4.3`) is
  `UNKNOWN`: find the real one.
- `v` and build metadata (`+build1`) are ignored, a patchlevel
  (`3.3.14p100`) is the release, `-rc1`, `-beta.2` and the like come
  before it, and a Docker tag's word (`-slim`) is dropped and noted.
- A package revision (`3.3.14-1+deb12u2`) is compared as its upstream
  version, and noted: a distribution often backports a fix without
  changing that version, so check the distribution's advisory.
