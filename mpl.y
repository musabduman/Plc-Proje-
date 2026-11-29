%{
#include <stdio.h>
#include <stdlib.h>

extern FILE *yyin;
extern int yylineno;
extern int previous_token_line;
extern char *yytext;
int yylex(void);
const char *keyword_spelling(const char *token_name);
void yyerror(const char *s);
%}

%define parse.error custom
%define parse.lac full

%token PROGRAM BASLA BITIR DEGISKEN
%token TIP_SAYI TIP_ONDALIK TIP_YAZI
%token EYER ISE DEGILSE SON_EYER
%token DONGU YAP SON_DONGU
%token IDENTIFIER "identifier"
%token INT_CONST "integer literal" FLOAT_CONST "decimal literal"
%token CHAR_CONST "character literal" STRING_CONST "string literal"
%token EQ "'=='" NEQ "'!='" LE "'<='" GE "'>='" LAND "'&&'" LOR "'||'"

/* Operator Oncelikleri (Asagidan yukariya dogru oncelik artar) */
%left LOR
%left LAND
%left EQ NEQ
%left '<' '>' LE GE
%left '+' '-'
%left '*' '/' '%'
%right '!' UMINUS

%%

program:
    PROGRAM IDENTIFIER BASLA statements BITIR
    ;

statements:
    /* bos blok olabilir */
    | statements statement
    ;

statement:
    var_decl
    | assignment
    | conditional
    | loop
    | ';'
    ;

/* Degisken Tanimlama: degisken a, b = 5: sayi; */
var_decl:
    DEGISKEN var_list ':' data_type ';'
    ;

data_type:
    TIP_SAYI | TIP_ONDALIK | TIP_YAZI
    ;

var_list:
    var_item
    | var_list ',' var_item
    ;

var_item:
    IDENTIFIER
    | IDENTIFIER '=' expression
    ;

/* Atama: sayac = sayac + 1; */
assignment:
    IDENTIFIER '=' expression ';'
    ;

/* Kosul Yapisi: eyer (...) ise ... degilse ... son_eyer; */
conditional:
    EYER '(' expression ')' ISE statements SON_EYER ';'
    | EYER '(' expression ')' ISE statements DEGILSE statements SON_EYER ';'
    ;

/* Dongu Yapisi: dongu (...) yap ... son_dongu; */
loop:
    DONGU '(' expression ')' YAP statements SON_DONGU ';'
    ;

/* Aritmetik, Karsilastirma ve Mantiksal Ifadeler */
expression:
    expression '+' expression
    | expression '-' expression
    | expression '*' expression
    | expression '/' expression
    | expression '%' expression
    | expression EQ expression
    | expression NEQ expression
    | expression '<' expression
    | expression '>' expression
    | expression LE expression
    | expression GE expression
    | expression LAND expression
    | expression LOR expression
    | '!' expression
    | '-' expression %prec UMINUS
    | '(' expression ')'
    | IDENTIFIER | INT_CONST | FLOAT_CONST | CHAR_CONST | STRING_CONST
    ;

%%

static int yyreport_syntax_error(const yypcontext_t *context) {
    yysymbol_kind_t expected[YYNTOKENS];
    int count = yypcontext_expected_tokens(context, expected, YYNTOKENS);
    if (count < 0)
        return count;

    fprintf(stderr, "Syntax error at line %d: unexpected ", yylineno);
    if (yypcontext_token(context) == YYSYMBOL_YYEOF) {
        fputs("end of file", stderr);
        /* At EOF, show the required closing keyword before any optional statement. */
        for (int i = 0; i < count; i++) {
            if (expected[i] == YYSYMBOL_BITIR || expected[i] == YYSYMBOL_SON_EYER
                || expected[i] == YYSYMBOL_SON_DONGU) {
                expected[0] = expected[i];
                count = 1;
                break;
            }
        }
    } else {
        fprintf(stderr, "'%s'", yytext);
    }

    for (int i = 0; i < count; i++) {
        const char *name = yysymbol_name(expected[i]);
        const char *spelling = keyword_spelling(name);
        fputs(i == 0 ? "; expected " : " or ", stderr);
        if (spelling)
            fprintf(stderr, "'%s'", spelling);
        else
            fputs(name, stderr);
    }

    if (count == 1 && expected[0] == YYTRANSLATE(';')
        && previous_token_line < yylineno)
        fprintf(stderr, " (check line %d)", previous_token_line);
    fputc('\n', stderr);
    return 0;
}

void yyerror(const char *s) {
    fprintf(stderr, "Parser error at line %d: %s\n", yylineno, s);
}

int main(int argc, char **argv) {
    if (argc > 1 && !(yyin = fopen(argv[1], "r"))) {
        fprintf(stderr, "Hata: Dosya acilamadi: %s\n", argv[1]);
        return 1;
    }

    if (yyparse() == 0) {
        printf("OK\n");
        return 0;
    }
    return 1;
}
