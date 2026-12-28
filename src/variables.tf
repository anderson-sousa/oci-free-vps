variable "tenancy_ocid" {
  description = "OCID of the OCI tenancy (root compartment)"
  type        = string
}

variable "compartment_id" {
  description = "OCID of the compartment where resources are created"
  type        = string
}

variable "image_id" {
  description = "OCID of the image used to boot the compute instance"
  type        = string
}

variable "alert_email" {
  description = "Email address that receives the budget alerts (separate several with commas)"
  type        = string
}
