<!---
NOTE: AUTO-GENERATED FILE
to edit this file, instead edit its template at: ./github/scripts/templates/README.md.j2
-->
<div align="center">


## Containers

_A heavily opinionated collection of container images_

</div>

<div align="center">

![GitHub Repo stars](https://img.shields.io/github/stars/JJGadgets/containers?style=for-the-badge)
![GitHub forks](https://img.shields.io/github/forks/JJGadgets/containers?style=for-the-badge)
![GitHub Workflow Status (with event)](https://img.shields.io/github/actions/workflow/status/JJGadgets/containers/release-scheduled.yaml?style=for-the-badge&label=Scheduled%20Release)

</div>

<div align="center">

[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/JJGadgets/containers/badge)](https://securityscorecards.dev/viewer/?uri=github.com/JJGadgets/containers)

</div>

Welcome to @JJGadgets' container images, if looking for a container start by [browsing the Packages tab in GitHub for this repo](https://github.com/JJGadgets?tab=packages&repo_name=containers).

## Mission statement

The containers found in this repo have similar baseline goals to the ones found in [onedr0p's containers repo](https://github.com/onedr0p/containers).

However, the containers found in this repo are more opinionated for my (@JJGadgets) use.

For example, using distroless base images, or adding on packages/plugins that fit my use case (e.g. Caddy plugins, installing smbclient packages on NextCloud, changing out the web servers on frontend containers from Nginx to Caddy), etc.

I (@JJGadgets) make no guarantees that the containers found here will work for everyone else, **as long as it works for me and fulfils my uses**, I consider it "stable and tested". If you understand that, feel free to use them too!

## Tag immutability

The containers built here do not use immutable tags, as least not in the more common way you have seen from [linuxserver.io](https://fleet.linuxserver.io/) or [Bitnami](https://bitnami.com/stacks/containers).

We do take a similar approach but instead of appending a `-ls69` or `-r420` prefix to the tag we instead insist on pinning to the sha256 digest of the image, while this is not as pretty it is just as functional in making the images immutable.

| Container                                                                 | Immutable  |
|---------------------------------------------------------------------------|------------|
| `registry.jjgadgets.tech/jjgadgets/gotosocial:rolling`                    | ❌         |
| `registry.jjgadgets.tech/jjgadgets/gotosocial:0.12.2.1507`                | ❌         |
| `registry.jjgadgets.tech/jjgadgets/gotosocial:rolling@sha256:8053...`     | ✅         |
| `registry.jjgadgets.tech/jjgadgets/gotosocial:0.12.2.1507@sha256:8053...` | ✅         |

_If pinning an image to the sha256 digest, tools like [Renovate](https://github.com/renovatebot/renovate) support updating the container on a digest or application version change._

## Passing arguments to a application

Some applications do not support defining configuration via environment variables and instead only allow certain config to be set in the command line arguments for the app. To circumvent this, for applications that have an `entrypoint.sh` read below.

1. First read the Kubernetes docs on [defining command and arguments for a Container](https://kubernetes.io/docs/tasks/inject-data-application/define-command-argument-container/).
2. Look up the documentation for the application and find a argument you would like to set.
3. Set the argument in the `args` section, be sure to include `entrypoint.sh` as the first arg and any application specific arguments thereafter.

    ```yaml
    args:
      - /entrypoint.sh
      - --port
      - "8080"
    ```

## Configuration volume

For applications that need to have persistent configuration data the config volume is hardcoded to `/config` inside the container. This is not able to be changed in most cases.

## Available Images

Each Image will be built with a `rolling` tag, along with tags specific to it's version. Available Images Below

Container | Channel | Image | Latest Tags
--- | --- | --- | ---
[amd-gpu-dra-driver](https://github.com/JJGadgets//containers/pkgs/container/amd-gpu-dra-driver) | stable | registry.jjgadgets.tech/jjgadgets/amd-gpu-dra-driver |![1.0.1](https://img.shields.io/badge/1.0.1-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[bird](https://github.com/JJGadgets//containers/pkgs/container/bird) | stable | registry.jjgadgets.tech/jjgadgets/bird |![2.15.1-r0](https://img.shields.io/badge/2.15.1--r0-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[cinny](https://github.com/JJGadgets//containers/pkgs/container/cinny) | stable | registry.jjgadgets.tech/jjgadgets/cinny |![5.0.3](https://img.shields.io/badge/5.0.3-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[cryptpad-sso](https://github.com/JJGadgets//containers/pkgs/container/cryptpad-sso) | stable | registry.jjgadgets.tech/jjgadgets/cryptpad-sso |![1.0.0](https://img.shields.io/badge/1.0.0-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[fava](https://github.com/JJGadgets//containers/pkgs/container/fava) | stable | registry.jjgadgets.tech/jjgadgets/fava |![1.31](https://img.shields.io/badge/1.31-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[forticertinetes](https://github.com/JJGadgets//containers/pkgs/container/forticertinetes) | stable | registry.jjgadgets.tech/jjgadgets/forticertinetes |![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[fortidynasync](https://github.com/JJGadgets//containers/pkgs/container/fortidynasync) | stable | registry.jjgadgets.tech/jjgadgets/fortidynasync |![0.0.3](https://img.shields.io/badge/0.0.3-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[goatcounter](https://github.com/JJGadgets//containers/pkgs/container/goatcounter) | stable | registry.jjgadgets.tech/jjgadgets/goatcounter |![2.7.0](https://img.shields.io/badge/2.7.0-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[gotosocial](https://github.com/JJGadgets//containers/pkgs/container/gotosocial) | stable | registry.jjgadgets.tech/jjgadgets/gotosocial |![0.22.6](https://img.shields.io/badge/0.22.6-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[gotosocial-rc](https://github.com/JJGadgets//containers/pkgs/container/gotosocial-rc) | rc | registry.jjgadgets.tech/jjgadgets/gotosocial-rc |![0.23.0-rc2](https://img.shields.io/badge/0.23.0--rc2-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[hf](https://github.com/JJGadgets//containers/pkgs/container/hf) | stable | registry.jjgadgets.tech/jjgadgets/hf |![2.8.0](https://img.shields.io/badge/2.8.0-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[jjgadgets-error-page-ingress-nginx](https://github.com/JJGadgets//containers/pkgs/container/jjgadgets-error-page-ingress-nginx) | stable | registry.jjgadgets.tech/jjgadgets/jjgadgets-error-page-ingress-nginx |![1.0.0-caddy-2.7.5](https://img.shields.io/badge/1.0.0--caddy--2.7.5-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[joplin](https://github.com/JJGadgets//containers/pkgs/container/joplin) | stable | registry.jjgadgets.tech/jjgadgets/joplin |![2.13.5-beta](https://img.shields.io/badge/2.13.5--beta-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[k8s-crd-extractor](https://github.com/JJGadgets//containers/pkgs/container/k8s-crd-extractor) | stable | registry.jjgadgets.tech/jjgadgets/k8s-crd-extractor |![2026.12.18](https://img.shields.io/badge/2026.12.18-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[lean-lsp-mcp]() | stable | registry.jjgadgets.tech/jjgadgets/lean-lsp-mcp |
[mindwtr-mcp](https://github.com/JJGadgets//containers/pkgs/container/mindwtr-mcp) | stable | registry.jjgadgets.tech/jjgadgets/mindwtr-mcp |![1.1.16](https://img.shields.io/badge/1.1.16-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[musepack](https://github.com/JJGadgets//containers/pkgs/container/musepack) | stable | registry.jjgadgets.tech/jjgadgets/musepack |![r475](https://img.shields.io/badge/r475-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[opencode](https://github.com/JJGadgets//containers/pkgs/container/opencode) | stable | registry.jjgadgets.tech/jjgadgets/opencode |![2.6.4](https://img.shields.io/badge/2.6.4-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[pg-dump-s3](https://github.com/JJGadgets//containers/pkgs/container/pg-dump-s3) | stable | registry.jjgadgets.tech/jjgadgets/pg-dump-s3 |![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[phanpy](https://github.com/JJGadgets//containers/pkgs/container/phanpy) | stable | registry.jjgadgets.tech/jjgadgets/phanpy |![2026.11.30.d173716](https://img.shields.io/badge/2026.11.30.d173716-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[piped-frontend](https://github.com/JJGadgets//containers/pkgs/container/piped-frontend) | stable | registry.jjgadgets.tech/jjgadgets/piped-frontend |![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[radicale](https://github.com/JJGadgets//containers/pkgs/container/radicale) | stable | registry.jjgadgets.tech/jjgadgets/radicale |![3.9.3](https://img.shields.io/badge/3.9.3-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[radicale-beta](https://github.com/JJGadgets//containers/pkgs/container/radicale-beta) | beta | registry.jjgadgets.tech/jjgadgets/radicale-beta |![3.2.2](https://img.shields.io/badge/3.2.2-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[rclone](https://github.com/JJGadgets//containers/pkgs/container/rclone) | stable | registry.jjgadgets.tech/jjgadgets/rclone |![1.76.1](https://img.shields.io/badge/1.76.1-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[redbot-distroless](https://github.com/JJGadgets//containers/pkgs/container/redbot-distroless) | stable | registry.jjgadgets.tech/jjgadgets/redbot-distroless |![3.5.26](https://img.shields.io/badge/3.5.26-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[samba-debian](https://github.com/JJGadgets//containers/pkgs/container/samba-debian) | stable | registry.jjgadgets.tech/jjgadgets/samba-debian |![4.17.12](https://img.shields.io/badge/4.17.12-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[sglang-omni]() | stable | registry.jjgadgets.tech/jjgadgets/sglang-omni |
[talosctl-image-pull-agent](https://github.com/JJGadgets//containers/pkgs/container/talosctl-image-pull-agent) | stable | registry.jjgadgets.tech/jjgadgets/talosctl-image-pull-agent |![1.14.8](https://img.shields.io/badge/1.14.8-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[vaultwarden](https://github.com/JJGadgets//containers/pkgs/container/vaultwarden) | stable | registry.jjgadgets.tech/jjgadgets/vaultwarden |![1.37.5](https://img.shields.io/badge/1.37.5-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)
[yt-dlp](https://github.com/JJGadgets//containers/pkgs/container/yt-dlp) | stable | registry.jjgadgets.tech/jjgadgets/yt-dlp |![2026.12.12](https://img.shields.io/badge/2026.12.12-blue?style=flat-square) ![rolling](https://img.shields.io/badge/rolling-blue?style=flat-square)


### Automated tags

Here's an example of how tags are created in the GitHub workflows, be careful with `metadata.json` as it does affect the outcome of how the tags will be created when the application is built.

| Application     | Channel   | Stable  | Base    | Generated Tag                    |
|-----------------|-----------|---------|---------|----------------------------------|
| `ubuntu`        | `focal`   | `true`  | `true`  | `ubuntu:focal-rolling`           |
| `ubuntu`        | `focal`   | `true`  | `true`  | `ubuntu:focal-19880312`          |
| `alpine`        | `3.16`    | `true`  | `true`  | `alpine:rolling`                 |
| `alpine`        | `3.16`    | `true`  | `true`  | `alpine:3.16.0`                  |
| `gotosocial`    | `develop` | `false` | `false` | `gotosocial-develop:0.12.2.1538` |
| `gotosocial`    | `develop` | `false` | `false` | `gotosocial-develop:rolling`     |
| `gotosocial`    | `main`    | `true`  | `false` | `gotosocial:0.12.2.1507`         |
| `gotosocial`    | `main`    | `true`  | `false` | `gotosocial:rolling`             |

## Deprecations

Containers here can be **deprecated** at any point, this could be for any reason described below.

1. The upstream application is **no longer actively developed**
2. The upstream application has an **official upstream container** that follows closely to the mission statement described here
3. The upstream application has been **replaced with a better alternative**
4. The **maintenance burden** of keeping the container here **is too bothersome**

**Note**: Deprecated containers in this repo may be removed at any time. Hopefully procrastination will keep the deprecated containers long enough.

## Credits

This repo's main pipeline code (found in `.github`) was taken from [onedr0p's containers repo](https://github.com/onedr0p/containers). Full attributions can be found in the `.github/CREDITS.md`.