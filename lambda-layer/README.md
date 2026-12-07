# Lambda Layer

This module sets up a Lambda layer.

## Usage

See `variables.tf` for the full argument reference.

```hcl
module "layer" {
  source = "github.com/script47/aws-tf-modules//lambda-layer?ref=vX.Y.Z"

  name        = "my-lambda-layer"
  description = "Some description for my lambda layer"

  compatible_runtimes      = ["nodejs26.x"]
  compatible_architectures = ["arm64"]

  src = abspath("${path.module}/../dist")
}
```

Lambda layers cannot be tagged, so the module takes no `tags`.
