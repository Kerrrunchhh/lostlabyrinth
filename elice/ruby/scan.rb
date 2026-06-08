# Copyright 2010 Richard Braakman <eligo@clueonic.net>
# See the COPYING file for details.

require 'strscan'

# Class to keep track of arbitrary nestings of CompilerIf and CompilerSelect
class ConditionalContext

  def initialize
    # For each level of the stack,
    #   level[0] is its keyword (:if, :select, :else, :default)
    #   level[1] is the selector or condition
    #   level[2] is whether its own context was already skipping
    #   level[3] used to signal that :select has seen a valid case already
    @stack = []
    @skipping = false   # top level never skips
  end

  def enter_if(condition)
    @stack.push [:if, condition, @skipping]
    @skipping = @skipping || !condition
    return @skipping
  end

  def enter_else
    key, condition, @skipping = @stack.last
    if key != :if
      raise ParseError, "unexpected CompilerElse"
    end
    @stack.last[0] = :else
    @skipping = @skipping || condition
    return @skipping
  end

  def end_if
    key, condition, @skipping = @stack.pop
    if key != :if && key != :else
      raise ParseError, "unexpected CompilerEndIf"
    end
    return @skipping
  end

  def enter_select(selector)
    @stack.push [:select, selector, @skipping, false]
    @skipping = true  # always skip until first CompilerCase
    return @skipping
  end

  def enter_case(value)
    key, selector, @skipping = @stack.last
    if key != :select
      raise ParseError, "unexpected CompilerCase"
    end
    @stack.last[3] = true if selector == value
    @skipping = @skipping || selector != value
    return @skipping
  end

  def enter_default
    key, selector, @skipping, skipdefault = @stack.last
    if key != :select
      raise ParseError, "unexpected CompilerDefault"
    end
    @stack.last[0] = :default
    @skipping = @skipping || skipdefault
    return @skipping
  end

  def end_select
    key, selector, @skipping = @stack.pop
    if key != :select && key != :default
      raise ParseError, "unexpected CompilerEndSelect"
    end
    return @skipping
  end

  def end_file
    return if @stack.empty?
    key = @stack.last[0]
    complaint = "Compiler" + key.to_s.capitalize
    raise ParseError, "#{complaint} not closed before end of file"
  end

end

class Scanner

  @keywords = Set[
      :XINCLUDEFILE, :INCLUDEFILE, :INCLUDEPATH, :INCLUDEBINARY,
      :ENABLEEXPLICIT, :DISABLEEXPLICIT,
      :ENABLEASM, :DISABLEASM,
      :COMPILERSELECT, :COMPILERCASE, :COMPILERDEFAULT, :COMPILERENDSELECT,
      :COMPILERIF, :COMPILERELSE, :COMPILERENDIF, :COMPILERERROR,
      :MACRO, :ENDMACRO,
      :ENUMERATION, :ENDENUMERATION,
      :STRUCTURE, :STRUCTUREUNION, :ENDSTRUCTUREUNION, :ENDSTRUCTURE, :EXTENDS,
      :WITH, :ENDWITH,
      :DIM, :REDIM, :NEWLIST, :NEWMAP, :LIST, :ARRAY, :MAP,
      :DECLARE, :PROCEDURE, :ENDPROCEDURE, :PROCEDURERETURN,
      :PROCEDUREDLL, :PROCEDURECDLL, :DECLAREDLL, :DECLARECDLL,
      :PROTOTYPE, :PROTOTYPEC,
      :INTERFACE, :ENDINTERFACE,
      :IMPORT, :ENDIMPORT,
      :DATASECTION, :ENDDATASECTION, :DATA, :READ, :RESTORE,
      :SHARED, :STATIC, :GLOBAL, :PROTECTED, :DEFINE, :THREADED,
      :IF, :ELSE, :ELSEIF, :ENDIF,
      :BREAK, :CONTINUE,
      :FOR, :TO, :STEP, :NEXT, :FOREACH,
      :REPEAT, :UNTIL, :FOREVER,
      :WHILE, :WEND,
      :SELECT, :CASE, :DEFAULT, :ENDSELECT,
      :GOTO, :GOSUB, :RETURN, :FAKERETURN,
      :END, :SWAP,
      :AND, :OR, :XOR, :NOT,
      :SIZEOF, :OFFSETOF, :ARRAYSIZE, :DEFINED, :SUBSYSTEM,
      :CLEARSTRUCTURE,
      :CALLDEBUGGER, :DEBUG, :DEBUGLEVEL, :DISABLEDEBUGGER, :ENABLEDEBUGGER
  ]

  def self.lookup_keyword(str)
    sym = str.upcase.to_sym
    if @keywords.include? sym then sym else nil end
  end

  def initialize(fname, input)
    @fname = fname
    @s = StringScanner.new(input)
    @skiptokens = false
    @simplemacros = {}
    @complexmacros = {}
    @macrostack = []
    @macrocontext = {}
    @macroparm = false
    @filestack = []
    @conditionalcontext = ConditionalContext.new
  end

  def include(fname, input)
    @filestack << [@fname, @s, @conditionalcontext]
    @fname = fname
    @s = StringScanner.new(input)
    @conditionalcontext = ConditionalContext.new
  end

  def expand_macro(text, context)
    @macrostack << [ @s, @macrocontext ]
    @s = StringScanner.new(text)
    @macrocontext = context
  end

  # Macro parameter value or default value: collect everything up
  # to next comma or closing parenthesis, respecting balanced quotes
  # and balanced parentheses in between.
  def scan_macroparm
    start = @s.pos
    depth = 0
    instring = false
    loop do
      @s.scan_until /[,()"]/
      if !@s.matched?
        raise ParseError, "expected end of macro parameter"
      elsif @s.matched == '"'
        instring = !instring
      elsif instring
      elsif @s.matched == '('
        depth += 1
      elsif @s.matched == ')'
        break if depth == 0
        depth -= 1
      elsif @s.matched == ','
        break if depth == 0
      end
    end
    # unscan the last comma or )
    @s.pos = @s.pos - 1
    return @s.string[start...@s.pos]
  end

  def next_token
    @s.skip /[ \t\0]+/

    # end of macro?
    while @s.eos? && !@macrostack.empty?
      @s, @macrocontext = @macrostack.pop
      @s.skip /[ \t\0]+/
    end

    # end of file
    if @s.eos?
      @conditionalcontext.end_file
      if @filestack.empty?
        return [false, false]   # end-of-input marker
      end
      @fname, @s, @conditionalcontext = @filestack.pop
      return [:LINE, :LINE]    # line always ends at end of a file

    # end of line
    # Check this before checking @skiptokens or @macrobody, so that
    # the parser can safely set those a bit early.
    elsif @s.scan /[\n\r]+/
      return [:LINE, :LINE]

    # comment to end of line
    elsif @s.scan /;[^\n\r]*[\n\r]/
      return [:LINE, :LINE]

    elsif @skiptokens
      if @s.scan_until /(Compiler(Select|Case|Default|EndSelect|If|Else|EndIf))/i
        # Turn @skiptokens off again so that Compiler statement can be
        # parsed. It is parser's responsibility to turn it on again if needed.
        @skiptokens = false
        kw = @s[1].upcase.to_sym
        return [kw, kw]
      end
      raise ParseError, "expected CompilerEndSelect or CompilerEndIf before end of file"

    # Macro body: collect everything until EndMacro as untokenized code.
    elsif @macrobody
      start = @s.pos
      if @s.scan_until /[:\n\r][ \t]*EndMacro/i
        # go back to the start of the matched pattern
        # (scan_until left pos at the end)
        @s.pos = @s.pos - @s.matched.length
        @macrobody = false
        text = @s.string[start...@s.pos]
        return [:TEXT, text]
      end
      raise ParseError, "expected EndMacro before end of file"

    # Special handling for '=' so that the parser can safely set @macroparm
    # a bit early when parsing a macro declaration.
    elsif @macroparm && !@s.match?(/=/)
      text = scan_macroparm
      @macroparm = false
      return [:TEXT, text]

    # float literal, several variations
    elsif @s.scan /[0-9]*\.[0-9]+([eE][+-]?[0-9]+)?/
      return [:NUMBER, @s[0].to_f]
    elsif @s.scan /[0-9]+\.([eE][+-]?[0-9]+)?/
      return [:NUMBER, @s[0].to_f]
    elsif @s.scan /[0-9]+[eE][+-]?[0-9]+/
      return [:NUMBER, @s[0].to_f]

    # integer literal
    elsif @s.scan /[0-9]+/
      return [:NUMBER, @s[0].to_i]

    # hex integer literal
    elsif @s.scan /\$[a-fA-F0-9]+/
      return [:NUMBER, @s[0].slice(1,@s[0].size).to_i(16)]

    # binary integer literal
    elsif @s.scan /%[01]+/
      return [:NUMBER, @s[0].slice(1,@s[0].size).to_i(2)]

    # string literal
    elsif @s.scan /"([^"]*)"/
      # TODO: figure out quoting rules in strings
      return [:STRING, @s[1]]

    # character literal
    elsif @s.scan /'(.)'/
      return [:NUMBER, @s[1][0]]

    # constant
    elsif @s.scan /#([_A-Za-z][_A-Za-z0-9]*)/
      return [:CONSTANT, @s[1].upcase.to_sym]

    # double-char operator
    elsif @s.scan /<>|>=|<=/
      return [@s[0], @s[0]]

    # single-char operator
    elsif @s.scan /[=+-><*\/%@&|!]/
      return [@s[0], @s[0]]

    # field selector
    elsif @s.scan /\\/
      return [:BACKSLASH, @s[0]]

    # syntax helpers
    elsif @s.scan /[\[\](),.:$]/
      return [@s[0], @s[0]]


    # macro concatenation
    elsif @s.scan /(([_A-Za-z][_A-Za-z0-9]*)(#[_A-Za-z][_A-Za-z0-9]*)+)/
      segments = @s[1].split '#'
      segments.map! do |seg|
        id = seg.downcase.to_sym
        @macrocontext[id] or @simplemacros[id] or seg
      end
      expand_macro(segments.join, @macrocontext)
      return next_token

    # keyword or identifier
    elsif @s.scan /([_A-Za-z][_A-Za-z0-9]*)/
      kw = Scanner.lookup_keyword(@s[1])
      return [kw, kw] if kw
      id = @s[1].downcase.to_sym
      if @complexmacros.has_key?(id) && @s.scan(/\(/)
        parms, body = @complexmacros[id]
        context = {}
        parms.each do |name, default|
          @s.skip /[ \t\0]+/
          if @s.check /\)/
            context[name] = default
          else
            context[name] = scan_macroparm
            @s.scan /,/
          end
        end
        unless @s.scan /\)/
          raise ParseError, "expected end of macro arguments"
        end
        expand_macro(body, context)
        return next_token
      elsif @macrocontext.has_key? id
        expand_macro(@macrocontext[id], {})
        return next_token
      elsif @simplemacros.has_key? id
        expand_macro(@simplemacros[id], {})
        return next_token
      else
        return [:ID, id]
      end

    else
      raise ParseError, "unknown token"
    end
  end

  def parse_stack
    s = if @macrostack.empty? then @s else @macrostack[0][0] end
    stack = @filestack + [[@fname, s]]
    stack = stack.reverse.map do |fname, s|
      s.scan //
      lineno = s.pre_match.count("\n") + 1
      "#{fname}:#{lineno}"
    end
    return stack
  end

  def cc(method, *args)
    @skiptokens = @conditionalcontext.send(method, *args)
  end

  def dirname
    @fname.dirname
  end

  def define_simplemacro(name, text)
    @simplemacros[name] = text
  end

  def define_complexmacro(name, parms, text)
    @complexmacros[name] = [parms, text]
  end

  def start_macrobody
    @macrobody = true
  end

  def start_macroparm
    @macroparm = true
  end

end

