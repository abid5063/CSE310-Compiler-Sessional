%option noyywrap
%x str_state
%x mul_comment_state
%x single_comment_state 

%{
#include<stdio.h>
#include<stdlib.h>
#include<bits/stdc++.h>
#include<cstring>
#include<string>

#include "2005063.cpp"
#include "y.tab.h"

using namespace std;

int line_count =1;
int capacity=10;
string foundString="";
string tokenString="";
string single_comment="";
string mul_comment ="";
int st=0;
int begin_line=0;
int error_count=0;
int warning_count =0;

FILE *logPrint;
FILE *tokenPrint;
FILE *errorPrint;
FILE *parser;

void yyerror(char* str);

extern SymbolTable *symbolTable;

char* to_upper(char *ptr) {
	char* t = ptr;
    while(*t) {
        *t = toupper(*t);
		t++;
    }
	return ptr;
}



%}


key_words "if"|"for"|"do"|"int"|"float"|"void"|"switch"|"default"|"else"|"while"|"break"|"char"|"double"|"return"|"case"|"continue"|"println"

digit [0-9]
digits {digit}+

floating_point {digits}?(\.{digits})?([Ee][-]?{digits})?



character '[ -~]{-}[\\\']'

special_character '\\\''|'\\\"'|'\\n'|'\\t'|'\\\\'|'\\a'|'\\f'|'\\r'|'\\b'|'\\v'|'\\0'

operators "+"|"-"|"="|"*"|"/"|"%"|"++"|"--"|"<"|"<="|">"|">="|"=="|"!="|"&&"|"||"|"!"|"("|")"|"{"|"}"|"["|"]"|","|";"|"<<"|">>"|"^"


letter [A-Za-z]
letter_ {letter}|_


identifier {letter_}({digits}|{letter_})*

new_line [\n]


more_than_one_char '([ -~][ -~]+)'

no_char ''

dig_first ({digit})+{letter_}({letter_}|digits|floating_point)*

too_dots {digits}(\.){digits}?[Ee]?[+-]?(\.)({digits})

ill_number {digits}?E{digits}*\.{digit}*|{digits}\.

unfinished_char '([ -~]{-}[\'])*|'\\'

white_space [ \t\v\f\r]+




%%
{unfinished_char} {
     error_count++;
    fprintf(logPrint, "Error at line# %d: UNFINISHED_CONST_CHAR %s\n",line_count ,yytext);
}

{too_dots} {
    error_count++;
    fprintf(logPrint, "Error at line# %d: TOO_MANY_DECIMAL_POINTS %s\n",line_count,yytext );
}

{ill_number} {
    error_count++;
    fprintf(logPrint, "Error at line# %d: ILLFORMED_NUMBER %s\n",line_count,yytext );
}



{no_char} {
    error_count++;
    fprintf(logPrint, "Error at line# %d: EMPTY_CONST_CHAR %s\n",line_count ,yytext);

}

{dig_first} {
     error_count++;
    fprintf(logPrint, "Error at line# %d: INVALID_ID_SUFFIX_NUM_PREFIX %s\n",line_count, yytext );
}


{white_space} {
    
}

{key_words} {
	char* kw = new char[yyleng];
	strcpy(kw, yytext);
	
    string ret_str = to_upper(kw);
	string str=ret_str;
		                  char*  nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
							

	    fprintf(logPrint, "Line# %d: Token <%s> Lexeme %s found\n", line_count, nm, yytext);


	if (ret_str == "IF") {
		return IF;
	} else if (ret_str == "ELSE") {
		return ELSE;
	} else if (ret_str == "FOR") {
		SymbolInfo *temp = new SymbolInfo("for", "FOR");
		temp->startLine=line_count;
		temp->endLine=line_count;
	    yylval.symbolInfo = temp;
		return FOR;
	} else if (ret_str == "WHILE") {
		SymbolInfo *temp = new SymbolInfo("while", "WHILE");
		temp->startLine=line_count;
		temp->endLine=line_count;
	    yylval.symbolInfo = temp;
		return WHILE;
	} else if (ret_str == "DO") {
		return DO;
	} else if (ret_str == "BREAK") {
		return BREAK;
	} else if (ret_str == "INT") {
		return INT;
	} else if (ret_str == "CHAR") {
		return CHAR;
	} else if (ret_str == "FLOAT") {
		return FLOAT;
	} else if (ret_str == "DOUBLE") {
		return DOUBLE;
	} else if (ret_str == "VOID") {
		return VOID;
	} else if (ret_str == "RETURN") {
		return RETURN;
	} else if (ret_str == "SWITCH") {
		return SWITCH;
	} else if (ret_str == "CASE") {
		return CASE;
	} else if (ret_str == "BREAK") {
		return BREAK;
	} else if (ret_str == "CONTINUE") {
		return CONTINUE;
	} else if (ret_str == "PRINTLN") {
		return PRINTLN;
	}
	else if (ret_str == "RETURN") {
		return RETURN;
	}
	
}


{digits} {

    string dig = yytext;
	fprintf(logPrint, "Line# %d: Token <CONST_INT> Lexeme %s found\n", line_count, yytext);
	SymbolInfo *temp = new SymbolInfo(dig, "CONST_INT");
	yylval.symbolInfo = temp;
	return CONST_INT;

}

{floating_point} {
	string dig = yytext;
	fprintf(logPrint, "Line# %d: Token <CONST_FLOAT> Lexeme %s found\n", line_count, yytext);
	SymbolInfo *temp = new SymbolInfo(dig, "CONST_FLOAT");
	yylval.symbolInfo = temp;
	return CONST_FLOAT;
}

{special_character} {

string cr = yytext;
	fprintf(logPrint, "Line# %d: Token <CONST_CHAR> Lexeme %c found\n", line_count, yytext[1]);
	SymbolInfo *temp = new SymbolInfo(cr, "CONST_CHAR");
	yylval.symbolInfo = temp;
	return CONST_CHAR;
    }


{character} {
	string cr = yytext;
	fprintf(logPrint, "Line# %d: Token <CONST_CHAR> Lexeme %c found\n", line_count, yytext[1]);
	SymbolInfo *temp = new SymbolInfo(cr, "CONST_CHAR");
	yylval.symbolInfo = temp;
	return CONST_CHAR;

}

{more_than_one_char} {

    error_count++;

    fprintf(logPrint, "Error at line# %d: MULTICHAR_CONST_CHAR %s\n",line_count , yytext);
}





{operators} {
string op = yytext;

	if (op == "+" || op == "-") {
		SymbolInfo *temp = new  SymbolInfo(op, "ADDOP");
		yylval.symbolInfo = temp;
		
		fprintf(logPrint, "Line# %d: Token <ADDOP> Lexeme %s found\n", line_count, yytext);
        return ADDOP;
	
   
	} else if (op == "*" || op == "/" || op == "%") {
        fprintf(logPrint, "Line# %d: Token <MULOP> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "MULOP");
		yylval.symbolInfo = temp;
		return MULOP;


    } else if (op == "++") {
		fprintf(logPrint, "Line# %d: Token <INCOP> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "INCOP");
		yylval.symbolInfo = temp;
		return INCOP;

	} else if (op == "--") {
		fprintf(logPrint, "Line# %d: Token <INCOP> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "DECOP");
		yylval.symbolInfo = temp;
		return DECOP;

	

	} else if (op == "=") {
		fprintf(logPrint, "Line# %d: Token <ASSIGNOP> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "ASSIGNOP");
		yylval.symbolInfo = temp;
		return ASSIGNOP;

    } else if (op == "!") {
		fprintf(logPrint, "Line# %d: Token <NOT> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "NOT");
		yylval.symbolInfo = temp;
		return NOT;

	} else if (op == "&&" || op == "||") {
		fprintf(logPrint, "Line# %d: Token <LOGICOP> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new SymbolInfo(op, "LOGICOP");
		yylval.symbolInfo = temp;
		return LOGICOP;

	} else if (op == "<" || op == "<=" || op == ">" || op == ">=" || op == "==" || op == "!=") {
		fprintf(logPrint, "Line# %d: Token <RELOP> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "RELOP");
		yylval.symbolInfo = temp;
		return RELOP;

	} else if (op == "(") {
		fprintf(logPrint, "Line# %d: Token <LPAREN> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "LPAREN");
		yylval.symbolInfo=temp;
		return LPAREN;
		
	} else if (op == ")") {
		fprintf(logPrint, "Line# %d: Token <RPAREN> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "RPAREN");
		yylval.symbolInfo=temp;
		return RPAREN;


	} else if (op == "[") {
		fprintf(logPrint, "Line# %d: Token <LSQUARE> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "LSQUARE");
		yylval.symbolInfo=temp;
		return LTHIRD;

	} else if (op == "]") {
		fprintf(logPrint, "Line# %d: Token <RSQUARE> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "RSQUARE");
		yylval.symbolInfo=temp;
		return RTHIRD;


	} else if (op == "{") {
		fprintf(logPrint, "Line# %d: Token <LCURL> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "LCURL");
		yylval.symbolInfo=temp;
		return LCURL;
		
	} else if (op == "}") {
		fprintf(logPrint, "Line# %d: Token <RCURL> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "RCURL");
		yylval.symbolInfo=temp;
		return RCURL;

	} else if (op == ",") {
		fprintf(logPrint, "Line# %d: Token <COMMA> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "COMMA");
		yylval.symbolInfo=temp;
		return COMMA;

	} else if (op == ";") {
		fprintf(logPrint, "Line# %d: Token <SEMICOLON> Lexeme %s found\n", line_count, yytext);
		SymbolInfo *temp = new  SymbolInfo(op, "SEMICOLON");
		yylval.symbolInfo=temp;
		return SEMICOLON;
	}
	
}



{identifier} {
  string id=yytext;
  fprintf(logPrint, "Line# %d: Token <ID> Lexeme %s found\n", line_count, yytext);
  SymbolInfo *temp=new SymbolInfo(id, "ID");
  yylval.symbolInfo=temp;
  return ID;
}



[ \n] {line_count++;}

. {if (yytext[0]=='@'){
         //fprintf(logPrint,"Error at line# %d: UNRECOGNIZED_CHAR %s\n", line_count,yytext);
         error_count++;
         }
         }



%%