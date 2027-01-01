# www.sksenthilmk11.online

This repository is configured for GitHub Pages at
`https://www.sksenthilmk11.online`.

## Cloudflare DNS records

Create these DNS records in Cloudflare:

| Type | Name | Content | Proxy |
|---|---|---|---|
| A | `@` | `185.199.108.153` | DNS only |
| A | `@` | `185.199.109.153` | DNS only |
| A | `@` | `185.199.110.153` | DNS only |
| A | `@` | `185.199.111.153` | DNS only |
| CNAME | `www` | `sksenthilmk11.github.io` | DNS only |

## Cloudflare Email Routing to Gmail

To forward `@sksenthilmk11.online` addresses to
`sksenthilmk11@gmail.com`:

1. Activate `sksenthilmk11.online` in Cloudflare.
2. Open **Email > Email Routing** and enable Email Routing.
3. Add `sksenthilmk11@gmail.com` as a destination address and verify it through
   the email sent by Cloudflare.
4. Use catch-all routing, or create rules for the addresses you need.
5. Forward matching mail to `sksenthilmk11@gmail.com`.

Cloudflare may automatically add these routing records:

| Type | Name | Content | Priority | Proxy |
|---|---|---|---:|---|
| MX | `@` | `route1.mx.cloudflare.net` | `10` | DNS only |
| MX | `@` | `route2.mx.cloudflare.net` | `10` | DNS only |
| MX | `@` | `route3.mx.cloudflare.net` | `10` | DNS only |
| TXT | `@` | `v=spf1 include:_spf.mx.cloudflare.net ~all` | - | DNS only |

Do not add Email Routing records manually unless Cloudflare's setup page
specifies different values. Cloudflare Email Routing cannot be activated with
GitHub credentials or repository files.

Repository automation:

```bash
export CLOUDFLARE_API_TOKEN="..."
export CLOUDFLARE_ZONE_ID="..."
./configure-email-routing.sh sksenthilmk11@gmail.com
```

The script requires an API token with Zone:Email Routing Rules Edit and
Zone:DNS Edit permissions. After creating the destination, Cloudflare sends
the Gmail verification email; routing is not complete until that address is
verified.

## Google Workspace email DNS

For a Google Workspace account using `@sksenthilmk11.online`, add these DNS
records after activating the Cloudflare zone:

| Type | Name | Content | Priority | Proxy |
|---|---|---|---:|---|
| MX | `@` | `ASPMX.L.GOOGLE.COM` | `1` | DNS only |
| MX | `@` | `ALT1.ASPMX.L.GOOGLE.COM` | `5` | DNS only |
| MX | `@` | `ALT2.ASPMX.L.GOOGLE.COM` | `5` | DNS only |
| MX | `@` | `ALT3.ASPMX.L.GOOGLE.COM` | `10` | DNS only |
| MX | `@` | `ALT4.ASPMX.L.GOOGLE.COM` | `10` | DNS only |
| TXT | `@` | `v=spf1 include:_spf.google.com ~all` | - | DNS only |
| TXT | `_dmarc` | `v=DMARC1; p=none` | - | DNS only |

Google Workspace also commonly assigns a domain-verification TXT record in
the Admin console. Add that exact record when Google provides it.

`sksenthilmk11@gmail.com` is a personal Gmail account and does not, by itself,
create `@sksenthilmk11.online` mailboxes. Use Google Workspace to create
custom-domain addresses or configure Cloudflare Email Routing for forwarding.

## HTTPS upgrade

After DNS propagation:

1. Activate `sksenthilmk11.online` as a zone in Cloudflare.
2. In the domain registrar, point the domain nameservers to the two nameservers
   assigned by Cloudflare.
3. Add the four apex `A` records and the `www` `CNAME` listed above. Keep every
   record on DNS only (the proxy must be disabled).
4. In GitHub, open **Settings > Pages** for `sksenthilmk11/domain`.
5. Set the custom domain to `www.sksenthilmk11.online` and complete verification.
6. Enable **Enforce HTTPS** after GitHub has issued the certificate.
7. Push to `main`; the Pages workflow deploys the static site automatically.

HTTPS cannot be activated by repository files alone. Cloudflare DNS and GitHub
Pages account settings require authenticated access.

Confirm DNS propagation with:

```bash
dig +short sksenthilmk11.online A
dig +short www.sksenthilmk11.online CNAME
curl -I https://www.sksenthilmk11.online
```

## Local preview

Install the notebook dependencies:

```bash
python3 -m pip install -r requirements.txt
```

Run the dependency-free website preview server:

```bash
python3 server.py --port 8001
```

Open `http://localhost:8001` to view the site.

## Google Cloud Run deployment

Build and deploy the static site as a container:

```bash
chmod +x deploy-cloud-run.sh
./deploy-cloud-run.sh YOUR_PROJECT_ID
```

The script enables the required APIs, creates an Artifact Registry repository,
builds the nginx container, and deploys it to Cloud Run in `us-central1`.

## Google Cloud TPU VM

Provision a TPU VM after configuring a Google Cloud project, billing, and TPU
quota:

```bash
chmod +x create-tpu-vm.sh
./create-tpu-vm.sh YOUR_PROJECT_ID
```

The default configuration is `v4-8` in `us-central1-b`. Override it with
environment variables:

```bash
GOOGLE_CLOUD_PROJECT=YOUR_PROJECT_ID \
GOOGLE_CLOUD_ZONE=us-central1-b \
TPU_ACCELERATOR_TYPE=v4-8 \
./create-tpu-vm.sh
```