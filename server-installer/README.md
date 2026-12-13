# SDE Server Installer v0.3 (Apptainer, validation candidate)

Reuse an existing authorized Forgejo-aneksajo service if available. This package prepares a separate fresh test service; it does not migrate or change the running lab service. Requires Linux, Apptainer, OpenSSL, network access to Codeberg, and an ordinary user. No Docker daemon is required.

```bash
bash install.sh --plan
bash install.sh --install
cd ~/sde-server-test
./forgejo.sh --version
./forgejo.sh web
```

The default test binds to loopback only (HTTP 13001, SSH 12223). Check that both ports are free before startup. In another terminal on the server, after the database has initialized, create the first administrator using the native CLI:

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

## Acceptance gates

1. Verify version, configuration parsing, HTTP and SSH listeners, admin login.
2. Create a private disposable repository, push and clone over SSH.
3. Transfer a synthetic >50 MiB file via git-annex using the server's supported annex remote configuration; retrieve from an independent client and compare SHA256. Do not assume clone alone proves annex transfer.
4. Restart and verify Git and annex content persists. Test backup and restore in a separate directory before hosting real data.
5. Only after these gates, prepare site-specific production deployment and publish the validated installer.

## Verified lab workflow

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
git push origin main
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

Compare hashes. Restart Forgejo and repeat with a fresh receiver directory. The installer now omits JWT_SECRET and LFS_JWT_SECRET to delegate key generation to Forgejo. Fresh startup must verify this change. Do not overwrite existing installations.
