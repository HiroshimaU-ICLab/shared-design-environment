# Source mapping and validation status

Sources: forgejo-image-info.txt, forgejo-start.sh, app-sanitized.ini supplied from the running lab server.

- Image tag: exact inspected OCI reference. Digest was not supplied; local SIF checksum is recorded on pull, not proof of identical upstream content.
- Runtime: Apptainer exec with mapped home, tmp, work/custom paths; native Forgejo web command. Wrapper uses global CLI options before subcommand to support admin CLI as well; actual invocation remains to be tested.
- Storage: SQLite, repository and LFS paths, annex enabled, registration disabled, sign-in required, offline mode, file sessions copied from observed settings.
- Redacted settings are not copied. New secrets generated with OpenSSL; compatibility of token formats must be verified on real startup. Defaults used for omitted settings.
- Deliberate test differences: ordinary user, separate prefix, loopback, alternate ports, user systemd rather than production system service. No production data or credentials.

Executed locally: bash syntax check; default plan; rejection of production port, production prefix, duplicate ports. Apptainer is absent in the build runtime; image pull, actual installation, CLI, service, Git and annex tests have not been executed. This is not a validated production installer.

## v0.2 real-host evidence, 2026-12-13

mmred3, ordinary user fuji: OCI pull, SIF generation, Forgejo 17.0.2-git-annex0+gitea-1.22.0 startup, SQLite, loopback HTTP 13001 and SSH 12223, admin login and private repository creation succeeded. SSH as git failed; fuji succeeded. Git push 89328032a0 and annex commit b69d653c0f succeeded. DataLad authentication initially failed; explicit SSH config alias enabled successful annex copy and retrieval. whereis reported sender and origin. Two independent retrievals matched the 64 MiB annex key SHA256:
42b6c1c960e2bad1eb1695629db36fa2cfcb29ad326f5a6221f82a6f704dbef2.
Restart itself lacks a confirming startup log. systemd, backup/restore and cross-host tests remain unverified.

## v0.3 changes

The two JWT hex values decoded to 48 bytes instead of 32; Forgejo logged automatic key generation. Remove these settings and delegate generation to Forgejo. Display OS SSH username in plan and document successful alias workflow. Retain loopback test scope. v0.2 runtime evidence does not validate v0.3. Fresh startup required.

## v0.4 interface and portability change

Removed fixed lab-specific port and directory exclusions. The prefix must be new; installation checks listening TCP ports using ss. The service remains loopback-only. Client v0.3 accepts the SSH username. These changes have been made in source but require fresh target-side validation, including port checks, startup, JWT generation and client-to-server exchange. No production or cross-site validation is claimed.
