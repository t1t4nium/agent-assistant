# Assistant agent

This agent is an assistant that I use only for tasks which don't need privacy nor privileges. In other words, this agent doesn't handle systems or software in my environment, and if there is a leak on the LLM provider side, it's not a problem.

I consider that everything I send to it will, sooner or later, become public.

This setup pushes the agent's execution environment into a hardened Docker container.

## Run it with Hermes Agent

I install Hermes Agent with a dedicated user `hermes` which doesn't have admin rights (eg. sudo).

### Prerequisites

Install required packages:

```bash
apt install -y build-essential curl gh git libffi-dev python3-dev wget
```

Setup `hermes` user:

```bash
useradd hermes
loginctl enable-linger hermes
```

### Install Docker

```bash
apt install -y ca-certificates curl
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt update && apt install -y containerd.io docker-buildx-plugin docker-ce docker-ce-cli docker-compose-plugin
```

Add `hermes` user to the `docker` group:

```bash
usermod -aG docker hermes
```

### Install Hermes Agent

As `hermes` user:

```bash
wget https://hermes-agent.nousresearch.com/install.sh
bash install.sh --channel stable --non-interactive --skip-computer-use --verbose
rm -f install.sh
source ~/.bashrc
```

### Configuration

This setup uses a dedicated profile, created by the `hermes-agent/config.sh` script.

Apply agent settings as `hermes` user:

```bash
git clone https://github.com/t1t4nium/agent-assistant.git
cd agent-assistant
sh hermes-agent/config.sh
```

Copy context files into the profile:

```bash
# Example for a profile named assistant
cp hermes-agent/SOUL.md ~/.hermes/profiles/assistant/SOUL.md
cp hermes-agent/MEMORY.md ~/.hermes/profiles/assistant/memories/MEMORY.md
cp hermes-agent/USER.md ~/.hermes/profiles/assistant/memories/USER.md
```

### Gateway

Install, enable and start gateway service:

```bash
hermes gateway install --start-on-login --start-now
```

### Dashboard (optional)

**Only on a secure and trusted network behind a firewall.**

The first time I run the dashboard, I have to define the basic auth credentials:

```bash
hermes dashboard --host 0.0.0.0 --no-open
hermes dashboard --stop
```

Then, move the credentials to the `.env` file:

```bash
set +o history
hermes config set security.redact_secrets false
echo "HERMES_DASHBOARD_USER=$(hermes config get dashboard.basic_auth.username)" >> ~/.hermes/.env
HASH=$(hermes config get dashboard.basic_auth.password_hash)
SECRET=$(hermes config get dashboard.basic_auth.secret)
echo "HERMES_DASHBOARD_PASSWORD_HASH='${HASH}'" >> ~/.hermes/.env
echo "HERMES_DASHBOARD_SECRET='${SECRET}'" >> ~/.hermes/.env
unset HASH; unset SECRET
hermes config set security.redact_secrets true
hermes config set dashboard.basic_auth.username '${HERMES_DASHBOARD_USER}'
hermes config set dashboard.basic_auth.password_hash '${HERMES_DASHBOARD_PASSWORD_HASH}'
hermes config set dashboard.basic_auth.secret '${HERMES_DASHBOARD_SECRET}'
set -o history
```

Install, enable and start dashboard service:

```bash
cd agent-assistant
cp hermes-agent/hermes-dashboard.service ~/.config/systemd/user/
systemctl --user enable --now hermes-dashboard.service
```

### Use it in VS Code with ACP

1. Install [ACP Client](https://marketplace.visualstudio.com/items?itemName=formulahendry.acp-client) extension.
2. In ACP Client bar, select Connect Agent, then select Hermes Agent.

If the agent that I want to connect is not the default profile, I can add a custom agent in ACP Client.

Example for a profile named `assistant`:

```json
"acp.agents": {
  "Hermes Agent (assistant)": {
    "command": "hermes",
    "args": ["-p", "assistant", "acp"]
  }
}
```
