---
name: repo-scan
description: Clones the repositories to check and lists every line where one pins a version of a product, in Dockerfiles, version files, manifests and lockfiles. Use to find which version a repository really runs.
---

# Repository scan

Clone the repositories your instructions name, once a session, shallow:

```sh
SKILL_DIR/scan.sh clone owner/name owner/other
```

`SKILL_DIR` is this skill's base directory, which the harness names when
the skill loads. They land under `repos/` in the current directory. It
exits non-zero, naming them, when any could not be cloned. Then name the
products the briefing is about, as they appear in files:

```sh
SKILL_DIR/scan.sh find ruby rails puma
```

```text
== ruby
acme/shop  Dockerfile:1                FROM ruby:3.3.10-slim
acme/shop  .ruby-version:1             3.3.10
acme/shop  Gemfile.lock:212            RUBY VERSION ruby 3.3.10p184
acme/api   NOT CLONED: unknown
```

It searches only files that pin versions, most telling first: Dockerfiles
and version files, then manifests, then compose files, Terraform and Helm
charts, then lockfiles, then CI workflows. It matches the product as a
whole word, case-insensitively, and shows at most 8 lines a file, saying
how many more there are. A repository listed as `none` pins no version
of the product in those files, which is not proof it does not use it. One
`NOT CLONED` is unknown, never safe.

Read the files; never run, build or install anything in a repository.
