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

The installer now accepts --ssh-user (default git), persists SDE_SSH_USER, and uses it when creating a new SSH configuration. Existing configurations are preserved. The package locks are unchanged. This change is not yet validated on a real host; the 0.1 field trial and 0.2 mock tests do not establish 0.3 execution.
