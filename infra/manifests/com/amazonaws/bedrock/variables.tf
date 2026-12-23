/* Variables */

variable "enabled" {
  description = "Whether or not Bedrock is enabled on my account."
  type        = bool
  sensitive   = false
  default     = false
}

variable "aws_region" {
  description = "AWS region to deploy resources to."
  type        = string
  sensitive   = false
  default     = "us-west-2"
}

variable "aws_bedrock_foundation_model_ids" {
  description = "List of IDs of the Bedrock foundation models to deploy."
  type        = list(string)
  sensitive   = false
  default = [
    "anthropic.claude-fable-5-2",
    "anthropic.claude-opus-5",
  ]
}

variable "aws_bedrock_cross_region" {
  description = "Cross-region inference profile to use. ['us', 'global']."
  type        = string
  sensitive   = false
  default     = "global" // ~10% cheaper

  validation {
    condition     = contains(["global", "us"], var.aws_bedrock_cross_region)
    error_message = "Valid values for var: aws_bedrock_cross_region are (global, us)."
  }
}

variable "aws_bedrock_use_case_for_model_access" {
  description = "Use case passed to Anthropic (not needed for non-Anthropic models)."
  type        = map(string)
  sensitive   = false
  default = {
    companyName         = "CaseySparkz",
    companyWebsite      = "https://www.caseysparkz.com",
    intendedUsers       = "1",
    industryOption      = "Software"
    otherIndustryOption = "",
    useCases            = <<-EOT
      * Generating developer documentation.
      * Code generation/refactoring.
      * Summarization of issues/documents.
    EOT
  }
}
