# ==============================================================================
# GUARDDUTY — DÉTECTION DES MENACES
#
# Active GuardDuty dans la région configurée par le provider AWS.
# Les findings seront ensuite transmis à Lambda via EventBridge.
# ==============================================================================

resource "aws_guardduty_detector" "labshop" {
  enable = true

  # Fréquence de publication des mises à jour des findings existants.
  finding_publishing_frequency = "FIFTEEN_MINUTES"

  tags = {
    Name      = "aws-lab-guardduty"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}

output "guardduty_detector_id" {
  description = "Identifiant du détecteur GuardDuty du lab."
  value       = aws_guardduty_detector.labshop.id
}