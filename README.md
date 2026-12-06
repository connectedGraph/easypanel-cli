# easypanel-cli

A command line client for the **Kangle-based EasyPanel** virtual-host panel used by
Chinese shared hosting providers (crzhong, and other hosts running EasyPanel/Kangle).

> Not to be confused with [easypanel.io](https://easypanel.io) — that is a Docker PaaS
> with its own [CLI](https://github.com/easypanel-io/cli). This project targets the
> PHP panel at `https://<host>/vhost/index.php?c=...&a=...`, which has no public API.

## Features

- `shell` — interactive pseudo-shell (ls/cd/get/put/edit/cat/sql/…) over FTP, for hosts without SSH
- `ssl show / upload / https on|off / http2 on|off` — inspect and replace the account certificate
- `domain list / add / del` — bound domains
- `ftp ls / get / put / rm / mkdir / rmdir / mv` — file transfer (Pure-FTPd)
- `sql query / exec` — MySQL access (optional `pymysql`)
- `php version / set` — switch PHP version
- `restart` — restart the site process
- `status` — one-shot summary
- `config` — named profiles, stored at `~/.config/easypanel-cli/config.json` (0600)
- `--json` on every command

Standard library only; the MySQL feature is the only optional dependency.

## Install

```sh
git clone https://github.com/connectedGraph/easypanel-cli.git
cd easypanel-cli
./install.sh
```

or:

```sh
pip install git+https://github.com/connectedGraph/easypanel-cli.git
pip install "easypanel-cli[mysql]"   # optional MySQL support
```

## Configure

```sh
epanel config add mysite \
  --url https://panel.example.com:4412/vhost/index.php \
  --user USERID
# password is prompted; or export EP_PASSWORD / pass --password
```

The panel host is also used as the default FTP and MySQL host. Override when needed:

```sh
epanel config add mysite --url ... --user ... --ftp-host 203.0.113.10 --db-name USERID
```

## Usage

```sh
epanel status
epanel ssl show
epanel ssl upload ./fullchain.pem ./privkey.pem
epanel ssl https on
epanel domain list
epanel domain add blog.example.com --dir wwwroot/blog
epanel php version
epanel php set php82
epanel ftp ls /wwwroot
epanel ftp put ./index.html /wwwroot/index.html
epanel sql query "select option_name, option_value from typecho_options limit 5"
epanel restart
```

All commands accept `--json`, e.g. `epanel --json ssl show`.

## Pseudo-shell (no SSH)

Shared hosts do not provide SSH and PHP `exec` is disabled, so `epanel shell`
gives you the operations that do work over FTP and MySQL:

```text
epanel:/> cd /wwwroot/blog
epanel:/wwwroot/blog> ls
epanel:/wwwroot/blog> cat config.inc.php
epanel:/wwwroot/blog> edit config.inc.php      # $EDITOR, then uploads back
epanel:/wwwroot/blog> sql select name,value from typecho_options limit 5
epanel:/wwwroot/blog> ssl
epanel:/wwwroot/blog> exit
```

One-shot mode: `epanel shell -c "ls /wwwroot"`.

Not available: arbitrary commands, daemons, cron jobs that run binaries.
The panel's "cron" only fetches a URL; its "shell" page is backup/restore.

## Certificates

The panel's SSL settings are **account-level**: one certificate covers every domain
bound to the account. Sign a certificate with all of your bound domains in its SAN
list, then upload the full chain plus the private key.

This pairs well with `certbot --manual --preferred-challenges dns` and a DNS API
hook; the CLI only handles the upload step.

## Notes and pitfalls

- **Chinese IDN domains**: some DNS providers do not publish TXT records for
  `_acme-challenge.xn--...` labels, so ACME issuance for IDN hostnames can fail.
  Use an ASCII alias for the certificate instead.
- **mihomo / TUN fake-IP**: if your machine routes DNS through a TUN fake-IP pool,
  the panel hostname may resolve to `198.18.x.x` and FTP/SQL may fail. Set
  `--ftp-host` / `--db-host` to the real IP, or add a direct rule for the host.
- The panel has no CSRF token and no API key; the CLI keeps a PHPSESSID cookie per
  invocation. Credentials are stored locally at 0600 — prefer `EP_PASSWORD`.
- `restart` interrupts running requests; it is not run automatically.

## License

MIT
