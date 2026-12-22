// Shared constants across service definitions and mixins.
local Network = import 'network.libsonnet';

{
  domain_base: 'home.base',
  subnet: '192.168.86.0/24',
  volume_prefix: '/docker',
  external_network: Network {
    name:: 'proxy',
    is_external:: true,
  },
}
