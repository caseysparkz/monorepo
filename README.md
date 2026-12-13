# `caseysparkz/monorepo`

[![CodeQL][imgcql]][lnkcql]
[![CI][imgci]][lnkci]
[![Terraform][imgtf]][lnktf]

This repository is a monorepo for everything I write. Its focus is predominantly
infrastructure-as-code, with a view to cloud security, and CI/CD.

## Software

### Required Software and Languages

* [Dagger][dag]
* [Docker][doc]/Docker Compose
* [Go][go] 1.26.4+
* [Python][pyt] 3.13+
* [Terraform][tf]
* [UV][uv]
* [OPA][opa]
* [Conftest][cnf]

### Recommended Software

* [gh][gh]
* [hadolint][hdl]
* [infracost][inf]
* [mdl][mdl]
* [mlc][mlc]
* [shellcheck][shc]
* [tfschema][tfs]
* [trivy][trv]
* Python `[dev,test]` dependencies (installed via `uv sync --group all`)

## Repository Structure

* [ansible/][ansdoc]. Ansible collections for hardening, tuning,
  and configuring Linux hosts.
* [dagger/][dagdoc]. Dagger CI modules (`dagger check`).
* [docker/][docdoc]. Dockerfiles and Compose files for base
  images pushed to ECR.
* `infra/manifests/`. Terraform root configurations, laid out by reverse-DNS
  name (e.g. `com/caseysparkz/`).
* [infra/modules/][tfmoddoc]. Reusable Terraform modules.
* `.github/`. GitHub Actions workflows and supplementary configuration.
* `docs/`. Documentation.

## Security

### Secrets Management

With the exception of AWS CLI credentials, all secrets should exist in AWS
Secrets Manager and be called by code.

### Prowler

I use Prowler internally for cloud security posture detection and management.

To exclude **known** false positives, add the tag 'Prowler=ignore' to a given
resource.

Run prowler scans against the AWS environment with:

```sh
prowler aws                                                                   \
    --region "${AWS_REGION}"                                                  \
    --profile "${AWS_PROFILE}"                                                \
    --mutelist-file .prowler/mutelist.yml                                     \
    --security-hub
```

## CI/CD

At this moment, CI/CD is split between GitHub Actions (old) and
Dagger (new). The `CI` GitHub Actions workflow already delegates most checks to
`dagger check`, filtered by which files changed in the pull request. GitHub is
becoming less-and-less reliable, and my CI/CD pipelines are really the only part
of my workflow with high vendor-lock-in.

I'll be fixing this over the coming weeks and months, as I move to a pure-Dagger
approach.

<!-- Links -->
[ansdoc]:./ansible/README.md
[cnf]:https://www.conftest.dev/
[dag]:https://dagger.io/
[dagdoc]:./dagger/README.md
[doc]:https://docs.docker.com/engine/install
[docdoc]:./docker/README.md
[gh]:https://cli.github.com
[go]:https://go.dev/doc/install
[hdl]:https://github.com/hadolint/hadolint
[imgci]:https://github.com/caseysparkz/monorepo/actions/workflows/ci.yml/badge.svg
[imgcql]:https://github.com/caseysparkz/monorepo/actions/workflows/github-code-scanning/codeql/badge.svg
[imgtf]:https://github.com/caseysparkz/monorepo/actions/workflows/terraform.yml/badge.svg
[inf]:https://www.infracost.io/docs/
[lnkci]:https://github.com/caseysparkz/monorepo/actions/workflows/ci.yml
[lnkcql]:https://github.com/caseysparkz/monorepo/actions/workflows/github-code-scanning/codeql
[lnktf]:https://github.com/caseysparkz/monorepo/actions/workflows/terraform.yml
[mdl]:https://github.com/markdownlint/markdownlint
[mlc]:https://github.com/becheran/mlc
[opa]:https://www.openpolicyagent.org/
[pyt]:https://www.python.org/downloads/
[shc]:https://github.com/koalaman/shellcheck
[tf]:https://developer.hashicorp.com/terraform/install
[tfmoddoc]:./infra/modules/README.md
[tfs]:https://github.com/minamijoyo/tfschema
[trv]:https://trivy.dev/docs/latest/getting-started/installation/
[uv]:https://docs.astral.sh/uv/getting-started/installation/
