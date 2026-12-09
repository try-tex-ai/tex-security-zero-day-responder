# Briefings

One page a briefing checked, named by its date and name:
`briefings/YYYY-MM-DD-<name>.md`.

```markdown
# 2026-11-19 ruby2shell

https://radar.cloudflare.com/zero-wire/ruby2shell

- **Affected:** Ruby before 3.3.14, 3.4.13 and 4.0.10
- **Workaround:** none
- **Urgency:** Prioritize patching

## Our systems

- [billing-api](../systems/billing-api.md): affected (Ruby 3.3.10).
  Dana patched it to 3.3.14 on 2026-11-20.
- [docs-site](../systems/docs-site.md): not affected (no Ruby).
```
