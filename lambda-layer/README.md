# Lambda Layer

This module allows you to setup a Lambda layer.

## Usage

See `variables.tf` for the full argument reference.

```hcl
module "layer" {
  source = "github.com/script47/aws-tf-modules//lambda-layer?ref=vX.Y.Z"

  name        = "my-lambda-layer"
  description = "Some description for my lambda layer"

  runtimes      = ["nodejs24.x"]
  architectures = ["arm64"]

  src = abspath("${path.module}/../dist")
}
```

Lambda layers cannot be tagged, so the module takes no `tags`.
