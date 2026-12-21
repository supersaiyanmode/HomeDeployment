local eagle = import 'hosts/eagle.libsonnet';
local nighthawk = import 'hosts/nighthawk.libsonnet';
local technitium = import 'services/technitium.libsonnet';

{
  nighthawk: [
    technitium(nighthawk),
  ],
  eagle: [
    technitium(eagle),
  ],
}
