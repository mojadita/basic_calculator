%{
/* exprs.l -- scanner for simple tokens (just number and symbols)
 * for simple calculator.
 *
 * Date      : Mon Dec  7 11:58:57 EET 2026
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

#include <ctype.h>
#include <stdio.h>

#include "exprp.tab.h"
#include "calc.h"

const char *symbol_char(char *s, char *buffer, size_t buffer_sz);

#define RETURN(_val) do {                          \
        if (config_flags & FLAG_TRACE_LEXICAL) {   \
            char buffer[100];                      \
            printf("LEX: TOKEN %s(%d): "           \
                    "lexeme = '%s'\n",             \
                    #_val, (_val),                 \
                    symbol_char(yytext,            \
                        buffer, sizeof buffer));   \
        }                                          \
        return _val;                               \
    } while (0) /* RETURN */

#define SYMBOL  (yytext[0])

%}

%option noyywrap

dec ((([1-9][0-9]*|0)(\.[0-9]*)?|\.[0-9]+)([eE][+-]?[0-9]+)?)

%%

[\ \t]  ;

{dec}      {    if (sscanf(yytext, "%lg", &yylval.d) != 1)
                    return ERROR;
                RETURN(NUMBER);
           }
\n         |
.          {    yylval.i = SYMBOL;
                RETURN(SYMBOL);
           }

%%

const char *symbol_char(char *s, char *buffer, size_t buffer_sz)
{
    char c;
    char *saved_buffer = buffer;
    while ((c = *s++) != '\0') {
        if (iscntrl(c)) {
            *buffer++ = '^';
            *buffer++ = c ^ 0x40;
        } else {
            *buffer++ = c;
        }
    }
    *buffer = '\0';

    return saved_buffer;
}
