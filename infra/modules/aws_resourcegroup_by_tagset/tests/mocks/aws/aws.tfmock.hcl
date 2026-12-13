/* AWS */

mock_data "aws_region" {
  defaults = { name = "us-west-2" }
}

mock_resource "aws_resourcegroups_group" {
  defaults = {
    arn    = "arn:aws:resource-groups:us-west-2:123456789012:group/test-resource-group"
    id     = "test-resource-group"
    region = "us-west-2"
    tags_all = {
      Name = "test-resource-group"
    }
  }
}
