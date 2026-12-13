# SDE Client Installer — prototype 0.3

Linux x86_64 with working Apptainer, curl, tar (bzip2 support), GNU realpath, SSH keygen, and outbound HTTPS. No root needed for a user-owned prefix. Install Apptainer separately using the site's supported method. No binaries included.

```bash
./install.sh --host forgejo.example.org --ssh-user git --port 2222 --web http://forgejo.example.org:3000 --plan
./install.sh --host forgejo.example.org --ssh-user git --port 2222 --web http://forgejo.example.org:3000
~/.local/share/sde-client/enter.sh
```

On first entry, enter your Git full name and email address when prompted. Existing nonempty Git identity settings in the isolated SDE home are preserved. Register the printed public key in Forgejo. Inside SDE, verify SSH with `ssh -F /sde/.ssh/config -T git@forgejo.example.org` (Forgejo may return nonzero even when authentication succeeds; inspect message). Then clone an authorized repository using `datalad clone ssh://git@forgejo.example.org:2222/OWNER/REPOSITORY.git`, enter it and use `datalad get .` and its documented execution command. Replace the example hostname, port, owner and SSH username with those in the authorized repository clone URL. For the rootless [Server Installer](../server-installer/README.md), use the server OS account shown in that URL, not necessarily git. The default SSH username is git. For a loopback test on the same host, use --host 127.0.0.1 --port 12223 --ssh-user SERVER_OS_USER --web http://localhost:13001 (replace SERVER_OS_USER). For a remote client use an authorized tunnel or site-approved endpoint. Host key verification remains enabled. No VPN setup or server changes.

`--prefix` and `--user-dir` select distinct new directories. Paths are canonicalized using GNU realpath -m. Existing paths (including dangling symbolic links), root paths and overlapping resolved directories are refused; failed installs leave partial files for inspection. `--plan` displays the resolved configuration and checks arguments and paths without installing anything; it does not verify platform compatibility, remaining prerequisites or connectivity. Do not use the existing production SDE paths. `doctor.sh` checks local tools, not remote authentication. For a shared deployment, administrator must review permissions and per-user configuration; this prototype is single-user.

## Evidence and decisions
- Path-safety revision after the v0.3 field trial: canonicalization and dangling-symlink rejection added. The revised installer has not yet been retested on mmred3.
- v0.3 real-host trial on mmred3: first-entry identity prompts, automatic SSH configuration with a non-default username, SSH authentication and DataLad clone of an empty private repository succeeded against server v0.4. See [VALIDATION.md](VALIDATION.md). Annex transfer and workflow execution were not repeated with v0.3.
- Existing mmred3: CentOS 7 x86_64, Apptainer 1.3.2, base python:3.11-bookworm, micromamba create with conda-forge git-annex datalad uv. 114 exact package URLs and MD5/SHA256 extracted from supplied metadata. Explicit file uses MD5 fragments; SHA256 manifest is retained for audit, not independently enforced by installer.
- Proposed change: build tools inside the container at stable /opt/sde-client/tools to avoid host glibc and prefix relocation problems. This differs from the original host-side creation and /sde/tools mount. Validated on mmred3 with prototype 0.1; see VALIDATION.md.
- Base image tag and micromamba latest endpoint are floating; exact image digest and bootstrap version not recovered. `--image` allows a digest-pinned reference. Full bitwise reproduction is not claimed.
- Record/Replay, EDA/PDK access, multi-user deployment are not implemented here. No automatic modification of existing SSH config. The separate server installer is optional. For existing client installations, preserve the SSH configuration and update its User field manually if needed; copying a new entry script alone does not change it.

## Updating an existing 0.1 installation (identity fix only)

Exit the SDE shell first. From this extracted release directory, run `cp -p enter.sh "$HOME/.local/share/sde-client/enter.sh"` (adjust for a custom prefix). No package download or reinstall is needed. The next entry fills missing Git identity fields only.
