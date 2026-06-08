# Copyright 2010 Richard Braakman <eligo@clueonic.net>
# See the COPYING file for details.

class LibraryModule
  attr_accessor :name, :path

  def initialize(name, path)
    @name = name
    @path = path
  end

  def interface_path
    @path + "interface.pb"
  end

  def <=>(y)
    self.name.to_s <=> y.name.to_s
  end
  
end

class BuiltinModule < LibraryModule
  undef_method :interface_path

end

$modules = Hash.new

def register_module(mod)
  return false if $modules.has_key? mod.name
  $modules[mod.name] = mod
  return true
end

def register_builtins(modname, path)
  $builtin = BuiltinModule.new(modname, path)
  register_module($builtin)
end
