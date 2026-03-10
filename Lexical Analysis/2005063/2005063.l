%option noyywrap
%x str_state
%x mul_comment_state
%x single_comment_state 

%{
#include<stdio.h>
#include<stdlib.h>
#include<bits/stdc++.h>
#include "2005063.cpp"
#include<cstring>
#include<string>

using namespace std;

int line_count =1;
int capacity=10;
string foundString="";
string single_comment="";
string mul_comment ="";
int st=0;
int error_count=0;
int warning_count =0;
FILE *logPrint;
FILE *tokenPrint;


SymbolTable our_sym_tab(capacity);

char* to_upper(char *ptr) {
	char* t = ptr;
    while(*t) {
        *t = toupper(*t);
		t++;
    }
	return ptr;
}



%}


key_words "if"|"for"|"do"|"int"|"float"|"void"|"switch"|"default"|"else"|"while"|"break"|"char"|"double"|"return"|"case"|"continue"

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

white_space [ \t\v]+



AlphaNumeric [a-zA-Z0-9*]
str_element {AlphaNumeric}*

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
    fprintf(logPrint, "Error at line# %d: ILLFORMED_NUMBER  %s\n",line_count,yytext );
}

{more_than_one_char} {
    error_count++;
    fprintf(logPrint, "Error at line# %d: MULTICHAR_CONST_CHAR %s\n",line_count , yytext);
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
	char* token_ptr = new char[yyleng];
	strcpy(token_ptr, yytext);
	
    char* token_in_uppercase = to_upper(token_ptr);
	fprintf(tokenPrint, "<%s, %s>\n",token_in_uppercase, yytext);
    fprintf(logPrint, "Line# %d: Token <%s> Lexeme %s found\n", line_count, token_in_uppercase, yytext);
	}

{digits} {
    fprintf(tokenPrint, "<CONST_INT, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <CONST_INT> Lexeme %s found\n", line_count, yytext);
}

{floating_point} {
	fprintf(tokenPrint, "<CONST_FLOAT, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <CONST_FLOAT> Lexeme %s found\n", line_count, yytext);
}

{character} {
	fprintf(tokenPrint, "<CONST_CHAR, %c>\n", yytext[1]);
    fprintf(logPrint, "Line# %d: Token <CONST_CHAR> Lexeme %c found\n", line_count, yytext[1]);
}





{operators} {

if (strcmp(yytext, "+") == 0 || strcmp(yytext, "-") == 0) {
    fprintf(tokenPrint, "<ADDOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <ADDOP> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "++") == 0 || strcmp(yytext, "--") == 0) {
    fprintf(tokenPrint, "<INCOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <INCOP> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "*") == 0 || strcmp(yytext, "/") == 0 || strcmp(yytext, "%") == 0) {
    fprintf(tokenPrint, "<MULOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <MULOP> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "<") == 0 || strcmp(yytext, "<=") == 0 || strcmp(yytext, ">") == 0 ||
           strcmp(yytext, ">=") == 0 || strcmp(yytext, "==") == 0 || strcmp(yytext, "!=") == 0) {
    fprintf(tokenPrint, "<RELOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <RELOP> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "=") == 0) {
    fprintf(tokenPrint, "<ASSIGNOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <ASSIGNOP> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "&&") == 0 || strcmp(yytext, "||") == 0) {
    fprintf(tokenPrint, "<LOGICOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <LOGICOP> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "!") == 0) {
    fprintf(tokenPrint, "<NOT, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <NOT> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "(") == 0) {
    fprintf(tokenPrint, "<LPAREN, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <LPAREN> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, ")") == 0) {
    fprintf(tokenPrint, "<RPAREN, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <RPAREN> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "{") == 0) {
    our_sym_tab.enter_scope();
    fprintf(tokenPrint, "<LCURL, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <LCURL> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "}") == 0) {
    our_sym_tab.exit_scope();
    fprintf(tokenPrint, "<RCURL, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <RCURL> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "[") == 0) {
    fprintf(tokenPrint, "<LSQUARE, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <LSQUARE> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, "]") == 0) {
    fprintf(tokenPrint, "<RSQUARE, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <RSQUARE> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, ",") == 0) {
    fprintf(tokenPrint, "<COMMA, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <COMMA> Lexeme %s found\n", line_count, yytext);
} else if (strcmp(yytext, ";") == 0) {
    fprintf(tokenPrint, "<SEMICOLON, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <SEMICOLON> Lexeme %s found\n", line_count, yytext);
}
else if (strcmp(yytext, ">>") == 0) {
    fprintf(tokenPrint, "<BITOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <BITOP> Lexeme %s found\n", line_count, yytext);
}
else if (strcmp(yytext, "<<") == 0) {
    fprintf(tokenPrint, "<BITOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <BITOP> Lexeme %s found\n", line_count, yytext);
}

else if (strcmp(yytext, "^") == 0) {
    fprintf(tokenPrint, "<BITOP, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <BITOP> Lexeme %s found\n", line_count, yytext);
}

}


{identifier} {
  fprintf(tokenPrint, "<ID, %s>\n", yytext);
    fprintf(logPrint, "Line# %d: Token <ID> Lexeme %s found\n", line_count, yytext);

    SymbolInfo* tem=our_sym_tab.current_table->loock_up(yytext);
    if (tem!=NULL)
     fprintf(logPrint,"\t%s already exists in the current ScopeTable\n",yytext);
     else{
    our_sym_tab.Insert(yytext, "ID");
    our_sym_tab.print_all(logPrint);
     }
}

\" {
	BEGIN str_state;
	//string foundWord = yytext;
	//foundString += foundWord;
}


<str_state>\" {
        char* nm;
         nm=(char*)malloc(foundString.size()+1);
            memcpy(nm, foundString.c_str(),foundString.size()+1);
            if(st==0){
        fprintf(tokenPrint, "<SINGLE LINE STRING,%s>",nm);
        fprintf(logPrint, "Line# %d: Token <SINGLE LINE STRING> Lexeme \"%s\" found\n", line_count, nm);}
        else{
            fprintf(tokenPrint, "<MULTI LINE STRING,%s>",nm);
        fprintf(logPrint, "Line# %d: Token <MULTI LINE STRING> Lexeme \"%s\" found\n", line_count, nm);
          st=0;
        }
		BEGIN INITIAL;
		foundString = "";
	}
    


<str_state>. {
		foundString+=yytext;
	}


<str_state>\\[\r]?\n {
    line_count++;
    fprintf(logPrint, "%s",yytext);
    st=1;
}
<str_state>\n {
    error_count++;
    fprintf(logPrint, "Error at line# %d: UNFINISHED_STRING %s",line_count, yytext );
    error_count++;
    line_count++;
    foundString="";
    BEGIN INITIAL;
}
<str_state>\\{letter} {
		string foundToken = yytext;
		

		char c = yytext[1];
		if (c == 't') {
			foundString += "\t";
		} else if (c == 'n') {
			foundString += "\n";
		} else if (c == 'v') {
			foundString += "\v";
		} else if (c == 'r') {
			foundString += "\r";
		} else if (c == 'b') {
			foundString += "\b";
		} else if (c == 'f') {
			foundString += "\f";
		} else if (c == '\\') {
			foundString += "\\";
		} else if (c == '0') {
			foundString += '\0';
		} else {
			foundString += foundToken;
		}
	}





"//" {
	BEGIN single_comment_state;
}
<single_comment_state>\n {
		BEGIN INITIAL;
        char* nm;
         nm=(char*)malloc(single_comment.size()+1);
            memcpy(nm, single_comment.c_str(),single_comment.size()+1);
	    fprintf(logPrint,"Line# %d: Token <SINGLE LINE COMMENT> Lexeme <%s> found \n",line_count, nm);
        line_count++;
	}


<single_comment_state>\\[\r]?\n {
    single_comment+=yytext;
    line_count++;
  }

<single_comment_state>. {
		single_comment+=yytext;
	}





\/\* {
	BEGIN mul_comment_state;
}

<mul_comment_state>\*\/ {

		char* nm;
        nm=(char*)malloc(mul_comment.size()+1);
        memcpy(nm, mul_comment.c_str(),mul_comment.size()+1);
        fprintf(logPrint,"Line# %d: Token <MULTI LINE COMMENT> Lexeme <%s> found \n",line_count, nm);

		BEGIN INITIAL;
		
	}

<mul_comment_state>\n {
        line_count++;
		mul_comment+="\n";
	}

<mul_comment_state><<EOF>> {
		fprintf(logPrint, "Error at line# %d: UNFINISHED_COMMENT %s\n", line_count,yytext);
        error_count++;
        our_sym_tab.print_all(logPrint);
         fprintf(logPrint, "Total lines: %d\n", line_count);
    fprintf(logPrint, "Total errors: %d", error_count);
    
        exit(1);
	}

<mul_comment_state>. {
		mul_comment+=yytext;
	}


    





[ \n] {line_count++;}
[\t]+ {}
. {if (yytext[0]=='@')
         fprintf(logPrint,"Error at line# %d: UNRECOGNIZED_CHAR %s\n", line_count,yytext);
         }



%%
int main(int argc,char *argv[]){
 
 if(argc!=2){
  printf("Please provide input file name and try again\n");
  return 0;
 }
 
 FILE *fin=fopen(argv[1],"r");
 if(fin==NULL){
  printf("Cannot open specified file\n");
  return 0;
 }
 

 logPrint=fopen("2005063_log.txt","w");
 tokenPrint=fopen("2005063_token.txt","w");

 yyin= fin;
 yylex();




our_sym_tab.print_all(logPrint);
 fprintf(logPrint, "Total lines: %d\n", line_count);
    fprintf(logPrint, "Total errors: %d", error_count);
 fclose(yyin);
 fclose(logPrint);
 fclose(tokenPrint);
 return 0;
}