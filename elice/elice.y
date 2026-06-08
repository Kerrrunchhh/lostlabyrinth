# Copyright 2006-2010 Richard Braakman <eligo@clueonic.net>
# See the COPYING file for details.

class Parser

  token
    LINE
    NUMBER STRING
    ID CONSTANT
    INCLUDEFILE XINCLUDEFILE INCLUDEPATH
    ENABLEEXPLICIT DISABLEEXPLICIT
    COMPILERSELECT COMPILERCASE COMPILERDEFAULT COMPILERENDSELECT
    COMPILERIF COMPILERELSE COMPILERENDIF COMPILERERROR
    MACRO ENDMACRO TEXT
    ENUMERATION ENDENUMERATION
    STRUCTURE STRUCTUREUNION ENDSTRUCTUREUNION ENDSTRUCTURE EXTEND
    DIM NEWLIST
    DECLARE PROCEDURE ENDPROCEDURE PROCEDURERETURN
    DATASECTION ENDDATASECTION DATA READ
    SHARED STATIC GLOBAL PROTECTED
    IF ELSE ELSEIF ENDIF
    BREAK CONTINUE
    FOR TO STEP NEXT FOREACH
    REPEAT UNTIL FOREVER
    WHILE WEND
    SELECT CASE DEFAULT ENDSELECT
    GOTO
    END
    AND OR NOT
    BACKSLASH
    SIZEOF OFFSETOF DEFINED

  # There is a shift/reduce conflict for ID followed by a colon.
  # It can either be a solitary varref followed by an endline,
  # or a label. Parser resolves it as a label.
  expect 1

rule
  # The distinction between 'all' and 'program' exists purely to support
  # the possibility of a DataSection without EndDataSection at the end
  # of the program.

  all: program
     | program DATASECTION datadecls

  program:
         | endline
         | program stmt_or_decl endline
         | program DATASECTION datadecls ENDDATASECTION endline

  stmt_or_decl: statement { @program.add_statement(val[0]) if val[0] }
         | compilerctl
         | macrodef
         | enumeration
         | GLOBAL globaldecls
         | declareproc
         | procedure

  statement: dimensioning
           | GLOBAL dimensioning { return val[1] }
           | protected
           | constant_def { return nil }
           | structure_def { return nil }
           | procreturn
           | proccall
           | varref { return nil } # just mention a variable to declare it
           | assignment
           | increment
           | decrement
           | if
           | repeat
           | while
           | for
           | foreach
           | selection
           | goto
           | label
           | READ varref { return [:read, val[1]] }
           | BREAK { return [:break, 1] }
           | BREAK constant_expr { return [:break, val[1].coerce_int] }
           | CONTINUE { return [:continue] }
           | END { return [:end, 0] }
           | END expr { return [:end, val[1].coerce_int] }

  compilerctl: include_stmt
             | includepath
             | COMPILERSELECT constant_expr
                 { @scanner.cc :enter_select, val[1] }
             | COMPILERCASE constant_expr { @scanner.cc :enter_case, val[1] }
             | COMPILERDEFAULT { @scanner.cc :enter_default }
             | COMPILERENDSELECT { @scanner.cc :end_select }
             | COMPILERIF constant_condition
                 { @scanner.cc :enter_if, (val[1] != 0) }
             | COMPILERELSE { @scanner.cc :enter_else }
             | COMPILERENDIF { @scanner.cc :end_if }
             | COMPILERERROR constant_expr { raise ProgramError, val[1].to_s }
             | ENABLEEXPLICIT { @explicit = true }
             | DISABLEEXPLICIT { @explicit = false }

  macrodef: MACRO ID { @scanner.start_macrobody } endline TEXT endline ENDMACRO
    { @scanner.define_simplemacro(val[1], val[4]) }
          | MACRO ID '(' macroparms ')' { @scanner.start_macrobody } endline TEXT endline ENDMACRO
    { @scanner.define_complexmacro(val[1], val[3], val[7]) }

  macroparms: macroparm  { return [val[0]] }
            | macroparms ',' macroparm  { val[0] << val[2] }

  macroparm: ID  { return [val[0], nil] }
           | ID { @scanner.start_macroparm } '=' TEXT  { return [val[0], val[3]] }

  datadecls: endline
           | datadecl endline
           | datadecls datadecl endline

  datadecl: DATA datadecltype dataitems

  datadecltype: decltype
    { unless simple_type? @defaulttype_line
        raise ParseError, "Data must be of primitive types (not #{@defaulttype_line})" 
      end
    }

  dataitems: data_expr
           | dataitems ',' data_expr

  data_expr: expr
    { value = assign_coerce(val[0], @defaulttype_line, "Data value")
      @program.declare_data(@defaulttype_line, value.evaluate_constant) }

  include_stmt: includefile constant_expr
    { if !val[1].is_a? String
        raise ParseError, "IncludeFile filename must be constant string"
      end
      fname = Pathname.new(val[1].gsub('\\', '/'))
      skip_dups = val[0] == :XINCLUDEFILE
      included = include_file(fname, skip_dups)
      if !included && @scope != @program
        emit_warning("XIncludeFile of #{fname} skipped inside procedure")
      end
    }

  includefile: INCLUDEFILE | XINCLUDEFILE

  includepath: INCLUDEPATH constant_expr
    { if !val[1].is_a? String
        raise ParseError, "IncludePath path must be a constant string"
      end
      # Record includepath relative to current file's location
      path = Pathname.new(val[1].gsub('\\', '/'))
      @includepath << (@scanner.dirname + path)
    }

  constant_def: CONSTANT '=' constant_expr
    { @program.define_constant(val[0], val[2]) }

  enumeration: ENUMERATION endline { @enumstate =  0 }
                           enumerated_constants ENDENUMERATION

  enumerated_constants:
                      | enumerated_constants CONSTANT endline
                           { @program.define_constant(val[1], @enumstate)
                             @enumstate += 1 }

  structure_def: structure_header structure_fields ENDSTRUCTURE
    { @program.define_structure(val[0], StructureFields.new(val[1])) }

  structure_header: STRUCTURE ID endline
    { @program.declare_structure(val[1]); return val[1] }

  structure_fields: { return [] }
                  | structure_fields fieldspec endline { val[0] << val[1] }
                  | structure_fields structunion endline { val[0] << val[1] }

  structunion: STRUCTUREUNION endline structure_fields ENDSTRUCTUREUNION
    { return StructureFields.new(val[2]) }

  fieldspec: typed_field_id  { return FieldSpec.new(val[0][0], val[0][1]) }
           | typed_field_id '[' constant_expr ']'
    { unless val[2].is_a?(Integer) && val[2] > 0
         raise ParseError, "Field size must be positive integer"
      end
      return FieldSpec.new(val[0][0], val[0][1], val[2])
    }

  dimensioning: DIM typed_id '(' comma_exprs ')'
       { name, type = val[1]
         sizes = val[3]
         @program.declare_array(name, type, sizes.size, with_default(type))
         # Dim a(10) creates an array with 11 elements; adjust it here.
         sizes.map! { |sz| BinaryOp.new(:"+", sz.coerce_int, 1).fixup.simplify }
         return ([:dim, name] + sizes)
       }

  declareproc: DECLARE proctype ID '(' procparams ')'
    { val[4].each { |p| p[1] = with_default(p[1]) }
      @program.declare_procedure(@mod, val[2], val[1], val[4]) }


  procedure: procedure_header endline
             procbody
             ENDPROCEDURE
               { @scope = @program }
             
  procedure_header: PROCEDURE proctype ID '(' procparams ')'
               { rtype = val[1]
                 name = val[2]
                 params = val[4]
                 params.each { |p| p[1] = with_default(p[1]) }
                 @scope = @program.declare_procedure(@mod, name, rtype, params)
                 @scope.open_scope
                 return name
               }

  proctype: { return @defaulttype_program }
          | '.' ID { return val[1] if simple_type? val[1]
                     raise ParseError, "Procedures must return simple types" }

  procparams:                           { return [] }
            | procparam                 { return [val[0]] }
            | procparams ',' procparam  { val[0] << val[2] }

  procparam: typed_id   { return val[0] }
           | typed_id '=' constant_expr { return val[0] << val[2] }
           | typed_id '(' ')'
               { name, basetype = val[0]
                 basetype = basetype || @defaulttype_line
                 return [ name, ListType.new(basetype) ] }

  procbody:
          | procbody procdecl endline
          | procbody compilerctl endline
          | procbody statement endline { @scope.add_statement(val[1]) if val[1] }

  procdecl: SHARED sharedecls
          | STATIC staticdecls
          | NEWLIST typed_id '(' ')'
              { name, type = val[1]
                @scope.declare_list(name, with_default(type)) }

  statements:                              { return [] }
            | statements statement endline { val[0] << val[1] if val[1] }
            | statements compilerctl endline

  procreturn: PROCEDURERETURN expr 
    { rval = assign_coerce(val[1], @scope.rtype, "procedure return")
      return [:return, rval.simplify] }

  sharedecls: sharedvar
            | sharedecls ',' sharedvar

  sharedvar: ID { name = val[0]
                  if @explicit && @program.lookup_var(name).nil?
                    emit_warning("Implicitly declaring shared variable #{name}")
                  end
                  var = @program.declare_shared(name, @defaulttype_line)
                  @scope.import_var(var)
                }

  staticdecls: staticvar
             | staticdecls ',' staticvar

  staticvar: typed_id { name, type = val[0]
                        @scope.declare_static(name, type, with_default(type)) }

  globaldecls: globaldecl
             | globaldecls ',' globaldecl

  globaldecl: globalvar
            | globalvar '=' expr
                # TODO: handle full assignment logic here
                { @program.add_statement([:"=", val[0], val[2].simplify]) }
            | NEWLIST typed_id '(' ')'
                { name, type = val[1]
                  @program.declare_global_list(name, with_default(type)) }

  globalvar: typed_id
    { name, type = val[0]
      return @program.declare_global(name, type, with_default(type)) }

  decltype:
          | '.' ID
    { unless @program.type_defined? val[1]
        raise ParseError, "Unknown type #{val[1]}"
      end
      @defaulttype_line = val[1]
    }

  protected: PROTECTED decltype protecteddecls { return make_seq val[2] }

  protecteddecls: protecteddecl
                | protecteddecls ',' protecteddecl
                    { return val[0] + val[2] }

  protecteddecl: protectedvar
                   { return [] }
               | protectedvar '=' expr
                   { # TODO: handle full assignment logic here
                     return [ [:"=", val[0], val[2].simplify] ] }

  protectedvar: default_typed_id
    { if @program == @scope
        raise ProgramError, "keyword Protected only valid inside procedures"
      end
      vname, vtype = val[0]
      @scope.protect_var(vname, vtype)
      return @scope.ref_var(vname, vtype)
    }

  repeat: REPEAT endline statements repeatcond
    { return [:repeat, TruthValue.new(val[3]).simplify] + val[2] }

  repeatcond: UNTIL condition { return val[1] }
            | FOREVER { return 0 }

  while: WHILE condition endline statements WEND
    { return [:while, TruthValue.new(val[1]).simplify] + val[3] }

  for: FOR varref '=' expr TO expr step endline statements next
    { if val[9] && val[1] != val[9]
        raise ParseError, "NEXT has different variable than matching FOR"
      end
      if ! integer_type?(val[1].expr_type)
        raise ParseError, "FOR variable must have integer type"
      end
      if ! integer_type?(val[6].expr_type)
        raise ParseError, "FOR STEP value must have integer type"
      end
      val[1].confirm!  # variable is used by the loop even if nowhere else
      from = val[3].coerce_int.simplify
      to = val[5].coerce_int.simplify
      return [:for, val[1], from, to, val[6]] + val[8]
    }

  step: { return 1 }
      | STEP constant_expr { return val[1] }

  next: NEXT        { return nil }
      | NEXT varref { return val[1] }

  foreach: FOREACH typed_id '(' ')' endline statements NEXT
    { name, basetype = val[1]
      unless @scope.list_declared? name
        raise ParseError, "unknown list #{name}"
      end
      list = @scope.lookup_list(name)
      unless list.basetype == basetype || basetype.nil?
        raise ParseError, "#{name} is list of #{list.basetype}, not #{basetype}"
      end
      # Hack: emit.rb will use these functions to implement ForEach.
      # Make sure they are included in the output.
      @program.lookup_procedure(:resetlist)
      @scope.uses_proc(:resetlist)
      @program.lookup_procedure(:nextelement)
      @scope.uses_proc(:nextelement)
      return [:foreach, list] + val[5]
    }

  if: IF condition endline
         statements
         elsepart
      ENDIF
    { return [:if, TruthValue.new(val[1]).simplify, val[3], val[4]] }

  # This one uses left-recursion, which is less efficient in the
  # parser, but it makes it easy to nest the if-parts right.
  # (An ELSEIF is parsed as an ELSE IF, basically)
  elsepart: { return [] }
          | ELSE endline statements { return val[2] }
          | ELSEIF condition endline statements elsepart
            { return [[:if, TruthValue.new(val[1]).simplify, val[3], val[4]]] }

  selection: SELECT expr endline cases ENDSELECT
    { return [:select, val[1].simplify] + val[3] }

  cases: { return [] }
       | cases CASE expr endline statements
          { val[0] << ([:case, val[2].simplify] + val[4]) }
       | cases DEFAULT endline statements
          { val[0] << ([:default] + val[3]) }
 
  goto: GOTO ID { return [:goto, val[1]] }

  label: ID ':'
    { @program.declare_label(val[0], @scope)
      return [:label, val[0]] }

  assignment: lvalue '=' expr
    { lvalue = val[0]
      ltype = lvalue.expr_type
      if structure_type? ltype
        raise ParseError, "cannot assign to structure type"
      end
      expr = assign_coerce(val[2], ltype, "assignment")
      return [:"=", lvalue, expr.simplify]
    }

  increment: lvalue '+' expr
    { lvalue = val[0]
      ltype = lvalue.expr_type
      if structure_type? ltype
        raise ParseError, "cannot increment structure type"
      end
      # Incrementing a pointer will coerce expr to an integer instead
      ltype = :i if ltype.is_a? PointerType
      expr = assign_coerce(val[2], ltype, "increment")
      return [:"+", lvalue, expr.simplify]
    }

  decrement: lvalue '-' expr
    { lvalue = val[0]
      ltype = lvalue.expr_type
      # Decrementing a pointer will coerce expr to an integer instead
      ltype = :i if ltype.is_a? PointerType
      if numeric_type? ltype
        expr = assign_coerce(val[2], ltype, "decrement")
      else
        raise ParseError, "decrement must be of numeric or pointer type"
      end
      return [:"-", lvalue, expr.simplify]
    }

  lvalue: varref
        | ID '(' comma_exprs ')'
            {  return ListCurrent.new(@scope, val[0]) if val[2].empty?
               return ArrayIndex.new(@scope, val[0], *val[2]) }
        | adorned_id '(' comma_exprs ')'
            {  return ListCurrent.new(@scope, val[0]) if val[2].empty?
               return ArrayIndex.new(@scope, val[0], *val[2]) }
        | lvalue BACKSLASH ID
            { return FieldRef.new(@scope, val[0], val[2]) }
        | lvalue BACKSLASH ID '.' ID  # type id -- do not verify
            { return FieldRef.new(@scope, val[0], val[2]) }
        | lvalue BACKSLASH ID '[' expr ']'
            { return FieldRef.new(@scope, val[0], val[2], val[4]) }

  varref: typed_id
    { vname, vtype = val[0]
      if @scope.lookup_var(vname).nil?
        emit_warning("Implicitly declaring variable #{vname}") if @explicit
        @scope.protect_var(vname, with_default(vtype))
        return @scope.lookup_var(vname)
      end
      return @scope.ref_var(vname, vtype)
    } 

  typed_id: typed_id1
          | '*' typed_id1 { name, type = val[1]
                            return ["*#{name}".to_sym, PointerType.new(type)] }

  default_typed_id: default_typed_id1
                  | '*' default_typed_id1
                          { name, type = val[1]
                            return ["*#{name}".to_sym, PointerType.new(type)] }

  # Structure fields with pointer type do not have the * as part of their name
  typed_field_id: default_typed_id1
                | '*' default_typed_id1 { name, type = val[1]
                                          return [name, PointerType.new(type)] }

  typed_id1: ID { return [val[0], nil] }
           | ID '$' { return ["#{val[0]}$".to_sym, :s] }
           | ID '.' ID { if @program.type_defined? val[2]
                           return [val[0], val[2]]
                         else
                           raise ParseError, "Unknown type #{val[2]}"
                         end }

  default_typed_id1: typed_id1 { val[0][1] = val[0][1] || @defaulttype_line }

  typed_id_nocheck: typed_id { return val[0][0] }

  # Like typed_id, but exclude the basic ID case. This helps disambiguate
  # a list or array ref (used as lvalue) from a procedure call (used as
  # statement). An adorned_id definitely starts a list or array, while a
  # bare ID is ambiguous and is handled separately in the two cases.
  # That way the parser does not have to reduce until it has a complete
  # proccall or array/list ref and can see what comes next.
  # The rules that use adorned_id don't check types so just return the name.
  adorned_id: ID '$' { return "#{val[0]}$".to_sym }
            | ID '.' ID { return val[0] }
            | '*' ID { return "*#{val[1]}".to_sym }

  proccall: ID '(' comma_exprs ')'
    { return [:call, ProcedureCall.new(@scope, val[0], *val[2]).simplify] }

  # Can't tell procedure calls apart from array indexing or list refs
  # without looking up the id.
  call_or_array_or_list: typed_id_nocheck '(' comma_exprs ')'
    { name = val[0]
      args = val[2]

      if args.size == 0 && @scope.list_declared?(name)
        return ListCurrent.new(@scope, name)
      end

      if @program.array_declared?(name)
        return ArrayIndex.new(@scope, name, *args)
      end

      pc = ProcedureCall.new(@scope, name, *args)
      if pc.expr_type.nil?
        raise ProgramError, "Procedure #{name} has no return value"
      end
      @program.procedure_value_used(name)  # info used for warnings
      return pc
    }

  defined: DEFINED '(' ID ',' constant_expr ')'
    { name = val[2]
      defined = case val[4].coerce_int
      when 0 then @program.constant_defined?(name.to_s.upcase.to_sym)
      when 1 then @scope.lookup_var(name)
      when 2 then @program.array_declared?(name) # TODO: local lookup
      when 3 then @scope.list_declared?(name)
      when 4 then false  # Map
      when 5 then @program.type_defined?(name) && !simple_type?(name)
      when 6 then false  # Interface
      when 7 then @program.procedure_declared?(name)
      else false  # unknown category
      end
      return defined ? 1 : 0
    }
      

  comma_exprs:                     { return [] }
            | expr                 { return [val[0]] }
            | comma_exprs ',' expr { val[0] << val[2] }

  factor: STRING
        | NUMBER
        | CONSTANT { return @program.lookup_constant(val[0]) }
        | varref
        | '@' varref { return VarAddress.new(val[1]) }
        | '@' typed_id_nocheck '(' ')' { return ListAddress.new(@scope, val[1]) }
        | factor BACKSLASH ID
            { return FieldRef.new(@scope, val[0], val[2]) }
        | factor BACKSLASH ID '[' expr ']'
            { return FieldRef.new(@scope, val[0], val[2], val[4]) }
        | call_or_array_or_list
        | SIZEOF '(' ID ')'
            { if @program.structure_fields(val[2]).nil?
                raise ParseError, "SizeOf expects a structure name"
              end
              return SizeOf.new(val[2])
            }
        | OFFSETOF '(' ID BACKSLASH ID ')'
            { fields = @program.structure_fields(val[2])
              unless fields
                raise ParseError, "OffsetOf expects a structure name"
              end
              field = fields.lookup(val[4])
              unless field
                raise ParseError, "#{val[2]} does not have field #{val[4]}"
              end
              return OffsetOf.new(val[2], field)
            }
        | defined
        | '(' condition ')' { return val[1] }
           # In most contexts this should be restricted to (expr), but
           # doing that would require duplicating the expr/term/factor tree.
           # Catch this in the compiler instead.

  term3: factor
      | term3 '%' factor { return BinaryOp.new(:"%", val[0], val[2]).fixup }
      | term3 '!' factor { return BinaryOp.new(:"!", val[0], val[2]).fixup }

  term2: term3
      | term2 '&' term3 { return BinaryOp.new(:"&", val[0], val[2]).fixup }
      | term2 '|' term3 { return BinaryOp.new(:"|", val[0], val[2]).fixup }

  term: term2
      | '-' term2 { return BinaryOp.new(:"-", 0, val[1]).fixup }
      | term '*' term2 { return BinaryOp.new(:"*", val[0], val[2]).fixup }
      | term '/' term2 { return BinaryOp.new(:"/", val[0], val[2]).fixup }

  expr: term
      | expr '+' term { return BinaryOp.new(:"+", val[0], val[2]).fixup }
      | expr '-' term { return BinaryOp.new(:"-", val[0], val[2]).fixup }

  comp: expr '=' expr  { return Comparison.new(:"=", val[0], val[2]).fixup }
      | expr '<>' expr { return Comparison.new(:"<>", val[0], val[2]).fixup }
      | expr '>' expr  { return Comparison.new(:">", val[0], val[2]).fixup }
      | expr '<' expr  { return Comparison.new(:"<", val[0], val[2]).fixup }
      | expr '>=' expr { return Comparison.new(:">=", val[0], val[2]).fixup }
      | expr '<=' expr { return Comparison.new(:"<=", val[0], val[2]).fixup }
        # boolean evaluation, but cannot use TruthValue here because
        # of the factor : '(' condition ')' rule. fixup the callers instead.
      | expr 

  cond: comp
      | NOT cond  { return LogicalNot.new(val[1]).fixup }

  disjunct: cond
          | disjunct OR cond { return LogicalOr.new(val[0], val[2]).fixup }

  conjunct: cond
          | conjunct AND cond  { return LogicalAnd.new(val[0], val[2]).fixup }

  # AND and OR are supposed to be on the same level of precedence, but
  # they do not seem to bind left-to-right. Until the rule is known,
  # forbid mixing them on the same level and force the use of parentheses.
  condition: cond
           | conjunct AND cond { return LogicalAnd.new(val[0], val[2]).fixup }
           | disjunct OR cond  { return LogicalOr.new(val[0], val[2]).fixup }

  constant_expr: expr
    { return val[0].evaluate_constant }

  constant_condition: condition
    { return val[0].evaluate_constant }

  endline: LINE { @defaulttype_line = @defaulttype_program }
         | ':'  { @defaulttype_line = @defaulttype_program } 
         | endline LINE

end
---- header
require 'set'

class ProgramError < Exception
end

---- inner

  def parse_file(fname, program, source, mod=nil)
    @program = program
    @scope = @program
    @mod = mod

    @scanner = Scanner.new(fname, source + "\n")

    @includepath = []
    @included_files = [ fname ]

    @explicit = false

    @defaulttype_program = :i  # only changed by Define keyword
    @defaulttype_line = @defaulttype_program  # can be changed for one line

    begin
      @yydebug = true
      do_parse
    rescue ParseError, ProgramError => e
      e.set_backtrace(@scanner.parse_stack)
      raise e
    end
  end

  def with_default(type)
    if type.is_a?(PointerType) && type.basetype.nil?
      return PointerType.new(@defaulttype_line)
    else
      return type || @defaulttype_line
    end
  end

  def make_seq(stmts)
    case stmts.length
    when 0 then nil
    when 1 then stmts[0]
    else [:seq] + stmts
    end
  end

  def includefile_find(fname)
    return fname if fname.absolute?
    @includepath.each do |path|
      return path + fname if (path + fname).exist?
    end
    # Construct fname relative to current file's location
    return @scanner.dirname + fname
  end

  def include_file(fname, skip_dups=false)
    fname = includefile_find fname
    return false if skip_dups && @included_files.include?(fname)
    begin
      source = fname.read + "\n"
    rescue
      raise ProgramError, "Cannot read includefile #{fname}"
    end
    @included_files << fname
    @scanner.include(fname, source)
    return true
  end

  def on_error(t, val, vstack)
    tname = token_to_str(t) || "?"
    if val.is_a?(String) && tname == val.inspect
      raise ParseError, "unexpected #{val.inspect}"
    elsif val.is_a?(Symbol) && tname == val.to_s
      raise ParseError, "unexpected token #{tname}"
    elsif val.is_a? Symbol
      raise ParseError, "unexpected #{tname} token #{val}"
    else
      raise ParseError, "unexpected #{tname} token #{val.inspect}"
    end
  end

  def next_token
    @scanner.next_token
  end

  def emit_warning(txt)
    $stderr.puts("#{@scanner.parse_stack[0]}: #{txt}")
  end

---- footer

# generated statement types:
# array sizing, [:dim, arrayname, sizes...]
# assignment,   [:"=", lvalue, expr]
# procreturn,   [:return, expr]
# proc call,    [:call, expr (proc call)]
# repeat,   [:repeat, cond, statement...]
# while,    [:while, cond, statement...]
# for,      [:for, var, expr (start), expr (stop), expr (step), statement...]
# foreach,  [:foreach, list, statement...]
# if,       [:if, cond, [statement...], [statement...]]
# select,   [:select, expr, [:case, expr, statement...]...]  (and :default)
# goto,     [:goto, label]
# label,    [:label, label]
# break,    [:break, levels]
# continue, [:continue]
# read,     [:read, var]
# exit program, [:end, exitcode]
# for the parser's convenience, [:seq, statement...]

# Generated expression nodes:
# String, Integer, Float (immediates)
# BasicVar
# VarAddress
# SizeOf
# OffsetOf
# LinkedList
# ListCurrent
# ListAddress
# FieldRef (structure fields)
# ArrayIndex
# ProcedureCall
# TruthValue (converts false values to 0 and true values to 1)
# LogicalNot
# LogicalOr
# LogicalAnd
# BinaryOp (+ - * / % & | !)
# Comparison (= <> < > >= <=)
# Concat (string +)
# PointerMod (pointer + or - int)
# PointerDiff (pointer - pointer)
# and Truncate can be inserted by coerce_int.

# Types can be simple builtin types (always one-letter Symbols),
# or structure types (the name of the structure as a Symbol),
# or list types (ListType class),
# or pointer types (PointerType class),
# or truth values (Truth constant) which are integers 0 or 1 in value

def simple_type?(type)
  integer_type?(type) || type == :s || type == :f || type == :d
end

def integer_type?(type)
  type == :q || type == :i || type == :l || type == :w || type == :u || type == :b || type == :c || type == :a || type == Truth
end

def float_type?(type)
  type == :f || type == :d
end

def numeric_type?(type)
  integer_type?(type) || type == :f || type == :d
end

def structure_type?(type)
  type.is_a?(Symbol) && !simple_type?(type)
end

def types_match?(otype, ntype)
  return true if otype.is_a?(PointerType) && otype.compatible?(ntype)
  return ntype.nil? || otype == ntype
end

# Return the highest type according to the type promotion sequence
# (.l -> .i -> .q -> .f -> .d)
# Only handles integral and float types.
def highest_numeric_type(xtype, ytype)
  return :d if xtype == :d || ytype == :d
  return :f if xtype == :f || ytype == :f
  return :q if xtype == :q || ytype == :q
  return :i if xtype == :i || ytype == :i
  return :l
end

class ListType
  # basetype can be nil to indicate this is a generic list type.
  # Generic lists are used as parameters to certain builtin procedures..
  attr_accessor :basetype

  def initialize(basetype=nil)
    @basetype = basetype
  end

  def ==(other)
    return other.is_a?(ListType) && self.basetype == other.basetype
  end

  def to_s
    return "list" if basetype.nil?
    return "list of #{basetype}"
  end

end

class PointerType
  # basetype can be nil to indicate a generic pointer type.
  # generic pointers cannot be dereferenced, but may be passed to
  # or returned from builtin procedures.
  attr_accessor :basetype

  def initialize(basetype)
    @basetype = basetype
  end

  def ==(other)
    return other.is_a?(PointerType) && self.basetype == other.basetype
  end

  def compatible?(other)
    return false unless other.is_a? PointerType
    return true if @basetype.nil? || other.basetype.nil?
    return @basetype == other.basetype
  end

  def to_s
    return "pointer" if basetype.nil?
    return "pointer to #{basetype}"
  end
end

Truth = Object.new   # Create a unique constant to compare against

# ExprNode interface for values that are directly used as constant expressions
module ImmediateValue

  def coerce_linkedlist(ltype)
    raise ProgramError, "expected linked list"
  end
  
  def evaluate_constant
    self
  end

  def constant?
    true
  end

  alias_method :simplify, :evaluate_constant
  alias_method :simplify_self, :simplify

  def promote(type)
    self
  end

end

class Integer
  include ImmediateValue

  def expr_type
    :i
  end

  def coerce_int
    self
  end

  def promote(type)
    return self.to_f if float_type? type
    self
  end

end

class String
  include ImmediateValue

  def expr_type
    :s
  end

  def coerce_int
    raise ProgramError, "string in integer context"
  end

end

class Float
  include ImmediateValue

  def expr_type
    :f
  end

  def coerce_int
    self.to_i
  end

end

# code-sharing class to set defaults for several methods of the expr-node
# interface.
class ExprNode
  # General note: calling "simplify" is done as a separate step when
  # constructing statements, rather than while creating expression nodes,
  # because some constant expressions actually evaluate differently
  # depending on whether they are assigned to a float or integer variable.
  # This is handled by the "promote" interface.
  # When the float-or-int context is known, simplify can be called early.

  def expr_type
    @type
  end

  def coerce_int
    type = self.expr_type
    return self if integer_type? type
    return Truncate.new(self, :i) if float_type? type
    return convert_pointer(self, :i) if type.is_a? PointerType
    raise ProgramError, "expected integer value"
  end

  def coerce_linkedlist(ltype)
    raise ProgramError, "expected linked list"
  end

  def evaluate_constant
    raise ProgramError, "Expected constant expression"
  end

  def constant?
    false
  end

  # If this expression's type is numeric, promote it to a higher type
  # and return the promoted expression.
  # May be called with types that are invalid for promotion; the method
  # should check before converting.
  # Does nothing by default. Promotion is primarily handled by binary ops.
  def promote(ptype)
    self
  end

  # simplify should simplify operands (if any) and then call simplify_self.
  def simplify
    @expr = @expr.simplify if @expr
    @x = @x.simplify if @x
    @y = @y.simplify if @y
    simplify_self
  end

  # simplify_self is called when this node's operands are already simplified.
  # It should perform any simplifications it can (such as constant folding)
  # and return the resulting expression.
  def simplify_self
    self
  end

end

class BasicVar < ExprNode
  attr_reader :type, :name
  attr_accessor :alloc, :confirmed

  # Known alloc types:  :local, :param, :shared, :static, :global
  def initialize(name, type, alloc)
    raise "internal error: BasicVar without type" if type.nil?
    @name = name
    @type = type
    @alloc = alloc
    # Confirmed status is used to generate warnings.
    # Variables are confirmed if they were declared explicitly, or if
    # they were declared implicitly and then used more than once.
    @confirmed = false
  end

  def <=>(y)
    self.name.to_s <=> y.name.to_s
  end

  def confirmed?
    @confirmed
  end

  def confirm!
    @confirmed = true
  end

end

class VarAddress < ExprNode

  def initialize(var)
    @var = var
    @type = PointerType.new(var.expr_type)
  end

end

class SizeOf < ExprNode

  def initialize(name)
    @name = name
    @type = :i
  end

  def evaluate_constant
    # It's hard to predict the size of structures in advance, but
    # some source code relies on this. Make it work for the builtin
    # structures that represent primitive types.
    case @name
    when :byte then 1
    when :word then 2
    when :long then 4
    when :integer 
      get_pointer_size or raise SystemError, "could not determine platform pointer size"
    when :quad then 8
    when :ascii then 1
    when :unicode then 2
    when :character then 1
    when :float then 4
    when :double then 8
    else super
    end
  end

end

class OffsetOf < ExprNode
  attr_reader :name, :field

  def initialize(name, field)
    @name = name
    @field = field
    @type = :i
  end

end

# This node is usually wrapped in ListCurrent or ListAddress.
# It is unwrapped in only one case: when passing a list as a
# procedure argument.
class LinkedList < ExprNode
  attr_reader :basetype, :name
  attr_accessor :alloc

  # Known alloc types:  :global, :local, :param
  def initialize(name, basetype, alloc)
    raise "internal error: LinkedList without basetype" if basetype.nil?
    @name = name
    @basetype = basetype
    @alloc = alloc or :local
    @type = ListType.new(@basetype)
  end

  def <=>(y)
    self.name.to_s <=> y.name.to_s
  end

  def coerce_linkedlist(ltype)
    return self if ltype.basetype.nil? || ltype.basetype == basetype
    raise ProgramError, "expected linked list of type #{basetype}"
  end

end

class ListCurrent < ExprNode

  def initialize(scope, name)
    list = scope.lookup_list(name)
    if list.nil?
      raise ProgramError, "unknown linked list #{name}"
    end
    @list = list
    @type = list.basetype
  end

  def coerce_linkedlist(ltype)
    @list.coerce_linkedlist(ltype)
  end

end

class ListAddress < ExprNode

  def initialize(scope, name)
    list = scope.lookup_list(name)
    if list.nil?
      raise ProgramError, "unknown linked list #{name}"
    end
    @list = list
    @type = PointerType.new(list.basetype)
  end

end

# Convert the result of an expression to integer.
# Also abused to convert pointers to integers.
class Truncate < ExprNode
  attr_reader :expr

  def initialize(expr, type)
    @expr = expr
    @type = type  # should be an integral type
  end

  def evaluate_constant
    @expr.evaluate_constant.to_i
  end

  def promote(totype)
    @type = highest_numeric_type(@type, totype)
    self
  end

  def simplify_self
    return @expr if @expr.expr_type == @type
    return @expr.to_i if @expr.constant?
    return self
  end

end

class FieldRef < ExprNode

  def initialize(scope, base, name, index = nil)
    @base = base
    @struct_name = base.expr_type
    if @struct_name.is_a? PointerType
      @struct_name = @struct_name.basetype
    end
    unless structure_type? @struct_name
      raise ProgramError, "field selection of non-structure type"
    end
    fields = scope.program.structure_fields(@struct_name)
    unless fields
      raise ProgramError, "unknown structure type #{@struct_name}"
    end
    @field = fields.lookup(name)
    unless @field
      raise ProgramError, "type #{@struct_name} does not have field #{name}"
    end
    if index && !@field.size
      raise ProgramError, "indexing field #{name} that is not an array"
    elsif @field.size && !index
      # Amazingly, indexing a field seems to be optional. 
      # I'm going to guess that it defaults to index 0.
      index = 0
      emit_warning("defaulting #{@struct_name}.#{name} to #{name}[0]")
    end
    @index = index.coerce_int.simplify if index
  end

  def expr_type
    @field.type
  end

end

class ArrayIndex < ExprNode

  def initialize(scope, name, *indices)
    @name = name
    @type = scope.program.array_type(name)
    if @type.nil?
       raise ProgramError, "unknown array #{name}"
    end
    dim = scope.program.array_dimensions(name)
    if dim != indices.size
      raise ProgramError, "#{name} has #{dim} dimensions"
    end
    @indices = indices.map { |i| i.coerce_int.simplify }
    @location = scope.name   # used for reporting bad indexing at runtime
  end

end

class ProcedureCall < ExprNode
  # These builtins come in two versions, for .f and for .d
  # They are silently promoted to the .d versions if their arguments are .d
  @@autopromote = Set[:abs, :round, :sin, :asin, :cos, :acos, :tan, :atan,
                      :log, :log10, :sqr, :pow]

  def initialize(scope, name, *args)
    proc = scope.program.lookup_procedure(name)
    argmin, argmax = proc.argcount
    if args.size < argmin || args.size > argmax
      if argmin == argmax
        raise ProgramError, "procedure #{name} expects #{argmax} arguments"
      else
        raise ProgramError, "procedure #{name} expects #{argmin} to #{argmax} arguments"
      end
    end

    if @@autopromote.include?(name) && args.any? {|a| a.expr_type == :d }
      name = "d$#{name}".to_sym
      proc = scope.program.lookup_procedure(name)
    end

    @name = name
    @type = proc.rtype
    @scope = scope   # may be needed for promote, later
    scope.uses_proc(@name)

    @args = []
    proc.params.each_with_index do |p, i|
      pname, ptype, pdefault = p
      arg = i < args.size ? args[i] : pdefault

      if numeric_type?(ptype)
        if arg.expr_type.is_a? PointerType
          if ptype != :i && ptype != :q
            raise ProgramError, "arg #{i+1} of #{name} is too small to hold pointer value"
          else
            arg = Truncate.new(arg, :i)
          end
        elsif !numeric_type?(arg.expr_type)
          raise ProgramError, "cannot convert arg #{i+1} of #{name} to number"
        end
        arg = arg.promote(ptype)
      elsif ptype.is_a? ListType
        arg = arg.coerce_linkedlist(ptype)
      elsif ptype.is_a? PointerType
        if !arg.expr_type.is_a? PointerType
          raise ProgramError, "expected #{ptype} for arg #{i+1} of #{name}"
        end
        if !ptype.compatible?(arg.expr_type)
          emit_warning("passing #{arg.expr_type} as #{ptype}")
        end
      elsif arg.expr_type != ptype
        raise ProgramError, "arg #{i+1} of #{name} should be .#{ptype}"
      end
      @args << arg
    end

    # Warn about some situations that can cause the target program to crash.
    if @name == :sortstructuredlist && @args[2].is_a?(OffsetOf)
      if (@args[0].expr_type.is_a?(ListType) &&
          @args[0].expr_type.basetype != @args[2].name)
        emit_warning("SortStructuredList: structure in OffsetOf does not match type of list")
      end
      typecodes = [:b, :w, :l, :s, :f, :d, :q, :c, :i, :a, :u]
      if (simple_type?(@args[2].field.type) && @args[3].constant? &&
          @args[2].field.type != typecodes[@args[3]])
        emit_warning("SortStructuredList: field type in OffsetOf does not match sort type")
      end
    end
  end

  def promote(totype)
    if totype == :d && @@autopromote.include?(@name)
      newname = "d$#{@name}".to_sym
      return ProcedureCall.new(@scope, newname, *@args)
    end
    self
  end

  def simplify
    @args.map! {|a| a.simplify }
    simplify_self
  end

  def simplify_self
    if @name == :int && (@args[0].constant? || @args[0].expr_type == :f)
      return Truncate.new(@args[0], :i).simplify_self
    end
    if @name == :intq && (@args[0].constant? || @args[0].expr_type == :d)
      return Truncate.new(@args[0], :q).simplify_self
    end
     
    # Simplifying constant Chr() often allows simplifying the resulting string.
    if @name == :chr && @args[0].constant?
      s = " "
      s[0] = @args[0]
      return s
    end
    return @args[0].to_s if @name == :str && @args[0].constant?
    return self
  end

  def evaluate_constant
    # Allow inlining of Int, Chr, and Str at compile time
    simplify_self.evaluate_constant
  end

end

class TruthValue < ExprNode
  attr_reader :expr

  def initialize(expr)
    @expr = expr
  end

  def expr_type
    Truth
  end

  def evaluate_constant
    @expr.evaluate_constant == 0 ? 0 : 1
  end

  def simplify_self
    if @expr.is_a?(Truncate) && @expr.expr.expr_type.is_a?(PointerType)
      @expr = @expr.expr
    end
    return @expr if @expr.expr_type == Truth
    return 1 if @expr.expr_type == :s
    return 1 if @expr.is_a? VarAddress
    return self.evaluate_constant if @expr.constant?
    return self
  end

end

class LogicalNot < ExprNode
  attr_reader :expr

  def initialize(expr)
    @expr = expr
  end

  def fixup
    @expr = TruthValue.new(@expr) if @expr.expr_type != Truth
    self
  end

  def expr_type
    Truth
  end

  def evaluate_constant
    @expr.evaluate_constant == 0 ? 1 : 0
  end

  def simplify_self
    return @expr.expr if @expr.is_a? LogicalNot
    # TODO: invert comparison op if @expr is one?
    return self.evaluate_constant if @expr.constant?
    return self
  end

end

# Known ops: 
#   + - * / % & | !
#
class BinaryOp < ExprNode
  attr_reader :op, :optype, :x, :y

  def initialize(op, x, y)
    @op = op
    @x = x
    @y = y
  end

  def fixup
    xtype = @x.expr_type
    ytype = @y.expr_type
    if structure_type?(xtype)
      emit_warning("#{xtype} structure used in #{op} operation")
      @x = 0
      xtype = @x.expr_type
    end
    if structure_type?(ytype)
      emit_warning("#{ytype} structure used in #{op} operation")
      @y = 0
      ytype = @y.expr_type
    end

    if xtype == :s || ytype == :s
       raise ProgramError, "operation not valid on strings" if @op != :"+"
       return Concat.new(@x, @y).fixup
    end

    if xtype.is_a?(PointerType) && ytype.is_a?(PointerType)
      raise ProgramError, "operation not valid between pointers" if @op != :"-"
      return PointerDiff.new(@x, @y)
    end

    if xtype.is_a?(PointerType) != ytype.is_a?(PointerType)
      if @op != :"-" && @op != :"+"
        raise ProgramError, "operation not valid on pointer type"
      end
      return PointerMod.new(@op, @x, @y).fixup
    end

    @optype = highest_numeric_type(xtype, ytype)
    @y = @y.promote(xtype)
    self
  end

  def expr_type
    return @optype || highest_numeric_type(@x.expr_type, @y.expr_type)
  end

  def promote(totype)
    return self unless numeric_type? totype
    @optype = highest_numeric_type(@optype, totype)
    # Pass conversion on to the operands
    @x = @x.promote(totype)
    @y = @y.promote(totype)
    self
  end

  def evaluate_constant
    x = @x.evaluate_constant
    y = @y.evaluate_constant

    case @op
    when :"+" then return x + y
    when :"-" then return x - y
    when :"*" then return x * y
    when :"/"
      raise ProgramError, "division by zero" if y == 0
      return x / y
    when :"%"
      raise ProgramError, "division by zero" if y == 0
      return x % y
    when :"&" then return x & y
    when :"|" then return x | y
    when :"!" then return x ^ y
    else
      raise RuntimeError, "unknown op #{@op}"
    end
  end

  def simplify_self
    return evaluate_constant if @x.constant? && @y.constant?

    # Other simplifications
    return @y if @op == :"+" && @x == 0
    return @x if @op == :"+" && @y == 0
    return @x if @op == :"-" && @y == 0
    return @y if @op == :"*" && @x == 1
    return @x if @op == :"*" && @y == 1
    # Not sure if this is allowed, since it short-circuits
    return 0 if @op == :"*" && (@x == 0 || @y == 0)
    return 0 if @op == :"/" && @x == 0
    return 0 if @op == :"%" && @x == 0
    return @x if @op == :"/" && @y == 1
    return 0 if @op == :"%" && @y == 1

    return self
  end

end

class Concat < ExprNode
  attr_reader :x, :y

  def initialize(x, y)
    @x = x
    @y = y
    @type = :s
  end

  def fixup
    if @x.expr_type != :s || @y.expr_type != :s
      raise ProgramError, "type mismatch between string and non-string"
    end
    self
  end

  def evaluate_constant
    return @x.evaluate_constant + @y.evaluate_constant
  end

  def simplify_self
    # Associativity: normalize to left-to-right evaluation
    while @y.is_a? Concat
      @x = Concat.new(@x, @y.x).simplify_self
      @y = @y.y
    end
    return @x + @y if @x.constant? && @y.constant?
    return @x if @y == ""
    return @y if @x == ""
    if @y.constant? && @x.is_a?(Concat) && @x.y.constant? 
      # Fold ((str + "a") + "b") to (str + "ab")
      return Concat.new(@x.x, @x.y + @y).simplify_self
    end
    return self
  end

end

class PointerMod < ExprNode
  attr_reader :op, :x, :y

  def initialize(op, x, y)
    @x = x
    @y = y
    @op = op
  end

  def fixup
    # Normalize to having the pointer on the left
    if @y.expr_type.is_a? PointerType
      raise ProgramError, "cannot subtract pointer" if @op == :"-"
      @x, @y = [@y, @x]
    end
    self
  end

  def expr_type
    @x.expr_type  # pointer should be on the left
  end

  def simplify_self
    # Associativity: normalize to having the bare pointer on one side
    # so that general BinaryOp simplification can be used on the other side.
    while @x.is_a? PointerMod
      # (ptr + xy) + y  => ptr + (xy + y)
      # (ptr + xy) - y  => ptr + (xy - y)
      # (ptr - xy) + y  => ptr - (xy - y)
      # (ptr - xy) - y  => ptr - (xy + y)
      subop = if @x.op == @op then (:"+") else (:"-") end
      @op = @x.op
      @y = BinaryOp.new(subop, @x.y, @y).simplify_self
      @x = @x.x
    end
    return @x if @y == 0
    self
  end

end

class PointerDiff < ExprNode
  attr_reader :x, :y

  def initialize(x, y)
    @x = x
    @y = y
    @type = :i
  end

  def simplify_self
    self
    # TODO: simplify PointerDiff
    # If operands are PointerMod, raise them above the PointerDiff
    # so that their integer operands can be combined and simplified.
  end

end

# Known comparison ops: 
#   = <> < > >= <=
class Comparison < ExprNode
  attr_reader :op, :optype, :x, :y

  def initialize(op, x, y)
    @op = op
    @x = x
    @y = y
    @type = Truth
  end

  # Process a freshly parsed comparison: check types, do type promotion.
  # Return fixed-up object, currently always self.
  def fixup
    xtype = @x.expr_type
    ytype = @y.expr_type

    if xtype == :s || ytype == :s
      @optype = :s
      if xtype != :s || ytype != :s
        raise ProgramError, "type mismatch between string and non-string"
      end
    end

    if structure_type?(xtype) || structure_type?(ytype)
      raise ProgramError, "structure used in comparison"
    end

    if xtype.is_a?(PointerType) && !ytype.is_a?(PointerType)
      @x = convert_pointer(@x, :i)
      xtype = :i
    end
    if ytype.is_a?(PointerType) && !xtype.is_a?(PointerType)
      @y = convert_pointer(@y, :i)
      ytype = :i
    end

    @optype = highest_numeric_type(xtype, ytype)
    @y = @y.promote(xtype)

    return self
  end

  def evaluate_constant
    x = @x.evaluate_constant
    y = @y.evaluate_constant
    
    case @op
    when :"=" then return (x == y) ? 1 : 0
    when :"<>" then return (x != y) ? 1 : 0
    when :">" then return (x > y) ? 1 : 0
    when :"<" then return (x < y) ? 1 : 0
    when :">=" then return (x >= y) ? 1 : 0
    when :"<=" then return (x <= y) ? 1 : 0
    else raise RuntimeError, "unknown comparison op #{@op}"
    end
  end

  def simplify_self
    return evaluate_constant if @x.constant? && @y.constant?
    # truth value redundancy
    return TruthValue.new(@x).simplify_self if @op == :"<>" && @y == 0
    return TruthValue.new(@y).simplify_self if @op == :"<>" && @x == 0
    return LogicalNot.new(TruthValue.new(@x).simplify_self).simplify_self if @op == :"=" && @y == 0
    return LogicalNot.new(TruthValue.new(@y).simplify_self).simplify_self if @op == :"=" && @x == 0
    self
  end

end

class LogicalOr < ExprNode
  attr_reader :x, :y

  def initialize(x, y)
    @x = x
    @y = y
    @type = Truth
  end

  def fixup
    @x = TruthValue.new(@x) if @x.expr_type != Truth
    @y = TruthValue.new(@y) if @y.expr_type != Truth
    return self
  end

  def evaluate_constant
    @x.evaluate_constant != 0 || @y.evaluate_constant != 0 ? 1 : 0
  end

  def simplify_self
    # Associativity: normalize to left-to-right evaluation
    while @y.is_a? LogicalOr
      @x = LogicalOr.new(@x, @y.x).simplify_self
      @y = @y.y
    end
    # The following rules must preserve side effects in left-hand
    # operands. They may assume short-circuit evaluation though.
    return @x if @y == 0    # (x or false) is x
    return @y if @x == 0    # (false or y) is y
    return 1 if @x.constant? && @x != 0    # (true or y) is true
    # ((x or true) or y) is (x or true)
    return @x if @x.is_a?(LogicalOr) && @x.y.constant? && @x.y != 0
    # TODO: (x or true) means parts of x that have no side effects
    # could be removed.

    return self
  end
end

class LogicalAnd < ExprNode
  attr_reader :x, :y

  def initialize(x, y)
    @x = x
    @y = y
    @type = Truth
  end

  def fixup
    @x = TruthValue.new(@x) if @x.expr_type != Truth
    @y = TruthValue.new(@y) if @y.expr_type != Truth
    return self
  end

  def evaluate_constant
    @x.evaluate_constant != 0 && @y.evaluate_constant != 0 ? 1 : 0
  end

  def simplify_self
    # Associativity: normalize to left-to-right evaluation
    while @y.is_a? LogicalAnd
      @x = LogicalAnd.new(@x, @y.x).simplify_self
      @y = @y.y
    end
    # The following rules must preserve side effects in left-hand
    # operands. They may assume short-circuit evaluation though.
    return @x if @y.constant? && @y != 0    # (x and true) is x
    return @y if @x.constant? && @x != 0    # (true and y) is y
    return 0 if @x == 0                    # (false and y) is false
    # ((x and false) and y) is (x and false)
    return @x if @x.is_a?(LogicalAnd) && @x.y == 0
    # TODO: (x and false) means parts of x that have no side effects
    # could be removed.

    return self
  end
end

def convert_pointer(expr, type)
  if type == :i || type == :q
    return Truncate.new(expr, type)
  elsif integer_type? type
    emit_warning("integer type too small to hold pointer value, use .i or .q")
    # allow checks against null
    return TruthValue.new(expr)
  else
    emit_warning("converting pointer to incompatible type #{type}")
    return expr
  end
end

def assign_coerce(expr, type, where)
  if numeric_type? type
    expr = convert_pointer(expr, type) if expr.expr_type.is_a? PointerType
    expr = expr.promote(type)
  elsif type == :s
    if expr.expr_type != :s
      raise ProgramError, "string value expected in #{where}"
    end
  elsif type.is_a? PointerType
    unless expr.expr_type.is_a? PointerType
      raise ProgramError, "cannot convert non-pointer to #{type} in #{where}"
    end
  elsif type == Truth
    expr = TruthValue.new(expr)
  end
  return expr
end

class StructureFields

  def initialize(fields)
    @byorder = fields
    @byname = {}   # includes fields from unions
    @byorder.each do |field|
      if field.is_a? StructureFields
        @byname.merge! field.instance_variable_get(:@byname)
      else
        @byname[field.name] = field
      end
    end
  end

  def lookup(name)
    @byname[name]
  end

end

class FieldSpec
  # If this field is an array field, size is the total number of elements.
  # Otherwise, size is nil.
  # Note that this is different from normal arrays. Fields of size n go
  # from field[0] to field[n-1], while arrays dimensioned as n go from
  # arr[0] to arr[n].
  attr_reader :name, :type, :size

  def initialize(name, type, size = nil)
    raise "internal error: FieldSpec without type" if type.nil?
    @name = name
    @type = type
    @size = size
  end

end

class Scope
  attr_reader :procs_used

  def initialize
    @vars = {}
    @lists = {}
    @code = []
    @procs_used = Set[]
  end

  def protect_var(name, ntype)
    ovar = @vars[name]
    if ovar.nil? || ovar.alloc != :local
      @vars[name] = BasicVar.new(name, ntype, :local)
    end
  end

  # ntype can be nil, or pointer to nil, to indicate no typechecking is needed
  def ref_var(name, ntype)
    ovar = @vars[name]

    if ovar.nil?
      raise ProgramError, "Unknown variable #{name}"
    end

    if !types_match?(ovar.type, ntype)
      raise ProgramError, "Type mismatch: #{name}.#{ntype} was declared #{ovar.alloc} #{name}.#{ovar.type}"
    end

    ovar.confirm!
    return ovar
  end

  def lookup_var(name)
    return @vars[name]
  end

  def lookup_list(name)
    @lists[name]
  end

  def list_declared?(name)
    @lists.has_key?(name)
  end

  def import_var(v)
    @vars[v.name] = v
  end

  def import_list(l)
    @lists[l.name] = l
  end

  def add_statement(stmt)
    @code << stmt
  end

  def lookup_name(name)
    return @lists[name] if list_declared?(name)
    return @vars[name] if @vars.has_key?(name)
    return nil
  end

  def uses_proc(name)
    procs_used.add(name)
  end

end

class Program < Scope

  def initialize
    super
    @constants = {}
    @structures = {}
    @procedures = {}
    @arrays = {}
    @labels = {}
    @data = []
  end

  def declare_shared(name, deftype)
    ovar = @vars[name]
 
    if ovar.nil?
      var = BasicVar.new(name, deftype, :shared)
      return @vars[name] = var
    end

    if ovar.alloc == :local
      ovar.alloc = :shared
    end

    ovar.confirm!
    return ovar
  end

  def declare_global(name, ntype, deftype)
    ovar = @vars[name]

    if ovar.nil?
      var = BasicVar.new(name, deftype, :global)
      var.confirm!
      return @vars[name] = var
    end

    if !types_match?(ovar.type, ntype)
      raise ProgramError, "Type mismatch: #{name}.#{ntype} was declared #{ovar.alloc} #{name}.#{ovar.type}"
    end

    if ovar.alloc == :local or ovar.alloc == :shared
      ovar.alloc = :global
    end

    ovar.confirm!
    return ovar
  end

  def declare_global_list(name, basetype)
    if @lists[name]
      raise ProgramError, "Redeclaration of linked list #{name}"
    end

    @lists[name] = LinkedList.new(name, basetype, :global)
    return @lists[name]
  end

  def define_constant(name, value)
    if !(value.is_a?(String) || value.is_a?(Integer) || value.is_a?(Float))
      raise ProgramError, "Constant must be defined as simple value"
    end
    if @constants.has_key? name && @constants[name] != value
      raise ProgramError, "Redefinition of constant #{name}"
    end
    @constants[name] = value
  end

  def lookup_constant(name)
    if !constant_defined?(name)
      raise ProgramError, "Unknown constant ##{name}"
    end
    return @constants[name]
  end

  def constant_defined?(name)
    @constants.has_key? name
  end

  def type_defined?(name)
    @structures.has_key?(name) || simple_type?(name)
  end

  def declare_structure(name)
    if simple_type?(name) || @structures[name]
      raise ProgramError, "Redefinition of type #{name}"
    end
    @structures[name] = nil
  end

  def define_structure(name, fields)
    if simple_type?(name) || @structures[name]
      raise ProgramError, "Redefinition of type #{name}"
    end
    @structures[name] = fields
  end

  def structure_fields(name)
    @structures[name]
  end

  def declare_procedure(mod, name, rtype, params)
    if BF.has_key? name
        raise ProgramError, "Redefinition of builtin #{name}"
    end
    if @procedures.has_key?(name)
      @procedures[name].redeclare(rtype, params)
    else
      @procedures[name] = Procedure.new(self, mod, name, rtype, params)
    end
    return @procedures[name]
  end

  def procedure_value_used(name)
    @procedures[name].value_used = true
  end

  def lookup_procedure(name)
    if @procedures.has_key? name
      return @procedures[name]
    elsif BF.has_key? name
      @procedures[name] = BuiltinProcedure.new(self, name)
      return @procedures[name]
    else
      raise ProgramError, "Procedure #{name} not declared"
    end
  end

  def procedure_declared?(name)
    @procedures.has_key?(name) || BF.has_key?(name)
  end

  def declare_array(name, ntype, dimensions, deftype)
    if dimensions == 0
      raise ProgramError, "Array must have at least one dimension"
    end
    otype, olddim = @arrays[name]
    if otype
      if !types_match?(otype, ntype)
        raise ProgramError, "Type mismatch: array #{name}.#{ntype} was declared #{name}.#{otype}"
      end
      if olddim != dimensions
        raise ProgramError, "Array #{name} redeclared with different number of dimensions"
      end
    else
      @arrays[name] = [deftype, dimensions]
    end
  end

  def array_declared?(name)
    @arrays.has_key?(name)
  end

  def array_type(name)
    return nil if @arrays[name].nil?
    @arrays[name][0]
  end

  def array_dimensions(name)
    return nil if @arrays[name].nil?
    @arrays[name][1]
  end

  def declare_label(name, scope)
    if @labels.has_key? name
      raise ProgramError, "redeclaration of label #{name}:"
    end
    @labels[name] = scope
  end

  def label_scope(name)
    @labels[name]
  end

  def add_statement(stmt)
    if (stmt[0] == :return)
      raise ProgramError, "Procreturn outside procedure"
    end
    super
  end

  def globals
    @vars.values.select { |v| v.alloc == :global }
  end

  def global_lists
    @lists.values.select { |l| l.alloc == :global }
  end

  def declare_data(dtype, data)
    @data << [dtype, data]
  end

  # Make it easier to do scope.program regardless of scope
  def program
    self
  end

  # Make it so callers can do scope.name
  def name
    "main program"
  end

end

class Procedure < Scope
  attr_reader :rtype, :name, :program, :mod, :params, :defined

  def initialize(program, mod, name, rtype, params)
    super()
    @defined = false
    @program = program
    @mod = mod
    @name = name
    @rtype = rtype
    @params = params
    # parameters with defaults must all be at the end of the param list
    @params.each_cons(2) do |prevp, thisp|  # scan adjacent parameters
      if thisp[2].nil? && !prevp[2].nil?
        raise ProgramError, "Procedure #{name} has non-default parameter after default parameter"
      end
    end
    @value_used = false
  end

  def open_scope
    if @defined
      raise ProgramError, "Redefinition of procedure #{@name}"
    end
    @program.globals.each { |v| import_var(v) }
    @program.global_lists.each { |l| import_list(l) }
    @params.each { |pname, ptype| declare_param(pname, ptype) }
    @defined = true
  end

  def redeclare(rtype, params)
    if rtype != @rtype
      raise ProgramError, "Redeclaration of procedure #{name} with different return type"
    end
    @params.zip(params).each do |oldparam, newparam|
      if oldparam[1] != newparam[1] # check type
        raise ProgramError, "Redeclaration of procedure #{name} with different parameters"
      end
      if oldparam[2] != newparam[2]
        raise ProgramError, "Redeclaration of procedure #{name} with different parameter defaults"
      end
    end
    @params = params unless @defined   # get the new parameter names
  end

  # return minimum and maximum number of arguments
  def argcount
    reqparams = @params.inject(0) { |count, p| p[2].nil? ? count + 1 : count }
    return [reqparams, @params.size]
  end

  def <=>(y)
    self.name.to_s <=> y.name.to_s
  end

  def declare_static(name, ntype, deftype)
    ovar = @vars[name]

    # allow shadowing of global vars because they were auto-imported
    # and will be visible in the local scope even if they haven't been
    # used yet.
    if ovar.nil? or ovar.alloc == :global
      var = BasicVar.new(name, deftype, :static)
      var.confirm!
      return @vars[name] = var
    end

    if ovar.alloc == :local or ovar.alloc == :param or ovar.alloc == :shared
      raise ProgramError, "#{name} was previously declared as #{ovar.alloc}"
    end

    if !types_match(ovar.type, ntype)
      raise ProgramError, "Type mismatch: #{name}.#{ntype} was previously declared as #{name}.#{ovar.type}"
    end

    ovar.confirm!
    return ovar
  end

  def declare_param(name, ntype)
    if ntype.is_a? ListType
      newlist = declare_list(name, ntype.basetype)
      newlist.alloc = :param
      return newlist
    end

    ovar = @vars[name]

    if !ovar.nil? and ovar.alloc == :param
      raise ProgramError, "Duplicate parameter #{name}"
    end

    @vars[name] = BasicVar.new(name, ntype, :param)
    @vars[name].confirm!
  end

  def declare_list(name, basetype)
    if @lists[name]
      raise ProgramError, "Redeclaration of linked list #{name}"
    end

    @lists[name] = LinkedList.new(name, basetype, :local)
    return @lists[name]
  end

  attr_writer :value_used
  def value_used?
    @value_used
  end

end

class BuiltinProcedure < Procedure

  def initialize(program, name)
    @name = name
    rtype = BF[name]["rtype"]
    rtype = PointerType.new(nil) if rtype == :"*"
    ptypes = BF[name]["params"]
    ptypes.map! { |p| p == :"()" ? ListType.new(nil) : p }
    ptypes.map! { |p| p == :"*" ? PointerType.new(nil) : p }
    pnames = Array.new(ptypes.size, nil)   # placeholders
    pdefaults = BF[name]["defaults"]
    pdefaults = Array.new(ptypes.size - pdefaults.size) + pdefaults
    params = pnames.zip(ptypes, pdefaults)
    super(program, $builtin, name, rtype, params)
    @defined = true
  end

end
