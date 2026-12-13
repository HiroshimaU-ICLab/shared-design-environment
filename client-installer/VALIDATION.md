# Validation

Performed locally: extracted 114 top-level URL/MD5/SHA256 triples from supplied grep output, compared exact values with manifest and explicit file, checked unique URLs. Bash syntax and plan tests below. No network download, Apptainer execution, package installation, or remote SSH/annex transfer tested in this environment.

Acceptance on target: run plan; install into new user paths; doctor succeeds; register key; verify SSH; clone authorized test repository; retrieve annex data; run documented workflow and compare reference results. Record any failures before changing production.

Local checks: bash -n passed; valid plan passed; invalid host and port rejected.

## mmred3 field trial — 0.1, 2026-12-13 (JST)

User-supplied terminal logs: CentOS 7, existing Apptainer 1.3.2. User-owned installation completed, 114 packages linked, doctor printed Git 2.56.1, git-annex 10.20260717, DataLad 1.8.0, uv 0.13.12 and Python 3.14.10. Shell entry and SSH key generation succeeded. Forgejo authentication succeeded after manual key registration. Initial clone failed at annex init because Git identity was missing; manual configuration and annex init succeeded, followed by a successful clone (nested in the first clone). `datalad get .` returned without an error; independent missing-annex inventory was not supplied. The SVD workflow completed with 60 designs, 5528 features, 5 coefficients and degree 3. Comparison of 13 CSV files gave maximum absolute difference 1.032e-13 and maximum scaled relative difference 8.588e-15; six S2P numeric comparisons reported zero difference. The comparison script does not enforce a threshold or verify PNG/model binaries; freshness of individual S2P files was not independently checked. This was a same-host independent client trial, not a cross-site trial.

## 0.2 change

First entry now checks and prompts for missing Git identity inside the isolated home, before opening the shell. Existing identity is preserved. No dependency or package lock changes. The revised entry script requires target-side confirmation.

Local 0.2 checks: Bash syntax passed; mocked Apptainer with real Git and a pre-existing dummy SSH key confirmed first-entry identity creation and second entry without prompts. Real Apptainer execution of revised script not tested.

## 0.3 interface change

The installer now accepts --ssh-user (default git), persists SDE_SSH_USER, and uses it when creating a new SSH configuration. Existing configurations are preserved. The package locks are unchanged. The following real-host trial validates the new configuration and SSH clone path.

## v0.3 real-host trial — 2026-12-13 (JST)

On mmred3, the installer was obtained directly from GitHub. Plan reported the new user-owned prefix and workspace and SSH fuji@127.0.0.1:12224. First-entry Git identity prompts were completed and the Apptainer shell opened. The generated /sde/.ssh/config contained HostName 127.0.0.1, User fuji, Port 12224, the generated key path and IdentitiesOnly yes, without manual edits. After public key registration on server v0.4, ssh -T 127.0.0.1 reported successful authentication (also displaying "Unable to access repository path" for the shell-only probe). DataLad clone of the empty private sdeadmin/sde-test repository returned install(ok); empty-repository warnings were expected. This validates the configurable SSH username and clone path on the same host. Git push, annex content transfer, SVD execution and cross-host operation were not repeated with v0.3. The default git username and existing-config preservation were not retested in this trial.
