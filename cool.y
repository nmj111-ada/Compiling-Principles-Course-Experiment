%{
#include <iostream>
#include <cstdlib>
#include "cool-tree.h"
#include "stringtab.h"
#include "utilities.h"

extern int curr_lineno;
extern char *curr_filename;
void yyerror(char *s);
extern int cool_yylex();

#define SET_NODELOC(Current) node_lineno = Current;

int node_lineno = 1; /* 用于 SET_NODELOC */

Program ast_root;
%}

/* Bison 声明部分 */
%union {
    Symbol symbol;
    Program program;
    Classes classes;
    Class_ class_;
    Features features;
    Feature feature;
    Formals formals;
    Formal formal;
    Expressions expressions;
    Expression expression;
    Case branch;
    Cases cases;
    int integer;
    char *str;
    Boolean boolean;
}

%token <symbol> TYPEID OBJECTID
%token CLASS ELSE FI IF IN INHERITS LET LOOP POOL THEN WHILE CASE ESAC OF
%token NEW ISVOID STRING ERROR
%token <integer> INT_CONST
%token <boolean> BOOL_CONST

/* punctuation as tokens */
%token ASSIGN NOT LE DARROW
%token <symbol> STR_CONST

/* numeric values (optional, keep consistent with course material if required) */
%token CLASS 258 ELSE 259 FI 260 IF 261 IN 262
%token INHERITS 263 LET 264 LOOP 265 POOL 266 THEN 267 WHILE 268
%token CASE 269 ESAC 270 OF 271 DARROW 272 NEW 273 ISVOID 274
%token STR_CONST 275 INT_CONST 276
%token BOOL_CONST 277
%token TYPEID 278 OBJECTID 279
%token ASSIGN 280 NOT 281 LE 282 ERROR 283

/* 各种非终结符的类型 */
%type <program> program
%type <classes> class_list
%type <class_> class
%type <features> feature_list
%type <feature> feature
%type <formals> formal_list
%type <formal> formal
%type <expressions> expr_list
%type <expression> expr
%type <cases> case_list
%type <case> case_branch

/* 运算符优先级（从低到高）*/
%nonassoc IN
%right ASSIGN
%right NOT
%nonassoc LE '<' '='
%left '+' '-'
%left '*' '/'
%left ISVOID
%left '~'
%left '@'
%left '.'

%%

/* ---------- grammar rules ---------- */

program
    : class_list
        { ast_root = program($1); }
    ;

class_list
    : class
        { $$ = single_Classes($1); }
    | class_list class
        { $$ = append_Classes($1, single_Classes($2)); }
    ;

class
    : CLASS TYPEID '{' feature_list '}' ';'
        {
            @$ = @2;
            SET_NODELOC(@2);
            $$ = class_($2,
                        idtable.add_string("Object"),
                        $4,
                        stringtable.add_string(curr_filename));
        }
    | CLASS TYPEID INHERITS TYPEID '{' feature_list '}' ';'
        {
            @$ = @2;
            SET_NODELOC(@2);
            $$ = class_($2,
                        $5,
                        $7,
                        stringtable.add_string(curr_filename));
        }
    | error ';'
        {
            /* 错误恢复：生成占位 class 节点，避免解析中止 */
            @$ = @1;
            SET_NODELOC(@1);
            $$ = class_(idtable.add_string("Error"),
                        idtable.add_string("Object"),
                        nil_Features(),
                        stringtable.add_string(curr_filename));
            omerrs++;
        }
    ;

/* feature 列表（类体内容） */
feature_list
    : /* empty */
        { $$ = nil_Features(); }
    | feature_list feature ';'
        { $$ = append_Features($1, single_Features($2)); }
    ;

/* 单个 feature：方法 或 属性 */
feature
    : OBJECTID '(' formal_list ')' ':' TYPEID '{' expr '}'    /* method */
        {
            @$ = @1;
            SET_NODELOC(@1);
            $$ = method($1, $3, $6, $8);
        }
    | OBJECTID ':' TYPEID ASSIGN expr                          /* attr with init */
        {
            @$ = @1;
            SET_NODELOC(@1);
            $$ = attr($1, $3, $5);
        }
    | OBJECTID ':' TYPEID                                       /* attr without init */
        {
            @$ = @1;
            SET_NODELOC(@1);
            $$ = attr($1, $3, no_expr()); /* no_expr() 通常在 cool-tree 中定义 */
        }
    | error ';'
        {
            /* 错误恢复：跳过损坏的 feature */
            omerrs++;
            $$ = method(idtable.add_string("error_method"),
                        nil_Formals(),
                        idtable.add_string("Object"),
                        no_expr());
        }
    ;

/* formal list */
formal_list
    : /* empty */
        { $$ = nil_Formals(); }
    | formal
        { $$ = single_Formals($1); }
    | formal_list ',' formal
        { $$ = append_Formals($1, single_Formals($3)); }
    ;

formal
    : OBJECTID ':' TYPEID
        {
            @$ = @1;
            SET_NODELOC(@1);
            $$ = formal($1, $3);
        }
    ;

/* expression list (comma separated) */
expr_list
    : /* empty */
        { $$ = nil_Expressions(); }
    | expr
        { $$ = single_Expressions($1); }
    | expr_list ',' expr
        { $$ = append_Expressions($1, single_Expressions($3)); }
    ;

/* case branch list */
case_list
    : case_branch
        { $$ = single_Cases($1); }
    | case_list case_branch
        { $$ = append_Cases($1, single_Cases($2)); }
    ;

case_branch
    : OBJECTID ':' TYPEID DARROW expr ';'
        {
            @$ = @1;
            SET_NODELOC(@1);
            $$ = branch($1, $3, $5);
        }
    ;

/* ---------- expressions ---------- */

expr
    : INT_CONST
        { @$ = @1; SET_NODELOC(@1); $$ = int_const($1); }
    | STR_CONST
        { @$ = @1; SET_NODELOC(@1); $$ = string_const($1); }
    | BOOL_CONST
        { @$ = @1; SET_NODELOC(@1); $$ = bool_const($1); }
    | OBJECTID
        { @$ = @1; SET_NODELOC(@1); $$ = object($1); }
    | SELF
        { /* 有些实现直接把 SELF 当 OBJECTID 处理；这里假设存在 self_sym */
            @$ = @1; SET_NODELOC(@1); $$ = object(idtable.add_string("self"));
        }
    | expr ASSIGN expr
        {
            @$ = @2; SET_NODELOC(@2);
            $$ = assign($1, $3);
        }
    | expr '.' OBJECTID '(' expr_list ')'
        {
            @$ = @2; SET_NODELOC(@2);
            $$ = dispatch($1, $3, $5);
        }
    | expr '@' TYPEID '.' OBJECTID '(' expr_list ')'
        {
            @$ = @3; SET_NODELOC(@3);
            $$ = static_dispatch($1, $3, $5, $7);
        }
    | OBJECTID '(' expr_list ')'
        {
            /* implicit self dispatch: foo(a,b) -> self.foo(a,b) */
            @$ = @1; SET_NODELOC(@1);
            $$ = dispatch(object(idtable.add_string("self")), $1, $3);
        }
    | NEW TYPEID
        {
            @$ = @1; SET_NODELOC(@1);
            $$ = new_(idtable.add_string($2->get_string()));
        }
    | ISVOID expr
        {
            @$ = @1; SET_NODELOC(@1);
            $$ = isvoid($2);
        }
    | expr '+' expr
        { @$ = @2; SET_NODELOC(@2); $$ = plus($1,$3); }
    | expr '-' expr
        { @$ = @2; SET_NODELOC(@2); $$ = sub($1,$3); }
    | expr '*' expr
        { @$ = @2; SET_NODELOC(@2); $$ = mul($1,$3); }
    | expr '/' expr
        { @$ = @2; SET_NODELOC(@2); $$ = divide($1,$3); }
    | expr '<' expr
        { @$ = @2; SET_NODELOC(@2); $$ = lt($1,$3); }
    | expr LE expr
        { @$ = @2; SET_NODELOC(@2); $$ = leq($1,$3); }
    | expr '=' expr
        { @$ = @2; SET_NODELOC(@2); $$ = eq($1,$3); }
    | NOT expr
        { @$ = @1; SET_NODELOC(@1); $$ = comp($2); }
    | '~' expr
        { @$ = @1; SET_NODELOC(@1); $$ = neg($2); }
    | '(' expr ')'
        { $$ = $2; }
    | IF expr THEN expr ELSE expr FI
        {
            @$ = @1; SET_NODELOC(@1);
            $$ = cond($2,$4,$6);
        }
    | WHILE expr LOOP expr POOL
        {
            @$ = @1; SET_NODELOC(@1);
            $$ = loop($2,$4);
        }
    | '{' expr_list '}'
        {
            /* block: expr_list 表示一系列以 ';' 分隔的 expr（这里假设 lexer 把 ; 作为 token）
               生成一个 Expressions 节点 */
            @$ = @1; SET_NODELOC(@1);
            $$ = block($2); /* block() 或者直接用 $2 视具体实现而定 */
        }
    | LET let_binding IN expr
        {
            /* single binding let */
            @$ = @1; SET_NODELOC(@1);
            /* 嵌套 let 的语义应在这里处理：let x:T<-e in body -> let(x,T,e,body) */
            $$ = let($2->get_name(), $2->get_type_decl(), $2->get_init(), $4);
        }
    | LET let_binding_list IN expr
        {
            /* 多绑定 -> 递归嵌套构造 */
            @$ = @1; SET_NODELOC(@1);
            /* we will make nested lets in semantic actions below */
            {
                /* 递归把 let_binding_list 和最后一个 binding 与 expr 嵌套 */
                /* 由于不同实现的 helper 函数名称不同，这里给出伪代码结构 */
                /* 假设 let_list_to_expr(list, body) 在 runtime/lib 或 helpers 可用 */
                $$ = let_list_to_expr($2, $4);
            }
        }
    | CASE expr OF case_list ESAC
        {
            @$ = @1; SET_NODELOC(@1);
            $$ = typcase($2, $4);
        }
    | error
        {
            /* 通用错误恢复：返回 no_expr() */
            omerrs++;
            $$ = no_expr();
        }
    ;

/* let_binding_list 支持多个绑定的结构（lexer: ','）*/
let_binding
    : OBJECTID ':' TYPEID ASSIGN expr
        {
            @$ = @1; SET_NODELOC(@1);
            /* 构造一个单绑定的 node（具体如何在 cool-tree 表示需按项目定义） */
            $$ = single_LetBinding($1, $3, $5);
        }
    | OBJECTID ':' TYPEID
        {
            @$ = @1; SET_NODELOC(@1);
            $$ = single_LetBinding($1, $3, no_expr());
        }
    ;

let_binding_list
    : let_binding
        { $$ = single_LetBindings($1); }
    | let_binding_list ',' let_binding
        { $$ = append_LetBindings($1, single_LetBindings($3)); }
    ;

/* end of grammar */
%%

/* C/C++ 代码段（第二个 %% 之后） */

void yyerror(char *s) {
    extern char *curr_filename;
    cerr << "\"" << curr_filename << "\", line " << curr_lineno << ": " 
         << s << " at or near ";
    print_cool_token(yychar);
    cerr << endl;
    omerrs++;
    if (omerrs > 50) {
        fprintf(stdout, "More than 50 errors\n");
        exit(1);
    }
}

/* 全局变量（编译器驱动程序可能需要） */
int curr_lineno = 1;
Program ast_root = NULL;
Symbol self_sym;

/* 如果需要在这里进行其他初始化操作，可以在 main / driver 中完成 */
