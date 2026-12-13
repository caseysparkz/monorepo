# `infra/modules`

Where I keep my Terraform modules!

* `aws_resourcegroup_by_tagset`. An AWS resource group matching a set of tags.
* `aws_bedrock`. Bedrock model agreement and application inference profile.
* `aws_ecr`. ECR repositories, built and pushed from the `docker/`
  Compose files.
* `hugo_static_site`. A Hugo static site on S3, with a Lambda contact form.
* `proton_domain`. Proton mail DNS records for a domain.
* [`aws_s3_artifacts`][asa]. An S3 bucket for Lambda artifacts.

<!-- Links -->
[asa]: ./aws_s3_artifacts/README.md
