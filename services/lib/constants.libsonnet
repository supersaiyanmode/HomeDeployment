// Shared constants across service definitions and mixins.
local Network = import 'network.libsonnet';

{
  domain_base: 'home.base',
  external_network: Network {
    name:: 'proxy',
    is_external:: true,
  },
}
