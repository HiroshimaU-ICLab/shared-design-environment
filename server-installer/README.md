# SDE Server Installer v0.4 (Apptainer, validation candidate)

Reuse an existing authorized Forgejo-aneksajo service if available. This package prepares a separate fresh test service; it does not migrate or change the running lab service. Requires Linux, Apptainer, OpenSSL, GNU realpath, awk, iproute2 (ss), network access to Codeberg, and an ordinary user. No Docker daemon is required.

```bash
bash install.sh --plan
bash install.sh --install
cd ~/sde-server-test
./forgejo.sh --version
./forgejo.sh web
```

The default test binds to loopback only (HTTP 13001, SSH 12223). The installer checks for listening TCP ports before installation and stops if ss fails; check again before startup. The prefix must not exist, including dangling symbolic links, before and after canonicalization. `--plan` checks arguments and paths and displays the configuration without testing the remaining prerequisites, port availability or connectivity. Ports 3000 and 2222 are permitted if free. --host sets the advertised hostname, not the listen address. Advertised URLs do not imply direct remote reachability. Remote access requires an authorized route such as an SSH tunnel. In another terminal on the server, after the database has initialized, create the first administrator using the native CLI:

```bash
./forgejo.sh admin user create --help
./forgejo.sh admin user create --username sdeadmin --email YOUR_EMAIL --admin --random-password
```

Keep the generated password private. The exact CLI options must be checked against the installed version. From a workstation, forward the test ports over SSH, then open http://localhost:13001/ and register an SSH public key. Example (replace SSH login and host with the authorized server access route):

```bash
ssh -L 13001:127.0.0.1:13001 -L 12223:127.0.0.1:12223 USER@SERVER
```

Stop the foreground process with Ctrl-C. Optional user systemd unit (only after foreground validation):

```bash
mkdir -p ~/.config/systemd/user
cp sde-forgejo-test.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user start sde-forgejo-test
```

User systemd availability and persistence after logout depend on the host. Production deployment requires a dedicated service account, administrator-approved systemd configuration, network binding, URL and firewall policy. This candidate does not automate those changes. Never use the existing production directory or ports. If installation fails, inspect the new directory and choose a new prefix for retry; no automatic deletion or overwrite is performed.

## Installer developer / administrator acceptance gates

1. Verify version, configuration parsing, HTTP and SSH listeners, admin login.
2. Create a private disposable repository, push and clone over SSH.
3. Transfer a synthetic >50 MiB file via git-annex using the server's supported annex remote configuration; retrieve from an independent client and compare SHA256. Do not assume clone alone proves annex transfer.
4. Restart and verify Git and annex content persists. Test backup and restore in a separate directory before hosting real data.
5. Only after these gates, qualify the candidate for site-specific production deployment. Public availability does not imply production validation. Ordinary researchers need only verify their authorized research exchange.

## Example validation workflow (same-host test)

For a fresh [SDE Client](../client-installer/README.md), specify --host 127.0.0.1 --port 12223 --ssh-user SERVER_OS_USER --web http://localhost:13001, replacing SERVER_OS_USER with the actual OS account. Use the clone URL and authorized endpoint appropriate to your site. The following historical example uses the lab test account; it is not a required user or address.

The SSH username is the server OS account shown in the clone URL (fuji in the lab test), not the Forgejo account (sdeadmin). Create an empty private repository sde-test and register the existing SDE public key in user settings. Inside the SDE client, add a unique alias to /sde/.ssh/config (adjust values for your site; do not duplicate existing aliases):

```sshconfig
Host sde-server-test
    HostName 127.0.0.1
    Port 12223
    User fuji
    IdentityFile /sde/.ssh/id_ed25519_forgejo
    IdentitiesOnly yes
```

```bash
export GIT_SSH_COMMAND="ssh -F /sde/.ssh/config"
ssh -F /sde/.ssh/config -T sde-server-test
cd /sde/workspace
git clone ssh://fuji@sde-server-test:12223/sdeadmin/sde-test.git
cd sde-test
echo '# SDE Server Test' > README.md
git add README.md
git commit -m 'Initial server validation'
git push -u origin HEAD
git annex init 'SDE test sender'
dd if=/dev/urandom of=test-data.bin bs=1M count=64
sha256sum test-data.bin
git annex add test-data.bin
git commit -m 'Add annex test data'
git push origin HEAD
git annex copy --to=origin test-data.bin
git annex sync origin
git annex whereis test-data.bin
```

Configure Git identity beforehand. Stop on unexpected errors. Confirm two copies before retrieval.

```bash
cd /sde/workspace
datalad clone ssh://fuji@sde-server-test:12223/sdeadmin/sde-test.git sde-test-receiver
cd sde-test-receiver
datalad get test-data.bin
sha256sum test-data.bin
```

Compare hashes. Restart Forgejo and repeat with a fresh receiver directory. The installer now omits JWT_SECRET and LFS_JWT_SECRET to delegate key generation to Forgejo. Fresh v0.4 startup confirmed automatic key generation. v0.4 also replaces lab-specific port and path exclusions with general existing-directory and listening-port checks. The v0.4 real-host trial confirmed installation, startup on alternate ports, SSH authentication and DataLad clone with client v0.3. See [VALIDATION.md](VALIDATION.md). Git push, annex transfer and restart were not repeated with v0.4; v0.3 was not separately tested. Do not overwrite existing installations.

A post-trial v0.4 revision aligns created directories with the configured work/data and work/log paths, strengthens prefix and port checks, and clarifies plan output. Forgejo configuration and launcher are unchanged. The revised installer has not yet been executed on mmred3.
