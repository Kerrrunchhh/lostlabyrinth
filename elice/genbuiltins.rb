# Copyright 2006-2010 Richard Braakman <eligo@clueonic.net>
# See the COPYING file for details.

require 'yaml'

if ARGV.size < 1
  puts "Usage: #{$0} builtins.yaml"
  exit 2
end

fragments = {}
c_funcs = {}
headers = {}

defs = YAML.load(ARGF)
defs.each do |d|
  if d.has_key? "fragment"
    name = d["fragment"].downcase.to_sym
    d.delete "fragment"
    d["fragments"] = (d["fragments"].map { |f| f.downcase.to_sym }) if d.has_key? "fragments"
    d["includes"] = [] if d["includes"].nil?
    d["includes"] = [d["includes"]] if d["includes"].is_a? String
    fragments[name] = d
  elsif d.has_key? "name"
    name = d["name"].downcase.to_sym
    d.delete("name")
    d["params"] = [] if d["params"].nil?
    d["params"].map! { |p| p.downcase.to_sym }
    d["defaults"] = [] if d["defaults"].nil?
    d["defaults"].map! { |df| df.to_i }
    d["code"] = (d["code"].chomp + "\n") if d["code"]
    d["rtype"] = d["return"].downcase.to_sym if d.has_key? "return"
    d["fragments"] = (d["fragments"].map { |f| f.downcase.to_sym }) if d.has_key? "fragments"
    d["includes"] = [] if d["includes"].nil?
    d["includes"] = [d["includes"]] if d["includes"].is_a? String
    c_funcs[name] = d
  elsif d.has_key? "header"
    name = d["header"]
    d.delete "header"
    headers[name] = d
  end
end

puts "# Copyright 2006-2010 Richard Braakman <eligo@clueonic.net>"
puts "# See the COPYING file for details."

print "FRAGMENTS = "
puts fragments.inspect

print "BF = "
puts c_funcs.inspect

print "HEADERINFO = "
puts headers.inspect

fragnames = c_funcs.values.map{ |cf| cf["fragments"] }
fragnames += fragments.values.map{ |f| f["fragments"] }
fragnames = fragnames.compact.flatten
fragnames.each do |name|
  if !fragments[name]
    $stderr.puts "Unknown fragment #{name}"
    exit(1)
  end
end
