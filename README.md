# IoT Gateway Docker image

Packages the prebuilt, self-contained .NET 8 Linux gateway and its utilities.
The image runs as the .NET image's `app` user (UID 1654).

## Build

To publish all Docker inputs from PowerShell in this repository, run:

```powershell
.\Publish-Linux.ps1
```

This requires the .NET SDK and the sibling `IoTGateway` checkout. The script
publishes the gateway and the 17 utilities referenced by the Dockerfile as
self-contained `linux-x64` applications, then checks the required content.

Place this repository beside `IoTGateway`. Publish the service into
`IoTGateway/Waher.IoTGateway.Svc/bin/Release/PublishOutputLinux/`, including its
content folders and Linux manifest. Publish the 17 utilities referenced by the
Dockerfile into their respective `bin/Release/PublishOutputLinux/linux-x64/`
directories. All outputs must target `linux-x64`; the Docker build packages these
outputs and does not compile them. Re-publish them with a patched .NET SDK when
updating the bundled runtime; updating the base image alone does not update a
self-contained application's .NET runtime.

From their parent directory:

```sh
docker build --platform linux/amd64 \
  -f IoTGatewayDocker/IoTGateway.Dockerfile \
  -t iotgateway:local .
```

In PowerShell, from `C:\My Projects\IoTGatewayDocker`, use the parent directory
as the build context (the final `..`):

```powershell
docker build --platform linux/amd64 -f .\IoTGateway.Dockerfile -t iotgateway:local ..
```

If `COPY` reports that `PublishOutputLinux` was not found, first check that the
published service exists:

```powershell
Test-Path ..\IoTGateway\Waher.IoTGateway.Svc\bin\Release\PublishOutputLinux
```

If this returns `False`, publish the service from this directory:

```powershell
dotnet publish ..\IoTGateway\Waher.IoTGateway.Svc\Waher.IoTGateway.Svc.csproj -c Release -r linux-x64 --self-contained true -o ..\IoTGateway\Waher.IoTGateway.Svc\bin\Release\PublishOutputLinux
```

The utilities must also be published to the paths above, and the service output
must include the content folders and Linux manifest. An empty directory will not
fix the build. The upstream `Waher.IoTGateway.Build` project defines the publishing
and packaging steps. Docker's `SecretsUsedInArgOrEnv` warnings are separate from
this missing-source error.

The service publish directory must contain only deployable Linux artifacts.
The complete directory is copied, including new dependencies and resources.
Utility copies select each utility's own named artifacts, preserving the
service's shared dependencies. Keep secrets outside publish directories.

## Run

Create a private copy of `IoTGateway.env`, edit it for your deployment, and pass
it at runtime. Settings are not Docker build arguments. Protect that private
file and do not commit credentials.

For `docker run --env-file`, use unquoted `NAME=value` assignments and put
comments on separate lines starting with `#`. Inline comments and surrounding
quotes become part of the value. After editing the environment file, recreate
the container with the updated `--env-file`; restarting it keeps the old values.

```sh
docker volume create iotgateway-data
docker run -d --name iotgateway \
  --env-file ./gateway.private.env \
  --mount 'type=volume,source=iotgateway-data,target=/var/lib/IoT Gateway' \
  --sysctl net.ipv4.ip_unprivileged_port_start=0 \
  -p 8080:80 -p 8443:443 \
  iotgateway:local
```

The sysctl permits the non-root process to bind its configured HTTP/HTTPS ports.
Port 8443 is useful when HTTPS is enabled in gateway configuration. Publish any
additional gateway protocol ports explicitly as needed.

New empty Docker volumes receive the image's initial configuration and content.
Existing volumes retain their data; the gateway handles content updates using
its manifests. Bind mounts hide image contents and must be writable by UID 1654.
Before switching an existing deployment to this non-root image, stop the old
container and ensure its data volume is writable by UID/GID 1654:1654. This image
does not recursively change existing volume ownership at startup.

XMPP protocol logging defaults to `false`; set `GATEWAY_XMPP_LOG=true` to enable
it for diagnostics. New installations store backup keys in `/var/lib/IoT Gateway/Keys`
and backups in `/var/lib/IoT Gateway/Backup`. Both are persisted in the data volume;
use a separately protected mount for the key directory when independent storage
is required. Existing backup keys are not moved automatically; retain their old
location or migrate them before changing an existing deployment's configuration.

## Include a reverse proxy and WAF policy

The `examples/proxy-waf/` directory contains a derived Dockerfile, a complete
`Gateway.config`, and a small `WAF.xml` policy. Both XML files were validated
against the schemas in the sibling gateway checkout. `Gateway.config` proxies
`/DeepFace` and its subpaths to `192.168.100.10:5000`. Edit that `ProxyResource`
if the upstream host, port, or local path changes. The WAF matches the resolved
resource name `/DeepFace`; update it too if you rename the proxy resource.
`remoteDomain` takes a host name, without a URL scheme. `encrypted` controls TLS
to the upstream; the gateway's public HTTPS certificate is configured separately.

Build from this repository after building `iotgateway:local`:

```sh
docker build -t iotgateway:proxy ./examples/proxy-waf
```

Use `iotgateway:proxy` in your run command and pass `--env-file ./IoTGateway.env`.
Set this entry in your private environment file (example addresses):

```dotenv
CONSUMER_IP=192.168.100.30,192.168.100.32/28
```

`CONSUMER_IP` accepts comma-separated IPv4/IPv6 addresses and CIDR ranges.
Only listed clients can access `/DeepFace` and its subpaths. An unset, empty,
or entirely invalid list denies DeepFace access. Invalid entries are ignored.
All other HTTP endpoints, including login, setup, admin pages and supporting
assets, are accessible from any IP subject to normal gateway authentication
and the explicit WAF path blocks below. There is no office IP allowlist.

These are HTTP WAF restrictions; they do not restrict the other published
protocol ports or access directly to the upstream DeepFace server. Rules use
the connection's remote IP, not client-supplied `X-Forwarded-For` headers. If
another proxy or NAT is in front, verify which source IP the gateway actually
sees before populating the list. Gateway authentication still applies.

If the upstream is another container,
connect both containers to the same user-defined Docker network and use that
container's network name as `remoteDomain`. `localhost` inside the gateway
container refers to the gateway container itself.

The derived image seeds `/var/lib/IoT Gateway/Gateway.config` and
`/var/lib/IoT Gateway/WAF.xml`. New empty data volumes receive these files.
Existing data volumes retain their configuration: back up and update those two
files in the existing volume, then restart the gateway to load proxy changes.
Do not remove the data volume to apply configuration updates. An existing volume
on `/opt/IoTGateway` also retains its previous application files and configuration.

The policy reads the environment variable directly; no XML templating or
application code changes are needed. After changing the list, recreate the
container with the updated environment file. A restart retains its existing
environment. When first applying this policy to an existing data volume, back up
the current WAF file, then copy the new policy into the container before
recreating it with the same volumes:

```sh
docker cp examples/proxy-waf/WAF.xml 'iotgateway:/var/lib/IoT Gateway/WAF.xml'
```

The WAF also blocks `/__waf_test__` and common `.git` and `.env` paths. These rules
are an IP access policy with example path blocks, rather than a comprehensive
attack rule set. After startup:

```sh
curl -i http://YOUR_GATEWAY/__waf_test__
curl -i http://YOUR_GATEWAY/DeepFace/
curl -i http://YOUR_GATEWAY/Login.md
docker logs iotgateway
```

The first request should return 403. The second passes the WAF only from a
consumer IP; other clients receive 403. The third passes the WAF from any IP.
The upstream and gateway authentication can still return
their own status codes. Check logs for
`Web Application Firewall configuration loaded.` and any configuration errors.

To run the policy integration checks using the gateway's published DLLs:

```sh
dotnet run --project tests/WafPolicy/WafPolicy.csproj -c Release
```

These checks exercise DeepFace allow/deny behavior, unrestricted admin IP access, IPv4/IPv6 and CIDRs,
missing/invalid lists, subpaths, and spoofed forwarding headers. The test harness
is not included in the Docker image.
