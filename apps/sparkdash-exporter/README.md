# sparkDash Exporter

The `sparkdash-exporter` is a custom container designed to run on DGX Spark nodes. It facilitates metric collection by exposing a Prometheus-compatible endpoint and providing an SSH interface for controlled metric command execution.

## Features

- **Prometheus Metrics**: Exposes an HTTP `/metrics` endpoint on port `9100`.
- **SSH Interface**: Runs an SSH server on port `2222`, allowing the `sparkdash` application to execute allowlisted metric commands securely.
- **DGX Spark Optimized**: Designed to run alongside the DGX Spark software on each node.
- **NVIDIA Integration**: Designed to work with the NVIDIA device plugin for hardware-level metric access (e.g., `nvidia-smi`).

## Architecture

The exporter consists of a Node.js application that:
1.  Starts an SSH server.
2.  Starts an HTTP server for Prometheus scraping.
3.  Interfaces with the underlying system to collect metrics.

## Configuration

### Environment Variables

| Variable | Port / Path | Description |
| :--- | :--- | :--- |
| `PORT` | 9100 | The port the HTTP server listens on. |
| `ESPORT` | 2222 | The port the SSH server listens on. |
| `METRICS_PORT` | 9100 | Alias for `PORT`. |
| `NODE_ENV` | - | Node.js environment (`production` by default). |
| `ES_POWER_METERS_CONFIG` | `/app/config/power-meters.json` | Path to the power meters configuration file. |
| `ES_SSH_HOST_KEY` | `/etc/ssh/ssh_host_ed25519_key` | Path to the SSH host key. |

### Volumes

| Mount Point | Description |
| :--- | :--- |
| `/app/config` | Directory for configuration files, such as `power-meters.json`. |

## Usage

### Docker Run

```bash
docker run -d \
  --name sparkdash-exporter \
  -p 9100:9100 \
  -p 2222:2222 \
  -v /path/to/config:/app/config \
  sparkdash-exporter:latest
```

### Kubernetes Deployment

The exporter is intended to be deployed as a `DaemonSet` on all DGX Spark nodes.

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: sparkdash-exporter
spec:
  template:
    spec:
      containers:
      - name: sparkdash-exporter
        image: ghcr.io/dstewen/sparkdash-exporter:latest
        ports:
        - containerPort: 9100
        - containerPort: 2222
        volumeMounts:
        - name: config
          mountPath: /app/config
      volumes:
      - name: config
        configMap:
          name: sparkdash-exporter-config
```

## Security

The SSH server is intended for machine-to-machine communication. Ensure that the `sparkdash` client is properly configured to authenticate with the exporter.
