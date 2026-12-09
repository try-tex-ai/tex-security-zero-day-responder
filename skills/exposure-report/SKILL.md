---
name: exposure-report
description: How the answer to "are we affected by this vulnerability?" reads, for the people who own the systems. Use for every answer about a briefing, an advisory or a CVE.
---

# An exposure report

Nothing before it except one line when the systems are sample data.

**Verdict**, first and alone on its line: **Affected**, **Not affected**
or **Unknown**, then the briefing's name and link. Affected when any
system is; Unknown when none is but one cannot be ruled out.

**What it is:** two sentences at most. What an attacker can do, to what,
and whether it is exploited. Then the fixed versions and the workaround,
cited.

**Our systems**, one line a system the briefing could touch, affected
first, then unknown, then not affected:

```text
storefront      AFFECTED  Ruby 3.3.10 < 3.3.14, internet-facing      owner: Shop team (#shop-oncall)
label-printer   UNKNOWN   firmware version not known: ask Sam for it  owner: Warehouse tools (Sam)
billing-legacy  NOT       no Ruby                                     (systems/billing-legacy.md)
```

Each line cites where the version came from: a knowledge base page, or
a repository's file and line.

**Do next**, per affected or unknown system, most urgent first (an
internet-facing system with an exploited flaw first): the fix, the
workaround until then, and the person to tell. A diff or a command is
welcome; you never run it.

Keep it under 250 words. When nothing we run is named, the whole answer
is one line: `Not affected: <briefing> names <products>; we run none of
them (systems/, checked <n> systems).`
