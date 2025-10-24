vpn_tunnel/ README

What this workspace contains
- `ssh_config`           - OpenSSH host entry you can drop into ~/.ssh/config
- `connect_ssh.sh`       - Script that attempts ssh -D 1080 using provided credentials
- `check_ports.sh`       - Quick script to test reachability of common ports
- `http_injector_payload.txt` - Payload text to paste into HTTP Injector app
- `http_custom_config.txt`    - Fields to copy into HC Custom (HTTP Custom) app
- `make_payloads_zip.sh` - Create a zip containing the payload files

Security note
This project contains an example password in the reference scripts and payloads
(username: trial-xx, password: kyo). This is intentionally included so the mobile
apps can be tested quickly. Storing plaintext credentials is insecure. Use
`connect_ssh_secure.sh` (loads from `.env`) or remove the password before
committing to a public repo.

Quickstart (Linux)
1. Install prerequisites:

   - OpenSSH client (ssh)
   - Optional: sshpass (for non-interactive password auth)
   - zip (to package payloads)

2. Make scripts executable:

   chmod +x vpn_tunnel/*.sh

3. Check ports to see which server ports are reachable:

   ./vpn_tunnel/check_ports.sh

4. Start an SSH dynamic SOCKS5 proxy (try the insecure example):

   ./vpn_tunnel/connect_ssh.sh

   Or use the secure loader which reads credentials from `.env`:

   cp vpn_tunnel/.env.sample vpn_tunnel/.env
   # edit .env to add your password, or set SSH_PASS environment variable
   ./vpn_tunnel/connect_ssh_secure.sh

5. Package payloads for sharing (creates `hc_httpinjector_payloads.zip`):

   ./vpn_tunnel/make_payloads_zip.sh

Using on Android
- HTTP Injector: paste the contents of `http_injector_payload.txt` into the
  Payload field, then set the SSH settings to the values shown in this repo.
- HC Custom: copy values from `http_custom_config.txt` into HC Custom fields.

Files you may want to edit
- `connect_ssh.sh` and `connect_ssh_secure.sh` — to change SOCKS port or timeouts.
- `http_injector_payload.txt` — tune the payload to match your APN/proxy.

Support
This is a small helper workspace. If you want me to add a systemd unit file,
auto-reconnect, or a single-file installer script, tell me which you prefer.
