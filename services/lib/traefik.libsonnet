// Computes a map of Traefik labels for a list of APIs belonging to `svc` on `host`.
// Automatically exposes all HTTP/HTTPS APIs.
local utils = import 'utils.libsonnet';

function(apis, svc, host)
  local apiNames = [api.name for api in apis];
  assert std.length(apiNames) == std.length(utils.sortedUnique(apiNames)) :
         'Traefik: duplicate API names found on ' + svc.container_name;
  local traefikApis = std.filter(
    function(api) std.member(['http', 'https'], api.protocol),
    apis,
  );
  local isHostNetwork = svc.network_mode == 'host';

  local labelsForApi(api) =
    assert api.port != null : 'Traefik requires `port` to be set for ' + api.name;
    assert !isHostNetwork || (host != null && std.objectHas(host, 'hostname') && host.hostname != null) :
           'Traefik requires `host.hostname` when network_mode=host for ' + svc.container_name;
    {
      ['traefik.http.routers.' + api.name + '.rule']:
        'Host(`' + api.public_endpoint + '`)',
      ['traefik.http.routers.' + api.name + '.entrypoints']:
        if api.is_secure then 'websecure' else 'web',
      ['traefik.http.routers.' + api.name + '.tls']:
        if api.is_secure then 'true' else 'false',
    } + (
      if isHostNetwork then {
        ['traefik.http.services.' + api.name + '.loadbalancer.server.url']:
          'http://' + host.hostname + ':' + std.toString(api.port),
      } else {
        ['traefik.http.services.' + api.name + '.loadbalancer.server.port']:
          std.toString(api.port),
      }
    );

  if std.length(traefikApis) == 0 then {}
  else std.foldl(
    function(acc, api) acc + labelsForApi(api),
    traefikApis,
    { 'traefik.enable': 'true' },
  )
