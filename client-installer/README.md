# SDE Client Installer — prototype 0.2

Linux x86_64 with working Apptainer, curl, tar (bzip2 support), SSH keygen, and outbound HTTPS. No root needed for a user-owned prefix. Install Apptainer separately using the site's supported method. No binaries included.

```bash
./install.sh --host 192.168.0.31 --port 2222 --web http://192.168.0.31:3000 --plan
./install.sh --host 192.168.0.31 --port 2222 --web http://192.168.0.31:3000
~/.local/share/sde-client/enter.sh
```

On first entry, enter your Git full name and email address when prompted. Existing nonempty Git identity settings in the isolated SDE home are preserved. Register the printed public key in Forgejo. Inside SDE, verify SSH with `ssh -F /sde/.ssh/config -T git@192.168.0.31` (Forgejo may return nonzero even when authentication succeeds; inspect message). Then clone an authorized repository using `datalad clone ssh://git@192.168.0.31:2222/Fujishima_Lab/REPOSITORY.git`, enter it and use `datalad get .` and its documented execution command. Replace example addresses for other sites. Host key verification remains enabled. No VPN setup or server changes.

`--prefix` and `--user-dir` select distinct new directories. Existing directories are refused; failed installs leave partial files for inspection. Do not use the existing production SDE paths. `doctor.sh` checks local tools, not remote authentication. For a shared deployment, administrator must review permissions and per-user configuration; this prototype is single-user.

## Evidence and decisions
- Existing mmred3: CentOS 7 x86_64, Apptainer 1.3.2, base python:3.11-bookworm, micromamba create with conda-forge git-annex datalad uv. 114 exact package URLs and MD5/SHA256 extracted from supplied metadata. Explicit file uses MD5 fragments; SHA256 manifest is retained for audit, not independently enforced by installer.
- Proposed change: build tools inside the container at stable /opt/sde-client/tools to avoid host glibc and prefix relocation problems. This differs from the original host-side creation and /sde/tools mount. Validated on mmred3 with prototype 0.1; see VALIDATION.md.
- Base image tag and micromamba latest endpoint are floating; exact image digest and bootstrap version not recovered. `--image` allows a digest-pinned reference. Full bitwise reproduction is not claimed.
- Record/Replay, EDA/PDK access, server installer and multi-user deployment are not implemented here. No automatic modification of existing SSH config.

## Updating an existing 0.1 installation

Exit the SDE shell first. From this extracted release directory, run `cp -p enter.sh "$HOME/.local/share/sde-client/enter.sh"` (adjust for a custom prefix). No package download or reinstall is needed. The next entry fills missing Git identity fields only.
