# SDE — User Guide

Shared Design Environment | Version 0.9 | 2026-12-14

This guide is for researchers using an established SDE environment. It explains how to find, retrieve, use, record and share research capabilities. Start with your actual research objective; do not create a demonstration project merely to follow this guide.

For collaboration principles, read the [Research Collaboration Guide](SDE_Research_Collaboration_Guide.md). For installation and site administration, use the [Technical Integration Guide](SDE_Technical_Integration_Guide.md) and the installer READMEs. For EDA-specific integration, use the [IC application guide](SDE_Application_Guide_for_Open_Source_IC_Design.md).

## 1. Enter your research workspace

If your site already provides a working client, use its documented entry command. For the optional client installer with its default prefix, run the following in the Linux host terminal:

```bash
~/.local/share/sde-client/enter.sh
```

Use the actual installation prefix if different. On first entry, provide your Git name and email if prompted, and register the printed **public** SSH key in your authorized repository account. Never upload the private key. Existing SSH settings are preserved by the entry script. Obtain the authorized endpoint and clone URL from your site administrator.

Inside the installed SDE shell:

```bash
pwd
git --version
datalad --version
```

The default container workspace is /sde/workspace. Replace /sde/workspace in the examples below with your actual workspace path when using another environment. Files there persist in the configured host user directory. Run the remaining terminal examples inside this shell, or in your existing compatible environment. EDA tools may require a separate approved execution environment.

To leave the container shell, type `exit`. To resume, enter again and change to your existing project directory; do not clone it again.

## 2. Find a capability

Use your site's existing authorized asset or process catalog, repository index or other discovery mechanism. SDE does not require a new catalog system. Search by research function, not just project name. Review inputs, outputs, technology, tools, validation and limitations. Follow the repository link for an asset or the execution-commit link for a recorded process. Obtain the clone URL, required revision and evaluation instructions.

If a suitable capability already exists, reuse it. If several capabilities meet different parts of the objective, combine them after checking their interfaces. Do not download unrelated datasets or install unrelated tools.

## 3. Retrieve an existing research asset

In the browser, copy the authorized SSH clone URL. If using a different site from your configured default, obtain the approved connection route and SSH settings first. The following URL and directory names are examples; substitute actual values throughout this guide.

```bash
cd /sde/workspace
datalad clone ssh://git@forgejo.example.org:2222/OWNER/REPOSITORY.git my-project
cd my-project
git log -1
git status --short
```

Use the SSH username, hostname and port from the actual clone URL, not necessarily git or 2222. For a specific revision, create a local working branch at the supplied commit (replace COMMIT with the actual identifier):

```bash
git switch -c research-work COMMIT
git rev-parse HEAD
```

Use a new branch name if it already exists. Read the repository README and retrieve only the annex-managed files required for your work:

```bash
datalad get input/data.csv
```

If all contents of the dataset are required and authorized, use `datalad get .` instead. Nested datasets may require additional retrieval according to the project instructions. Clone retrieves repository history and file references; it does not establish availability of all file contents. Check the retrieval result before running the research software.

For an ordinary Git repository without DataLad/annex content, normal Git clone and checkout are sufficient.

## 4. Use or replay a capability

For a reusable model, design or result, read its conditions and validation evidence and check suitability for your intended use. No replay of the originating computation is required if that is not the authorized exchange route.

For an executable process, obtain the exact recorded revision, inputs, environment requirements and comparison criteria. Use a fresh clone for independent verification and keep reference outputs separate from regenerated outputs. For example, copy the required reference file outside the dataset after obtaining it with datalad get.

For a Python project with an existing pyproject.toml and uv.lock, use the repository's documented Python version and command. An illustrative command is:

```bash
uv run --locked python analysis.py
```

For a DataLad run record, replace RUN_COMMIT with the actual recorded execution commit. In a fresh clone with a clean working tree, inspect the record and preview the replay from the original run's parent revision:

```bash
git show --no-patch RUN_COMMIT
git status --short
datalad -f json_pp rerun --report --onto= --branch=verify-run RUN_COMMIT
```

Report mode previews the rerun without executing the recorded command or creating the verification branch. Review the reported command, inputs, outputs and starting revision. Inspect the implementation and any external dependencies before execution. If the working tree is not clean, resolve that first. Use an unused branch name in both commands. Once the required environment and authorized inputs are available and the preview is acceptable, execute separately:

```bash
datalad rerun --onto= --branch=verify-run RUN_COMMIT
```

For this single-run example, the empty --onto value selects the parent of the recorded run commit, and --branch creates a separate verification branch. Without --onto, rerun normally starts at the current HEAD; use that route only when intentionally evaluating the recorded command against the current project state. The --onto option does not restore subdataset working trees; establish their required revisions separately if applicable. Rerun does not restore external tools or PDKs. Do not run unreviewed commands. See the [DataLad rerun command reference](https://docs.datalad.org/en/stable/generated/man/datalad-rerun.html) and [DataLad rerun tutorial](https://handbook.datalad.org/en/latest/basics/101-109-rerun.html).

Compare regenerated results with the preserved reference using the project's existing comparison procedure and tolerances. Record the actual revision, conditions, result and discrepancies. An exit code of zero alone does not establish numerical agreement or scientific validity.

For EDA, follow the repository's approved launcher and mount instructions. The client does not install EDA or PDKs or automatically connect to them.

## 5. Record your own research

Use your existing project, not an additional training project. If it is already a DataLad dataset, continue using it. For a new project directory, create a dataset:

```bash
cd /sde/workspace
datalad create my-new-project
cd my-new-project
```

For an existing ordinary Git repository, follow the [DataLad Handbook](https://handbook.datalad.org/en/latest/) procedure for adding DataLad while preserving history; do not recreate the repository.

Place only the authorized project files in the dataset. Keep credentials, protected PDK installations and unrelated data outside it. Document the purpose, inputs, outputs, environment and evaluation procedure in README.md. Save selected files explicitly. For example, for an existing Python analysis with locked dependencies:

```bash
datalad save -m "Save analysis inputs and environment" README.md analysis.py pyproject.toml uv.lock input/data.csv
datalad status
```

Review the dataset and ensure it is clean before recording. Use the actual command and paths:

```bash
datalad run -m "Evaluate the research objective" -i input/data.csv -i analysis.py -i pyproject.toml -i uv.lock -o results/output.csv 'uv run --locked python analysis.py'
git log -1
```

The analysis command must generate the declared output and create any required parent directories if they do not already exist. Verify that the recorded output was produced by the executed command. For other research software, substitute the actual supported command. A saved layout or result is a reusable asset but is not by itself a recorded execution. Record meaningful executions; do not record every debugging attempt by default.

See [DataLad input and output](https://handbook.datalad.org/en/latest/basics/101-110-run2.html). Automated SDE Record/Replay wrappers are separate work and are not assumed here.

## 6. Publish and register your capability

Create an empty authorized repository through the site's web interface if no suitable destination exists. Do not initialize it with unrelated history. For a new local dataset without an origin remote, configure the actual destination:

```bash
git remote add origin ssh://git@forgejo.example.org:2222/OWNER/REPOSITORY.git
git remote -v
git status --short
```

For an existing remote, inspect it instead of adding another origin. Before publishing, review the complete history and data to be shared, not only the latest working tree. Use a separate authorized export if the original history contains restricted information.

For a Git-only repository, publish the current branch with:

```bash
git push -u origin HEAD
```

For a DataLad dataset with a configured annex-capable publication destination, the native publication route is:

```bash
datalad push --to origin
```

This is an official DataLad operation, not a newly validated SDE wrapper. The annex content selected for transfer depends on the destination configuration and data-selection policy. Follow your site's configured publication dependencies and verify that all required content is available to the receiving site. For the Forgejo-aneksajo reference service, the explicit Git/annex transfer sequence used in the earlier same-host trial is also documented in the [server README](server-installer/README.md). A Git-only hosting service may require a separate annex content remote. See [DataLad push](https://handbook.datalad.org/en/latest/basics/101-141-push.html).

Check publication results and verify that a receiving workspace can retrieve the required content. For an annex-managed file, `git annex whereis input/data.csv` reports recorded content locations; actual retrieval verifies accessibility. Do not treat a successful Git push as proof of data transfer.

Register the reusable outcome in the existing authorized catalog or agreed discovery mechanism. Use the Asset Catalog for a reusable capability and the Process Catalog for a recorded execution, linking to the repository or exact execution commit respectively. Include the existing figure, evaluation, limitations and reused assets as applicable. See section 6 of the [Technical Integration Guide](SDE_Technical_Integration_Guide.md#6-register-reusable-research-capabilities).

## 7. Update an existing capability

If the existing capability meets your objective, no modification is required. Otherwise, work on a branch based on the received revision. Change only what is necessary, save selected modifications, record the new execution if applicable and compare the results.

```bash
git status --short
git switch -c improvement
```

Make the required changes using your existing research tools. When the changes are ready, save them:

```bash
datalad save -m "Describe the necessary improvement" analysis.py README.md
```

Use actual changed paths and a meaningful message. Record and verify the new execution as in section 5. Publish the authorized branch and required data as in section 6. Preserve the original revision and reference results.

## 8. Exchange with another research site

Send the partner the authorized repository URL, exact revision, required data and environment, evaluation criteria and access instructions. Do not send passwords or private keys. The partner uses its own workspace and authorized execution environment.

For returned contributions, add the partner's authorized repository as a separate remote in your existing project and inspect its history:

```bash
git remote add partner ssh://git@partner.example.org:2222/OWNER/REPOSITORY.git
git fetch partner
git branch -r
git log --oneline partner/BRANCH
```

Replace BRANCH with the actual returned branch. If the remote already exists, inspect its URL instead of adding it again. For independent evaluation, clone the returned repository into a separate workspace and retrieve its required annex content as in section 3. Review and replay or evaluate the contribution as appropriate. Incorporate verified changes using the site's normal Git review and merge procedure only when useful to the research objective. No automatic bidirectional mirroring or forced push is required.

Cross-firewall exchange requires an approved network route and actual access to the content storage. The installers do not establish that route automatically.

## 9. Common problems

| Symptom | Action |
|---|---|
| Cannot enter SDE | Check the installed entry path and consult the local administrator or client README. |
| SSH authentication fails | Check the authorized endpoint, SSH username, port and registered public key. Verify host identity through the site administrator. |
| Clone succeeds but data are missing | Run datalad get for the required paths; check the configured annex remote and access rights. |
| Replay cannot find a tool or PDK | Check the documented execution environment and mount mapping; obtain authorized access rather than copying restricted dependencies. |
| Replay produces different results | Preserve both results and inspect revision, inputs, environment and numerical settings. |
| Push is rejected | Inspect the remote and branch history; resolve through ordinary Git collaboration, not a forced overwrite. |

## 10. Validation status and further reading

This guide combines documented native tool operations with the SDE reference installation. The earlier client v0.1 SVD execution and comparison, server v0.2 Git/annex transfer, and client v0.3/server v0.4 authentication and clone are recorded in the [client](client-installer/VALIDATION.md) and [server](server-installer/VALIDATION.md) validation records. The complete workflow in this guide has not been executed end to end as a new test, and cross-site exchange remains unverified.

For individual commands, use the [Git documentation](https://git-scm.com/doc), [DataLad Handbook](https://handbook.datalad.org/en/latest/), [git-annex walkthrough](https://git-annex.branchable.com/walkthrough/) and [uv documentation](https://docs.astral.sh/uv/). The purpose is to reach your research objective with less duplicated effort, not to exercise every tool.
