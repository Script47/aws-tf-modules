# aws-tf-modules

Terraform modules for AWS, one per folder. Each folder's README shows how to use it.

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
