variable "name" {
  type        = string
  description = "The name of the layer"
}

variable "description" {
  type        = string
  default     = ""
  description = "The description of the layer"
}

variable "compatible_runtimes" {
  type        = list(string)
  default     = ["nodejs26.x"]
  description = "Runtimes the layer works with"
}

variable "compatible_architectures" {
  type        = list(string)
  default     = ["arm64"]
  description = "Architectures the layer works with"
}

variable "src" {
  type        = string
  description = "The src path for the layer"
}
