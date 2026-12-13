#!/usr/bin/env bash
set -euo pipefail
base=$(cd -- "$(dirname -- "$0")" && pwd)
source "$base/client.conf"
SDE_SSH_USER=${SDE_SSH_USER:-git}
umask 077
mkdir -p "$SDE_USER_DIR"/{workspace,.ssh,.cache/uv/python}
chmod 700 "$SDE_USER_DIR" "$SDE_USER_DIR/.ssh"
if [[ ! -f $SDE_USER_DIR/.ssh/id_ed25519_forgejo ]]; then
 ssh-keygen -q -t ed25519 -N '' -f "$SDE_USER_DIR/.ssh/id_ed25519_forgejo"
 printf 'Register this public key in Forgejo: %s\n' "$SDE_WEB"
 cat "$SDE_USER_DIR/.ssh/id_ed25519_forgejo.pub"
fi
if [[ ! -e $SDE_USER_DIR/.ssh/config ]]; then
 printf 'Host %s\n  HostName %s\n  User %s\n  Port %s\n  IdentityFile /sde/.ssh/id_ed25519_forgejo\n  IdentitiesOnly yes\n' "$SDE_HOST" "$SDE_HOST" "$SDE_SSH_USER" "$SDE_PORT" > "$SDE_USER_DIR/.ssh/config"
fi
export APPTAINERENV_PREPEND_PATH=/opt/sde-client/tools/bin
export APPTAINERENV_UV_CACHE_DIR=/sde/.cache/uv
export APPTAINERENV_UV_PYTHON_INSTALL_DIR=/sde/.cache/uv/python
export APPTAINERENV_GIT_SSH_COMMAND='ssh -F /sde/.ssh/config'
# Configure Git in the isolated SDE home before entering the workspace.
sde_git() {
 apptainer exec --home "$SDE_USER_DIR:/sde" --bind "$base:/opt/sde-client:ro" "$base/sde-client.sif" /opt/sde-client/tools/bin/git "$@"
}
for field in user.name user.email; do
 if [[ -z $(sde_git config --global --get "$field" || true) ]]; then
  case "$field" in user.name) prompt='Git full name';; user.email) prompt='Git email address';; esac
  while true; do
   read -r -p "$prompt: " value || { echo 'Git identity setup requires interactive input.' >&2; exit 1; }
   [[ $value =~ [^[:space:]] ]] && break
  done
  sde_git config --global "$field" "$value"
 fi
done
exec apptainer shell --home "$SDE_USER_DIR:/sde" --bind "$base:/opt/sde-client:ro" --pwd /sde/workspace "$base/sde-client.sif"
