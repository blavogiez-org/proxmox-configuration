# Proxmox infrastructure configuration

## Development info

The shared base is built and maintained by **Baptiste Lavogiez** and **Jonas Facon**, with the goal of running a reliable, automated, and reproducible server infrastructure on Proxmox VE.

The common repository serves as the shared foundation for our personal Proxmox infrastructures (VM templates, admin tooling like VPN, etc.). Since we each run a server with different needs and services, we each maintain a personal fork.

Because the repository and its workflows need to stay public, we host it on GitHub for simplicity.

**For security reasons regarding self-hosted runners, fork repositories do not accept external PRs (an unauthorized workflow run could reach the private PVE network). If you are not a member and want to open a PR, target the shared base repository instead (it has no private runner attached).**

This project follows an Infrastructure as Code and GitOps-oriented approach.

### Authors

| Author            | Email                                                             | GitHub                                    |
| ----------------- | ----------------------------------------------------------------- | ----------------------------------------- |
| Baptiste Lavogiez | [baptiste.lavogiez@proton.me](mailto:baptiste.lavogiez@proton.me) | [blavogiez](https://github.com/blavogiez) |
| Jonas Facon       | [jonas.facon@proton.me](mailto:jonas.facon@proton.me)             | [Jonas0o0](https://github.com/Jonas0o0)   |

## Overview

The goal of this project is to build a turnkey Proxmox VE server.
It provides a baseline covering the core services any server needs, such as a VPN, a reverse proxy, and a hardened configuration.
This includes disk encryption, automated backups, and virtual network management.

For more details on network architecture and components, see the **[infrastructure documentation](docs/INFRA.md)**.

## Development conventions

Since this is a shared project, we follow a few ground rules:
- When adopting a new tool, take time to check best practices first
- Apply [DRY, KISS, YAGNI](https://scalastic.io/solid-dry-kiss/)
- Use [feature branches](https://www.atlassian.com/git/tutorials/comparing-workflows/feature-branch-workflow) and pull requests (except for small edits or doc updates)
- For complex setups, write a short doc or procedure so the other can reproduce it

## GitOps approach and auto-deployment

The project relies on a GitOps workflow: the Git repository is the single source of truth for the infrastructure.

Every merged change on the deployment branch automatically triggers server updates, keeping configuration consistent, versioned, and reproducible.

In short, admin services are deployed via Ansible playbooks, with a generic playbook able to deploy any service passed as an argument (thanks to a uniform directory structure across the repo). In CI/CD, we iterate over all deployable services and invoke this playbook.

This playbook:
- decrypts the service secrets stored in Git with **SOPS / age** (when the service has any);
- copies the stack to the target host (named after the service), whether it is a VM or an LXC container;
- renders Jinja2 templates with variables and decrypted secrets;
- restarts the Docker Compose stack if anything changed.

For Kubernetes workloads managed by ArgoCD, secrets are also stored encrypted with **SOPS / age** and decrypted in-cluster by the SOPS Kubernetes Operator.

### Optimization

We use a [reusable action](https://github.com/tj-actions/changed-files) to detect which service files changed in the latest commit (container config or mounted files). That way, only modified services (= the ones that actually need a redeploy) are redeployed. This is faster than running Ansible against every host to check for drift, since most services rarely change and Git already tells us what changed.

On GitHub Actions, a matrix strategy runs service deployments in parallel across the list of services (fetched with [this reusable action](https://github.com/philips-labs/list-folder-action)).

These updates run on the personal forks. Here is an example run (manual trigger deploying everything):
<img width="1198" height="596" alt="GitHub Actions matrix deployment run" src="https://github.com/user-attachments/assets/1bae44da-15ec-4ae2-846d-1de670e07528" />

[Corresponding workflow run](https://github.com/blavogiez-org/proxmox-configuration/actions/runs/28758799580)

Not every service has SOPS-encrypted secrets attached. When none exist, the playbook logs a warning and continues.
For an example with secrets, see the `cloudflared` service and [its job run](https://github.com/blavogiez-org/proxmox-configuration/actions/runs/28758799580/job/85270533716).
