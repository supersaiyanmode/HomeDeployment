local eagle = import 'hosts/eagle.libsonnet';
local nighthawk = import 'hosts/nighthawk.libsonnet';
local utils = import 'lib/utils.libsonnet';
local tailscale = import 'services/tailscale.libsonnet';
local technitium = import 'services/technitium.libsonnet';

local deployments = {
  nighthawk: [
    technitium(nighthawk, 0),
  ],
  eagle: [
    technitium(eagle, 1),
    tailscale(eagle),
  ],
};

local keys = [
  kv.key + '/' + stack.name + '/docker-compose.yml'
  for kv in utils.objectKeysValues(deployments)
  for stack in kv.value
];

assert std.length(keys) == std.length(utils.sortedUnique(keys)) :
       'Duplicate host/stack deployment output path';

local cleanStack(s) = {
  [k]: s[k]
  for k in std.objectFields(s)
  if s[k] != null && s[k] != {}
};

{
  [kv.key + '/' + stack.name + '/docker-compose.yml']:
    std.manifestYamlDoc(cleanStack(stack), indent_array_in_object=true, quote_keys=false) + '\n'
  for kv in utils.objectKeysValues(deployments)
  for stack in kv.value
}
