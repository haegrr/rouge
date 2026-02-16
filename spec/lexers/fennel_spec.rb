# -*- coding: utf-8 -*- #
# frozen_string_literal: true

describe Rouge::Lexers::Fennel do
  let(:subject) { Rouge::Lexers::Fennel.new }

  describe 'guessing' do
    include Support::Guessing

    it 'guesses by filename' do
      assert_guess :filename => 'foo.fnl'
      assert_guess :filename => 'foo.fnlm'
    end

    it 'guesses by mimetype' do
      assert_guess :mimetype => 'text/x-fennel'
    end
  end

  describe 'lexing' do
    include Support::Lexing

    it 'tokens core forms and literals' do
      assert_tokens_equal '(fn fib [n] (if true (print :ok n) nil))',
        ['Punctuation', '('],
        ['Keyword.Declaration', 'fn'],
        ['Text.Whitespace', ' '],
        ['Name.Variable', 'fib'],
        ['Text.Whitespace', ' '],
        ['Punctuation', '['],
        ['Name.Variable', 'n'],
        ['Punctuation', ']'],
        ['Text.Whitespace', ' '],
        ['Punctuation', '('],
        ['Keyword', 'if'],
        ['Text.Whitespace', ' '],
        ['Name.Constant', 'true'],
        ['Text.Whitespace', ' '],
        ['Punctuation', '('],
        ['Name.Builtin', 'print'],
        ['Text.Whitespace', ' '],
        ['Literal.String.Symbol', ':ok'],
        ['Text.Whitespace', ' '],
        ['Name.Variable', 'n'],
        ['Punctuation', ')'],
        ['Text.Whitespace', ' '],
        ['Name.Constant', 'nil'],
        ['Punctuation', '))']
    end

    it 'does not overmatch keywords and builtins within longer identifiers' do
      assert_tokens_equal 'ifx printx',
        ['Name.Variable', 'ifx'],
        ['Text.Whitespace', ' '],
        ['Name.Variable', 'printx']
    end

    it 'supports function_highlighting option' do
      no_builtin_lexer = Rouge::Lexers::Fennel.new(function_highlighting: false)

      assert_tokens_equal 'print', no_builtin_lexer,
        ['Name.Variable', 'print']
    end

    it 'supports disabling lua builtin modules' do
      disabled_lexer = Rouge::Lexers::Fennel.new(disabled_modules: ['basic'])

      assert_tokens_equal 'print', disabled_lexer,
        ['Name.Variable', 'print']
    end
  end
end
