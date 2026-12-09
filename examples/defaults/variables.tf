variable "enable_telemetry" {
  type        = bool
  default     = true
  description = "Controls whether telemetry is enabled for the module."
  nullable    = false
}

variable "location" {
  type        = string
  default     = "swedencentral"
  description = "The Azure region for the test deployment. It must support availability zones and Log Analytics workspace replication."
  nullable    = false
}
