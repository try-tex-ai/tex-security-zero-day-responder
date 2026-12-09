locals {
  skills = concat(
    ["exposure-report", "version-check"],
    length(var.repos) > 0 ? ["repo-scan"] : [],
  )

  skill_files = {
    for s in local.skills : s => {
      for f in fileset("${path.module}/skills/${s}", "**") :
      f => file("${path.module}/skills/${s}/${f}")
    }
  }

  executable = {
    "version-check" = ["affected.py"]
    "repo-scan"     = ["scan.sh"]
  }

  # Zero Wire's feed, to read a briefing someone names; GitHub, to clone
  # the repos. Nothing else: the agent pushes nowhere and holds no token.
  egress = concat(
    ["radar.cloudflare.com"],
    length(var.repos) > 0 ? ["github.com", "codeload.github.com"] : [],
  )
}

resource "tex_knowledge_base" "security" {
  name        = "${var.name_prefix}${var.knowledge_base}"
  description = "What we run, where and who owns it, and every security briefing checked against it."
  guidance    = templatefile("${path.module}/knowledge-base-guidance.md.tftpl", { sample = var.sample })

  curator {
    model          = var.curator_model
    tokens_per_day = 2000000
  }

  # Starting pages. Once the curator or a person changes one, it is
  # theirs: a later apply leaves it as it is.
  seed = merge(
    {
      for f in fileset("${path.module}/knowledge", "**/*.md") :
      f => file("${path.module}/knowledge/${f}")
    },
    {
      "index.md" = templatefile("${path.module}/knowledge/index.md.tftpl", {
        systems = var.systems
        sample  = var.sample
        repos   = var.repos
      })
    },
    {
      for s in var.systems :
      "systems/${s.name}.md" => templatefile("${path.module}/knowledge/systems/system.md.tftpl", s)
    },
    var.sample ? {
      for f in fileset("${path.module}/sample", "**/*.md") :
      "sample/${f}" => file("${path.module}/sample/${f}")
    } : {},
  )
}

# Cloudflare Radar's Zero Wire: Cloudforce One's security briefings as
# RSS, no token needed. Baselined, so the agent starts on briefings
# published after the apply, not on the ones already listed.
resource "tex_feed" "zero_wire" {
  count  = var.watch_zero_wire ? 1 : 0
  name   = "${var.name_prefix}zero-wire"
  format = "rss"
  url    = "https://radar.cloudflare.com/zero-wire/feed"
}

resource "tex_agent" "zero_day_responder" {
  name           = "${var.name_prefix}zero-day-responder"
  model          = var.model
  knowledge_base = tex_knowledge_base.security.name
  instructions = templatefile("${path.module}/agents/zero-day-responder.md", {
    sample = var.sample
    repos  = var.repos
  })

  dynamic "trigger" {
    for_each = tex_feed.zero_wire
    content {
      feed = trigger.value.name
    }
  }

  dynamic "trigger" {
    for_each = var.slack_channel == null ? [] : [var.slack_channel]
    content {
      slack = trigger.value
    }
  }

  sandbox {
    egress     = local.egress
    web_search = true
  }

  budget {
    sessions_per_day   = 20
    tokens_per_session = 1500000
    max_turns          = 60
  }

  dynamic "notify" {
    for_each = length(var.notify_email) > 0 ? [var.notify_email] : []
    content {
      email {
        to = notify.value
        on = ["finished", "failed", "needs_you"]
      }
    }
  }

  dynamic "skill" {
    for_each = local.skills
    content {
      name       = skill.value
      files      = local.skill_files[skill.value]
      executable = lookup(local.executable, skill.value, null)
    }
  }
}

output "agent" {
  description = "The agent to message, or to mention in the Slack channel."
  value       = tex_agent.zero_day_responder.name
}
