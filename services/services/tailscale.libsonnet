local constants = import '../lib/constants.libsonnet';
local DockerService = import '../lib/docker_service.libsonnet';
local Stack = import '../lib/stack.libsonnet';

function(host) Stack {
  containers:: [
    DockerService {
      host:: host,
      image: 'tailscale/tailscale:latest',
      container_name: 'tailscale',
      network_mode: 'bridge',
      devices+: ['/dev/net/tun:/dev/net/tun'],
      capabilities+: ['NET_ADMIN'],
      mounts+: ['/tailscale-config'],
      environment+: {
        TS_STATE_DIR: '/tailscale-config',
        TS_ACCEPT_DNS: 'true',
        TS_AUTHKEY: '${TAILSCALE_AUTH_KEY}',
        TS_HOSTNAME: constants.domain_base,
        TS_ROUTES: constants.subnet,
        TS_EXTRA_ARGS: '--advertise-exit-node',
      },
    },
  ],
}
