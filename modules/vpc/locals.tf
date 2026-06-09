locals {
  # Automatic resource naming based on environment/region combination
  # If a custom name is provided, use that instead
  name = var.name != null ? var.name : "ai-defense-hybrid-${var.environment}-${var.region}"

  # Dynamically determine availability zones based on region
  azs = ["${var.region}a", "${var.region}b", "${var.region}c"]

  # Merged tags combining global mandatory tags with environment-specific ones
  # This approach preserves mandatory global tags while allowing environment customization
  common_tags = merge(
    jsondecode(var.global_tags),      # Mandatory global tags (from global variable set)
    jsondecode(var.environment_tags), # Environment-specific tags
    var.tags,                         # Any additional tags passed directly
    {
      Region = var.region # Always add region tag
    }
  )
}
