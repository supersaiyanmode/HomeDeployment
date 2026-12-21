// HTTP API definition extending API (automatically exposed via Traefik).
local API = import 'api.libsonnet';

API {
  protocol:: 'http',
  is_secure:: true,
}
