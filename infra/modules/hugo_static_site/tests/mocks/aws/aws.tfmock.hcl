/* AWS */

mock_data "aws_iam_policy_document" {
  defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
}

mock_data "aws_region" {
  defaults = { name = "us-east-1" }
}

mock_resource "aws_ses_domain_dkim" {
  defaults = {
    dkim_tokens = [
      "mock-dkim-token-1",
      "mock-dkim-token-2",
      "mock-dkim-token-3",
    ]
  }
}
