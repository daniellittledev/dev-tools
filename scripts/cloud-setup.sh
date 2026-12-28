#!/usr/bin/env bash
# Prepares a Claude cloud environment: our preferences as the user CLAUDE.md, and PowerShell for scripts.
# Pass --dotnet to add the .NET SDK. Bash, because it runs before pwsh exists. The README says how to use it.

PREFERENCES_URL=https://raw.githubusercontent.com/daniellittledev/dev-tools/main/templates/AGENTS.md
DOTNET_VERSION=11.0
DOTNET_PACKAGES=(dotnet-host dotnet-{sdk,runtime,hostfxr,targeting-pack,apphost-pack}-"$DOTNET_VERSION" aspnetcore-{runtime,targeting-pack}-"$DOTNET_VERSION")

warn() { echo "cloud-setup: $*" >&2; }

install_preferences() {
  mkdir -p ~/.claude &&
    curl -fsSL --retry 3 "$PREFERENCES_URL" -o ~/.claude/CLAUDE.md
}

# Unpacks Microsoft's packages instead of installing them, which skips refreshing Ubuntu's package lists, the slowest step.
# It also gets .NET past two obstacles: the default network blocks its usual download site, and these packages are built
# for Debian and ask for libraries by Debian's names. apt still checks every signature, and its state stays in a temporary folder.
unpack() (
  work="$(mktemp -d)" || exit 1
  apt=(apt-get -qq
    -o "Dir::Etc::SourceList=$work/sources.list" -o Dir::Etc::SourceParts=/dev/null
    -o "Dir::State::Lists=$work/lists" -o "Dir::Cache=$work"
    -o APT::Sandbox::User=root -o Acquire::Retries=3)

  mkdir -p "$work/lists/partial" "$work/debs" &&
    cd "$work/debs" &&
    curl -fsSL --retry 3 https://packages.microsoft.com/keys/microsoft.asc -o "$work/microsoft.asc" &&
    echo "deb [arch=amd64 signed-by=$work/microsoft.asc] https://packages.microsoft.com/debian/12/prod bookworm main" > "$work/sources.list" &&
    "${apt[@]}" update &&
    "${apt[@]}" download "$@" || exit 1

  for deb in *.deb; do dpkg-deb -x "$deb" / || exit 1; done
)

# Unpacking doesn't bring dependencies, and both PowerShell and .NET crash without this one.
install_icu() {
  ldconfig -p | grep -q libicuuc && return
  apt-get update -qq && apt-get install -y -qq '^libicu[0-9]+$' >/dev/null
}

has_pwsh() { pwsh --version >/dev/null 2>&1; }
has_dotnet() { dotnet --list-sdks 2>/dev/null | grep -q "^$DOTNET_VERSION"; }

# A failing setup script can stop the session from starting, and nothing here is worth that.
install_preferences || warn 'the user CLAUDE.md was not installed.'
install_icu || warn 'the ICU library was not installed.'
has_pwsh || unpack powershell
has_pwsh || warn 'PowerShell is not working, so the dev: skill scripts will not run.'
if [ "${1:-}" = --dotnet ]; then
  # Unpacking over another .NET would hide its SDKs from the projects that need them.
  command -v dotnet >/dev/null || unpack "${DOTNET_PACKAGES[@]}"
  has_dotnet || warn ".NET $DOTNET_VERSION is not available."
fi
exit 0
