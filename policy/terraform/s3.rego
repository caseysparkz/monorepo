package main

import rego.v1

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_s3_bucket"
	r.config.force_destroy
	msg := sprintf("%s: force_destroy must be false", [r.address])
}

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_s3_bucket_versioning"
	vc := r.config.versioning_configuration[_]
	vc.status != "Enabled"
	msg := sprintf("%s: versioning must be enabled", [r.address])
}

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_s3_bucket_public_access_block"
	not r.config.block_public_acls
	msg := sprintf("%s: block_public_acls must be true", [r.address])
}

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_s3_bucket_public_access_block"
	not r.config.block_public_policy
	msg := sprintf("%s: block_public_policy must be true", [r.address])
}

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_s3_bucket_public_access_block"
	not r.config.ignore_public_acls
	msg := sprintf("%s: ignore_public_acls must be true", [r.address])
}

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_s3_bucket_public_access_block"
	not r.config.restrict_public_buckets
	msg := sprintf("%s: restrict_public_buckets must be true", [r.address])
}

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_s3_bucket_server_side_encryption_configuration"
	rule := r.config.rule[_]
	defaults := rule.apply_server_side_encryption_by_default[_]
	algorithm := defaults.sse_algorithm
	not algorithm in {"aws:kms", "AES256"}
	msg := sprintf("%s: sse_algorithm must be aws:kms or AES256, got %s", [r.address, algorithm])
}
