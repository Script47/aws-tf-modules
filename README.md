# aws-tf-modules

Terraform modules for AWS, one per folder. Each folder's README shows how to use it.

## Modules

| Module | Description |
|---|---|
| [acm-certificate](acm-certificate/) | ACM certificate with optional Route 53 DNS validation |
| [github-oidc-iam-role](github-oidc-iam-role/) | IAM role for GitHub Actions OIDC authentication |
| [github-oidc-provider](github-oidc-provider/) | GitHub OIDC identity provider |
| [guardrails](guardrails/) | Account-level security guardrails (EBS, S3, IAM) |
| [http-api](http-api/) | API Gateway HTTP API with Lambda integrations and an authorizer |
| [http-api-domain](http-api-domain/) | Custom domain for HTTP APIs, shared across APIs |
| [lambda-function](lambda-function/) | Lambda function with IAM role, CloudWatch logs, and permissions |
| [lambda-layer](lambda-layer/) | Lambda layer |
| [ses-domain-identity](ses-domain-identity/) | SES domain identity with DNS records |
| [sqs](sqs/) | SQS queue with optional dead-letter queue |
| [static-site](static-site/) | Static site on S3, CloudFront, and Route 53 |

The `http-api` and `http-api-domain` modules work together. See [http-api/README.md](http-api/README.md) for a full example.

## Versions

A project pins a released version in the module's `source`:

```hcl
module "static_site" {
  source = "github.com/script47/aws-tf-modules//static-site?ref=v1.26.0"
}
```

A project changes only when it moves to a new version.

Releases are automatic. Each pull request is squash-merged, and its title, written as a [conventional commit](https://www.conventionalcommits.org), decides the next version:

| Title starts with | Version |
|---|---|
| `fix:` | patch (x.y.**z**) |
| `feat:` | minor (x.**y**.0) |
| `feat!:` | major (**x**.0.0), for a change that projects must adapt to |
| `chore:`, `ci:`, `docs:`, `refactor:`, `test:` | no release |

On the merge, the Release workflow tags the version and publishes its GitHub release, whose notes list the changes.
