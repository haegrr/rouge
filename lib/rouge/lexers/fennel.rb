# -*- coding: utf-8 -*- #
# frozen_string_literal: true

require_relative 'lua'

module Rouge
  module Lexers
    class Fennel < RegexLexer
      title "Fennel"
      desc "The Fennel programming language (fennel-lang.org)"

      tag "fennel"
      aliases "fnl"

      filenames "*.fnl", "*.fnlm"
      mimetypes "text/x-fennel"

      option :function_highlighting, "Whether to highlight builtin functions (default: true)"
      option :disabled_modules, "builtin modules to disable"

      # depends on lua builtins
      def self.eager_load!
        super
        Lua.eager_load!
      end

      def initialize(*)
        super

        @function_highlighting = bool_option(:function_highlighting) { true }
        @disabled_modules = list_option(:disabled_modules)
      end

      # Current as of Pygments' Fennel lexer source for Fennel 1.5.3.
      special_forms = %w(
        # % * + - -> ->> -?> -?>> . .. / // : < <= = > >= ?. ^
        accumulate and assert-repl band bnot bor bxor case case-try collect
        comment do doto each eval-compiler faccumulate fcollect for hashfn
        icollect if import-macros include length let lshift lua macrodebug
        match match-try not not= or partial pick-args pick-values quote
        require-macros rshift set set-forcibly! tail! tset unquote values
        when while with-open ~=
      ).freeze

      declarations = %w(
        fn global lambda local macro macros var λ
      ).freeze

      delimiter = /[\s()\[\]{}",'`;]|$/

      special_forms_re = /(?:#{Regexp.union(special_forms).source})(?=#{delimiter.source})/
      declarations_re = /(?:#{Regexp.union(declarations).source})(?=#{delimiter.source})/
      valid_name = /[a-zA-Z_!$%&*+\/:<=>?^~|-][\w!$%&*+\/:<=>?^~|.-]*/
      dotted_name = /[A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z_][A-Za-z0-9_]*)*/

      def builtins
        return [] unless @function_highlighting

        @builtins ||= Set.new.tap do |builtins|
          Lua::BUILTINS.each do |mod, fns|
            next if @disabled_modules.include? mod
            builtins.merge(fns)
          end
        end
      end

      state :root do
        rule %r/;.*$/, Comment::Single

        rule %r/,+/, Text
        rule %r/\s+/m, Text::Whitespace

        rule %r/-?\d+\.\d+/, Num::Float
        rule %r/-?\d+/, Num::Integer

        rule %r/"(\\\\|\\[^\\]|[^"\\])*"/, Str

        rule %r/(?:true|false|nil)(?=#{delimiter.source})/, Name::Constant

        # Fennel keyword literals, e.g. :ok
        rule %r/:#{valid_name.source}/, Str::Symbol

        rule special_forms_re, Keyword
        rule declarations_re, Keyword::Declaration

        rule %r/\.\.\./, Name::Variable
        rule dotted_name do |m|
          if builtins.include?(m[0])
            token Name::Builtin
          else
            token Name::Variable
          end
        end
        rule valid_name, Name::Variable

        rule %r/[()\[\]{}]/, Punctuation
        rule %r/#/, Punctuation
        rule %r/`/, Punctuation
      end
    end
  end
end
