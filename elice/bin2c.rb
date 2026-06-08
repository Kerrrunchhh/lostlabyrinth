#! /usr/bin/ruby
# Copyright 2009 Richard Braakman <eligo@clueonic.net>
# See the COPYING file for details.

$license = nil
$name = nil

while !ARGV.empty?
  arg = ARGV.shift
  case arg
  when "--"
    break
  when "--license"
    $license = File.read(ARGV.shift)
  when "--name"
    $name = ARGV.shift
  when /^-/
    $stderr.print "Unknown option #{arg}\n"
    exit 2
  else
    ARGV.unshift(arg)
    break
  end
end

if $license
  print $license
  print "\n"
end

print "static const char #{$name}[] = {\n" if $name

bytecount = 0;
ARGF.each_byte { |b|
  if bytecount == 0
    print b
  elsif bytecount % 16 == 0
    print ",\n#{b}"
  else
    print ",#{b}"
  end
  bytecount += 1
}
print "\n"
print "};\n" if $name
