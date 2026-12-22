local constants = import '../lib/constants.libsonnet';
local DockerService = import '../lib/docker_service.libsonnet';
local Stack = import '../lib/stack.libsonnet';

function(host) Stack {
  containers:: [
    DockerService {
      host:: host,
      image: 'ghcr.io/finsys/hawser:latest',
      container_name: 'hawser-agent',
      mounts+: [
        {
          container_location: '/var/run/docker.sock',
          host_location: '/var/run/docker.sock',
          read: true,
          write: true,
        },
        {
          container_location: '/etc/hosts',
          host_location: '/etc/hosts',
          read: true,
          write: false,
        },
      ],
      environment+: {
        DOCKHAND_SERVER_URL: 'wss://dockhand.' + constants.domain_base + '/api/hawser/connect',
        TOKEN: '${HAWSER_JOIN_TOKEN}',
        AGENT_NAME: host.hostname,
        AGENT_ID: host.hostname + '-hawser',
        TLS_SKIP_VERIFY: 'true',
      },
    },
  ],
}
