#!/usr/bin/env bash
set -euo pipefail
src=$(cd -- "$(dirname -- "$0")" && pwd)
prefix="$HOME/.local/share/sde-client"; host=; port=2222; sshuser=git; web=; userdir="$HOME/sde-client"; image=docker://python:3.11-bookworm; plan=0
while (($#)); do
 case "$1" in
 --prefix) prefix=$2; shift 2;; --user-dir) userdir=$2; shift 2;; --host) host=$2; shift 2;; --port) port=$2; shift 2;; --ssh-user) sshuser=$2; shift 2;; --web) web=$2; shift 2;; --image) image=$2; shift 2;; --plan) plan=1; shift;; *) echo "Unknown option: $1" >&2; exit 2;; esac
done
[[ $prefix = /* && $userdir = /* && $prefix != *:* && $userdir != *:* && $sshuser =~ ^[a-zA-Z_][a-zA-Z0-9_.-]*$ && $host =~ ^[a-zA-Z0-9.-]+$ && $port =~ ^[0-9]{1,5}$ ]] || { echo 'Specify --host HOST and absolute paths; valid SSH port required.' >&2; exit 2; }
((10#$port >= 1 && 10#$port <= 65535)) || exit 2
command -v realpath >/dev/null || { echo 'Missing prerequisite: GNU realpath'; exit 1; }
# Reject existing paths (including dangling symlinks) before canonicalization.
[[ ! -e $prefix && ! -L $prefix ]] || { echo 'Install prefix already exists; choose a new prefix (no overwrite).' >&2; exit 1; }
[[ ! -e $userdir && ! -L $userdir ]] || { echo 'User directory already exists; choose a new directory.' >&2; exit 1; }
# GNU realpath resolves existing symlink components and normalizes missing paths.
prefix=$(realpath -m -- "$prefix")
userdir=$(realpath -m -- "$userdir")
[[ $prefix != / && $userdir != / && $prefix != *:* && $userdir != *:* && $prefix != "$userdir" && $userdir != "$prefix/"* && $prefix != "$userdir/"* ]] || { echo 'Use separate non-root directories without colons.' >&2; exit 2; }
[[ ! -e $prefix && ! -L $prefix && ! -e $userdir && ! -L $userdir ]] || { echo 'Resolved directories must not exist.' >&2; exit 1; }
printf 'Install: %s\nUser workspace: %s\nSSH: %s@%s:%s\nImage: %s\n' "$prefix" "$userdir" "$sshuser" "$host" "$port" "$image"
if ((plan)); then echo "Plan only: paths checked; platform, remaining prerequisites and connectivity not tested."; exit 0; fi
[[ $(uname -s) = Linux && $(uname -m) = x86_64 ]] || { echo 'Linux x86_64 required'; exit 1; }
for cmd in apptainer curl tar; do command -v "$cmd" >/dev/null || { echo "Missing prerequisite: $cmd"; exit 1; }; done
[[ ! -e $prefix && ! -L $prefix ]] || { echo 'Install prefix already exists; choose a new prefix (no overwrite).'; exit 1; }
[[ ! -e $userdir && ! -L $userdir ]] || { echo 'User directory already exists; choose a new directory.'; exit 1; }
mkdir -p "$prefix/bin" "$prefix/locks"
trap 'echo "Installation failed; partial files may remain at $prefix. Existing installations were not intentionally modified." >&2' ERR
cp "$src"/sde-{linux-64.explicit.txt,package-manifest.json} "$prefix/locks/"
apptainer pull "$prefix/sde-client.sif" "$image"
# Bootstrap inside Debian container, avoiding old host glibc.
curl --fail --location --retry 2 https://micro.mamba.pm/api/micromamba/linux-64/latest -o "$prefix/micromamba.tar.bz2"
tar -xjf "$prefix/micromamba.tar.bz2" -C "$prefix" bin/micromamba
# Install at the same container-visible prefix used during execution.
apptainer exec --bind "$prefix:/opt/sde-client" "$prefix/sde-client.sif" env MAMBA_ROOT_PREFIX=/opt/sde-client/mamba-root /opt/sde-client/bin/micromamba create -y -p /opt/sde-client/tools --file /opt/sde-client/locks/sde-linux-64.explicit.txt
cp "$src/enter.sh" "$src/doctor.sh" "$prefix/"
printf 'SDE_USER_DIR=%q\nSDE_HOST=%q\nSDE_PORT=%q\nSDE_SSH_USER=%q\nSDE_WEB=%q\n' "$userdir" "$host" "$port" "$sshuser" "$web" > "$prefix/client.conf"
"$prefix/doctor.sh"
printf 'Installed. Start: %q\n' "$prefix/enter.sh"
