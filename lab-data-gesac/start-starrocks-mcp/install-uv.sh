#!/usr/bin/env sh
# Install Astral uv for the current user.
# Usage: sh install-uv.sh

set -eu

if command -v uv >/dev/null 2>&1; then
  printf 'uv is already installed: %s\n' "$(uv --version)"
  exit 0
fi

installer="$(mktemp)"
trap 'rm -f "$installer"' EXIT HUP INT TERM

downloaded=false

if command -v curl >/dev/null 2>&1; then
  # Some corporate proxies terminate curl's default connection unexpectedly.
  # HTTP/1.1 is broadly compatible, and retries handle transient TLS failures.
  attempt=1
  while [ "$attempt" -le 3 ]; do
    if curl --fail --location --silent --show-error --http1.1 \
      https://astral.sh/uv/install.sh --output "$installer"; then
      downloaded=true
      break
    fi
    printf 'uv installer download failed (attempt %s/3).\n' "$attempt" >&2
    attempt=$((attempt + 1))
    sleep 2
  done
fi

if [ "$downloaded" = false ] && command -v wget >/dev/null 2>&1; then
  if wget --quiet --output-document="$installer" https://astral.sh/uv/install.sh; then
    downloaded=true
  fi
fi

if [ "$downloaded" = false ]; then
  printf '%s\n' 'Error: could not download uv. Check network/proxy access to https://astral.sh.' >&2
  exit 1
fi

sh "$installer"

# The official installer normally places uv here.  Include it for this run so
# verification succeeds even before a new shell has loaded the PATH changes.
export PATH="$HOME/.local/bin:$PATH"

if command -v uv >/dev/null 2>&1; then
  printf 'Installed %s\n' "$(uv --version)"
  printf '%s\n' 'If uv is unavailable in a new terminal, add $HOME/.local/bin to PATH.'
else
  printf '%s\n' 'uv installation completed, but uv was not found on PATH.' >&2
  exit 1
fi
