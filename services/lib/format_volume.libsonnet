// Format a volume object { container_location, host_location, read?, write? }
// into Docker Compose `host:container[:ro]` syntax.
function(vol)
  assert std.isObject(vol) : 'formatVolume requires a volume object';
  assert std.objectHas(vol, 'container_location') && std.objectHas(vol, 'host_location') :
         'formatVolume requires container_location and host_location';
  local canRead = if std.objectHas(vol, 'read') then vol.read else true;
  local canWrite = if std.objectHas(vol, 'write') then vol.write else true;
  assert canRead || canWrite : 'Volume must allow at least read or write';
  assert canRead : 'Docker bind mounts do not support write-only (read=false, write=true)';
  vol.host_location + ':' + vol.container_location + (if !canWrite then ':ro' else '')
