%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int line_no;
extern char* yytext;
extern int yylex();

void yyerror(const char* s);

// Enhanced Symbol table structure
typedef struct symbol {
    char* name;
    char* type;
    char* data_type;
    int scope;
    int line_declared;
    int array_size;
    struct symbol* next;
} Symbol;

// Symbol table
Symbol* symbol_table = NULL;

// Current scope
int current_scope = 0;

// Current data type
char* current_data_type = NULL;

// Function to add symbol to symbol table
void add_symbol(char* name, char* type, char* data_type, int array_size) {
    Symbol* new_symbol = (Symbol*)malloc(sizeof(Symbol));
    new_symbol->name = strdup(name);
    new_symbol->type = strdup(type);
    new_symbol->data_type = strdup(data_type);
    new_symbol->scope = current_scope;
    new_symbol->line_declared = line_no;
    new_symbol->array_size = array_size;
    new_symbol->next = symbol_table;
    symbol_table = new_symbol;
}

// Function to print symbol table
void print_symbol_table() {
    printf("\n-------------- Symbol Table --------------\n");
    printf("%-15s %-15s %-15s %-10s %-10s %-10s\n", 
           "Name", "Type", "Data Type", "Scope", "Line", "Array Size");
    printf("--------------------------------------------------------------\n");
    Symbol* current = symbol_table;
    while (current != NULL) {
        printf("%-15s %-15s %-15s %-10d %-10d %-10d\n", 
               current->name, 
               current->type, 
               current->data_type, 
               current->scope, 
               current->line_declared,
               current->array_size);
        current = current->next;
    }
    printf("--------------------------------------------------------------\n");
}

// Function to free symbol table
void free_symbol_table() {
    Symbol* current = symbol_table;
    while (current != NULL) {
        Symbol* temp = current;
        current = current->next;
        free(temp->name);
        free(temp->type);
        free(temp->data_type);
        free(temp);
    }
}

// Function to print grammar reduction
void print_reduction(const char* rule) {
    printf("Line no. %d: %s\n", line_no, rule);
}

%}

%union {
    int intval;
    float floatval;
    char charval;
    char* strval;
}

%token <strval> IDENTIFIER
%token <intval> INTEGER_CONSTANT
%token <floatval> FLOATING_CONSTANT
%token <charval> CHARACTER_CONSTANT
%token <strval> STRING_LITERAL

%token RETURN VOID FLOAT INTEGER CHAR FOR CONST WHILE BOOL IF DO ELSE
%token BEGIN_BLOCK END_BLOCK
%token ARROW INC DEC
%token LEFT_SHIFT RIGHT_SHIFT LE_OP GE_OP EQ_OP NE_OP AND_OP OR_OP

%type <strval> type_specifier

%start translation_unit

%%

translation_unit
    : external_declaration
    {
        print_reduction("translation-unit --> external-declaration");
    }
    | translation_unit external_declaration
    {
        print_reduction("translation-unit --> translation-unit external-declaration");
    }
    ;

external_declaration
    : function_definition
    {
        print_reduction("external-declaration --> function-definition");
    }
    | declaration
    {
        print_reduction("external-declaration --> declaration");
    }
    ;

function_definition
    : type_specifier declarator compound_statement
    {
        print_reduction("function-definition --> declaration-specifiers declarator declaration-list-opt compound-statement");
    }
    ;

declaration
    : type_specifier init_declarator_list ';'
    {
        print_reduction("declaration --> declaration-specifiers init-declarator-list-opt ;");
        current_data_type = NULL;
    }
    ;

type_specifier
    : VOID
    {
        print_reduction("type-specifier --> void");
        current_data_type = strdup("void");
        $$ = strdup("void");
    }
    | CHAR
    {
        print_reduction("type-specifier --> char");
        current_data_type = strdup("char");
        $$ = strdup("char");
    }
    | INTEGER
    {
        print_reduction("type-specifier --> integer");
        current_data_type = strdup("integer");
        $$ = strdup("integer");
    }
    | FLOAT
    {
        print_reduction("type-specifier --> float");
        current_data_type = strdup("float");
        $$ = strdup("float");
    }
    | BOOL
    {
        print_reduction("type-specifier --> bool");
        current_data_type = strdup("bool");
        $$ = strdup("bool");
    }
    ;

declarator
    : direct_declarator
    {
        print_reduction("declarator --> pointer-opt direct-declarator");
    }
    ;

direct_declarator
    : IDENTIFIER
    {
        print_reduction("direct-declarator --> identifier");
        add_symbol($1, "variable", current_data_type, 0);
    }
    | IDENTIFIER '[' INTEGER_CONSTANT ']'
    {
        print_reduction("direct-declarator --> [ INTEGER-CONSTANT ]");
        add_symbol($1, "array", current_data_type, $3);
    }
    | IDENTIFIER '(' parameter_type_list_opt ')'
    {
        print_reduction("direct-declarator --> identifier ( parameter-type-list-opt )");
        add_symbol($1, "function", current_data_type, 0);
    }
    ;

parameter_type_list_opt
    : parameter_type_list
    {
        print_reduction("parameter-type-list --> parameter-list");
    }
    | /* empty */
    {
        print_reduction("parameter-type-list --> epsilon");
    }
    ;

parameter_type_list
    : parameter_declaration
    {
        print_reduction("parameter-list --> parameter-declaration");
    }
    | parameter_type_list ',' parameter_declaration
    {
        print_reduction("parameter-list --> parameter-list , parameter-declaration");
    }
    ;

parameter_declaration
    : type_specifier declarator
    {
        print_reduction("parameter-declaration --> declaration-specifiers declarator");
    }
    ;

init_declarator_list
    : init_declarator
    {
        print_reduction("init-declarator-list-opt --> init-declarator");
    }
    | init_declarator_list ',' init_declarator
    {
        print_reduction("init-declarator-list-opt --> init-declarator-list , init-declarator");
    }
    ;

init_declarator
    : declarator
    {
        print_reduction("init-declarator --> declarator");
    }
    | declarator '=' initializer
    {
        print_reduction("init-declarator --> declarator = initializer");
    }
    ;

initializer
    : assignment_expression
    {
        print_reduction("initializer --> assignment-expression");
    }
    ;

compound_statement
    : BEGIN_BLOCK { current_scope++; } block_item_list_opt END_BLOCK
    {
        print_reduction("compound-statement -->  begin block-item-list-opt  end");
        current_scope--;
    }
    ;

block_item_list_opt
    : block_item_list
    {
        print_reduction("block-item-list-opt --> block-item-list");
    }
    | /* empty */
    {
        print_reduction("block-item-list-opt --> epsilon");
    }
    ;

block_item_list
    : block_item
    {
        print_reduction("block-item-list --> block-item");
    }
    | block_item_list block_item
    {
        print_reduction("block-item-list --> block-item-list block-item");
    }
    ;

block_item
    : declaration
    {
        print_reduction("block-item --> declaration");
    }
    | statement
    {
        print_reduction("block-item --> statement");
    }
    ;

statement
    : compound_statement
    {
        print_reduction("statement --> compound-statement");
    }
    | expression_statement
    {
        print_reduction("statement --> expression-statement");
    }
    | iteration_statement
    {
        print_reduction("statement --> iteration-statement");
    }
    | jump_statement
    {
        print_reduction("statement --> jump-statement");
    }
    ;

expression_statement
    : expression_opt ';'
    {
        print_reduction("expression-statement --> expression-opt ;");
    }
    ;

iteration_statement
    : FOR '(' expression_opt ';' expression_opt ';' expression_opt ')' statement
    {
        print_reduction("iteration-statement --> for ( expression-opt ; expression-opt ; expression-opt ) statement");
    }
    ;

jump_statement
    : RETURN expression_opt ';'
    {
        print_reduction("jump-statement --> return expression-opt ;");
    }
    ;

expression_opt
    : expression
    {
        print_reduction("expression-opt --> expression");
    }
    | /* empty */
    {
        print_reduction("expression-opt --> epsilon");
    }
    ;

expression
    : assignment_expression
    {
        print_reduction("expression --> assignment-expression");
    }
    ;

assignment_expression
    : conditional_expression
    {
        print_reduction("assignment-expression --> conditional-expression");
    }
    | unary_expression assignment_operator assignment_expression
    {
        print_reduction("assignment-expression --> unary-expression assignment-operator assignment-expression");
    }
    ;

assignment_operator
    : '='
    {
        print_reduction("assignment-operator --> =");
    }
    ;

conditional_expression
    : logical_OR_expression
    {
        print_reduction("conditional-expression --> logical-OR-expression");
    }
    ;

logical_OR_expression
    : logical_AND_expression
    {
        print_reduction("logical-OR-expression --> logical-AND-expression");
    }
    ;

logical_AND_expression
    : equality_expression
    {
        print_reduction("logical-AND-expression --> equality-expression");
    }
    ;

equality_expression
    : relational_expression
    {
        print_reduction("equality-expression --> relational-expression");
    }
    ;

relational_expression
    : additive_expression
    {
        print_reduction("relational-expression --> additive-expression");
    }
    | relational_expression '<' additive_expression
    {
        print_reduction("relational-expression --> relational-expression < shift-expression");
    }
    ;

additive_expression
    : multiplicative_expression
    {
        print_reduction("additive-expression --> multiplicative-expression");
    }
    | additive_expression '+' multiplicative_expression
    {
        print_reduction("additive-expression --> additive-expression + multiplicative-expression");
    }
    ;

multiplicative_expression
    : unary_expression
    {
        print_reduction("multiplicative-expression --> unary-expression");
    }
    | multiplicative_expression '*' unary_expression
    {
        print_reduction("multiplicative-expression --> multiplicative-expression * unary-expression");
    }
    ;

unary_expression
    : postfix_expression
    {
        print_reduction("unary-expression --> postfix-expression");
    }
    ;

postfix_expression
    : primary_expression
    {
        print_reduction("postfix-expression --> primary-expression");
    }
    | postfix_expression '[' expression ']'
    {
        print_reduction("postfix-expression --> postfix-expression [ expression ]");
    }
    | postfix_expression '(' argument_expression_list_opt ')'
    {
        print_reduction("postfix-expression --> postfix-expression ( argument-expression-list-opt )");
    }
    ;

primary_expression
    : IDENTIFIER
    {
        print_reduction("primary-expression --> identifier");
    }
    | INTEGER_CONSTANT
    {
        print_reduction("primary-expression --> integer_constant");
    }
    ;

argument_expression_list_opt
    : argument_expression_list
    {
        print_reduction("argument-expression-list-opt --> argument-expression-list");
    }
    | /* empty */
    {
        print_reduction("argument-expression-list-opt --> epsilon");
    }
    ;

argument_expression_list
    : assignment_expression
    {
        print_reduction("argument-expression-list --> assignment-expression");
    }
    ;

%%

void yyerror(const char* s) {
    fprintf(stderr, "Parser error: %s at line %d\n", s, line_no);
}

int main() {
    printf("............. Starting the parsing process .............\n\n");
    yyparse();
    print_symbol_table();
    free_symbol_table();
    return 0;
}