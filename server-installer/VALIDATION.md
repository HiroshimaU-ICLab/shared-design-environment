# Source mapping and validation status

## Initial development record (before real-host trials)

Sources: forgejo-image-info.txt, forgejo-start.sh, app-sanitized.ini supplied from the running lab server.

- Image tag: exact inspected OCI reference. Digest was not supplied; local SIF checksum is recorded on pull, not proof of identical upstream content.
- Runtime: Apptainer exec with mapped home, tmp, work/custom paths; native Forgejo web command. Wrapper uses global CLI options before subcommand to support admin CLI as well; actual invocation remains to be tested.
- Storage: SQLite, repository and LFS paths, annex enabled, registration disabled, sign-in required, offline mode, file sessions copied from observed settings.
- Redacted settings are not copied. New secrets generated with OpenSSL; compatibility of token formats must be verified on real startup. Defaults used for omitted settings.
- Deliberate test differences: ordinary user, separate prefix, loopback, alternate ports, user systemd rather than production system service. No production data or credentials.

At the initial development stage, executed locally: bash syntax check; default plan; rejection of production port, production prefix, duplicate ports. Apptainer is absent in the build runtime; image pull, actual installation, CLI, service, Git and annex tests have not been executed. These statements describe the initial development stage, not the later real-host trials below. Production deployment remains unverified.

## v0.2 real-host evidence, 2026-12-13

mmred3, ordinary user fuji: OCI pull, SIF generation, Forgejo 17.0.2-git-annex0+gitea-1.22.0 startup, SQLite, loopback HTTP 13001 and SSH 12223, admin login and private repository creation succeeded. SSH as git failed; fuji succeeded. Git push 89328032a0 and annex commit b69d653c0f succeeded. DataLad authentication initially failed; explicit SSH config alias enabled successful annex copy and retrieval. whereis reported sender and origin. Two independent retrievals matched the 64 MiB annex key SHA256:
42b6c1c960e2bad1eb1695629db36fa2cfcb29ad326f5a6221f82a6f704dbef2.
Restart itself lacks a confirming startup log. systemd, backup/restore and cross-host tests remain unverified.

## v0.3 changes

The two JWT hex values decoded to 48 bytes instead of 32; Forgejo logged automatic key generation. Remove these settings and delegate generation to Forgejo. Display OS SSH username in plan and document successful alias workflow. Retain loopback test scope. v0.2 runtime evidence does not validate v0.3. Fresh startup required.

## v0.4 interface and portability change

Removed fixed lab-specific port and directory exclusions. The prefix must be new; installation checks listening TCP ports using ss. The service remains loopback-only. Client v0.3 accepts the SSH username. Fresh target-side evidence is recorded below. No production or cross-site validation is claimed.

## v0.4 real-host trial — 2026-12-13 (JST)

Direct GitHub clone on mmred3; plan and install succeeded as ordinary user fuji with new prefix ~/sde-server-test-v04, HTTP 13002 and SSH 12224. Installation reused the cached SIF. Forgejo 17.0.2-git-annex0+gitea-1.22.0 started at 22:05:46 JST. Both omitted JWT settings logged decoded length 0 and automatic key creation at INFO level; SQLite initialization succeeded, HTTP and SSH listened on loopback at the specified ports, and LFS and git-annex were enabled. Admin/key registration and private empty repository creation were followed by successful SSH authentication and DataLad clone from client v0.3 using its automatically generated fuji SSH configuration. The SSH probe also printed "Unable to access repository path"; the subsequent clone returned install(ok). This is a same-host trial. Occupied-port and existing-prefix rejection, fresh image download, JWT persistence after restart, Git push, annex content transfer, systemd, backup/restore and cross-host deployment were not retested with v0.4. Earlier v0.2 transfer evidence remains separate.

## Post-trial v0.4 safety revision

Static review prompted removal of unused top-level data/log directory creation in favor of work/data and work/log, prefix checks before and after canonicalization, explicit failure handling for ss, and clearer plan and advertised endpoint output. Forgejo configuration and launcher remain unchanged. The revised script has not undergone a new execution trial; earlier v0.4 evidence applies to the pre-revision script.
