#!/usr/bin/env python3
"""Compare versions we run with an advisory's fixed versions, by branch."""

import argparse
import re
import sys

# 3.3.10, then whatever follows it: -rc1, p100, -1, -slim, ...
HEAD = re.compile(r"^(\d+(?:\.\d+)*)(.*)$")
PRE = re.compile(r"^[-.~]?(alpha|beta|rc|pre|preview|dev|a|b)[-.]?(\d.*)?$", re.I)
PATCHLEVEL = re.compile(r"^p\d+$")  # Ruby's 3.3.10p184
REVISION = re.compile(r"^-\d+([.~][0-9A-Za-z.~]*)?$")  # a package revision, -1 or -2~bpo12


def parse(v):
    """A version as (numbers, pre-release parts or None, note), or None if unreadable.

    Build metadata (+...), a patchlevel and a package revision count as the
    release itself; an alpha, beta or rc is before it; any other suffix,
    such as a Docker tag's -slim, is dropped and noted.
    """
    v = v.strip()
    if v[:1] in "vV":
        v = v[1:]
    v = v.split("+", 1)[0]
    m = HEAD.match(v)
    if not m:
        return None
    nums = tuple(int(n) for n in m.group(1).split("."))
    rest = m.group(2)
    if not rest:
        return nums, None, ""
    pre = PRE.match(rest)
    if pre:
        tail = pre.group(2) or ""
        parts = [pre.group(1).lower()] + [p for p in re.split(r"[.-]", tail) if p]
        return nums, tuple(parts), ""
    if PATCHLEVEL.match(rest):
        return nums, None, ""
    if REVISION.match(rest):
        return nums, None, "a package revision: a distribution may backport a fix, so check its own advisory"
    return nums, None, f"ignored {rest!r}"


def pre_key(pre):
    # A release sorts after its own pre-releases; pre-release parts compare
    # as semver's do: numbers as numbers, and below words.
    if pre is None:
        return (1,)
    return (0,) + tuple((0, int(p), "") if p.isdigit() else (1, 0, p) for p in pre)


def cmp(a, b):
    n = max(len(a[0]), len(b[0]))
    ka = (a[0] + (0,) * (n - len(a[0])), pre_key(a[1]))
    kb = (b[0] + (0,) * (n - len(b[0])), pre_key(b[1]))
    return (ka > kb) - (ka < kb)


def text(p):
    s = ".".join(str(x) for x in p[0])
    return s + ("-" + ".".join(p[1]) if p[1] else "")


def verdict(ours, fixed, introduced):
    p = parse(ours)
    if p is None:
        return "UNKNOWN", "cannot read this version"
    note = f" ({p[2]})" if p[2] else ""
    if introduced is not None and cmp(p, introduced) < 0:
        return "not affected", "older than the first affected version" + note
    # The fix on our branch: a fixed version whose parts but its last are ours.
    for f in sorted(fixed, key=lambda f: -len(f[0])):
        branch = f[0][: max(1, len(f[0]) - 1)]
        if p[0][: len(branch)] != branch:
            continue
        name = ".".join(str(x) for x in branch)
        if len(p[0]) <= len(branch) < len(f[0]):
            return "UNKNOWN", f"{text(p)} does not say its patch level; the fix is {text(f)} on branch {name}"
        if cmp(p, f) < 0:
            return "AFFECTED", f"fixed in {text(f)} on branch {name}" + note
        return "fixed", f"at or past {text(f)} on branch {name}" + note
    branch = ".".join(str(x) for x in p[0][:2])
    if all(cmp(p, f) < 0 for f in fixed):
        return "AFFECTED", f"no fix listed for branch {branch}, older than every fix: say whether the advisory still supports it" + note
    return "UNKNOWN", f"no fix listed for branch {branch}: read the advisory for it" + note


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--fixed", nargs="+", required=True, help="the fixed versions, one a branch")
    ap.add_argument("--introduced", help="the first affected version, if the advisory gives one")
    args = ap.parse_args()

    fixed = []
    for f in args.fixed:
        p = parse(f)
        if p is None:
            sys.exit(f"affected.py: cannot read the fixed version {f!r}")
        fixed.append(p)
    introduced = None
    if args.introduced:
        introduced = parse(args.introduced)
        if introduced is None:
            sys.exit(f"affected.py: cannot read the introduced version {args.introduced!r}")

    rows = []
    for line in sys.stdin:
        fields = line.split()
        if not fields or fields[0].startswith("#"):
            continue
        if len(fields) == 1:
            rows.append((fields[0], "-", "UNKNOWN", "no version given"))
            continue
        name, version = " ".join(fields[:-1]), fields[-1]
        rows.append((name, version) + verdict(version, fixed, introduced))
    if not rows:
        sys.exit("affected.py: give the versions we run on standard input, as '<system> <version>' a line")
    w = [max(len(r[i]) for r in rows) for i in range(3)]
    for r in rows:
        print(f"{r[0]:<{w[0]}}  {r[1]:<{w[1]}}  {r[2]:<{w[2]}}  {r[3]}")


if __name__ == "__main__":
    main()
