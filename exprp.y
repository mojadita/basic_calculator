%{
/* exprp.y -- basic calculator parser.
 *
 * Date      : Mon Dec  7 13:35:48 EET 2026
 * Author    : Luis Colorado <luiscoloradourcola@gmail.com>
 * Copyright : (C) 2026 Luis Colorado.   All rights reserved.
 * License   : BSD v3
 *
 * Redistribution and use in source and binary forms, with or
 * without modification, are permitted provided that the following
 * conditions are met:
 *
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above
 *    copyright notice, this list of conditions and the following
 *    disclaimer in the documentation and/or other materials
 *    provided with the distribution.
 * 3. The names of the authors may not be used to endorse or promote
 *    products derived from this software without specific prior
 *    written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE AUTHOR AND CONTRIBUTORS ``AS
 * IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
 * FOR A PARTICULAR PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL THE
 * AUTHOR OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
 * INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
 * (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
 * OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
 * WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
 * NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
 * THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

#include <stdarg.h>
#include <stdio.h>

#include "calc.h"

void do_rule(int num, const char *left_symbol, ...);

#define RULE(_num, _left, ...) do {                         \
        if (config_flags & FLAG_TRACE_PARSER)               \
            do_rule(_num, NT(#_left), ##__VA_ARGS__, NULL); \
    } while (0) /* RULE */

#define NT(_arg) "<" #_arg ">"
#define T(_arg)  #_arg
#define EMPTY    "/* empty */"

%}

%token <d> NUMBER
%token     ERROR
%type  <d> expr term fact
%type  <i> add_op_opt add_op mult_op

%union {
    int        i;
    double     d;
}

%%

session
    : session expr '\n' {
        RULE(1, session, NT(session), NT(expr), T('<nl>'));
        printf("%60.10lg\n", $2);
        if (config_flags & FLAG_INTERACTIVE)
            fputs(prompt, stdout);
    }
    | session '\n' {
        RULE(2, session, NT(session), T('<nl>'));
        if (config_flags & FLAG_INTERACTIVE)
            fputs(prompt, stdout);
    }

    | /* empty */ {
        RULE(3, session, EMPTY);
        if (config_flags & FLAG_INTERACTIVE)
            fputs(prompt, stdout);
    }
    ;

expr
    : expr add_op term {
        RULE(3, expr, NT(expr), NT(add_op), NT(term));
        switch ($2) {
        case '+': $$ = $1 + $3; break;
        case '-': $$ = $1 - $3; break;
        }
    }
    | add_op_opt term {
        RULE(4, expr, NT(add_op_opt), NT(term));
        $$ = ($1 == '-')
            ? -$2
            :  $2;
    }
    ;

add_op_opt
    : add_op {
        RULE(5, add_opt_opt, NT(add_op));
    }
    | /* empty */ {
        RULE(5, add_opt_opt, EMPTY);
        $$ = '+';
    }
    ;

add_op
    : '+' {
        RULE(6, add_op, T('+'));
    }
    | '-' {
        RULE(7, add_op, T('-'));
    }
    ;

term
    : term mult_op fact {
        RULE(8, term, NT(term), NT(mult_op), NT(fact));
        switch ($2) {
        case '*': $$ = $1 * $3; break;
        case '/': $$ = $1 / $3; break;
        }
    }
    | fact {
        RULE(9, term, NT(fact));
    }
    ;

mult_op
    : '*' {
        RULE(10, mult_op, T('*'));
    }
    | '/' {
        RULE(11, mult_op, T('/'));
    }
    ;

fact
    : NUMBER {
        RULE(10, fact, T(NUMBER));
    }
    | '(' expr ')' {
        RULE(11, fact, T('('), NT(expr), T(')'));
        $$ = $2;
    }
    ;

%%

void do_rule(int num, const char *left_sym, ...)
{
    printf("PARSE: Rule #%2d: %15s ::= ",
            num, left_sym);

    va_list args;
    va_start(args, left_sym);
    const char *right_sym,
               *sep = "";
    while ((right_sym = va_arg(args, const char *)) != NULL) {
        printf("%s%s", sep, right_sym);
        sep = " ";
    }
    printf("%s.\n", sep);
    va_end(args);
}

void yyerror(const char *s)
{
    printf("* ");
    printf("PARSE: %s\n", s);
}
