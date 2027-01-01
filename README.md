# sksenthilmk11.online

This repository is configured for GitHub Pages at
`https://sksenthilmk11.online`.

## Cloudflare DNS records

Create these DNS records in Cloudflare:

| Type | Name | Content | Proxy |
|---|---|---|---|
| A | `@` | `185.199.108.153` | DNS only |
| A | `@` | `185.199.109.153` | DNS only |
| A | `@` | `185.199.110.153` | DNS only |
| A | `@` | `185.199.111.153` | DNS only |
| CNAME | `www` | `sksenthilmk11.github.io` | DNS only |

Then enable HTTPS and add the custom domain in the GitHub Pages settings for
the `sksenthilmk11/domain` repository.