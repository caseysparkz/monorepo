# Policy

[OPA](https://www.openpolicyagent.org/) policies for validating infrastructure
code. Policies are written in [Rego][reg] and intended to be evaluated
with [Conftest][cnf].

## Directory Structure

* `terraform/lib/helpers.rego`. Shared helper rules that parse Terraform
  HCL into a structured `resources` set for use by policy rules.
* `terraform/lib/exceptions.rego`. Loads the `ignored` resource set
  from `--data` for pragma-based bypasses.
* `terraform/s3.rego`. S3 bucket policies: versioning, public access
  block, encryption algorithm, and force\_destroy.
* `terraform/ecr.rego`. ECR repository policies: tag immutability,
  scan on push, and KMS encryption.
* `terraform/kms.rego`. KMS key policies: key rotation.
* `terraform/iam.rego`. IAM role policies: max session duration.
* `terraform/generate_exceptions.sh`. Pre-processor that scans `.tf`
  files for `// pragma:rego:ignore` comments and generates a JSON
  exceptions file.

## Usage

Validate Terraform manifests against policies with Conftest:

```sh
conftest test --policy policy/terraform \
    infra/manifests/com/caseysparkz/www/*.tf
```

## Exceptions

Add a `// pragma:rego:ignore` comment directly above a resource block
to bypass all policy rules for that resource:

```hcl
// pragma:rego:ignore
resource "aws_s3_bucket" "web_root" {
  force_destroy = true
}
```

Generate and pass the exceptions file to Conftest:

```sh
policy/terraform/generate_exceptions.sh \
    infra/manifests/com/caseysparkz/www/*.tf \
    > /tmp/exceptions.json

conftest test --policy policy/terraform \
    --data /tmp/exceptions.json \
    infra/manifests/com/caseysparkz/www/*.tf
```

<!-- Links -->
[cnf]: https://www.conftest.dev/
[opa]: https://www.openpolicyagent.org/
[reg]: https://www.openpolicyagent.org/docs/policy-language
