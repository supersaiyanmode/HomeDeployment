local eagle = import 'hosts/eagle.libsonnet';
local nighthawk = import 'hosts/nighthawk.libsonnet';
local utils = import 'lib/utils.libsonnet';
local technitium = import 'services/technitium.libsonnet';

local deployments = {
  nighthawk: [
    technitium(nighthawk),
  ],
  eagle: [
    technitium(eagle),
  ],
};

local keys = [
  kv.key + '/' + stack.name + '/docker-compose.yml'
  for kv in utils.objectKeysValues(deployments)
  for stack in kv.value
];

assert std.length(keys) == std.length(utils.sortedUnique(keys)) :
       'Duplicate host/stack deployment output path';

{
  [kv.key + '/' + stack.name + '/docker-compose.yml']:
    std.manifestYamlDoc(stack, indent_array_in_object=true, quote_keys=false) + '\n'
  for kv in utils.objectKeysValues(deployments)
  for stack in kv.value
}
