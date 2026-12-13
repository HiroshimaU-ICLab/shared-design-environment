# SDE — Research Collaboration Guide

Shared Design Environment | International onboarding | Version 0.9, 2026-12-13

## Purpose

Reduce Time-to-Goal and total research effort by making existing research capabilities usable across locations. Start from a research objective, identify existing tools and assets, omit unnecessary work, and develop only the missing capabilities. SDE is a research practice supported by existing software, not a requirement to build a new platform.

## Quick Start

1. Agree on a research objective, contributions and sharing permissions with the partner. Start with explicitly shareable assets and open tools if restricted exchanges are not authorized.
2. Select an existing capability relevant to that objective from the catalogs or published resources. Exchange its repository link, revision, required environment and evaluation criteria.
3. Prepare only the local tools and access required to retrieve and use it. Reuse existing installations and approved repository services. If clients are missing, consider the [Client Installer](client-installer/README.md); if a new self-hosted service is necessary, consider the [Server Installer](server-installer/README.md) for an isolated test deployment. Installation alone does not establish research asset exchange: confirm authorized connectivity and access to the required repository and data. Follow the Technical Integration Guide for selection and validation status and, for IC design, the application guide.
4. For executable process exchange, independently replay and review the relevant process. For authorized result or model exchange, review the available validation evidence and verify suitability for the intended use; do not claim independent replay of the originating process.
5. Reuse or combine the capability for the actual research objective. Reuse unchanged if sufficient. If refinement is needed, record it and share the authorized new revision for evaluation. Share research outcomes as agreed, without requiring an asset modification.
6. Register reusable outcomes and assess research progress and total effort. Improve the environment only when actual use reveals a necessary gap.

Do not require a cloud server, GPU, VPN, automatic synchronization or self-hosted repository unless the selected task needs it. Do not wait for a complete SDE deployment before starting research.

## Research workflow: from objective to new capability

The goal is not to replay every previous computation. It is to reach a new research objective with less duplicated effort by building on capabilities that already exist.

```mermaid
flowchart TD
 G[Define research objective] --> D[Discover existing tools and research capabilities]
 D --> U[Understand applicability and limitations]
 U --> C[Select and combine suitable capabilities]
 C --> V[Verify suitability for the new objective]
 V --> Q{What work remains?}
 Q -->|Necessary gap| F[Refine or develop only what is missing]
 F --> V
 Q -->|Objective met| R[Record and register reusable outcomes]
 R -.-> D
```

Use existing capabilities unchanged wherever they meet the objective. Combine them when their inputs, outputs and assumptions are compatible. A successful, evaluated replay provides a starting point for understanding and modifying an existing process; Review examines the method, applicability and limitations; Refine addresses the remaining research need. Record meaningful executions and preserve reusable improvements so that the next researcher can build on them. The catalog supports discovery across repositories, not merely storage of past results.

## Independent research sites

Each participating group owns and administers its repository, computing environment, accounts and access policies. A group may use its own GitHub organization or a self-hosted Forgejo service. No group needs to provide the other group's repository infrastructure. For executable process exchange, replay on your own computing environment; logging into the originating site’s computing environment is not a prerequisite. Share authorized repositories or specific recorded executions, not unrestricted access to a laboratory network.

```mermaid
flowchart LR
 A[Site A: own repository and compute] <-->|Authorized assets and recorded executions| B[Site B: own repository and compute]
 B <-->|Authorized assets and recorded executions| C[Other participating site]
```

A repository owner maintains the authoritative history. Collaborators retrieve a specific authorized revision, use it locally, report relevant results and propose improvements only when needed. Use ordinary Git collaboration mechanisms rather than automatic bidirectional mirroring of independently edited repositories.

## Representative collaboration scenario

Consider an illustrative research objective: optimize an RF passive component. Site A has an EM analysis capability that generates S-parameters from a parameterized geometry; Site B has a modeling and optimization capability. Rather than repeatedly requesting new simulation files, B retrieves A's authorized process and uses it locally to generate additional data, provided the environment and interface are compatible. B connects its modeling and optimization methods to that process and returns the recorded integrated workflow and proposed geometry. A independently evaluates the proposal with EM analysis. Both sites can then reuse the improved capability.

The benefit sought is fewer manual exchanges and less duplicated method development, while retaining independent scientific evaluation. This is a hypothetical scenario, not a completed collaboration or a prescribed initial project. See the IC application guide for interface and validation details.

## Research outputs

Distinguish a design result (a particular design), a design asset (a reusable capability), and a design process (a recorded execution). Preserve the implementation in a repository and link the corresponding asset or process record to the repository or execution commit. Use the catalog registration procedure in the Technical Integration Guide.

## Evaluate the collaboration

Evaluate elapsed Time-to-Goal and cumulative person-hours across sites for equivalent verified research objectives. Include discovery, learning, setup, development, execution, integration, verification, coordination, registration and maintenance. Use available records; distinguish measured effort from estimates and report missing baselines rather than claiming savings. Replay is an enabling capability, not the final measure of research success. The technical acceptance criteria are defined in the Technical Integration Guide.

## Responsibilities

The participating principal investigators agree on the initial research objective and contributions, and obtain required institutional approvals before sharing. Follow each institution’s existing procedures for IP, publication, export control, data handling, costs and access termination; this guide does not establish contract terms. The local administrator provides accounts, storage and access where needed. The researcher records and verifies the process. The receiving researcher verifies suitability, independently replays executable processes when applicable, and reports discrepancies or limitations. Each site maintains its own backups and access lifecycle and documents its environment so another authorized researcher can maintain and use it without relying on the original builder. If AI assistance is used, prioritize existing capabilities, respect access restrictions, and keep responsibility for understanding, verification and research decisions with the researcher. AI integration is not a prerequisite.

## Next reading

- [Technical Integration Guide](SDE_Technical_Integration_Guide.md) — common technical architecture and workflow.
- [Application Guide for Open-Source IC Design](SDE_Application_Guide_for_Open_Source_IC_Design.md) — IC-specific environment and recording requirements.
