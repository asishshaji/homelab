# Open WebUI

Open WebUI is configured in `compose/openwebui.yaml`.

## Access and Ollama

- Web interface: `http://SERVER:3000` by default.
- Application data is stored under `data/openwebui/`.
- By default, the container connects to Ollama on the Docker host at
  `http://host.docker.internal:11434`.

Set `OLLAMA_BASE_URL` in `.env` if Ollama is running at another reachable
address. Ensure the Ollama server is reachable from the container and is
configured to accept the connection.

The web interface binds to localhost by default. Set `LAN_BIND_IP` for LAN
access, and do not publish the interface directly to the public internet.
