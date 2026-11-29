%{
#include <stdio.h>
#include <string.h>
#include "y.tab.h"
#include "anahtar_kelimeler.h"

#define YY_DECL static int scan_token(void)

int previous_token_line = 1;

/* Anahtar kelime -> Token eslestirme tablosu */
typedef struct {
    const char *kelime;
    int token;
    const char *token_name;
} Keyword;

#define KEYWORD(spelling, token) {spelling, token, #token}
static const Keyword keywords[] = {
    KEYWORD(KELIME_PROGRAM, PROGRAM),   KEYWORD(KELIME_BASLA, BASLA),
    KEYWORD(KELIME_BITIR, BITIR),       KEYWORD(KELIME_DEGISKEN, DEGISKEN),
    KEYWORD(KELIME_SAYI, TIP_SAYI),     KEYWORD(KELIME_ONDALIK, TIP_ONDALIK),
    KEYWORD(KELIME_YAZI, TIP_YAZI),     KEYWORD(KELIME_EYER, EYER),
    KEYWORD(KELIME_ISE, ISE),           KEYWORD(KELIME_DEGILSE, DEGILSE),
    KEYWORD(KELIME_SON_EYER, SON_EYER), KEYWORD(KELIME_DONGU, DONGU),
    KEYWORD(KELIME_YAP, YAP),           KEYWORD(KELIME_SON_DONGU, SON_DONGU)
};
#undef KEYWORD

static const size_t keyword_count = sizeof(keywords) / sizeof(keywords[0]);

/* Gelen kelimenin anahtar kelime mi yoksa degisken adi mi oldugunu bulur */
static int check_keyword(const char *s) {
    for (size_t i = 0; i < keyword_count; i++) {
        if (strcmp(s, keywords[i].kelime) == 0)
            return keywords[i].token;
    }
    return IDENTIFIER;
}

const char *keyword_spelling(const char *token_name) {
    for (size_t i = 0; i < keyword_count; i++) {
        if (strcmp(token_name, keywords[i].token_name) == 0)
            return keywords[i].kelime;
    }
    return NULL;
}
%}

%option noyywrap
%option yylineno

%%

("#"|"//")[^\n]*        { /* Comment lines are ignored */ } /* Commands and whitespaces */
[ \t\r\n]+              { /* Spaces and new lines are ignored */ }

[0-9]+"."[0-9]+         { return FLOAT_CONST; } /* Decimal literal */
[0-9]+                  { return INT_CONST; } /*Integer literal */
'([^'\\\n]|\\.)'        { return CHAR_CONST; } /* Character literal */
\"([^\"\\\n]|\\.)*\"    { return STRING_CONST; } /* String literal */

[-+*/%!<>():;,=]        { return yytext[0]; } /* Operators and punctuation */
[a-zA-Z][a-zA-Z0-9_]*   { return check_keyword(yytext); } /* Identifier */
.                       { return yytext[0]; }

"=="                    { return EQ; }
"!="                    { return NEQ; }
"<="                    { return LE; }
">="                    { return GE; }
"&&"                    { return LAND; }
"||"                    { return LOR; }

%%

int yylex(void) {
    previous_token_line = yylineno;
    return scan_token();
}
