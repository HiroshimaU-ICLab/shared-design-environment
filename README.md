
# Shared Design Environment (SDE)

**Accelerating Research through the Reuse of Research Capabilities**

## Research Without Boundaries

[**View the one-page SDE overview (PDF)**](SDE_Research_Without_Boundaries.pdf)

The Shared Design Environment (SDE) is a methodology for discovering, understanding, reusing, combining, and selectively improving research capabilities across independent research environments.

Its primary objective is to reduce Time-to-Goal by making effective use of existing research assets, tools, and expertise.

SDE is not a new research management platform. It connects existing research environments using established tools and technologies, without requiring participating institutions to adopt identical infrastructure.

## Documentation

The following three guides describe how to establish and conduct research collaboration using SDE.

| Guide | Description |
| --- | --- |
| [Research Collaboration Guide](SDE_Research_Collaboration_Guide.md) | Research principles, collaboration workflow, and Quick Start. Start here. |
| [Technical Integration Guide](SDE_Technical_Integration_Guide.md) | Technical architecture, research asset exchange, process recording, replay, and verification. |
| [Application Guide for Open-Source IC Design](SDE_Application_Guide_for_Open_Source_IC_Design.md) | Practical application to IC design, including open-source and commercial EDA environments. |

## Client Installer

The [Linux client installer (prototype v0.2)](client-installer/README.md) provides a reproducible, rootless, single-user setup using Apptainer and a pinned conda-forge package set. It has been validated on a separate client installation on mmred3; see the [field-trial record](client-installer/VALIDATION.md). Automated Record/Replay remains separate work.

## Server Installer

The [Apptainer server installer (validation candidate v0.3)](server-installer/README.md) prepares an isolated, rootless Forgejo-aneksajo service. Git and git-annex/DataLad transfer were verified on a real host with v0.2; see the [validation record](server-installer/VALIDATION.md). Fresh v0.3 startup and production deployment remain unverified.

## Getting Started

Start with a research objective, identify existing research capabilities that can contribute to it, and establish only the environment necessary to use them.

Improve the environment only when actual research reveals a necessary gap.

## Current Version

Version 0.8

The documentation provides a baseline for research collaboration. Future improvements will be driven by actual research needs and practical experience.

## Maintained by

Fujishima Laboratory  
Hiroshima University, Japan
