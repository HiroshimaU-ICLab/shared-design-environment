#!/usr/bin/env bash
set -euo pipefail
base=$(cd -- "$(dirname -- "$0")" && pwd)
apptainer exec --bind "$base:/opt/sde-client:ro" "$base/sde-client.sif" /bin/bash -ec 'export PATH=/opt/sde-client/tools/bin:$PATH; git --version; git annex version; datalad --version; uv --version; python --version; command -v ssh; command -v ssh-keygen'
