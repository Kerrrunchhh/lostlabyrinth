# Copyright 2008-2010 Richard Braakman <eligo@clueonic.net>
# See the COPYING file for details.

class Scope
  def warn_singleref_vars
  end
end

class Program

  def warn_procedure_return
    self.proclist.each do |proc|
      if proc.value_used? && !proc.always_returns_value?
        $stderr.puts("warning: procedure #{proc.name} might exit without ProcedureReturn")
      end
    end
  end

  def warn_singleref_vars
    @vars.each_value do |v|
      # Do not warn for shared variables, because that single use will be
      # in the procedure that declares it Shared, so warn about it there
      if !v.confirmed? && v.alloc != :shared
        $stderr.puts("warning: #{v.alloc} variable #{v.name} referenced only once")
      end
    end
    self.proclist.each { |proc| proc.warn_singleref_vars }
  end

end

class Procedure

  def always_returns_value?
    return code_always_returns_value(@code)
  end

  def code_always_returns_value(code)
    return false if code.empty?
    case code.last[0]
    when :return, :goto, :end
      return true
    # If and Select: check all branches
    when :if
      return (code_always_returns_value(code.last[2]) &&
              code_always_returns_value(code.last[3]))
    when :select
      has_default = false
      code.last[2..-1].each do |branch|
        if branch[0] == :default
          has_default = true
          return false unless code_always_returns_value(branch[1..-1])
        else
          return false unless code_always_returns_value(branch[2..-1])
        end
        return false unless has_default
        return true
      end
    # Loops: infinite loops either don't return or use ProcedureReturn
    when :while
      return code.last[1].constant? && code.last[1] == 0
    when :repeat
      return code.last[1].constant? && code.last[1] != 0

    else
      return false
    end
  end

  def warn_singleref_vars
    @vars.each_value do |v|
      # do not warn for :param, because a single-use :param is really
      # an unused parameter and that is a different warning
      # do not warn for :global because Program has already done that
      if !v.confirmed? && v.alloc != :global && v.alloc != :param
        $stderr.puts("warning: #{v.alloc} variable #{v.name} referenced only once in #{name}")
      end
    end
  end

end
