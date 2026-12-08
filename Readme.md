Hello,

This is a basic (very basic) calculator developed with yacc(1)/lex(1), to demonstrate how
easy is to generate a simple parser for anything you can desire.

This project has been made with BSD yacc(1) and GNU Flex(1) (the tools that are normally
installed in FreeBSD) But it can be adapted to GNU Bison (IMHO both yacc and bison
have some very similar implementations, but the set of options are not exactly the
same, not sure)  To compile, just execute:

make

After that, you'll get an easy calculator with just the four operators (+, -, * and
/)

If you want to install it (man page included):

sudo make install

The grammar for this calculator is very simple to allow you to start using lex(1)/yacc(1)
based interpreters.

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

The program accepts several options:

calc [ -lpi ] [ -P prompt ]

-l This allows you to activate lexical token gathering.  Each time a new token is read,
   a trace is output to standard output, showing the token and lexeme introduced.
-p This allows you to activate parsing log as rules are reduced.  This allows you to
   understand how the parsing is done (bottom-up).
-P <prompt>  Allows you to change the default prompt in interactive mode (default is
   "> ")
-i interactive mode on/off.  All boolean flags toggle the default value each time the
   flag is specified in the command line.  By default this flag activates interactive
   mode if input comes from a tty device (by means of a call to isatty(3) routine)

