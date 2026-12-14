
# Shared Design Environment (SDE)

**Accelerating Research through the Reuse of Research Capabilities**

## Research Without Boundaries

[**View the one-page SDE overview (PDF)**](SDE_Research_Without_Boundaries.pdf)

The Shared Design Environment (SDE) is a methodology for discovering, understanding, reusing, combining, and selectively improving research capabilities across independent research environments.

Its primary objective is to reduce Time-to-Goal by making effective use of existing research assets, tools, and expertise.

SDE is not a new research management platform. It connects existing research environments using established tools and technologies, without requiring participating institutions to adopt identical infrastructure. The provided client and server installers constitute one reference implementation of SDE, not mandatory components of the methodology.

## Documentation

The following guides describe how to establish, use and conduct research collaboration using SDE.

| Guide | Description |
| --- | --- |
| [Research Collaboration Guide](SDE_Research_Collaboration_Guide.md) | Research principles, collaboration workflow, and Quick Start. Start here. |
| [User Guide](SDE_User_Guide.md) | Daily research operations in an established SDE environment: retrieve, replay, record, publish and exchange assets. |
| [Technical Integration Guide](SDE_Technical_Integration_Guide.md) | Technical architecture, research asset exchange, process recording, replay, and verification. |
| [Application Guide for Open-Source IC Design](SDE_Application_Guide_for_Open_Source_IC_Design.md) | Practical application to IC design, including open-source and commercial EDA environments. |

## Client Installer

The [Linux client installer (prototype v0.3)](client-installer/README.md) provides a rootless, single-user setup using Apptainer and a pinned conda-forge package set. The v0.1 installation and SVD workflow were tested on mmred3; v0.2 identity setup was mock-tested, and v0.3 first-entry identity setup, configurable SSH username, authentication and DataLad clone were verified on mmred3. See the [field-trial record](client-installer/VALIDATION.md). The subsequent path-safety revision has not yet been retested on mmred3. Automated Record/Replay remains separate work.

## Server Installer

The [Apptainer server installer (validation candidate v0.4)](server-installer/README.md) prepares an isolated, rootless Forgejo-aneksajo service. Git and git-annex/DataLad transfer were verified on a real host with v0.2; see the [validation record](server-installer/VALIDATION.md). v0.4 installation, startup on alternate ports, native JWT key generation, SSH authentication and DataLad clone with client v0.3 were verified on mmred3. Git push and annex transfer were not repeated with these versions; production and cross-site deployment remain unverified. The subsequent directory, path and port safety revision has not yet undergone a new execution trial.

## Getting Started

Start with a research objective, identify existing research capabilities that can contribute to it, and establish only the environment necessary to use them.

Choose the minimum installation route:

- Reuse existing suitable clients and authorized repository/content storage without installing anything.
- If clients are missing, use the optional Client Installer or supported official installation methods.
- If a new self-hosted service is necessary, use the Server Installer for isolated evaluation; production networking and service management require site-specific configuration. Install clients only if needed.

Neither installer installs EDA or PDKs, and automated Record/Replay is separate work. Begin with the Research Collaboration Guide and use the User Guide for daily operations and the Technical Integration Guide for technical choices. Improve the environment only when actual research reveals a necessary gap.

## Current Version

Version 0.9

The documentation provides a baseline for research collaboration. Future improvements will be driven by actual research needs and practical experience.

## Maintained by

Integrated Systems Laboratory  
Hiroshima University, Japan
