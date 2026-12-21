// Network definition for DockerService and Stack.
{
  name:: error 'Network: name is required',
  is_external:: false,
  external: self.is_external,
}
