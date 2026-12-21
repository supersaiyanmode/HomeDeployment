// Renders a list of DockerService definitions (`containers::`) into a top-level
// Docker Compose YAML object (`services`, `networks`, `volumes`).
local utils = import 'utils.libsonnet';

{
  local stack = self,

  // List of DockerService objects
  containers:: error 'Stack: containers list is required',
  name:
    if std.length(stack.containers) == 1 then stack.containers[0].container_name
    else error 'Stack: name is required for multi-container stacks',
  extra_volumes:: {},

  local allNetworks = {
    [n.name]: n
    for n in std.flattenArrays([c.configured_networks for c in stack.containers])
  },

  local containerNames = [c.container_name for c in stack.containers],
  local stackTraefikApiNames = std.flattenArrays([
    [
      a.name
      for a in c.apis
      if std.member(['http', 'https'], a.protocol)
    ]
    for c in stack.containers
  ]),

  // --- Rendered top-level docker-compose.yml ---
  services:
    assert std.length(containerNames) == std.length(utils.sortedUnique(containerNames)) :
           'Stack: duplicate container_name found across containers';
    assert std.length(stackTraefikApiNames) == std.length(utils.sortedUnique(stackTraefikApiNames)) :
           'Stack: duplicate Traefik API names found across containers';
    {
      [c.container_name]: std.prune(c)
      for c in stack.containers
    },
  [if std.length(allNetworks) > 0 then 'networks']: allNetworks,
  [if std.length(stack.extra_volumes) > 0 then 'volumes']: stack.extra_volumes,
}
