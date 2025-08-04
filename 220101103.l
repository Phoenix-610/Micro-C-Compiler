%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "y.tab.h"

int line_no = 1;
%}

%option noyywrap

/* Regular expressions */
DIGIT       [0-9]
NONZERO     [1-9]
IDENTIFIER  [a-zA-Z_][a-zA-Z0-9_]*
WHITESPACE  [ \t]+
NEWLINE     \n

%%

"return"    { return RETURN; }
"void"      { return VOID; }
"float"     { return FLOAT; }
"integer"   { return INTEGER; }
"char"      { return CHAR; }
"for"       { return FOR; }
"const"     { return CONST; }
"while"     { return WHILE; }
"bool"      { return BOOL; }
"if"        { return IF; }
"do"        { return DO; }
"else"      { return ELSE; }
"begin"     { return BEGIN_BLOCK; }
"end"       { return END_BLOCK; }

"["         { return '['; }
"]"         { return ']'; }
"("         { return '('; }
")"         { return ')'; }
"->"        { return ARROW; }
"++"        { return INC; }
"--"        { return DEC; }
"&"         { return '&'; }
"*"         { return '*'; }
"+"         { return '+'; }
"-"         { return '-'; }
"!"         { return '!'; }
"/"         { return '/'; }
"%"         { return '%'; }
"<<"        { return LEFT_SHIFT; }
">>"        { return RIGHT_SHIFT; }
"<"         { return '<'; }
">"         { return '>'; }
"<="        { return LE_OP; }
">="        { return GE_OP; }
"=="        { return EQ_OP; }
"!="        { return NE_OP; }
"^"         { return '^'; }
"|"         { return '|'; }
"&&"        { return AND_OP; }
"||"        { return OR_OP; }
"?"         { return '?'; }
":"         { return ':'; }
";"         { return ';'; }
"="         { return '='; }
","         { return ','; }

{NONZERO}{DIGIT}*           { yylval.intval = atoi(yytext); return INTEGER_CONSTANT; }
0                           { yylval.intval = 0; return INTEGER_CONSTANT; }
{DIGIT}+"."{DIGIT}*([eE][+-]?{DIGIT}+)?  { yylval.floatval = atof(yytext); return FLOATING_CONSTANT; }
{DIGIT}*"."{DIGIT}+([eE][+-]?{DIGIT}+)?  { yylval.floatval = atof(yytext); return FLOATING_CONSTANT; }
{DIGIT}+[eE][+-]?{DIGIT}+   { yylval.floatval = atof(yytext); return FLOATING_CONSTANT; }

'.'         { yylval.charval = yytext[1]; return CHARACTER_CONSTANT; }
'\\.'       { 
    switch(yytext[2]) {
        case 'n': yylval.charval = '\n'; break;
        case 't': yylval.charval = '\t'; break;
        case '\\': yylval.charval = '\\'; break;
        case '\'': yylval.charval = '\''; break;
        case '\"': yylval.charval = '\"'; break;
        default: yylval.charval = yytext[2];
    }
    return CHARACTER_CONSTANT;
}

\"[^\"]*\"  { 
    yylval.strval = strdup(yytext+1);
    yylval.strval[strlen(yylval.strval)-1] = '\0';
    return STRING_LITERAL;
}

{IDENTIFIER} { 
    yylval.strval = strdup(yytext);
    return IDENTIFIER;
}

{WHITESPACE} { /* ignore */ }
{NEWLINE}    { line_no++; }

"/*"        {
    int c;
    while ((c = input()) != 0) {
        if (c == '*') {
            if ((c = input()) == '/')
                break;
            else
                unput(c);
        }
        else if (c == '\n')
            line_no++;
    }
}

"//"        {
    int c;
    while ((c = input()) != '\n' && c != 0)
        ;
    if (c == '\n')
        line_no++;
}

.           { 
    // Ignore unexpected characters instead of printing an error
    // printf("Lexical error: unexpected character '%s' at line %d\n", yytext, line_no); 
}

%%