// Base API endpoint definition for DockerService `apis`.
local constants = import 'constants.libsonnet';

{
  local api = self,

  name:: error 'API: name is required',
  port:: error 'API: port is required',
  host_port:: api.port,
  protocol:: error 'API: protocol must be one of tcp, udp, http, https',
  public_endpoint:: api.name + '.' + constants.domain_base,

  local allowedProtocols = ['tcp', 'udp', 'http', 'https'],

  port_mapping::
    assert std.member(allowedProtocols, api.protocol) :
           'API: protocol must be one of tcp, udp, http, https (got ' + std.toString(api.protocol) + ')';
    {
      container_port: api.port,
      host_port: api.host_port,
    },
}
