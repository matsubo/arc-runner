# Runner image of matsubo's self-hosted ARC runners (the p720 CI VM's scale
# sets). The stock image plus what GitHub-hosted runners ship and the
# workflows kept installing per job:
#   gh               gh-based steps (auto-merge, labelling, issues)
#   build-essential  gems and npm packages with native extensions
#   libatomic1       the official Node binaries (setup-node) exit 127 without it
# Rebuilt every day from :latest (.github/workflows/build.yml): ARC runners
# never self-update, and GitHub stops queueing jobs to a runner version 30 days
# after a newer one is released.
FROM ghcr.io/actions/actions-runner:latest

USER root

# gh from GitHub's own apt repository (Ubuntu's universe carries a far older gh).
RUN install -d -m 755 /etc/apt/keyrings \
 && curl -fsSLo /etc/apt/keyrings/githubcli-archive-keyring.gpg \
      https://cli.github.com/packages/githubcli-archive-keyring.gpg \
 && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends build-essential gh libatomic1 \
 && rm -rf /var/lib/apt/lists/*

# Opt-in only: other scale sets select their own runtimes. Preserve npm/npx's
# relative symlinks and keep Bun independent of Node version selection.
COPY --from=node:26-bookworm-slim /usr/local/ /opt/node/
COPY --from=oven/bun:1.4.2 /usr/local/bin/bun /opt/bun/bin/bun

USER runner
