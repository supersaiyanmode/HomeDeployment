// Format a mount entry (string container path or { container_location, host_location, read?, write? })
// into Docker Compose `host:container[:ro]` syntax.
local constants = import 'constants.libsonnet';

local transformMountPath(path) =
  local replaced = std.strReplace(path, '/', '-');
  if std.startsWith(replaced, '-') then std.substr(replaced, 1, std.length(replaced) - 1)
  else replaced;

function(svc, mount)
  local vol =
    if std.isString(mount) then
      assert std.length(mount) > 0 : 'formatVolume string mount path cannot be empty';
      {
        container_location: mount,
        host_location: constants.volume_prefix + '/' + svc.container_name + '/' + transformMountPath(mount),
        read: true,
        write: true,
      }
    else mount;
  assert std.isObject(vol) : 'formatVolume requires a string or volume object';
  assert std.objectHas(vol, 'container_location') && std.objectHas(vol, 'host_location') :
         'formatVolume requires container_location and host_location';
  local canRead = if std.objectHas(vol, 'read') then vol.read else true;
  local canWrite = if std.objectHas(vol, 'write') then vol.write else true;
  assert canRead || canWrite : 'Volume must allow at least read or write';
  assert canRead : 'Docker bind mounts do not support write-only (read=false, write=true)';
  vol.host_location + ':' + vol.container_location + (if !canWrite then ':ro' else '')
