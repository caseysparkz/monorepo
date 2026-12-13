package main

import rego.v1

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_kms_key"
	not r.config.enable_key_rotation
	msg := sprintf("%s: key rotation must be enabled", [r.address])
}
