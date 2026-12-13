package main

import rego.v1

deny contains msg if {
	some r in resources
	not r.address in ignored
	r.type == "aws_iam_role"
	r.config.max_session_duration > 3600
	msg := sprintf("%s: max_session_duration must not exceed 3600", [r.address])
}
