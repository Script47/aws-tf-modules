# aws-tf-modules

Terraform modules for AWS, one per folder. Each folder's README shows how to use it.

## Modules

| Module | Description |
|---|---|
| [acm-certificate](acm-certificate/) | ACM certificate with optional Route 53 DNS validation |
| [github-oidc-iam-role](github-oidc-iam-role/) | IAM role for GitHub Actions OIDC authentication |
| [github-oidc-provider](github-oidc-provider/) | GitHub OIDC identity provider |
| [guardrails](guardrails/) | Account-level security guardrails (EBS, S3) |
| [http-api](http-api/) | API Gateway HTTP API with Lambda integrations and an authorizer |
| [http-api-domain](http-api-domain/) | Custom domain for HTTP APIs, shared across APIs |
| [lambda-function](lambda-function/) | Lambda function with IAM role, CloudWatch logs, and permissions |
| [lambda-layer](lambda-layer/) | Lambda layer |
| [ses-domain-identity](ses-domain-identity/) | SES domain identity with DNS records |
| [sqs](sqs/) | SQS queue with optional dead-letter queue |
| [static-site](static-site/) | Static site on S3, CloudFront, and Route 53 |

The `http-api` and `http-api-domain` modules work together. See [http-api/README.md](http-api/README.md) for a full example.

## Conventions

These modules are opinionated: they cover what my projects need rather than every AWS option, and settings that are easy to forget, such as log retention, are safe by default.

### Names

- Name a setting the way the AWS Terraform provider names it, leaving out any prefix that the object it sits in already gives. For example, inside `authorizer` use `result_ttl_in_seconds`, not `authorizer_result_ttl_in_seconds`. If the provider's name is unclear on its own, choose plainer words: SQS's `delay_seconds` becomes `delivery_delay_in_seconds`.
- Abbreviate only where the short form is well known, such as `dlq` or `env_vars`.
- End a number that has a unit with `_in_<unit>`, such as `timeout_in_seconds` or `retention_in_days`. End a rate with `_per_<unit>`, such as `rate_limit_per_second`.
- End a reference to another resource with `_arn`, `_id`, or `_name`, whichever the module expects. Use `_name` even where AWS calls it an ID, as it does for S3 buckets.
- Give each resource a single name variable, with no separate "existing" or "override" name.
- Use the same name and structure for a setting in every module, such as `cors` in both static-site and http-api.

### Structure

- Use top-level variables for the main resource and for anything it can't work without, such as a Lambda function's role or a static site's bucket.
- Group the settings for an optional feature into an object named after the feature, such as `logs`, `dlq`, or `schedules`. An object can also group settings that AWS groups, such as `viewer_certificate`.
- Don't end object names with `_config`.
- Turn an optional feature on by default only if nearly every project wants it, as with logs. Give a feature that works with defaults an `enabled` flag, and leave a feature that needs its own values as `null` until it's set.
- Use a `create_<thing>` flag to choose between creating something in the module and using an existing one, named by the same variable.
- For repeated settings, use a map of objects keyed by a name you choose, such as `schedules = { nightly = { ... } }`.

### Files

- Name each file after the AWS service of the resources in it, such as `iam.tf`, `route53.tf`, or `eventbridge.tf`. Keep variables, outputs, providers, and data sources in `variables.tf`, `outputs.tf`, `providers.tf`, and `data.tf`.
- Put a local that several files use in `locals.tf`, and a local that one file uses at the top of that file.
- Write the module's own IAM policies in `data.tf` with `aws_iam_policy_document`. Policies passed in through variables can be objects or JSON text, such as an `aws_iam_policy_document`'s `json`.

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
