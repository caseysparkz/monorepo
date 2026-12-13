package main

import rego.v1

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_ecr_repository"
	r.config.image_tag_mutability != "IMMUTABLE"
	msg := sprintf("%s: image_tag_mutability must be IMMUTABLE", [r.address])
}

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_ecr_repository"
	not ecr_scan_on_push(r)
	msg := sprintf("%s: scan_on_push must be enabled", [r.address])
}

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_ecr_repository"
	not ecr_kms_encrypted(r)
	msg := sprintf("%s: encryption_type must be KMS", [r.address])
}

ecr_scan_on_push(r) if {
	r.config.image_scanning_configuration[_].scan_on_push == true
}

ecr_kms_encrypted(r) if {
	r.config.encryption_configuration[_].encryption_type == "KMS"
}
