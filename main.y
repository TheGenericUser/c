(* 
make a text file named input.txt and put some text in it
win_flex ques2.l
gcc lex.yy.c -o ques2.exe 
ques2.exe < input.txt 
*)

(* 1: Write a Lex program to count the number of lines and characters in the input file *)
%{
#include <stdio.h>

int lines = 0;
int chars = 0;
%}

%option noyywrap

%%
\n      { lines++; chars++; }
.       { chars++; }
%%

int main() {
    yylex();
    printf("Total Lines: %d\n", lines);
    printf("Total Characters: %d\n", chars);
    return 0;
}

(* 2: Lex program to count the number of vowels and consonants in a given string *)
%{
#include <stdio.h>

int vowels = 0;
int consonants = 0;
%}

%option noyywrap

%%
[aeiouAEIOU]      { vowels++; }
[a-zA-Z]          { consonants++; }
.|\n              ;    /* ignore other characters */
%%

int main() {
    yylex();
    printf("Total Vowels: %d\n", vowels);
    printf("Total Consonants: %d\n", consonants);
    return 0;
}


(* 3. Write a Lex program that implements the Caesar cipher: it replaces every letter with the one three letters after in in alphabetical order, wrapping around at Z. e.g. a is replaced by d, b by e, and so on z by c. *)
%{
#include <stdio.h>

char shift_char(char c) {
    if (c >= 'a' && c <= 'z') {
        return 'a' + ((c - 'a' + 3) % 26);
    }
    if (c >= 'A' && c <= 'Z') {
        return 'A' + ((c - 'A' + 3) % 26);
    }
    return c;
}
%}

%option noyywrap

%%
[a-zA-Z]   { printf("%c", shift_char(yytext[0])); }
.|\n       { printf("%s", yytext); }
%%

int main() {
    yylex();
    return 0;
}


(* 4. Write a Lex program that finds the longest word (defined as a contiguous string of upper and lower case letters) in the input. *)
%{
#include <stdio.h>
#include <string.h>

char longest[1000] = "";
%}

%option noyywrap

%%
[a-zA-Z]+  {
                if (strlen(yytext) > strlen(longest)) {
                    strcpy(longest, yytext);
                }
            }

.|\n        ;
%%

int main() {
    yylex();
    printf("Longest Word: %s\n", longest);
    printf("Length: %lu\n", strlen(longest));
    return 0;
}


(* 5. Write a Lex program that distinguishes keywords, integers, floats, identifiers, operators, and comments in any simple programming language. *)
%{
#include <stdio.h>
%}

KEYWORD      (int|float|char|if|else|while|for|return)
IDENTIFIER   [a-zA-Z_][a-zA-Z0-9_]*
NUMBER       [0-9]+(\.[0-9]+)?
OPERATOR     [\+\-\*/=<>]
SPECIAL      [\(\)\{\}\[\];,]

%%

{KEYWORD}      { printf("Keyword: %s\n", yytext); }
{NUMBER}       { printf("Number: %s\n", yytext); }
{IDENTIFIER}   { printf("Identifier: %s\n", yytext); }
{OPERATOR}     { printf("Operator: %s\n", yytext); }
{SPECIAL}      { printf("Special Symbol: %s\n", yytext); }

[ \t\n]+       ;    
.              { printf("Unknown: %s\n", yytext); }

%%

int main() {
    yylex();
    return 0;
}

int yywrap() {
    return 1;
}


(* 6. Write a Lex program to count the number of words, characters, blank spaces and lines in a C file. *)
%{
#include <stdio.h>

int chars = 0, words = 0, spaces = 0, lines = 0;
%}
WORD        [a-zA-Z0-9_]+
%%
{WORD}          { words++; chars += yyleng; }
" "             { spaces++; chars++; }
\n              { lines++; chars++; }
.               { chars++; }
%%
int main() {
    yylex();
    printf("Total Characters: %d\n", chars);
    printf("Total Words: %d\n", words);
    printf("Total Blank Spaces: %d\n", spaces);
    printf("Total Lines: %d\n", lines);
    return 0;
}

int yywrap() { return 1; }

(* 7. Write a Lex specification program that generates a C program which takes a
string “abcd” and prints the following output:
abcd
abc
ab
a *)
%{
#include <stdio.h>
#include <stdlib.h>
%}

%%

. {
    printf("#include <stdio.h>\n");
    printf("int main() {\n");
    printf("    char str[] = \"abcd\";\n");
    printf("    for (int i = 4; i > 0; i--) {\n");
    printf("        for (int j = 0; j < i; j++) {\n");
    printf("            printf(\"%%c\", str[j]);\n");
    printf("        }\n");
    printf("        printf(\"\\n\");\n");
    printf("    }\n");
    printf("    return 0;\n");
    printf("}\n");
    exit(0);
}

%%

int main() {
    yylex();
    return 0;
}

int yywrap() { return 1; }




(* 8. A program in Lex to recognize a valid arithmetic expression. *)
%{
#include <stdio.h>
int valid = 1;   // assume expression is valid initially
%}

%%
[0-9]+                  { }     // numbers
[a-zA-Z_][a-zA-Z0-9_]*  { }     // variables / identifiers
[+\-*/]                 { }     // arithmetic operators
"("                     { }
")"                     { }
[ \t\n]+                { }     // ignore whitespace

.                       { valid = 0; }   // any invalid character
%%

int main()
{
    printf("Enter an arithmetic expression:\n");
    yylex();

    if(valid)
        printf("Valid arithmetic expression\n");
    else
        printf("Invalid arithmetic expression\n");

    return 0;
}

int yywrap() { return 1; }
(* //win_flex ques8.l
//gcc lex.yy.c -o ques8.exe 
//ques8.exe 
//(a+b)*10 - c - it should be valid expression
//(a+b)*10 - c$ - it should be invalid expression *)

(* 9. Write a YACC program to find the validity of a given expression (for operators + - * and /)A program in YACC which recognizes a valid variable which starts with letter followed by a digit. The letter should be in lowercase only. *)
%{
#include "y.tab.h"
%}

%%

[0-9]+          { return NUM; }
[a-z][0-9]      { return VAR; }
[+\-*/()]       { return yytext[0]; }
[ \t]           { /* ignore spaces */ }
\n              { return '\n'; }

.               { return 0; }   /* invalid */

%%

int yywrap() { return 1; }

(* you have to make one more file  name --> ques9.y *)
%{
#include <stdio.h>
#include <stdlib.h>

void yyerror(const char *s);
int yylex();
%}

%token VAR NUM

%%

start : expr '\n' { printf("Valid Expression\n"); }
      ;

expr  : expr '+' expr
      | expr '-' expr
      | expr '*' expr
      | expr '/' expr
      | '(' expr ')'
      | VAR
      | NUM
      ;

%%

void yyerror(const char *s)
{
    printf("Invalid Expression\n");
}

int main()
{
    printf("Enter Expression: ");
    yyparse();
    return 0;
}
(* //this is how to run the code :- run these 3 commands in cmd
//win_bison -dy ques9.y -> this will create a {y.tab.c} file
// win_flex ques9.l -> this will create a {lex.yy.c} file
// gcc lex.yy.c y.tab.c -o ques9.exe -> this will create {.exe} file
// ques9.exe *)


(* 10. A Program in YACC to evaluate an expression (simple calculator program for addition and subtraction, multiplication, division). *)
%{
#include "y.tab.h"
%}

%%

[0-9]+         { yylval = atoi(yytext); return NUM; }

[+\-*/()]      { return yytext[0]; }

[ \t]          { /* skip spaces */ }

\n             { return '\n'; }

.              { /* ignore invalid character */ }

%%

int yywrap() { return 1; }
(* you have to make one more file  name --> ques10.y *)
%{
#include <stdio.h>
#include <stdlib.h>

int yylex();
void yyerror(const char *s);
%}

%token NUM

%%

start : expr '\n'   { printf("Result = %d\n", $1); }
      ;

expr  : expr '+' expr   { $$ = $1 + $3; }
      | expr '-' expr   { $$ = $1 - $3; }
      | expr '*' expr   { $$ = $1 * $3; }
      | expr '/' expr   { 
                            if ($3 == 0) {
                                yyerror("Division by zero!");
                                exit(1);
                            }
                            $$ = $1 / $3;
                         }
      | '(' expr ')'     { $$ = $2; }
      | NUM              { $$ = $1; }
      ;

%%

void yyerror(const char *s)
{
    printf("Error: %s\n", s);
}

int main()
{
    printf("Enter Expression: ");
    yyparse();
    return 0;
}

(* 11. Program in YACC to recognize the string „abbb‟, „ab‟ „a‟ of the langauge (an b n , n>=1). *)
%{
#include "y.tab.h"
%}

%%

a       { return 'a'; }
b       { return 'b'; }
\n      { return '\n'; }
[ \t]   { /* ignore spaces */ }

.       { return yytext[0]; }

%%

int yywrap() { return 1; }

(* // you have to make one more file  name --> ques11.y *)
%{
#include <stdio.h>
#include <stdlib.h>

int yylex();
void yyerror(const char *s);
%}

%%

start : S '\n'   { printf("Valid string (a^n b^n)\n"); }
      ;

S : 'a' S 'b'    /* a S b → ensures equal number of a and b */
  | 'a' 'b'      /* base case: ab */
  ;

%%

void yyerror(const char *s)
{
    printf("Invalid string\n");
}

int main()
{
    printf("Enter string: ");
    yyparse();
    return 0;
}

(* 12. Program in YACC to recognize the language (an b , n>=10). (output to say input is valid or not) *)
%{
#include "y.tab.h"
%}

%%

a       { return 'a'; }
b       { return 'b'; }
\n      { return '\n'; }
[ \t]   { /* ignore spaces */ }

.       { return yytext[0]; }

%%

int yywrap() { return 1; }

(* you have to make one more file  name --> ques12.y *)
%{
#include <stdio.h>
#include <stdlib.h>

int yylex();
void yyerror(const char *s);
%}

%%

start : A 'b' '\n'     { printf("Valid string\n"); }
      ;

A : A 'a'              /* keep counting more a’s */
  | a10                /* at least 10 a's initially */
  ;

a10 : 'a''a''a''a''a''a''a''a''a''a'   /* exactly 10 a’s */

%%

void yyerror(const char *s)
{
    printf("Invalid string\n");
}

int main()
{
    printf("Enter string: ");
    yyparse();
    return 0;
}
