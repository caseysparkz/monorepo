/* Bedrock Tests */

// Mocks =======================================================================
mock_provider "aws" {
  source = "./tests/mocks/aws"
}

// Variables ===================================================================
variables {
  resource_name_prefix = "test"
  enabled              = true
}

// Tests =======================================================================
run "aws_bedrock_inference_profile" {
  command = plan

  override_data {
    target = data.aws_bedrock_foundation_model_agreement_offers.this
    values = {
      offers = [{ offer_token = "mock-offer-token" }]
    }
  }

  assert {
    condition     = aws_bedrock_inference_profile.this[0].name == "test-inference-profile"
    error_message = "Invalid inference profile name."
  }

  assert {
    condition     = aws_bedrock_inference_profile.this[0].description == "Application inference profile for anthropic.claude-opus-5."
    error_message = "Invalid inference profile description."
  }
}

run "disabled" {
  command = plan

  override_data {
    target = data.aws_bedrock_foundation_model_agreement_offers.this
    values = {
      offers = [{ offer_token = "mock-offer-token" }]
    }
  }

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_bedrock_inference_profile.this) == 0
    error_message = "Inference profile should not be created when disabled."
  }

  assert {
    condition     = length(aws_bedrock_foundation_model_agreement.this) == 0
    error_message = "Model agreement should not be created when disabled."
  }
}
