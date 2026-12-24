# Security zero-day responder

A security agent that answers "are we affected?" within minutes of a
vulnerability being published, and changes nothing. Each new
[Cloudflare Radar Zero Wire](https://radar.cloudflare.com/zero-wire)
briefing, or a person asking about one, starts a check against what you
run: the inventory in its knowledge base and the versions your
repositories pin. It answers with the verdict, each affected system and
its owner, and the fix, citing every claim. A curator files each check
and keeps the inventory current, so the next briefing starts from what
the last one taught. It runs on [Tex](https://trytex.ai), defined here as
Terraform.

## Try it on the sample

You need a Tex org and [Terraform](https://developer.hashicorp.com/terraform/install) 1.11 or later.
To run an agent, the org also needs credit (Settings, Billing, from $5).
Model tokens can go on your own API key instead (Settings, Model keys), but
run minutes still use credit.

1. In Tex, as an admin, open Settings, API tokens, and make a token.
2. Apply it as it is. `sample = true` seeds Harbor, an invented shop, as
   the systems to check, and nothing runs until you message the agent:

   ```sh
   git clone https://github.com/try-tex-ai/tex-security-zero-day-responder
   cd tex-security-zero-day-responder
   export TEX_API_KEY=...   # the token
   terraform init
   terraform apply
   ```

3. In Tex, open zero-day-responder and send it
   `Check the newest Zero Wire briefing against our systems.`

## Use it on your systems

```sh
cp terraform.tfvars.example terraform.tfvars
```

Set `sample = false`, then delete Harbor's pages, under `sample/` in the
knowledge base, in Tex: the knowledge base keeps a page it no longer
seeds. Then set:

- **`systems`:** what you run, with versions, its owner and where it
  runs. Each becomes a page the curator keeps. A system you leave out can
  still be taught in a session: "we also run a Jenkins 2.480 in the
  office."
- **`repos`:** public GitHub repositories whose Dockerfiles, version
  files and lockfiles the agent reads for the versions they really pin.
- **`watch_zero_wire = true`:** a check on each new Zero Wire briefing.
  Most name nothing you run, and those answers are one line.
- **`slack_channel`:** the channel's id. Install Tex's Slack app in
  Settings, Slack, and `/invite @Tex` there. A message that mentions Tex
  starts a check, answered in its thread. Only members of your Tex org,
  matched by their Slack email, can start one, and when several agents
  listen in the channel, the word after the mention names the agent.
- **`notify_email`:** members emailed when a check finishes.

## Sample

The agent's answer to the message above, from a real run on 2026-12-17
with `sample = true`. The briefing is real and was the newest that day;
Harbor's systems are invented. […] marks what we cut.

> These are sample systems (Harbor): the knowledge base lists none of ours yet, so add your real systems to `systems/` before relying on this check.
>
> **Affected**: Microsoft IIS Forms authentication bypass, CVE-2026-105519. https://radar.cloudflare.com/zero-wire/microsoft-iis-forms-authentication-bypass
>
> **What it is:** With one crafted request and no login, an attacker can get past the access restrictions of IIS apps that use ASP.NET Forms authentication; at worst they can run code. It is being exploited and is on CISA's Known Exploited Vulnerabilities list. The fix is Microsoft's 10 Dec 2026 out-of-band update (KB5143584 on Windows Server 2022) plus the latest .NET Framework update. Microsoft says no workaround replaces the update (briefing).
>
> **Our systems**
> ```text
> billing-legacy  AFFECTED  IIS 10 + ASP.NET Web Forms on Windows Server 2022, last updated 2026-11-10, before the 2026-12-10 fix; VPN only   owner: Finance engineering (#fin-eng)   (sample/systems/billing-legacy.md)
> storefront      NOT       no IIS (Ruby/Puma on ECS)                 (sample/systems/storefront.md)
> marketing-site  NOT       no IIS (nginx/PHP)                        (sample/systems/marketing-site.md)
> label-printer   NOT       no IIS (Node.js)                          (sample/systems/label-printer.md)
> ```
> […]
>
> **Do next: billing-legacy** (tell #fin-eng)
> 1. On both VMs, install KB5143584 and the latest .NET Framework security update (8 Dec 2026, which fixes CVE-2026-142748). Then restart: Microsoft says the server is not protected until the restart is done.
> 2. Being reachable only over the VPN lowers the risk but does not remove it, since the flaw is exploited. Until the update is in, review the security controls in front of it, as Microsoft advises.
> 3. Look for signs of compromise: Defender detections `Exploit:Win32/IISMemLeak.BT` and "Possible IIS web shell". If ASP.NET machine keys may have been exposed, rotate them following Microsoft's guidance, because attackers can use stolen keys to keep access after the update.

## How it works

```text
main.tf                          the knowledge base, its curator, the feed and the agent
variables.tf                     sample, systems, repos, Zero Wire, Slack, email
agents/zero-day-responder.md     the agent's instructions
skills/exposure-report/          Markdown: how the answer reads
skills/version-check/affected.py Python: our versions against the fixed ones, branch by branch
skills/repo-scan/scan.sh         Bash: clones the repos and lists the lines that pin versions (with repos only)
knowledge/                       the knowledge base's starting pages and page formats
sample/                          Harbor's invented systems (with sample only)
```

The agent reads the knowledge base at `/knowledge_base` and never writes
it: the curator does, after each session. Correct a check in its session
("billing-legacy was retired last month") and the curator updates the
system's page. The starting pages are a seed: once the curator or a
person changes one, a later `terraform apply` leaves it as it is.

Each skill loads read-only, as a Claude Code or Codex skill. The sandbox
has bash, git and Python 3.

## What it is not

It finds exposure; it does not patch. It has no tool that writes and no
credential, so the fix is a person's. A verdict is only as good as the
inventory: a system nobody listed is one it cannot see, and a version it
cannot find is reported as unknown, never as safe.

[docs/safety.md](docs/safety.md) says what the agent can reach and spend.

## License

MIT
