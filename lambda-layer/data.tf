locals {
  output_dir  = "${path.root}/build/lambda/layers"
  output_path = "${local.output_dir}/${var.name}"
}

data "archive_file" "layer" {
  type        = "zip"
  source_dir  = var.src
  output_path = local.output_path
}
