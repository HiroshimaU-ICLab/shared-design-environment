# SDE — Technical Integration Guide

Shared Design Environment | Version 0.9 | 2026-12-13

Read the [Research Collaboration Guide](SDE_Research_Collaboration_Guide.md) first. This guide explains how existing tools work together. Reuse existing installations first. Optional SDE installers combine established tools for supported Linux/Apptainer environments; use official documentation for other environments and individual operations.

## 1. Architecture

```mermaid
flowchart LR
 G[Research objective] --> C[Authorized asset and process catalog]
 C -->|Select capability and revision| R[Site-owned Git repository]
 R -->|History, code, run records| W[Local DataLad workspace]
 A[Authorized annex content storage] -->|Required data| W
 W -->|Recorded command| E[Local execution environment]
 E -->|Outputs| W
 W -->|New or combined capability| R
 R -->|Register reusable outcome| C
 W -->|Annex content if used| A
```

This architecture illustrates executable process exchange. Authorized result or model exchange may use only the components needed for retrieval, evaluation and reuse.

Each site has its own repository and execution environment. The catalog identifies reusable capabilities and recorded executions; it does not replace their repositories. Git preserves history, DataLad associates executions with that history, git-annex manages file content when needed, and the execution environment supplies the actual research software. The receiving site retrieves an authorized revision and uses it locally; independent execution applies to executable process exchange.

## 2. Select existing tools

| Component | Role and selection | Official reading |
|---|---|---|
| GitHub or Forgejo | Use an existing approved service; self-host only when required | [GitHub repository creation](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-new-repository), [SSH](https://docs.github.com/en/authentication/connecting-to-github-with-ssh), [Forgejo installation](https://forgejo.org/docs/latest/admin/installation/) |
| Git | Source, configuration, history and branches | [Pro Git](https://git-scm.com/book/en/v2), sections 1.5–1.6, 2.1–2.5 and chapter 3 |
| DataLad | Dataset management and recorded execution | [Installation](https://handbook.datalad.org/en/latest/intro/installation.html), [Handbook](https://handbook.datalad.org/en/latest/), Basics 1 and 2 |
| git-annex | Manage large content separately from Git history when needed | [Walkthrough](https://git-annex.branchable.com/walkthrough/) |
| uv | Lock and restore Python project dependencies when Python is used | [Installation](https://docs.astral.sh/uv/getting-started/installation/), [Locking and syncing](https://docs.astral.sh/uv/concepts/projects/sync/) |
| Research software | Perform the actual computation; retain the existing suitable environment | For IC design, see the [IC application guide](SDE_Application_Guide_for_Open_Source_IC_Design.md) |

DataLad uses Git and git-annex; a separate annex content service is needed only if required content is annex-managed and not otherwise accessible. uv is not a replacement for an EDA installation or system libraries.

## 3. Discover capabilities and establish a research site

Start from the research objective rather than a preferred tool or repository. Consult the authorized asset and process catalogs and existing public tools. Compare candidate capabilities by purpose, inputs and outputs, assumptions, limitations, required environment and access conditions. Retrieve only the relevant revisions and data. Review the implementation and replay relevant recorded processes where needed to establish a trustworthy baseline.

Decide whether an existing capability can be used unchanged, whether several can be combined, or whether a necessary gap remains. For a combination, check interfaces, units, data formats, assumptions and environment compatibility. Reuse the existing implementations and add only the integration or research work required by the objective. Preserve the identities of the reused revisions and verify the combined result against the new objective.

### Connect existing capabilities

Use existing data formats and interfaces before designing a new one. For each connection, identify the producer output and consumer input, format, units, parameter definitions, assumptions, valid range and required environment. Identify which parameters or interfaces may be changed and which constraints must remain satisfied. Put details that cannot fit the catalog in the linked repository README or existing configuration; do not duplicate information already encoded in the files. Check compatibility with a relevant existing input and evaluate the integrated result. Adapt only the incompatible part. A new common schema or adapter is justified only by an actual unresolved research need.

### Choose an installation route

| Existing infrastructure | Action |
|---|---|
| Suitable clients and approved repository/content storage | Reuse unchanged; no installer required. |
| Approved repository/content storage, missing clients | Use the [Client Installer](client-installer/README.md) where supported, or official installation methods. |
| A new self-hosted service is necessary | Consider the [Server Installer](server-installer/README.md) for an isolated loopback test; arrange site-approved production networking, accounts, backup and service management separately. Install clients only where missing. |

The client packages Git, DataLad, git-annex and uv; it does not install EDA, PDKs or Apptainer. Use the SSH username, host and port from the authorized clone URL. The rootless server may advertise its OS account rather than git. A GitHub repository alone does not provide annex content storage. See the [client validation record](client-installer/VALIDATION.md) and [server validation record](server-installer/VALIDATION.md) for version-specific evidence. Installer acceptance tests are for maintainers/administrators, not mandatory research exercises.

### Establish operational access

The optional installers are one reference implementation, not a required infrastructure configuration. For a new deployment, distinguish the following stages and omit those already satisfied by existing infrastructure:

1. Install the required tools and prepare configuration files.
2. If a new server is needed, start the service, initialize its database and create authorized accounts using the server README. The installer itself does not start the service.
3. Establish an institution-approved communication route and verify authentication. The supplied server installer listens on 127.0.0.1 for both HTTP and SSH; it is intended for isolated evaluation. An advertised hostname does not change the listen address. For remote evaluation, use the authorized SSH forwarding procedure in the [server README](server-installer/README.md). Production and inter-institutional connectivity require site-specific approval and configuration; cross-firewall exchange has not yet been validated with these installers.
4. Retrieve the authorized repository revision and obtain the required annex-managed file content separately where applicable. A successful clone does not establish that annex content is available.
5. Use the retrieved capability or replay its recorded execution as appropriate to the research objective.

The server test defaults are HTTP 13001 and SSH 12223, whereas the client defaults to SSH port 2222 and username git. For the same-host server test, set the client host to 127.0.0.1, port to 12223, SSH username to the server OS account and web URL to http://localhost:13001/. For forwarded or other approved endpoints, use the actual reachable host and port and the SSH username from the authorized clone URL. Follow the linked installer READMEs rather than assuming matching defaults.

For a new site, prepare the following infrastructure as needed:

1. Select a shareable capability relevant to the objective and its execution environment. Use an existing process or tutorial if suitable; do not build an extra demonstration project.
2. Prepare a site-owned repository and authorized accounts using the selected hosting documentation or the optional Server Installer test route where appropriate. If importing existing history, avoid prepopulating the destination with unrelated commits.
3. Reuse installed clients or use the optional Client Installer; otherwise follow official instructions. Record actual versions. On managed hosts, use an approved isolated environment rather than changing the existing EDA installation. Verify mounts, permissions and credentials; isolation of a home directory alone does not establish confidentiality.
4. When recorded execution is required, prepare a DataLad dataset. A Git hosting repository is not by itself a DataLad dataset with recorded runs. Create a dataset for new work or use the documented procedure for adding DataLad to an existing Git repository, preserving its history. Consult [DataLad Handbook](https://handbook.datalad.org/en/latest/), Basics 1 (datasets) and 2 (recorded execution).
5. Decide where each required file will reside. Keep suitable small files in Git; configure accessible annex content storage for annex-managed data. A GitHub push of Git history alone does not publish annex objects. Consult Handbook [8.2 Publishing datasets](https://handbook.datalad.org/en/latest/basics/101-139-hostingservices.html), [8.5 Git LFS special remote on GitHub](https://handbook.datalad.org/en/latest/basics/101-139-gitlfs.html) if applicable, and [8.9 DataLad push](https://handbook.datalad.org/en/latest/basics/101-141-push.html). Check access, quotas, retention and backup for the selected storage.
6. Use the actual authorized exchange below to confirm authentication, publishing and retrieval. No separate transport exercise is required.

## 4. Record a research process

Use the existing DataLad tutorials: [2.2 DataLad, rerun!](https://handbook.datalad.org/en/latest/basics/101-109-rerun.html), [2.3 Input and output](https://handbook.datalad.org/en/latest/basics/101-110-run2.html) and [6.1 A data analysis project](https://handbook.datalad.org/en/latest/basics/101-126-intro.html). Do not create a new training program to learn these operations.

Record the objective, implementation revision, required inputs, parameters, command, environment, outputs and comparison criteria. Use relative project paths where possible. Record meaningful executions and relevant failures; automatic capture of every debugging attempt is not required.

For Python, preserve `pyproject.toml`, `uv.lock`, actual Python version and platform. The following integration pattern illustrates how DataLad records a command executed with locked dependencies; substitute actual paths and script names, not a new exercise:

```bash
datalad run -i input/data.csv -i analysis.py -i pyproject.toml -i uv.lock -o results/output.csv 'uv run --locked python analysis.py'
```

For other software, replace the inner command with the actual research command or approved launcher. Record external executable, container and technology versions as applicable. A run record alone does not install those dependencies. Preserve reference results and agree on exact or numerical comparison criteria before replay.

## 5. Exchange, replay, review and refine

Distinguish two exchange routes according to the research objective and authorized access:

- **Executable process exchange:** the receiving site can retrieve the required inputs, implementation and environment and independently replay the recorded process.
- **Reusable result or model exchange:** the receiving site can use authorized outputs or models with documented conditions, validation evidence and limitations, even when the originating process cannot be independently replayed there. This does not establish equivalent reproducibility.

```mermaid
sequenceDiagram
 participant A as Site A
 participant B as Site B
 A->>B: Authorized revision, conditions and evaluation criteria
 alt Executable process exchange
  B->>B: Retrieve, replay, compare and review
 else Result or model exchange
  B->>B: Review evidence and verify intended use
 end
 B->>B: Reuse unchanged or combine as needed
 opt Research objective requires refinement
  B->>B: Refine necessary parts and record results
  B->>A: Authorized revision and evaluation evidence
  A->>A: Evaluate the returned contribution
 end
```

Use [Handbook 4.3 Retrace and reenact](https://handbook.datalad.org/en/latest/basics/101-118-sharelocal3.html) for executable process exchange and the publishing chapters above for transferring history and content.

For executable exchange, retrieve the exact revision in a fresh workspace, obtain required annex content, establish the documented environment and replay the recorded command. Compare regenerated outputs against preserved references; record actual conditions, discrepancies and outcomes. Do not overwrite references to make comparisons pass. For result or model exchange, review the available provenance, conditions and validation evidence and verify the intended downstream use. Record inaccessible dependencies and checks that could not be performed. In both routes, review methodology, assumptions, applicability and limitations.

Reuse unchanged when sufficient. If refinement is necessary, branch from the received history where applicable, make only the required change, record the new execution and publish authorized contributions to the receiving site's repository. Return the relevant revision, access instructions, changes and evaluation evidence. The originating site evaluates the contribution using the applicable exchange route and decides whether to incorporate it. No artificial modification or automatic mirroring is required.

### Evaluate the capability, not only the replay

| Evaluation | Question |
|---|---|
| Reproducibility | Can the recorded execution be repeated under the stated conditions? |
| Numerical verification | Are the numerical procedure, convergence and accuracy adequate? |
| Scientific validity | Are the method and results consistent with the relevant scientific assumptions and evidence? |
| Applicability | Does the capability meet the requirements of the new research objective? |

Select checks appropriate to the research task. Record the method, conditions, results and limitations of checks actually performed; distinguish untested conditions from verified ones. Replay agreement alone does not establish scientific validity or applicability. No universal certification or new status system is required.

## 6. Register reusable research capabilities

Agree on an authorized catalog location and access method with the participating sites; the catalog need not reside in the same repository as the assets. Use the existing PowerPoint asset and process catalog templates (obtain the approved copies from the participating group; a common distribution URL has not been established). Use one PowerPoint slide per record. In the existing Asset Catalog, link the title to the repository and use Function / Purpose, Inputs, Outputs, Technology / PDK, Tools / Versions, Validation (date, method, results) and Limitations / Notes to support selection. In the Process Catalog, link the title to the exact execution commit and use Design Setup, Design Method, Results and Evaluation (metric, target, result), Important Failures / Limitations, Time & Effort and Reused Assets. Both templates require an existing figure and concise caption. Keep detailed instructions and interface information in the linked repository; do not create another metadata registry. Identify the applicable revision and sharing restrictions before retrieval. Use the existing catalog browsing/search facilities; add extraction or indexing only if actual discovery needs justify it. Include required environment, input/output interfaces and applicability limits so a researcher can select a capability before downloading it. Link reused assets and their revisions when registering a combined process. Update the catalog entry or register a new revision after a verified improvement, preserving links to earlier versions. Keep detailed implementation and data in repositories. Minimize additional registration effort by reusing information already recorded during research. Ten minutes including Git operations is a reference target, not a mandatory limit; do not omit necessary research verification to meet it.

## 7. Acceptance criteria

Apply acceptance criteria to the intended exchange and authorized access, not to every asset indiscriminately.

| Evaluation | Acceptance criteria |
|---|---|
| Environment readiness | Discover, select, retrieve and use the relevant authorized revision. For executable process exchange, independently replay with required data and environment and compare against agreed criteria. For result or model exchange, review validation evidence and verify intended use; record unavailable replay and limitations. |
| Collaboration capability | Where research requires refinement, support recording, sharing and evaluation of authorized changes. Demonstrate this through actual necessary work; do not require a modification of every asset or invent an exercise. |
| Research effectiveness | Evaluate achievement of the research objective and Time-to-Goal and total person-hours against an equivalent baseline where available. Unchanged reuse is a valid outcome. |

Verify permissions throughout, including derived records, models, outputs and AI-accessible copies. Report which capabilities were demonstrated, which were not required, and which remain unverified. A successful replay alone does not demonstrate reduced Time-to-Goal. Use existing process Time & Effort fields where applicable.

These are collaboration acceptance criteria, not a requirement to retest the basic functions of existing software. This guide describes the integration; it does not claim that every new-site configuration has been executed.
