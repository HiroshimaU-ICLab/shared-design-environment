#!/usr/bin/env bash
set -euo pipefail
umask 077
host=localhost; prefix="$HOME/sde-server-test"; http=13001; ssh=12223; mode=plan
image=codeberg.org/forgejo-aneksajo/forgejo-aneksajo:v17.0.2-git-annex0-rootless
while (($#)); do
 case "$1" in
 --host) host="$2"; shift 2;; --prefix) prefix="$2"; shift 2;; --http-port) http="$2"; shift 2;; --ssh-port) ssh="$2"; shift 2;; --plan) mode=plan; shift;; --install) mode=install; shift;; *) echo "Unknown argument: $1" >&2; exit 2;; esac
done
[[ $host =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]*$ && $prefix =~ ^/[a-zA-Z0-9_./-]+$ ]] || exit 2
for p in "$http" "$ssh"; do [[ $p =~ ^[1-9][0-9]{3,4}$ ]] && ((p>=1024 && p<=65535)) || exit 2; done
[[ $http != "$ssh" ]] || exit 2
command -v realpath >/dev/null || { echo 'Missing prerequisite: GNU realpath' >&2; exit 1; }
[[ ! -e "$prefix" && ! -L "$prefix" ]] || { echo 'Prefix already exists' >&2; exit 2; }
prefix=$(realpath -m -- "$prefix")
[[ $prefix =~ ^/[a-zA-Z0-9_./-]+$ ]] || exit 2
[[ $prefix != / && ! -e "$prefix" && ! -L "$prefix" ]] || exit 2
printf 'Mode: %s\nPrefix: %s\nImage: %s\nAdvertised Web: http://%s:%s/\nAdvertised SSH: %s@%s:%s\n' "$mode" "$prefix" "$image" "$host" "$http" "$(id -un)" "$host" "$ssh"
echo 'Listeners are loopback-only; remote access requires an authorized route.'
if [[ $mode != install ]]; then echo 'Plan only: arguments and paths checked; remaining prerequisites, ports and connectivity not tested.'; exit 0; fi
[[ $(id -u) != 0 ]] || { echo 'Run as an ordinary user'; exit 1; }
command -v apptainer >/dev/null
command -v openssl >/dev/null
command -v ss >/dev/null
listeners=$(ss -H -lnt) || { echo 'Cannot inspect listening TCP ports' >&2; exit 1; }
for p in "$http" "$ssh"; do
 if awk -v port="$p" '$4 ~ (":" port "$") {found=1} END {exit !found}' <<< "$listeners"; then echo "Port already listening: $p" >&2; exit 1; fi
done
mkdir -m 700 "$prefix" # refuse any existing directory
mkdir -p "$prefix"/{conf,custom,work/data,work/log,tmp}
apptainer pull "$prefix/forgejo-aneksajo.sif" "docker://$image"
sha256sum "$prefix/forgejo-aneksajo.sif" > "$prefix/image.sha256"
cat > "$prefix/conf/app.ini" <<INI
APP_NAME = SDE Forgejo
RUN_USER = $(id -un)
WORK_PATH = /forgejo/work
RUN_MODE = prod
[database]
DB_TYPE = sqlite3
PATH = /forgejo/work/data/forgejo.db
[repository]
ROOT = /forgejo/work/data/forgejo-repositories
[server]
HTTP_ADDR = 127.0.0.1
HTTP_PORT = $http
DOMAIN = $host
ROOT_URL = http://$host:$http/
APP_DATA_PATH = /forgejo/work/data
START_SSH_SERVER = true
SSH_LISTEN_HOST = 127.0.0.1
SSH_LISTEN_PORT = $ssh
SSH_PORT = $ssh
SSH_DOMAIN = $host
DISABLE_SSH = false
LFS_START_SERVER = true
OFFLINE_MODE = true
[lfs]
PATH = /forgejo/work/data/lfs
[mailer]
ENABLED = false
[service]
DISABLE_REGISTRATION = true
REQUIRE_SIGNIN_VIEW = true
DEFAULT_ALLOW_CREATE_ORGANIZATION = true
[openid]
ENABLE_OPENID_SIGNIN = false
ENABLE_OPENID_SIGNUP = false
[session]
PROVIDER = file
[log]
MODE = console
LEVEL = info
ROOT_PATH = /forgejo/work/log
[security]
INSTALL_LOCK = true
SECRET_KEY = $(openssl rand -hex 32)
INTERNAL_TOKEN = $(openssl rand -hex 64)
[oauth2]
[annex]
ENABLED = true
INI
cat > "$prefix/forgejo.sh" <<'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
BASE=$(cd -- "$(dirname -- "$0")" && pwd)
exec apptainer exec --home "$BASE:/forgejo" --bind "$BASE/tmp:/tmp" --pwd /forgejo/work --env USER="$(whoami)" --env TMPDIR=/tmp --env GITEA_WORK_DIR=/forgejo/work --env GITEA_CUSTOM=/forgejo/custom "$BASE/forgejo-aneksajo.sif" forgejo --config /forgejo/conf/app.ini --work-path /forgejo/work --custom-path /forgejo/custom "$@"
SCRIPT
chmod 700 "$prefix/forgejo.sh"
cat > "$prefix/sde-forgejo-test.service" <<UNIT
[Unit]
Description=Isolated SDE Forgejo test
[Service]
WorkingDirectory=$prefix
ExecStart=$prefix/forgejo.sh web
Restart=on-failure
RestartSec=5
[Install]
WantedBy=default.target
UNIT
printf 'Files prepared; service not started. See README for bootstrap and tests.\n'
