## Basic calculator

Hello,

This is a basic (very basic) calculator developed with _yacc(1)_/_lex(1)_, to demonstrate how
easy is to generate a simple parser for anything you can desire.  It allows to use simple
expressions with numbers (sorry, to simplify the syntax, and to add no unnecessary
complexity to the project, only real numbers are accepted) the four operators `+`, `-`,
`*` and `/` are used, and parenthesis `(` and `)` are allowed.

This project has been made with BSD _yacc(1)_ and GNU _Flex(1)_ (the tools that are normally
installed in FreeBSD) But it can be adapted to GNU Bison (IMHO both _yacc(1)_ and _bison(1)_
have some very similar implementations, but the set of options are not exactly the
same, not sure)  To compile, just execute:

```sh
make
```

After that, you'll get an easy and simple calculator.

If you consider this program valuable, (but see more projects in my repositories before,
specially `hoc`) and want to install it (man page included):

```sh
sudo make install
```

The grammar for this calculator is very simple to allow you to start using
_lex(1)_/_yacc(1)_ based interpreters.

```yacc
session: session expr '\n'
       | session '\n'         (to allow for empty lines, with no expression)
	   | /* empty */          (in case you want to run calc </dev/null)
	   ;

expr: expr add_op term
    | add_op_opt term
	;

add_op_opt: add_op | /* empty */ ;
add_op: '+' | '-' ;

term: term mult_op factor
    | factor ;

factor: NUMBER
      | '(' expr ')'
	  ;
```

The program accepts several options:

```sh
calc [ -lpi ] [ -P prompt ]
```

* `-l` This allows you to activate lexical token gathering.  Each time a new token is read,
   a trace is output to standard output, showing the token and lexeme introduced.
* `-p` This allows you to activate parsing log as rules are reduced.  This allows you to
   understand how the parsing is done (bottom-up).
* `-P` _prompt_  Allows you to change the default prompt in interactive mode (default is
   "> ")
* `-i` interactive mode on/off.  All boolean flags toggle the default value each time the
   flag is specified in the command line.  By default this flag activates interactive
   mode if input comes from a _tty(4)_ device (by means of a call to _isatty(3)_ routine)

