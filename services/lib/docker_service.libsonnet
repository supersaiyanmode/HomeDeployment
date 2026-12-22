// Base DockerService prototype.
// Evaluates directly to a Compose service definition; Stack applies `std.prune`
// to omit unset (`null`) and empty (`[]` / `{}`) fields.
local formatVolume = import 'format_volume.libsonnet';
local traefik = import 'traefik.libsonnet';
local utils = import 'utils.libsonnet';

{
  local svc = self,

  // --- Hidden DSL inputs (for inheritance/mixins; excluded from YAML) ---
  host:: null,
  // List of API / HttpApi definitions
  apis:: [],
  // List of Network definitions
  configured_networks:: [],
  // List of container path strings or { container_location, host_location, read?: bool, write?: bool }
  mounts:: [],
  capabilities:: [],
  restart_mode:: 'unless-stopped',
  // Map of key -> value, merged after Traefik labels and formatted to Compose `labels`
  metadata:: {},

  local portMappings = utils.joinKeyValue(
    {
      [std.toString(api.port_mapping.host_port)]: api.port_mapping.container_port
      for api in svc.apis
    },
    ':',
  ),

  // --- Compose service fields ---
  image: error 'DockerService: image is required',
  container_name: error 'DockerService: container_name is required',
  hostname: svc.container_name,
  restart: svc.restart_mode,
  network_mode: null,
  networks:
    assert svc.network_mode != 'host' || std.length(svc.configured_networks) == 0 :
           'DockerService: cannot specify configured_networks when network_mode=host on ' + svc.container_name;
    utils.sortedUnique([n.name for n in svc.configured_networks]),
  ports:
    if svc.network_mode == 'host' && std.length(portMappings) >= 0 then null
    else portMappings,
  environment: {},
  volumes: [formatVolume(svc, mount) for mount in svc.mounts],
  cap_add: svc.capabilities,
  labels: utils.joinKeyValue(traefik(svc.apis, svc, svc.host) + svc.metadata),
}
