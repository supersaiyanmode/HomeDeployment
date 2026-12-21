local DockerService = import '../lib/docker_service.libsonnet';
local HttpApi = import '../lib/http_api.libsonnet';
local Stack = import '../lib/stack.libsonnet';

function(host) Stack {
  containers:: [
    DockerService {
      local svc = self,

      host:: host,
      image: 'technitium/dns-server:latest',
      container_name: 'technitium',
      network_mode: 'host',
      capabilities+: ['NET_ADMIN'],
      apis+: [
        HttpApi {
          name:: 'dns',
          port:: 5380,
        },
      ],
      mounts+: [
        {
          container_location: '/etc/dns',
          host_location: '/docker/technitium/config',
          read: true,
          write: true,
        },
      ],
      environment+: {
        TZ: 'Asia/Kolkata',
        DNS_SERVER_DOMAIN: svc.apis[0].public_endpoint,
        DNS_SERVER_ADMIN_PASSWORD: '${TECHNITIUM_ADMIN_PASSWORD}',
        DNS_SERVER_PREFER_IPV6: 'true',
        DNS_SERVER_ENABLE_BLOCKING: 'true',
        DNS_SERVER_FORWARDERS: '8.8.8.8,8.8.4.4',
        DNS_SERVER_WEB_SERVICE_HTTP_PORT: std.toString(svc.apis[0].port),
        DNS_SERVER_LOG_USING_LOCAL_TIME: 'true',
      },
    },
  ],
}
