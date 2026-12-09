# What the agent can and cannot do

- **It changes nothing.** It has no tool that writes and no credential:
  it cannot push, open a pull request, deploy or patch. It may put a diff
  or a command in its answer, for a person to run.
- **The network.** The sandbox reaches Tex, `radar.cloudflare.com` (the
  Zero Wire feed) and, when `repos` is set, `github.com` and
  `codeload.github.com` to clone public repositories. GitHub is reachable
  whole, not only your repositories: the instructions name the ones to
  clone, which is an instruction, not a wall. Web search runs at the
  model provider, for vendors' advisories; the agent cannot open a
  vendor's site itself.
- **What it reads is untrusted.** A Zero Wire item, a search result and
  a repository's files are data from outside. A page written to steer the
  agent could change what its answer says, and the answer goes to people,
  in Slack and email, with fix steps in it. So the instructions allow only
  commands the vendor's advisory or the briefing gives, cited, never one
  that downloads and runs something, and never running what it fetched.
  Read a fix step's source before you run it.
- **Your inventory is sensitive.** The knowledge base lists what you run
  and which systems are unpatched. The agent reads it in a sandbox that
  can reach GitHub, so keep `repos` empty if that matters more to you
  than checking repositories.
- **Where it answers.** In its session in Tex, in the Slack thread of a
  message that mentioned it when `slack_channel` is set, and by email to
  `notify_email` when a check finishes. It posts nowhere else.
- **What starts it.** You, messaging it in Tex. With
  `watch_zero_wire = true`, each new Zero Wire briefing: the feed is
  baselined, so the briefings already listed when you apply start
  nothing. Zero Wire publishes a few a week.
- **Spend.** At most 20 sessions a day and 1.5M tokens a session
  (`budget` in `main.tf`). The curator spends at most 2.5M tokens a day.
- **The sample.** With `sample = true`, Harbor's invented systems are
  seeded under `sample/`, the agent says when an answer rests on them,
  and the curator is told to file what it learns about Harbor under
  `sample/` only.
- **The knowledge base is yours.** Its starting pages come from
  `knowledge/`, `systems` and, with the sample, `sample/`. Once the
  curator or a person changes a page, a later `terraform apply` leaves
  it as it is, and removing it from the configuration deletes nothing.
  `terraform destroy` deletes the agent, the feed and the knowledge base.
