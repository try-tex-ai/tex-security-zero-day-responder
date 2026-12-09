variable "sample" {
  description = "Try the agent on Harbor first, an invented shop whose systems are seeded under sample/ in the knowledge base. Set it to false once systems lists your own."
  type        = bool
  default     = true
}

variable "systems" {
  description = "What you run, each a starting page in the knowledge base: its name, the team that owns it, where it runs, and the software in it with versions, such as \"Ruby 3.3.10\". The agent matches each briefing against these; the curator keeps them current from what sessions find."
  type = list(object({
    name  = string
    owner = string
    where = string
    runs  = list(string)
  }))
  default = []
  validation {
    condition     = alltrue([for s in var.systems : can(regex("^[a-z0-9][a-z0-9-]*$", s.name))])
    error_message = "A system's name is lowercase letters, digits and dashes, such as billing-api: it names its page."
  }
}

variable "repos" {
  description = "Public GitHub repositories to check, as owner/name. The agent clones them read-only and reads their Dockerfiles, version files and lockfiles for the versions they pin. Empty, it checks the inventory alone."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for r in var.repos : can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", r))])
    error_message = "A repository is owner/name, such as rails/rails."
  }
}

variable "watch_zero_wire" {
  description = "Start a session on each new Cloudflare Radar Zero Wire briefing. Off, the agent runs only when someone messages it."
  type        = bool
  default     = false
}

variable "slack_channel" {
  description = "A Slack channel's id, such as C0123ABCD. A message there that mentions Tex (\"are we exposed to ruby2shell?\") starts a check, answered in its thread. Unset, you message the agent in Tex."
  type        = string
  default     = null
}

variable "notify_email" {
  description = "Members of your Tex org, by sign-in address, emailed when a check finishes. Empty, Tex emails no one."
  type        = list(string)
  default     = []
}

variable "knowledge_base" {
  description = "The knowledge base's name, after name_prefix."
  type        = string
  default     = "security"
}

variable "name_prefix" {
  description = "Put before the names of the knowledge base, the feed and the agent, such as \"test-\", to apply this beside another copy."
  type        = string
  default     = ""
}

variable "model" {
  description = "The agent's model."
  type        = string
  default     = "claude-opus-5-5"
}

variable "curator_model" {
  description = "The curator's model, which files each check and keeps the inventory current."
  type        = string
  default     = "claude-sonnet-5-5"
}
