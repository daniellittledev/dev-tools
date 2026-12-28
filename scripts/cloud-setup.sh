#!/usr/bin/env bash
# Prepares a Claude cloud environment: our preferences as the user CLAUDE.md, and PowerShell for the skill scripts.
# Bash, because it runs before pwsh exists. The README says how to use it.

PREFERENCES_URL=https://raw.githubusercontent.com/daniellittledev/dev-tools/main/templates/AGENTS.md

install_preferences() {
  mkdir -p ~/.claude &&
    curl -fsSL --retry 3 "$PREFERENCES_URL" -o ~/.claude/CLAUDE.md
}

install_pwsh() {
  . /etc/os-release &&
    curl -fsSL --retry 3 https://packages.microsoft.com/keys/microsoft.asc -o /usr/share/keyrings/microsoft.asc &&
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.asc] https://packages.microsoft.com/ubuntu/$VERSION_ID/prod $VERSION_CODENAME main" \
      > /etc/apt/sources.list.d/microsoft.list &&
    apt-get update -qq &&
    apt-get install -y -qq powershell &&
    pwsh --version
}

# A failing setup script can stop the session from starting, and neither of these is worth that.
install_preferences || echo 'The user CLAUDE.md was not installed.' >&2
command -v pwsh >/dev/null || install_pwsh || echo 'PowerShell was not installed; the dev: skill scripts will not run.' >&2
exit 0
