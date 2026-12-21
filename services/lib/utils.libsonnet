// Shared Jsonnet helper utilities for Docker Compose rendering.
{
  // Backport of std.objectKeysValues for Jsonnet 0.18 compatibility.
  objectKeysValues(obj):
    assert std.isObject(obj) : 'objectKeysValues requires an object';
    [{ key: k, value: obj[k] } for k in std.objectFields(obj)],

  // Convert an object of { key: value } into a sorted list of "<key><joiner><value>" strings.
  joinKeyValue(obj, joiner='='):
    assert std.isObject(obj) : 'joinKeyValue requires an object';
    assert std.isString(joiner) : 'joinKeyValue joiner must be a string';
    [kv.key + joiner + std.toString(kv.value) for kv in self.objectKeysValues(obj)],

  // Sort an array and remove duplicate elements.
  sortedUnique(arr):
    assert std.isArray(arr) : 'sortedUnique requires an array';
    std.uniq(std.sort(arr)),
}
