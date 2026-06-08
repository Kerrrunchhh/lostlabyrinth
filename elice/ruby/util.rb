# Copyright 2006-2008 Richard Braakman <eligo@clueonic.net>
# See the COPYING file for details.

class Hash

  def sorted_symbols
    self.keys.map{ |s| s.to_s }.sort.map{ |s| s.to_sym }
  end

end

class Set

  def sorted_symbols
    self.map{ |s| s.to_s }.sort.map{ |s| s.to_sym }
  end

end

class Array

  def delete_after(obj = nil)
    length.times do |i|
      if (block_given? && yield(self[i])) || self[i] == obj
        result = self[i+1..-1]
        self[i+1..-1] = nil
        return result
      end
    end
    return nil
  end

end

def with_tempfile(suffix, &block)
  require 'fcntl'
  dir = Pathname.new(ENV['TMPDIR'] || '/tmp')
  charset = "ABCDEFGHIJKLMNOPQRZTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
  flags = Fcntl::O_RDWR | Fcntl::O_CREAT | Fcntl::O_EXCL
  10.times do |i|
    letters = Array.new(8) { charset[rand(charset.length), 1] }
    pathname = dir + ("el" + letters.join + "." + suffix)

    begin
      fd = IO.sysopen(pathname.to_s, flags, 0600)
    rescue Errno::EEXIST
      dir = Pathname.new("/tmp") if i >= 5
      continue
    end

    begin
      # The block expects to be able to do file.path on its argument
      # IO doesn't remember the path, so reopen it as a File.
      # There's no race condition here because the file already exists
      # and nobody else can write to it.
      IO.open(fd).close
      retval = pathname.open("w+", &block)
    ensure
      begin
        pathname.unlink
      rescue
      end
    end

    return retval
  end
  raise IOError, "could not create temporary file"
end

def show_cmdline(cmdline)
  cmdline = cmdline.map do |word|
    if word.match(/^[a-zA-Z.\/+\-_0-9]+$/)
      word
    else
      word.inspect
    end
  end
  cmdline.join(" ")
end

def get_pointer_size
  # Some PureBasic code relies on evaluating SizeOf at compile time,
  # for example in CompilerIf. This is a problem for elice, which
  # goes through a C++ compiler and tries to generate platform-independent
  # code for that. Most of the types used are fixed size, but elice
  # doesn't know how wide pointers are going to be.
  # In theory it would be possible to translate the size-dependent
  # statements to C preprocessor directives, but this would be a
  # radical change in elice's design. So instead, sacrifice platform
  # independence and interrogate the compiler about its pointer size.
  return $opts.pointersize if $opts.pointersize
  psize = IO.popen("echo | g++ -E -dM -") do |pipe|
    pipe.each_line do |line|
      if line.include?("SIZEOF_POINTER") && line =~ /(\d+)$/
        break $&.to_i
      else
        nil
      end
    end
  end
  $opts.pointersize = psize if psize == 4 || psize == 8
  return $opts.pointersize
end
