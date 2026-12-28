#!/usr/bin/env bash
# Installs PowerShell in a Claude cloud environment. Bash, because it runs before pwsh exists.
# Paste it into the environment's setup script at claude.ai/code.

install_pwsh() {
  . /etc/os-release &&
    curl -fsSL --retry 3 https://packages.microsoft.com/keys/microsoft.asc -o /usr/share/keyrings/microsoft.asc &&
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.asc] https://packages.microsoft.com/ubuntu/$VERSION_ID/prod $VERSION_CODENAME main" \
      > /etc/apt/sources.list.d/microsoft.list &&
    apt-get update -qq &&
    apt-get install -y -qq powershell &&
    pwsh --version
}

# A failing setup script can stop the session from starting, and PowerShell isn't worth that.
command -v pwsh >/dev/null || install_pwsh || echo 'PowerShell was not installed; the dev: skill scripts will not run.' >&2
exit 0
