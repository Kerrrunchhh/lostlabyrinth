# Copyright 2006-2010 Richard Braakman <eligo@clueonic.net>
# See the COPYING file for details.

class Symbol

  def c_type
    case self
    when :b then "int8_t"
    when :c, :a then "uint8_t"
    when :w then "int16_t"
    when :u then "uint16_t"
    when :l then "int32_t"
    when :i then "intptr_t"
    when :q then "int64_t"
    when :f then "float"
    when :d then "double"
    when :s then "std::string"
    else "struct st_#{self}"
    end
  end

  alias_method :c_param_type, :c_type

  def c_initializer
    return "0" if integer_type? self
    return "0.0" if float_type? self
    return '""' if self == :s
    return "st_#{self}()"
  end

  def c_id(prefix)
    s = self.to_s
    if s.chomp! '$'
      prefix += "s"
    end
    if s[0..0] == '*'
      prefix += "p"
      s = s[1...s.length]
    end
    return "#{prefix}_#{s}"
  end

end

class NilClass

  def c_type
    return "void"
  end

end

class ListType

  def c_type
    return "LinkedList" if @basetype.nil?
    return "TypedList<#{@basetype.c_type}>"
  end

  def c_param_type
    return "#{c_type}&"
  end

end

class PointerType

  # Pointers are always represented as char *, because pointer
  # addition is defined in terms of bytes and in any case the
  # source laguage plays fast and loose with pointer types.
  # They are cast to the appropriate type when dereferenced.
  def c_type
    "char *"
  end

  alias_method :c_param_type, :c_type

  def c_initializer
    "0"
  end

end

def c_constructor?(type)
  return !numeric_type?(type) && !type.is_a?(PointerType)
end

# Some builtin procedures have special names that need to be in a 
# different namespace from normal procedures. This is handled by
# putting a prefix and a $ in their names. Decode that here.
# It's not handled by the Procedure class because ProcedureCall
# only has the procedure's name, not its object.
def procedure_name(name)
  name = name.to_s
  if name.include? "$"
    prefix, name = name.split "$"
    return "p#{prefix}_#{name}"
  else
    return "p_#{name}"
  end
end

# Operator priorities, used by c_expr to decide whether parentheses are needed.
P_Low = 0         # caller is at statement or parenthized level
P_Assign = 1      # assigning operator
P_Logical = 2     # logical operator || or &&
P_Bitwise = 3      # binary operator | or & or ^
P_Comp = 4        # comparison (==, !=, < etc)
P_Add = 5         # additive operator (+ -)
P_Mul = 6         # multiplicative operator (* / %)
P_Prefix = 7      # unary prefix operators (- ! *) including typecast
P_Postfix = 8     # unary postfix operators (. -> [])

class ExprNode

  def c_expr(prio, op); "(#{c_expr_bare})"; end

  # Called to remove redundant casts from expressions
  def implicit_c_cast(type); self; end

end

class Integer

  def c_expr(prio, op); self.to_s; end
  def implicit_c_cast(type); self; end

end

class String

  def c_expr(prio, op); self.inspect; end
  def implicit_c_cast(type); self; end

end

class Float

  def c_expr(prio, op); self.to_s; end
  def implicit_c_cast(type); self; end

end

class BasicVar

  def c_name
    case @alloc
    when :global, :shared then @name.c_id("g")
    when :param, :local, :static then @name.c_id("v")
    end
  end

  def c_def
    return "#{@type.c_type} #{c_name}"
  end

  def c_expr(prio, op)
    c_name
  end

end

class VarAddress

  def c_expr_bare
    if @var.type == :s
      return "(char *) #{@var.c_name}.data()"
    else
      return "(char *) &#{@var.c_name}"
    end
  end

  def c_expr(prio, op)
    return c_expr_bare if prio <= P_Prefix
    super
  end

end

class SizeOf

  def c_expr_bare
    "(int32_t) sizeof(st_#{@name})"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio <= P_Prefix
    super
  end

end

class OffsetOf

  def c_expr(prio, op)
    "OFFSETOF(st_#{@name}, #{@field.c_name})"
  end

end

class LinkedList

  def c_name
    @name.c_id("ll")
  end

  def c_def
    return "#{@type.c_type} #{c_name}"
  end

  def c_expr(prio, op)
    c_name
  end

end

class ListCurrent

  def c_expr(prio, op)
    "LIST_CURRENT(#{@list.c_name},#{@type.c_type})"
  end

end

class ListAddress

  def c_expr_bare
    "(char *) (#{@list.c_name}.current ? #{@list.c_name}.current + 1 : 0)"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio <= P_Prefix
    super
  end

end

class Truncate

  def implicit_c_cast(type)
    return @expr if type == @type && !@expr.expr_type.is_a?(PointerType)
    self
  end

  def c_expr_bare
    "(#{@type.c_type}) #{@expr.c_expr P_Prefix, :cast}"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio <= P_Prefix
    super
  end
end

class FieldRef

  def c_expr(prio, op)
    if @base.expr_type.is_a? PointerType
      sep = "->"
      type = @base.expr_type.basetype.c_type
      base = "((#{type} *) #{@base.c_expr P_Prefix, :cast})"
    else
      sep = "."
      base = @base.c_expr P_Postfix, :"."
    end
    field = "#{base}#{sep}#{@field.c_name}"
    return "#{field}[#{@index.implicit_c_cast(:l).c_expr P_Low, nil}]" if @index
    return field
  end

end

class ArrayIndex

  def c_expr(prio, op)
    i = @indices.map { |i| i.implicit_c_cast(:l).c_expr P_Low, nil }.join(", ")
    return "#{@name.c_id("a")}(\"#{@location}\", #{i})"
  end

end

class ProcedureCall

  def c_expr(prio, op)
    # TODO: implicit_c_cast based on parameter type
    args = @args.map { |a| a.c_expr P_Low, nil }.join(", ")
    "#{procedure_name(@name)}(#{args})"
  end

end

class TruthValue

  def implicit_c_cast(type)
    return @expr if type == Truth
    self
  end

  def c_expr_bare
    "#{@expr.c_expr P_Comp, :"!="} != 0"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio < P_Comp
    super
  end

end

class LogicalNot

  def c_expr_bare
    "!#{@expr.implicit_c_cast(Truth).c_expr P_Prefix, :"!"}"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio <= P_Prefix
    super
  end

end

class LogicalAnd

  def c_expr_bare
    cx = @x.implicit_c_cast(Truth).c_expr P_Logical, :and
    cy = @y.implicit_c_cast(Truth).c_expr P_Logical, :and
    "#{cx} && #{cy}"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio < P_Logical || op == :and
    super
  end

end

class LogicalOr

  def c_expr_bare
    cx = @x.implicit_c_cast(Truth).c_expr P_Logical, :or
    cy = @y.implicit_c_cast(Truth).c_expr P_Logical, :or
    "#{cx} || #{cy}"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio < P_Logical || op == :or
    super
  end

end

class BinaryOp

  def c_op
    case @op
    when :"!" then :"^"
    else @op
    end
  end

  def c_prio
    case @op
    when :"+", :"-" then P_Add
    when :"*", :"/", :"%" then P_Mul
    when :"&", :"|", :"^" then P_Bitwise
    end
  end

  def c_expr(prio, op)
    if @optype && @optype != :l && @optype != @x.expr_type && @optype != @y.expr_type
      cast = @optype.c_type
      cx = @x.c_expr P_Prefix, :cast
      cy = @y.c_expr c_prio, c_op
      "((#{cast}) #{cx} #{c_op} #{cy})"
    else
      cx = @x.c_expr c_prio, c_op
      cy = @y.c_expr c_prio, c_op
      return "(#{cx} #{c_op} #{cy})"
    end
  end

end

class Concat

  def c_expr_bare
    cx = @x.c_expr P_Add, :"+"
    cy = @y.c_expr P_Add, :"+"
    "#{cx} + #{cy}"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio < P_Add || op == :"+"
    super
  end

end

class PointerMod

  def c_expr_bare
    cx = @x.c_expr P_Add, @op
    cy = @y.c_expr P_Add, @op
    "#{cx} #{@op} #{cy}"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio < P_Add
    super
  end

end

class PointerDiff

  def c_expr_bare
    cx = @x.c_expr P_Add, :"-"
    cy = @y.c_expr P_Add, :"-"
    "#{cx} - #{cy}"
  end

  def c_expr(prio, op)
    return c_expr_bare if prio < P_Add
    super
  end

end

class Comparison

  def c_op
    case @op
    when :"=" then :"=="
    when :"<>" then :"!="
    else @op
    end
  end

  def c_expr_bare
    if @optype && @optype != :l && @optype != @x.expr_type && @optype != @y.expr_type
      cast = @optype.c_type
      cx = @x.c_expr P_Prefix, :cast
      cy = @y.c_expr P_Comp, c_op
      "(#{cast}) #{cx} #{c_op} #{cy}"
    else
      cx = @x.c_expr P_Comp, c_op
      cy = @y.c_expr P_Comp, c_op
      return "#{cx} #{c_op} #{cy}"
    end
  end

  def c_expr(prio, op)
    # Excluding bitwise ops is not strictly needed but is good style
    return c_expr_bare if prio < P_Comp && prio != P_Bitwise
    super
  end

end

# This is either the field list of a structure type, in which case
# Program.c_structure handles it from outside, or it is the field list
# of an internal StructureUnion. Emit StructureUnion as an anonymous union.
class StructureFields
  attr_reader :byorder

  # c_structure calls this to get a field name to initialize.
  # Not sure what to do with a union. Settle for initializing the first field.
  def c_name
    @byorder[0].c_name
  end

  def c_def(indent = "\t")
    body = @byorder.map { |f| f.c_def(indent + "\t") + ";\n#{indent}\t" }
    return "union {\n#{indent}\t#{body}}"
  end

end

class FieldSpec

  def c_name
    @name.c_id("f")
  end

  def c_def(indent = nil)  # indent arg for symmetry with StructureFields
    if @size
      return "#{@type.c_type} #{c_name}[#{@size}]"
    else
      return "#{@type.c_type} #{c_name}"
    end
  end

end

def c_statement(stmt, scope, indent, context)
  # "context" is a stack of containing statements. Each element is
  # a list of the statement's symbol, followed by a slot for a
  # label at the end of the statement (which is nil until assigned).
  # This stack is needed to support the Break statement, which is
  # why only loops use it so far. Oh, and Select statements that
  # are encoded as "switch", because that interferes with C-level break
  # statements.
  case stmt[0]
  when :dim   # array sizing, [:dim, arrayname, sizes...]
    name = stmt[1].c_id("a")
    sizes = stmt[2...stmt.size].map { |sz| sz.implicit_c_cast(:l).c_expr P_Low, nil }.join(", ")
    return "#{indent}#{name}.dim(\"#{stmt[1]}\", #{sizes});\n"
  when :"="   # assignment,   [:"=", lvalue, expr]
    lvalue = stmt[1].c_expr P_Assign, :"="
    expr = stmt[2].implicit_c_cast(stmt[1].expr_type).c_expr P_Assign, :"="
    return "#{indent}#{lvalue} = #{expr};\n"
  when :"+"   # increment,   [:"+", lvalue, expr]
    lvalue = stmt[1].c_expr P_Assign, :"+="
    expr =  stmt[2].implicit_c_cast(stmt[1].expr_type).c_expr P_Assign, :"+="
    return "#{indent}#{lvalue} += #{expr};\n"
  when :"-"   # decrement,   [:"-", lvalue, expr]
    lvalue = stmt[1].c_expr P_Assign, :"-="
    expr =  stmt[2].implicit_c_cast(stmt[1].expr_type).c_expr P_Assign, :"-="
    return "#{indent}#{lvalue} -= #{expr};\n"
  when :return   # [:return, expr]
    val = stmt[1].implicit_c_cast(scope.rtype).c_expr P_Low, nil
    return "#{indent}return #{val};\n"
  when :call     # [:call, expr]
    return "#{indent}#{stmt[1].c_expr P_Low, nil};\n"
  when :repeat   # [:repeat, cond, statement...]
    context << [ :repeat, nil ]
    # condition is negated in the do { } while loop
    cond = LogicalNot.new(stmt[1]).simplify_self
    cond = cond.implicit_c_cast(Truth).c_expr P_Low, nil
    body = stmt[2...stmt.size].map do |s|
      c_statement(s, scope, indent + "\t", context)
    end
    label = (context.pop)[1]
    label = "\n#{indent}#{label}: " if label
    return "#{indent}do {\n#{body}#{indent}} while (#{cond});#{label}\n"
  when :while    # while,    [:while, cond, statement...]
    context << [ :while, nil ]
    cond = stmt[1].implicit_c_cast(Truth).c_expr P_Low, nil
    body = stmt[2...stmt.size].map do |s|
      c_statement(s, scope, indent + "\t", context)
    end
    label = (context.pop)[1]
    label = "\n#{indent}#{label}: " if label
    return "#{indent}while (#{cond}) {\n#{body}#{indent}}#{label}\n"
  when :for
    # [:for, var, expr (start), expr (stop), Integer (step), statement...]
    context << [ :for, nil ]
    var = stmt[1].c_expr P_Comp, :"<="
    init = stmt[2].implicit_c_cast(:l).c_expr P_Assign, :"="
    stop = stmt[3].implicit_c_cast(:l).c_expr P_Comp, :"<="
    step = stmt[4]
    body = stmt[5...stmt.size].map do |s|
      c_statement(s, scope, indent + "\t", context)
    end
    label = (context.pop)[1]
    label = "\n#{indent}#{label}: " if label
    if step >= 0
      return "#{indent}for (#{var} = #{init}; #{var} <= #{stop}; #{var} += #{step}) {\n#{body}#{indent}}#{label}\n"
    else
      return "#{indent}for (#{var} = #{init}; #{var} >= #{stop}; #{var} -= #{-step}) {\n#{body}#{indent}}#{label}\n"
    end
  when :foreach  # [:foreach, list, statement...]
    context << [ :for, nil ]
    list = stmt[1].c_expr P_Low, nil
    body = stmt[2...stmt.size].map do |s|
      c_statement(s, scope, indent + "\t", context)
    end
    label = (context.pop)[1]
    label = "\n#{indent}#{label}: " if label
    return "#{indent}p_resetlist(#{list});\n#{indent}while (p_nextelement(#{list})) {\n#{body}#{indent}}#{label}\n"
  when :if       # [:if, cond, [statement...], [statement...]]
    cond = stmt[1].implicit_c_cast(Truth).c_expr P_Low, nil
    thenpart = stmt[2].map do |s|
      c_statement(s, scope, indent + "\t", context)
    end
    if stmt[3].empty?
      return "#{indent}if (#{cond}) {\n#{thenpart}#{indent}}\n"
    else
      elsepart = stmt[3].map do |s|
        c_statement(s, scope, indent + "\t", context)
      end
      return "#{indent}if (#{cond}) {\n#{thenpart}#{indent}} else {\n#{elsepart}#{indent}}\n"
    end
  when :select   # [:select, expr, [:case, expr, statement...]...]
    if stmt[1].expr_type == :s
      expr = stmt[1].c_expr P_Low, nil
      intro = "#{indent}{\n#{indent}\tstd::string selector = #{expr};\n"
      extro = "#{indent}}\n"
      indent += "\t"
      cases = stmt[2...stmt.size].map do |c|
        if c[0] == :case
          w = c[1].c_expr P_Low, nil
          body = c[2...c.size].map do |s|
            c_statement(s, scope, indent + "\t", context)
          end
          "if (selector == #{w}) {\n#{body}#{indent}} else "
        else  # [:default, statement...]
          body = c[1...c.size].map do |s|
            c_statement(s, scope, indent + "\t", context)
          end
          "if (1) {\n#{body}#{indent}} else "
        end
      end
      return "#{intro}#{indent}#{cases}{}\n#{extro}"
    else
      context << [ :switch, nil ]
      cases = stmt[2...stmt.size].map do |c|
        if c[0] == :case
          w = c[1].c_expr P_Low, nil
          body = c[2...c.size].map do |s|
            c_statement(s, scope, indent + "\t", context)
          end
          "#{indent}case #{w}:\n#{body}#{indent}\tbreak;\n"
        else  # [:default, statement...]
          body = c[1...c.size].map do |s|
            c_statement(s, scope, indent + "\t", context)
          end
          "#{indent}default:\n#{body}#{indent}\tbreak;\n"
        end
      end
      expr = stmt[1].c_expr P_Low, nil
      label = (context.pop)[1]
      label = "\n#{indent}#{label}: " if label
      return "#{indent}switch (#{expr}) {\n#{cases}#{indent}}#{label}\n"
    end
  when :break    # break from current loop, [:break, levels]
    levels = stmt[1]
    return "#{indent}break;\n" if levels == 1 && context.last[0] != :switch
    context.reverse_each do |c|
      levels -= 1 if c[0] != :switch
      if levels == 0
        c[1] = scope.get_anon_label if c[1].nil?
        return "#{indent}goto #{c[1]};\n"
      end
    end
    return "#{indent}break;\n"
  when :continue  # skip to next loop iteration, [:continue]
    return "#{indent}continue;\n";
  when :end      # exit program, [:end, exitcode]
    return "#{indent}exit(#{stmt[1].c_expr P_Low, nil});\n"
  when :goto
    # NOTE: fully general use of goto is not supported.
    # The target label must either be in the same scope (either within
    # the same procedure, or from the main program to another part of
    # the main program), or from a procedure to the main program.
    # The former case is translated straight to the C goto/label construct.
    # The latter case is handled by throwing an exception to the main
    # program, which then does the goto from there.
    if scope.program.label_scope(stmt[1]) == scope
      return "#{indent}goto L_#{stmt[1]};\n"
    else
      return "#{indent}throw Lv_#{stmt[1]};\n"
    end
  when :label
    return "L_#{stmt[1]}: ;\n"
  when :read    # read from data section, [:read, lvalue]
    t = stmt[1].expr_type
    pos = "data_#{t}_pos"
    max = "DATA_#{t.to_s.upcase}_MAX"
    lvalue = stmt[1].c_expr P_Assign, :"="
    return "#{indent}#{lvalue} = #{pos} > #{max} ? #{t.c_initializer} : data_#{t}[#{pos}++];\n"
  when :seq
    sequence = stmt[1..stmt.size].map do |s|
      c_statement(s, scope, indent, context)
    end
    return sequence.join
  end
  raise RuntimeError, "Unknown statement type #{stmt[0].inspect}"
end

class Program

  def get_anon_label
    @anon_label_count += 1
    return "l#{@anon_label_count}".to_sym
  end

  # Generate list of application-level defined procedures, ordered by name
  def proclist
    @procedures.values.select { |p| p.defined && p.mod.nil? }.sort!
  end

  def used_procedures
    used = Set.new(self.procs_used)  # start with procs used from main program
    worklist = used.to_a  # keep working set as an array to enable use of pop
    until worklist.empty?
      # examine procedures on the worklist
      # look for newly used procedures and add them to the worklist
      new_used = @procedures[worklist.pop].procs_used - used
      worklist.concat(new_used.to_a)
      used.merge(new_used)
    end

    if $opts.warn? :unused_procs
      proclist.each do |p|
        if !used.include?(p.name)
          $stderr.puts("warning: procedure #{p.name} not used")
        end
      end
    end
    return @procedures.values.select { |p| used.include? p.name }.sort!
  end

  def c_structure(f, name, fields)
    # Define the structure as a C++ struct with a default constructor that
    # initializes all fields.
    f.print "struct st_#{name} {\n"
    fields.byorder.each { |field| f.print "\t#{field.c_def};\n" }
    init = fields.byorder.map { |field|"#{field.c_name}()" }.join(", ")
    f.print "\tst_#{name}() : #{init} {};\n"
    f.print "};\n"
  end

  # Emit constants from the DataSection
  def c_data(f)
    datatypes = [:b, :a, :c, :u, :w, :l, :i, :q, :s, :f, :d]
    datatypes.each do |t|
      tdata = @data.select { |d| d[0] == t }
      unless tdata.empty?
        type = t.c_type
        # These are constant strings, no need for std::string overhead
        type = "char *" if t == :s
        decl = "static const #{type} data_#{t}[#{tdata.length}]"
        init = tdata.map { |d| d[1].c_expr P_Low, nil }.join(", ")
        f.print "#{decl} = {#{init}};\n"
        f.print "static size_t data_#{t}_pos;\n"
        f.print "static const size_t DATA_#{t.to_s.upcase}_MAX = #{tdata.length-1};\n"
        f.print "\n"
      end
    end
  end

  def c_include(f, name)
    return if @includes_printed.include? name
    f.puts "#include <#{name}>\n"
    @includes_printed << name
  end

  def c_fragment(f, name)
    return if @fragments_printed.include? name
    # Add this first, to break dependency loops
    @fragments_printed << name
    if FRAGMENTS[name]["fragments"]
      FRAGMENTS[name]["fragments"].each { |fr| c_fragment(f, fr) }
    end
    FRAGMENTS[name]["includes"].each { |inc| c_include(f, inc) }
    if FRAGMENTS[name]["code"]
      f.print FRAGMENTS[name]["code"]
    elsif FRAGMENTS[name]["file"]
      pathname = (Pathname.new($LIBDIR) + "runtime" + FRAGMENTS[name]["file"]).to_s
      f.print File.read(pathname)
    else
      $stderr.puts("warning: no code found for fragment ${name}")
    end
  end

  def emit_procs(f, procs)
    # Emit procedure definitions, and emit prototypes as needed.
    # Try to emit them in bottom-up order, because g++ only
    # considers inlining a function call if it has seen the
    # function definition before the call.
    emitted = Set[]  # names of procs that can be safely called
    # Don't do more work than this threshold. This prevents the algorithm
    # from going overboard on programs with very long call chains.
    threshold = 5 * procs.size
    worklist = Array.new(procs)
    until worklist.empty?
      oldsize = worklist.size
      worklist.delete_if do |p|
        if p.procs_used.all? { |name| name == p.name || emitted.include?(name) }
          p.c_proc(f)
          emitted << p.name
          true
        else
          false
        end
      end
      threshold -= oldsize
      if worklist.size == oldsize || threshold < 0
        break
      end
    end
    # If there is anything left in the worklist, then either the
    # threshold was reached or the remaining procedures depend on
    # one or more dependency cycles.
    worklist.each { |p| p.c_proto(f) }
    f.print "\n"
    worklist.each { |p| p.c_proc(f) }
  end

  def c_program(f)
    @anon_label_count = 1000
    @fragments_printed = Set[]

    # Emit things in alphabetical order to make it easier to debug
    # small changes to the compiler; it makes the output easier to diff.

    @includes_printed = Set[]
    c_include(f, "stdint.h")   # for int32_t and such
    c_include(f, "stdlib.h")   # for exit()
    c_include(f, "stdio.h")    # for fprintf in unimplemented funcs
    c_include(f, "string")     # for std::string
    f.print "\n"

    c_fragment(f, :arrays)
    c_fragment(f, :listdecl)
    c_fragment(f, :offsetof)

    @mainlabels = @labels.sorted_symbols.select { |n| @labels[n] == self }

    unless @mainlabels.empty?
      labels = @mainlabels.map { |l| "Lv_#{l}" }.join(", ")
      f.print "enum label { NOLABEL, #{labels}};\n";
    end

    @structures.sorted_symbols.each do |name|
      c_structure(f, name, @structures[name])
    end

    @arrays.sorted_symbols.each do |name|
      type, dims = @arrays[name]
      f.print "static Array<#{type.c_type}> #{name.c_id("a")};\n"
    end
    f.print "\n"

    c_data(f) unless @data.empty?

    @lists.values.sort.each { |l| f.print "static #{l.c_def};\n" }
    f.print "\n"

    @vars.values.sort.each { |v| f.print "static #{v.c_def};\n" }
    f.print "\n"

    procs = used_procedures
    procs.each { |p| p.needs_includes.each { |inc| c_include(f, inc) } }
    f.print "\n"
    procs.each { |p| p.fragments_used.each { |fr| c_fragment(f, fr) } }
    f.print "\n"
    emit_procs(f, procs)

    f.print "int main() {\n"

    unless @mainlabels.empty?
      f.print "\tenum label gotolabel = NOLABEL;\n"
    end

    @fragments_printed.sorted_symbols.each do |name|
      if FRAGMENTS[name]["initialize"]
        f.print("\t" + FRAGMENTS[name]["initialize"] + "\n")
      end
    end

    indent = "\t"
    unless @mainlabels.empty?
      f.print "\tDISPATCH: try {\n"
      f.print "\t\tswitch (gotolabel) {\n"
      f.print "\t\tcase NOLABEL: break;\n"
      @mainlabels.each do |l|
        f.print "\t\tcase Lv_#{l}: goto L_#{l};\n"
      end
      f.print "\t\t}\n";
      indent = "\t\t"
    end

    @code.each do |c|
      s = c_statement(c, self, indent, [])
      f.print(s) if s
    end

    unless @mainlabels.empty?
      f.print "\t} catch (enum label l) {\n"
      f.print "\t\tgotolabel = l;\n"
      f.print "\t\tgoto DISPATCH;\n"
      f.print "\t};\n"
    end

    f.print "\treturn 0;\n}\n\n"
  end

  def includepaths_needed
    paths = Set[]
    @includes_printed.each do |header|
      if HEADERINFO.has_key?(header) && HEADERINFO[header].has_key?("path")
        paths << HEADERINFO[header]["path"]
      end
    end
    return paths
  end

  def libs_needed
    libs = Set[]
    @includes_printed.each do |header|
      if HEADERINFO.has_key?(header) && HEADERINFO[header].has_key?("lib")
        libs << HEADERINFO[header]["lib"]
      end
    end
    return libs
  end

end

class Procedure < Scope

  def c_proto(f)
    p = @params.map{ |p| p[1].c_param_type }.join(", ")
    f.print "static #{@rtype.c_type} #{procedure_name(@name)}(#{p});\n"
  end

  def c_proc(f)
    if !defined
      raise ProgramError, "procedure #{@name} is used but not defined"
    end
    p = @params.map { |p| "#{p[1].c_param_type} #{lookup_name(p[0]).c_name}" }.join(", ")
    f.print "static #{@rtype.c_type} #{procedure_name(@name)}(#{p}) {\n"
    @vars.values.sort.each do |v|
      case v.alloc
      when :local
        init = c_constructor?(v.type) ? "" : " = #{v.type.c_initializer}"
        f.print "\t#{v.c_def}#{init};\n"
      when :static
        f.print "\tstatic #{v.c_def};\n"
      # Nothing for :param
      end
    end

    @lists.values.sort.each do |l|
      if l.alloc == :local
        f.print "\t#{l.c_def};\n"
      end
    end

    #f.print "\tfprintf(stdout, \"entering p_#{@name}\\n\");\n" # trace

    @code.each do |c|
      s = c_statement(c, self, "\t", [])
      f.print(s) if s
    end

    f.print "\treturn 0;\n" if @type
    f.print "}\n\n"
  end

  def c_main_initialize(f)
  end

  def fragments_used
    return []
  end

  def needs_includes
    return []
  end

end

class BuiltinProcedure < Procedure

  def c_proc(f)
    p = (0...@params.size).map { |i| "#{@params[i][1].c_param_type} p#{i+1}" }.join(", ")
    f.print "static #{rtype.c_type} #{procedure_name(@name)}(#{p}) {\n"
    if BF[name]["code"]
      f.print BF[name]["code"]
    elsif BF[name]["file"]
      pathname = (Pathname.new($LIBDIR) + "runtime" + BF[name]["file"]).to_s
      f.print File.read(pathname)
    else
      f.print "\tfprintf(stderr, \"%s\", \"#{name} not implemented.\\n\");\n"
      f.print "\texit(1);"
    end
    f.print "\n}\n\n"
  end

  def c_main_initialize(f)
    f.print(BF[@name]["initialize"]) if BF[@name]["initialize"]
  end

  def fragments_used
    return BF[@name]["fragments"] || []
  end

  def needs_includes
    return BF[@name]["includes"]
  end

end
