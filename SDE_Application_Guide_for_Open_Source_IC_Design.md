# SDE — Application Guide for Open-Source IC Design

Shared Design Environment | Version 0.9 | 2026-12-13

Use this guide with the [Research Collaboration Guide](SDE_Research_Collaboration_Guide.md) and [Technical Integration Guide](SDE_Technical_Integration_Guide.md). It describes IC-specific integration, not a replacement for EDA manuals.

## 1. Choose capabilities and an existing design environment

Start from the IC research objective. Search the authorized asset and process catalogs for existing circuit, layout, electromagnetic analysis or numerical modeling capabilities. Review their technology requirements, interfaces and applicability before choosing what to retrieve. Use the common discovery and reuse workflow in the Technical Integration Guide; do not rebuild a capability merely because it originated at another site.

For initial collaboration without shared commercial PDK access, IIC-OSIC-TOOLS with IHP SG13G2 provides an existing open-source IC design environment. Consult the [IIC-OSIC-TOOLS README](https://github.com/iic-jku/iic-osic-tools), section 4 Quick Launch for Designers and section 5.1 Podman, and the [IHP Open PDK repository](https://github.com/IHP-GmbH/IHP-Open-PDK).

Use a local PC or an approved remote server according to the actual workload. Use the upstream Docker or Podman launch route where supported. If neither is available, a site-supported Apptainer environment is an alternative; consult [Apptainer bind paths and mounts](https://apptainer.org/docs/user/latest/bind_paths_and_mounts.html). This reference does not establish an IIC-specific Apptainer GUI launch procedure. Use authorized remote desktop access where necessary, without exposing unrestricted desktop ports. Do not acquire additional computing resources before determining the research need.

## 2. Connect design and recording environments

```mermaid
flowchart LR
 R[Site repository and authorized data] <-->|DataLad / Git / annex| W[Persistent research workspace]
 W <-->|Mounted project files| E[IIC-OSIC-TOOLS]
 P[Installed IHP PDK] --> E
 E --> S[Circuit / layout / EM tools]
 S -->|Results| W
```

If the required recording clients are missing, the optional [SDE Client Installer](client-installer/README.md) prepares Git, DataLad, git-annex and uv in a separate Apptainer environment. It does not install IIC-OSIC-TOOLS, commercial EDA, PDKs or Apptainer itself. Reuse existing clients where suitable. When the recording client and EDA run in separate environments, configure an approved common persistent project directory and verify both see the same inputs and outputs; the installer does not automatically integrate the EDA launcher.

Keep the research workspace persistent across container restarts. Use the upstream launcher configuration (README section 4.4) to expose the required project directory to the design tools. The recording client and the EDA process must refer to the same project files and outputs. Record the actual mount mapping, working directory, image identity, launcher revision, PDK version and relevant tool versions. Keep the PDK installation separate from the research repository; document its required version and installation source. Exclude restricted directories and credentials from externally connected workspaces.

For a recorded automated analysis, the DataLad command must invoke the actual EDA execution environment and write declared outputs into the persistent project workspace. A host-side DataLad run may invoke a supported container launcher; alternatively the recording client may operate within an approved environment that has access to the same workspace. Select the route supported by the site; no universal launcher command is assumed. Interactive design edits can be versioned as assets, but a saved layout alone is not a recorded executable simulation.

## 3. Use existing examples and tools

| Research task | Existing tool | Starting material |
|---|---|---|
| Circuit design and simulation | Xschem and ngspice | Installed SG13G2 examples and [IHP Open PDK](https://github.com/IHP-GmbH/IHP-Open-PDK) |
| Layout and verification | KLayout and applicable PDK verification tools | Installed PDK examples and documentation |
| Electromagnetic analysis | openEMS | [Official Python tutorials](https://docs.openems.de/en/latest/python/openEMS/Tutorials/) |

For EM analysis, the Parallel Plate Waveguide is a minimal example; the [Microstrip Notch Filter](https://docs.openems.de/en/stable/python/openEMS/Tutorials/MSL_NotchFilter.html) is relevant to RF analysis and design modification. The latter is generic, not an IHP-specific design or a ready-made DataLad dataset. The official tutorial index is the fallback if its direct page is unavailable. Choose only the example relevant to the objective, or use an existing authorized research process. No new tutorial is required.

## 4. Combine capabilities for the research objective

Where the objective requires more than one capability, use the outputs of an existing process as inputs to another suitable process. For example, an EM simulation may provide numerical data for an existing modeling or optimization method. This is an illustrative integration pattern, not a validated research result or a required exercise. Check port definitions, units, frequency grids, geometry parameters and model assumptions as relevant. Replay the component processes where needed to establish their behavior, then verify the combined process against the actual research objective. Adapt only incompatible interfaces or missing research functionality. Record the component revisions, the integration and its results so the combined capability can be reused.

### Interface example: EM analysis to modeling and optimization

Use Touchstone for S-parameters where supported, existing SPICE-compatible netlists for circuit models where appropriate, GDSII/OASIS for layout exchange where supported, and existing numerical formats for other data. These formats do not guarantee compatibility by themselves.

| Connection | Check information relevant to the receiving method |
|---|---|
| Geometry to EM solver | Dimensions, units, layer/material definitions, parameter bounds, ports, mesh, excitation and boundaries |
| EM solver to model extraction | Touchstone format, port count/order/definition, reference impedance, frequency range/grid/units, reference planes and relevant de-embedding assumptions |
| Model to circuit simulation or optimization | Model representation, parameter meanings, valid frequency and geometry ranges, required simulator, constraints and accuracy |
| Optimized geometry to verification | Feasible dimensions, technology constraints and evaluation criteria |

Reuse metadata already present in the files; document only missing information needed for correct use. For example, check EM mesh convergence and model accuracy against appropriate reference data, and passivity, causality or stability where relevant. Verify the optimized geometry with the appropriate analysis and design constraints. These are task-dependent checks, not claims of completed validation.

## 5. Record IC-specific information

Apply the common recording workflow with the following task-dependent information:

| Process | Information required for independent replay |
|---|---|
| Circuit simulation | Schematic/netlist, model and PDK identity, bias, analysis settings, command and outputs |
| Layout verification | Layout revision, technology and rule-deck identity, verification settings, command and reports |
| EM simulation | Geometry, technology/material properties, mesh, ports, excitation, boundaries, frequency settings, solver command, numerical results and post-processing |

Preserve the source revision of reused examples and any actual modifications. For automated replay, use a command that can finish without interactive intervention and produces declared outputs in the workspace. If an existing example only displays plots or writes temporary files, adapt it only when required by the actual research process; do not develop a separate training script. Agree on physical quantities, units, frequency grids and numerical tolerances appropriate to the selected analysis. Preserve the reference outputs separately from regenerated results.

## 6. Apply the same workflow to authorized commercial EDA

The open-source environment is an initial route, not a mandatory replacement for existing commercial EDA. The common Git/DataLad recording and reuse workflow can also invoke authorized local commercial tools, subject to license, PDK and institutional restrictions. Retain existing EDA installations and record their dependencies without distributing protected PDK resources.

Distinguish three sharing situations: open research using explicitly shareable assets; restricted collaboration using assets authorized for the participating institutions; and local confidential execution, where protected inputs remain in the authorized local environment. In the last situation, exchange only outputs or models specifically authorized for sharing. Derived or abstracted results are not automatically unrestricted. If a partner cannot access required inputs or tools, do not describe the process as independently replayable by that partner. Authorized results or models can still be reused after review of their validation evidence and verification of suitability for the downstream task. Apply the result/model exchange criteria in the Technical Integration Guide; do not treat this as independent replay of the original computation. The actual authorization and research objective determine the route; no migration to commercial EDA is required for initial collaboration.

## 7. Begin collaboration

Select an authorized capability relevant to the joint objective and use the common guide to retrieve, review, reuse or refine it. Apply the cross-site exchange and acceptance criteria in the [Technical Integration Guide](SDE_Technical_Integration_Guide.md#7-acceptance-criteria). Register verified reusable IC assets or combined processes for subsequent discovery. Use open-source tools and explicitly shareable data until other exchanges are authorized. Open-source tool availability does not itself authorize disclosure of designs or results.

The objective is reusable IC research capability, not exhaustive validation of every installed EDA tool. Existing tutorials establish the learning route; actual cross-site use and evaluation establish the collaboration outcome. Independent replay is required for executable process exchange, not for every authorized result or model exchange. Refine only when the research objective requires it.
