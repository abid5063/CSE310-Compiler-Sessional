//%define api.value.type{symbolInfo*}

%{
#include<bits/stdc++.h>

#include "2005063.cpp"
#include "genarate_asm.cpp"


using namespace std;

int yyparse(void);
int yylex(void);

extern FILE *yyin;



extern int line_count;
extern int error_count;

SymbolTable *symbolTable = new SymbolTable(11);

FILE *fp;

extern FILE *logPrint;
extern FILE *errorPrint;
extern FILE* parser;
FILE* asm_file;

vector<SymbolInfo*> parameters;

vector<SymbolInfo*> arguments;

SymbolInfo* root;

void parse_pnt(SymbolInfo* x, int sp){
	
    for(int i=0;i<sp;i++){fprintf(parser," ");}

	string str=x->get_name()+" : " +x->get_type();
	str+="\t<line: "+to_string(x->startLine)+","+to_string(x->endLine)+">";

    fprintf(parser,"%s\n",str.c_str());
	
	
	    for(int j=0;j<x->child.size();j++){
			//cout<<x->child[j]->get_name();
 		    parse_pnt(x->child[j],sp+1);
			
 	    }
    

	//if (x)delete x;

}




void yyerror(const char *s)
{
	error_count++;
	
	fprintf(logPrint, "Error at line no %d : syntax error \n",line_count);
	fprintf(errorPrint, "line# %d: syntax error \n", line_count);
	return;
}

string dtype = "";


%}

%union {
	SymbolInfo *symbolInfo;
}

%token<symbolInfo> IF ELSE FOR WHILE DO BREAK INT CHAR FLOAT DOUBLE VOID RETURN SWITCH CASE DEFAULT CONTINUE PRINTLN
%token<symbolInfo> ADDOP INCOP DECOP MULOP RELOP ASSIGNOP LOGICOP NOTOP LPAREN RPAREN LCURL RCURL LTHIRD RTHIRD COMMA SEMICOLON NOT
%token<symbolInfo> ID CONST_INT CONST_FLOAT CONST_CHAR




%type <symbolInfo> start program unit var_declaration type_specifier declaration_list func_declaration
%type <symbolInfo> func_definition variable parameter_list error

%type <symbolInfo> expression_statement compound_statement statements unary_expression factor statement
%type <symbolInfo> expression logic_expression simple_expression rel_expression term arguments argument_list
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE


%%

start : program 
	{
		cout << "r1 " << "\n";
	    string str="";
        str+="start : program  \n";
		char* nm;
        nm=(char*)malloc(str.size()+1);
        memcpy(nm, str.c_str(),str.size()+1);
        fprintf(logPrint, "%s", nm);


		$$ = new SymbolInfo("start", "program");
		$$->addChildren($1);

        root=$$;
		
		delete symbolTable;
	}
	;



program : program unit {cout << "r2" << "\n";
            string str="";
        str+="program : program unit \n";
		char* nm;
        nm=(char*)malloc(str.size()+1);
        memcpy(nm, str.c_str(),str.size()+1);
        fprintf(logPrint, "%s", nm);
	      
			
			$$ = new SymbolInfo("program", "program unit");
		$$->addChildren({$1,$2});
		}
		| unit {cout << "r3 " << "\n";
			     string str="";
        str+="program : unit \n";
		char* nm;
        nm=(char*)malloc(str.size()+1);
        memcpy(nm, str.c_str(),str.size()+1);
        fprintf(logPrint, "%s", nm);
			$$ = new SymbolInfo("program", "unit");
		$$->addChildren($1);
		}
		;
	
unit : var_declaration {cout << "r4" << "\n";
        string str="";
        str+="unit : var_declaration \n";
		char* nm;
        nm=(char*)malloc(str.size()+1);
        memcpy(nm, str.c_str(),str.size()+1);
        fprintf(logPrint, "%s", nm);
		
		$$ = new SymbolInfo("unit", "var_declaration");
		$$->addChildren($1);
	}

    | func_declaration {cout << "r5 " << "\n";

		string str="";
        str+="unit : func_declaration \n";
		char* nm;
        nm=(char*)malloc(str.size()+1);
        memcpy(nm, str.c_str(),str.size()+1);
        fprintf(logPrint, "%s", nm);


		$$ = new SymbolInfo("unit", "func_declaration");
		$$->addChildren($1);
	}
    | func_definition {cout << "r6 " << "\n";
        
		string str="";
        str+="unit : func_defination \n";
		char* nm;
        nm=(char*)malloc(str.size()+1);
        memcpy(nm, str.c_str(),str.size()+1);
        fprintf(logPrint, "%s", nm);
		
		$$ = new SymbolInfo("unit", "func_definition");
		$$->addChildren($1);


	}
    ;
     
func_declaration : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON {cout << "r6 " << "\n";
                    
	                string str="func_declaration : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON \n";
		            char* nm=(char*)malloc(str.size()+1);
                    memcpy(nm, str.c_str(),str.size()+1);
                    fprintf(logPrint, "%s", nm);
					
                    $$ = new SymbolInfo("func_declaration", "type_specifier ID LPAREN parameter_list RPAREN SEMICOLON"); 

                    // $3=new SymbolInfo("LPAREN","(");
					$3->startLine=line_count;
					$3->endLine =line_count;
                    // $5=new SymbolInfo("RPAREN",")");
					$5->startLine=line_count;
					$5->endLine =line_count;

					$$->addChildren({$1, $2,$3,  $4, $5 , $6});
					
					
						symbolTable->Insert($2->get_name(), $2->get_type());

						$2->set_parameter_cnt(parameters.size());
						$2->setDtp($1->get_name());						
					 

					parameters.clear();
				}
				| type_specifier ID LPAREN RPAREN SEMICOLON {
					cout << "r7 " << "\n";
					string str="func_declaration : type_specifier ID LPAREN RPAREN SEMICOLON \n";
		            char* nm=(char*)malloc(str.size()+1);
                    memcpy(nm, str.c_str(),str.size()+1);
                    fprintf(logPrint, "%s", nm);
					
					$$ = new SymbolInfo("func_declaration", "type_specifier ID LPAREN RPAREN SEMICOLON");
					// $3=new SymbolInfo("LPAREN","(");
					$3->startLine=line_count;
					$3->endLine =line_count;
                    // $4=new SymbolInfo("RPAREN",")");
					$4->startLine=line_count;
					$4->endLine =line_count; 
					$$->addChildren({$1, $2,$3, $4, $5});

					
						symbolTable->Insert($2->get_name(), $2->get_type());
						$2->setDtp($1->get_name());
					
				}
				;
		 
func_definition : type_specifier ID LPAREN parameter_list RPAREN {cout << "r8 " << "\n";
	string str=""; char* nm;
			

				symbolTable->Insert($2->get_name(), $2->get_type());
				$2->setDtp($1->get_name());
				$2->set_parameter_cnt(parameters.size());
			 
			}
			compound_statement {cout << "r9 " << "\n";
			string str=""; char* nm;
			
			
			str="func_definition : type_specifier ID LPAREN parameter_list RPAREN compound_statement \n";
		                nm=(char*)malloc(str.size()+1);
                        memcpy(nm, str.c_str(),str.size()+1);
                        fprintf(logPrint, "%s", nm);
						
			$$ = new SymbolInfo("func_definition", "type_specifier ID LPAREN parameter_list RPAREN compound_statement"); 
			// $3=new SymbolInfo("LPAREN","(");
					$3->startLine=line_count;
					$3->endLine =line_count;
                    // $5=new SymbolInfo("RPAREN",")");
					$5->startLine=line_count;
					$5->endLine =line_count;

			int parameter_cnt= parameters.size();
			for(int i=0; i<parameter_cnt;i++) {
				SymbolInfo *tem = parameters.at(i);
				symbolTable->look_up($2->get_name())->addParameters(tem->get_name());
			}
			$$->addChildren({$1, $2, $3, $4, $5, $7});


			parameters.clear();
			
		}

		| type_specifier ID LPAREN RPAREN {cout << "r10 " << "\n";
			string str=""; char* nm;
			
				symbolTable->Insert($2->get_name(), $2->get_type());

				$2->setDtp($1->get_name());
			
		}
		compound_statement {cout << "r11 " << "\n";
			string str=""; char* nm;
			
			str="func_definition : type_specifier ID LPAREN RPAREN compound_statement \n";
		                nm=(char*)malloc(str.size()+1);
                        memcpy(nm, str.c_str(),str.size()+1);
                        fprintf(logPrint, "%s", nm);
						
			$$ = new SymbolInfo("func_definition", "type_specifier ID LPAREN RPAREN compound_statement"); 
			// $3=new SymbolInfo("LPAREN","(");
					$3->startLine=line_count;
					$3->endLine =line_count;
                    // $4=new SymbolInfo("RPAREN",")");
					$4->startLine=line_count;
					$4->endLine =line_count;
			
					$$->addChildren({$1, $2,$3,  $4, $6});
		
		}
 		;				


parameter_list  : parameter_list COMMA type_specifier ID {cout << "r12 " << "\n";
	                string str=""; char* nm;

					    str="parameter_list : parameter_list COMMA type_specifier ID \n";
		                nm=(char*)malloc(str.size()+1);
                        memcpy(nm, str.c_str(),str.size()+1);
                        fprintf(logPrint, "%s", nm);
					

					SymbolInfo *temp = new SymbolInfo($4->get_name(), $3->get_name());

					
					$$ = new SymbolInfo("parameter_list","parameter_list COMMA type_specifier ID"); 
					$$->addChildren({$1, $2,$3,  $4});

					parameters.push_back(temp);

				}
				| parameter_list COMMA type_specifier {cout << "r13 " << " \n";
					string str=""; char* nm;
					
					str="parameter_list : parameter_list COMMA type_specifier \n";
		                nm=(char*)malloc(str.size()+1);
                        memcpy(nm, str.c_str(),str.size()+1);
                        fprintf(logPrint, "%s", nm);

					SymbolInfo *temp = new SymbolInfo("", $3->get_name());

					

					$$ = new SymbolInfo("parameter_list","parameter_list COMMA type_specifier"); 
					$$->addChildren({$1, $2,$3});

					parameters.push_back(temp);
				}

				| type_specifier ID {
					cout << "r14 " << "\n";
					string str=""; char* nm;
                    str="parameter_list : type_specifier ID \n";
		                nm=(char*)malloc(str.size()+1);
                        memcpy(nm, str.c_str(),str.size()+1);
                        fprintf(logPrint, "%s", nm);


					SymbolInfo *temp = new SymbolInfo($2->get_name(), $1->get_name());

					

					$$ = new SymbolInfo("parameter_list","type_specifier ID"); 
					$$->addChildren({$1, $2});

					parameters.push_back(temp);
				}

				| type_specifier {cout << "r15 " << "\n";
					string str=""; char* nm;
					str="parameter_list : type_specifier \n";
		                nm=(char*)malloc(str.size()+1);
                        memcpy(nm, str.c_str(),str.size()+1);
                        fprintf(logPrint, "%s", nm);

					$$ = new SymbolInfo("parameter_list","type_specifier"); 
					$$->addChildren($1);

					SymbolInfo *temp = new SymbolInfo("", $1->get_name());

					parameters.push_back(temp);
				} 
				;

 		
compound_statement : LCURL {
	                    cout << "r16 " << "\n";
	                    string str=""; char* nm;
						symbolTable->enter_scope();

						int parameter_count = parameters.size();
						int i = 0;
						for(i=0;i<parameter_count;i++){
							SymbolInfo *temp = parameters.at(i);
							symbolTable->Insert(temp->get_name(), "ID");
							
													
						}
						$1->startLine=line_count;
					        $1->endLine=line_count;
					}

					statements RCURL {cout << "r17 " << "\n";
						string str=""; char* nm;
						str="compound_statement : LCURL statements RCURL \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
				
					symbolTable->print_all(logPrint);

					symbolTable->exit_scope();
					
					$$ = new SymbolInfo("compound_statement","LCURL statements RCURL"); 
					
					$4->startLine=line_count;
					$4->endLine=line_count;

					$$->addChildren({$1,$3,$4});
					
				}
				| LCURL {cout << "r18 " << "\n";
					string str=""; char* nm;
					symbolTable->enter_scope();
					$1->startLine=line_count;
					        $1->endLine=line_count;
				}
				RCURL {cout << "r19 " << "\n";
					string str=""; char* nm;
					str="compound_statement : LCURL RCURL \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							$3->startLine=line_count;
					        $3->endLine=line_count;
							
					$$ = new SymbolInfo("compound_statement","LCURL RCURL"); 
					$$->addChildren({$1,$3});
					symbolTable->print_all(logPrint);
					symbolTable->exit_scope();
				}
				;
 		    
var_declaration : type_specifier declaration_list SEMICOLON {cout << "r20" << "\n";
	                string str=""; char* nm;

					str="var_declaration : type_specifier declaration_list SEMICOLON \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
					
					
					
					$$ = new SymbolInfo("var_declaration","type_specifier declaration_list SEMICOLON"); 
					$$->addChildren({$1,$2,$3});
					dtype = "";

				}
 				;
 		 
type_specifier	: INT {cout << "r21 " << "\n";
	                string str=""; char* nm;

					str="type_specifier : INT \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
							fprintf(logPrint, "%s", nm);
							cout << "r21 " << "\n";
                            
					$$ = new SymbolInfo("type_specifier","INT"); 
				    $1=new SymbolInfo("INT","int");
					$1->startLine=line_count;
					$1->endLine=line_count;
					$$->addChildren($1);
					
					dtype = "int";
				}
 				| FLOAT {cout << "r22 " << "\n";
					string str=""; char* nm;
					str="type_specifier : FLOAT \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
					$$ = new SymbolInfo("type_specifier","FLOAT"); 
					$1=new SymbolInfo("FLOAT","float");
					$1->startLine=line_count;
					$1->endLine=line_count;
					$$->addChildren($1);
					
					dtype = "float";
				}
 				| VOID {cout << "r23 " << "\n";
					string str=""; char* nm;
					str="type_specifier : VOID \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
					$$ = new SymbolInfo("type_specifier","VOID"); 
					$1=new SymbolInfo("VOID","void");
					$1->startLine=line_count;
					$1->endLine=line_count;
					$$->addChildren($1);
					
					dtype = "void";
				}
 				;
 		
declaration_list : declaration_list COMMA ID {cout << "r24 " << "\n";
	                string str=""; char* nm;

					symbolTable->Insert($3->get_name(), $3->get_type(), dtype, 1);
                    
					str="declaration_list : declaration_list COMMA ID \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
					$$ = new SymbolInfo("declaration_list","declaration_list COMMA ID"); 
					// $3=new SymbolInfo("ID",$3->get_name());

					$3->startLine=line_count;
					$3->endLine=line_count;
					
					$$->addChildren({$1, $2,$3});

				}
				| declaration_list COMMA ID LTHIRD CONST_INT RTHIRD {cout << "r25 " << "\n";
                    string str=""; char* nm;

					symbolTable->Insert($3->get_name(), $3->get_type(), dtype, 2);

                    str="declaration_list : declaration_list COMMA ID LSQUARE CONST_INT RSQUARE \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							

					$$ = new SymbolInfo("declaration_list","declaration_list COMMA ID LSQUARE CONST_INT RSQUARE"); 
					// $3=new SymbolInfo("ID",$3->get_name());
					$3->startLine=line_count;
					$3->endLine=line_count;

					//$5=new SymbolInfo("CONST_INT","const_int");
					$5->startLine=line_count;
					$5->endLine=line_count;
		
					$$->addChildren({$1, $2,$3, $4, $5, $6});
				}
 		  		| ID {cout << "r26 " << "\n";
					
					string str=""; char* nm;
					symbolTable->Insert($1->get_name(), $1->get_type(), dtype, 1);

					$$ = new SymbolInfo("declaration_list","ID"); 
					//$1=new SymbolInfo("ID",$1->get_name());
					$1->startLine=line_count;
					$1->endLine=line_count;
					$$->addChildren($1);
					str="declaration_list : ID \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);

				} 
				
 		  		| ID LTHIRD CONST_INT RTHIRD {
					cout << "r27 " << "\n";
                    string str=""; char* nm;
					symbolTable->Insert($1->get_name(), $1->get_type(), dtype, 2);
                    str="declaration_list : ID LSQUARE CONST_INT RSQUARE \n" ;
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
					$$ = new SymbolInfo("declaration_list","ID LSQUARE CONST_INT RSQUARE"); 
					//$1=new SymbolInfo("ID",$1->get_name());
					$1->startLine=line_count;
					$1->endLine=line_count;

					//$3=new SymbolInfo("CONST_INT","const_int");
					$3->startLine=line_count;
					$3->endLine=line_count;
					$$->addChildren({$1,$2,$3,$4});
				}
 		  		;

statements : statement {cout << "r28 " << "\n";
	            string str=""; char* nm; 
				str= "statements : statement \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
				$$ = new SymbolInfo("statements","statement"); 
					
					$$->addChildren($1);
			}
			| statements statement {cout << "r29 " << "\n";
				string str=""; char* nm; 
				str= "statements : statements statement \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
				$$ = new SymbolInfo("statements","statements statement"); 
					
					$$->addChildren({$1,$2});
			}
	   		;
	   
statement : var_declaration {cout << "r30 " << "\n";
	string str=""; char* nm; 
            str= "statement : var_declaration \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("statement","var_declaration"); 
					
					$$->addChildren($1);
		}
		| expression_statement {
			cout << "r31 " << "\n";
			string str=""; char* nm; 
            str= "statement : expression_statement \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							

			$$ = new SymbolInfo("statement","expression_statement"); 
					
					$$->addChildren($1);
		}
		| compound_statement {
			cout << "r32" << "\n";
			string str=""; char* nm; 
            str= "statement : compound_statement \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
            $$ = new SymbolInfo("statement","compound_statement"); 
					$$->addChildren($1);
		}
		| FOR LPAREN expression_statement expression_statement expression RPAREN statement {
			cout << "r33 " << "\n";
			string str=""; char* nm; 
			
			str= "statement : FOR LPAREN expression_statement expression_statement expression RPAREN statement \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							

			$$ = new SymbolInfo("statement","FOR LPAREN expression_statement expression_statement expression RPAREN statement"); 
			// $2=new SymbolInfo("LPAREN","(");
					$2->startLine=line_count;
					$2->endLine =line_count;
                    // $6=new SymbolInfo("RPAREN",")");
					$6->startLine=line_count;
					$6->endLine =line_count;
					
					$$->addChildren({$1,$2,$3,$4,$5,$6,$7});
		}
		| IF LPAREN expression RPAREN statement %prec LOWER_THAN_ELSE {
			cout << "r34 " << "\n";
			string str=""; char* nm; 
			str= "statement : IF LPAREN expression RPAREN statement \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("statement","IF LPAREN expression RPAREN statement"); 
			        $1=new SymbolInfo("if","IF");
					$1->startLine=line_count;
					$1->endLine =line_count;
			// $2=new SymbolInfo("LPAREN","(");
					$2->startLine=line_count;
					$2->endLine =line_count;
                    // $4=new SymbolInfo("RPAREN",")");
					$4->startLine=line_count;
					$4->endLine =line_count;
					
					$$->addChildren({$1,$2,$3,$4,$5});



		}
		| IF LPAREN expression RPAREN statement ELSE statement {
			cout << "r35 " << "\n";
			string str=""; char* nm;
			
			str= "statement : IF LPAREN expression RPAREN statement ELSE statement \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							

			$$ = new SymbolInfo("statement","IF LPAREN expression RPAREN statement ELSE statement"); 

                     $1=new SymbolInfo("if","IF");
					$1->startLine=line_count;
					$1->endLine =line_count;
			// $2=new SymbolInfo("LPAREN","(");
					$2->startLine=line_count;
					$2->endLine =line_count;
                    // $4=new SymbolInfo("RPAREN",")");
					$4->startLine=line_count;
					$4->endLine =line_count;
					
					$$->addChildren({$1,$2,$3,$4,$5,$6,$7});
		}

		| WHILE LPAREN expression RPAREN statement {
			cout << "r36 " << "\n";
			string str=""; char* nm;
			str= "statement : WHILE LPAREN expression RPAREN statement \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("statement","WHILE LPAREN expression RPAREN statement"); 
			// $2=new SymbolInfo("LPAREN","(");
					$2->startLine=line_count;
					$2->endLine =line_count;
                    // $4=new SymbolInfo("RPAREN",")");
					$4->startLine=line_count;
					$4->endLine =line_count;
					
					$$->addChildren({$1,$2,$3,$4,$5});
		}
		| PRINTLN LPAREN ID RPAREN SEMICOLON {
			cout << "r37 " << "\n";
			string str=""; char* nm;
            str= "statement : PRINTLN LPAREN ID RPAREN SEMICOLON \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);

			

			$$ = new SymbolInfo("statement","PRINTLN LPAREN ID RPAREN SEMICOLON"); 
				    $1=new SymbolInfo("PRINTLN","println");
					$1->startLine=line_count;
					$1->endLine=line_count;

					// $2=new SymbolInfo("LPAREN","(");
					$2->startLine=line_count;
					$2->endLine=line_count;

					// $3=new SymbolInfo("ID",$3->get_name());
					$3->startLine=line_count;
					$3->endLine=line_count;

					// $4=new SymbolInfo("RPAREN",")");
					$4->startLine=line_count;
					$4->endLine=line_count;

					// $5=new SymbolInfo("SEMICOLON",";");
					$5->startLine=line_count;
					$5->endLine=line_count;

					$$->addChildren({$1,$2,$3,$4,$5});

		}
		| RETURN expression SEMICOLON {
			cout << "r38 " << "\n";
			string str=""; char* nm;
			str= "statement : RETURN expression SEMICOLON \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("statement","RETURN expression SEMICOLON"); 
					$1=new SymbolInfo("RETURN","return");
					$1->startLine=line_count;
					$1->endLine=line_count;

					


					// $3=new SymbolInfo("SEMICOLON",";");
					$3->startLine=line_count;
					$3->endLine=line_count;

					$$->addChildren({$1,$2,$3});
		}
		;
	  
expression_statement : SEMICOLON {
	cout << "r39 " << "\n";
	                    string str=""; char* nm;
						str= "expression_statement : SEMICOLON \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
						$$ = new SymbolInfo("expression_statement","SEMICOLON"); 
						// $1=new SymbolInfo("SEMICOLON",";");
					$1->startLine=line_count;
					$1->endLine=line_count;

					$$->addChildren($1);
					}			
					| expression SEMICOLON {
						cout << "r1 " << "\n";
						string str=""; char* nm;
						str= "expression_statement : expression SEMICOLON \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
						$$ = new SymbolInfo("expression_statement","expression SEMICOLON"); 
						// $2=new SymbolInfo("SEMICOLON",";");
					$2->startLine=line_count;
					$2->endLine=line_count;


					$$->addChildren({$1,$2});
					}
					;
	  
variable : ID {
	cout << "r40 " << "\n";
	        string str=""; char* nm;
			str= "variable : ID \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);

			
			$$ = new SymbolInfo("variable","ID"); 
						// $1=new SymbolInfo("ID",$1->get_name());
					$1->startLine=line_count;
					$1->endLine=line_count;
					$$->addChildren($1);
			
		}
		| ID LTHIRD expression RTHIRD 
		{
			cout << "r41 " << "\n";
			string str=""; char* nm;
		    str= "variable : ID LSQUARE expression RSQUARE \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
						

			$$ = new SymbolInfo("variable","ID LSQUARE expression RSQUARE"); 
						// $1=new SymbolInfo("ID",$1->get_name());
					$1->startLine=line_count;
					$1->endLine=line_count;

					// $2=new SymbolInfo("LSQUARE","[");
					$2->startLine=line_count;
					$2->endLine=line_count;

                    // $4=new SymbolInfo("RSQUARE","]");
					$4->startLine=line_count;
					$4->endLine=line_count;

					$$->addChildren({$1,$2,$3,$4});
		}
		;
	 
expression : logic_expression {
	cout << "r42 " << "\n";
                    string str=""; char* nm;
	                str= "expression : logic_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);

					$$ = new SymbolInfo("expression","logic_expression"); 
					$$->addChildren($1);
 			}
			| variable ASSIGNOP logic_expression {
				cout << "r43 " << "\n";
				string str=""; char* nm;
				string variableName;
				string functionName;
                
				str= "expression : variable ASSIGNOP logic_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);

				if ($1->get_type() == "ARRAY_VAR") {
					int position = $1->get_name().find('[');
					variableName = $1->get_name().substr(0,position);
				} else if($1->get_type() == "ID") {
					variableName = $1->get_name();
				}
				dtype = "";
				

				$$ = new SymbolInfo("expression","variable ASSIGNOP logic_expression"); 
				// $2=new SymbolInfo("ASSIGNOP","=");
					$2->startLine=line_count;
					$2->endLine=line_count;
					$$->addChildren({$1,$2,$3});
			}	
			;
			
logic_expression : rel_expression {
	cout << "r44 " << "\n";
	                string str=""; char* nm;
					str=  "logic_expression : rel_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);

					$$ = new SymbolInfo("logic_expression","rel_expression"); 
				
					$$->addChildren($1);
				}
				| rel_expression LOGICOP rel_expression {
					cout << "r1 " << "\n";
					string str=""; char* nm;
					str=  "logic_expression : rel_expression LOGICOP rel_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
							$$ = new SymbolInfo("logic_expression","rel_expression LOGICOP rel_expression"); 
				// $2=new SymbolInfo("LOGICOP",$2->get_name());
					$2->startLine=line_count;
					$2->endLine=line_count;
					$$->addChildren({$1,$2,$3});
				} 	
				;
			
rel_expression	: simple_expression {
	cout << "r45" << "\n";
	            string str=""; char* nm;
					str=  "rel_expression : simple_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
				$$ = new SymbolInfo("rel_expression","simple_expression"); 
				
					$$->addChildren($1);
				}
				| simple_expression RELOP simple_expression	{
					cout << "r46 " << "\n";
					string str=""; char* nm;
					str=  "rel_expression : simple_expression RELOP simple_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
					$$ = new SymbolInfo("rel_expression","simple_expression RELOP simple_expression"); 
				// $2=new SymbolInfo("RELOP",$2->get_name());
					$2->startLine=line_count;
					$2->endLine=line_count;
					$$->addChildren({$1,$2,$3});
				}
				;
				
simple_expression : term {
	cout << "r47" << "\n";
	                string str=""; char* nm;
					str=  "simple_expression : term \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
					$$ = new SymbolInfo("simple_expression","term"); 
				
					$$->addChildren($1);
				}
				| simple_expression ADDOP term {
					cout<<"r48"<<"\n";
					string str=""; char* nm;
					str=  "simple_expression : simple_expression ADDOP term \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
					$$ = new SymbolInfo("simple_expression","simple_expression ADDOP term"); 
				// $2=new SymbolInfo("ADDOP",$2->get_name());
					$2->startLine=line_count;
					$2->endLine=line_count;
					$$->addChildren({$1,$2,$3});
				} 
				
				;
					
term :	unary_expression {
	cout << "r50 " << "\n";
	string str=""; char* nm;
					str=  "term : unary_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
		$$ = new SymbolInfo("term","unary_expression"); 
				
					$$->addChildren($1);
	}
    |  term MULOP unary_expression {
		cout << "r51 " << "\n";
		string str=""; char* nm;
					str=  "term : term MULOP unary_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);

		$$ = new SymbolInfo("term","term MULOP unary_expression"); 
				    // $2=new SymbolInfo("MULOP",$2->get_name());
					$2->startLine=line_count;
					$2->endLine=line_count;
					$$->addChildren({$1,$2,$3});
	}
    ;

unary_expression : ADDOP unary_expression {
	cout << "r52 " << "\n";
	string str=""; char* nm;
	str=  "unary_expression : ADDOP unary_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("unary_expression","ADDOP unary_expression"); 
				    // $1=new SymbolInfo("ADDOP",$1->get_name());
					$1->startLine=line_count;
					$1->endLine=line_count;
					$$->addChildren({$1,$2});
		}  
		| NOT unary_expression {
			cout << "r53 " << "\n";
			string str=""; char* nm;
	str=  "unary_expression : NOT unary_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("unary_expression","NOT unary_expression"); 
				    // $1=new SymbolInfo("NOT","!");
					$1->startLine=line_count;
					$1->endLine=line_count;
					$$->addChildren({$1,$2});
		}
		| factor {
			cout << "r54 " << "\n";
			string str=""; char* nm;
	str=  "unary_expression : factor \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("unary_expression","factor"); 
				    
					$$->addChildren($1);
		} 
		;
	
factor	: variable {
	cout << "r55 " << "\n";
	        string str=""; char* nm;
	str=  "factor : variable \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("factor","variable"); 
				    
					$$->addChildren($1);
		}
		| ID LPAREN argument_list RPAREN {
			cout << "r56 " << "\n";
			string str=""; char* nm;
	                        str=  "factor : ID LPAREN argument_list RPAREN \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			
			arguments.clear();

			
			$$ = new SymbolInfo("factor","ID LPAREN argument_list RPAREN"); 
				    //$1=new SymbolInfo("ID",$1->get_name());
					$1->startLine=line_count;
					$1->endLine=line_count;
				    
					//$2=new SymbolInfo("LPAREN","(");
					$2->startLine=line_count;
					$2->endLine=line_count;

					//$4=new SymbolInfo("RPAREN",")");
					$4->startLine=line_count;
					$4->endLine=line_count;
				
					$$->addChildren({$1,$2,$3,$4});
		}
		| LPAREN expression RPAREN {
			cout << "r57 " << "\n";
			string str=""; char* nm;
	                        str=  "factor : LPAREN expression RPAREN \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
		$$ = new SymbolInfo("factor","LPAREN expression RPAREN"); 
				    
					// $1=new SymbolInfo("LPAREN","(");
					$1->startLine=line_count;
					$1->endLine=line_count;

					// $3=new SymbolInfo("RPAREN",")");
					$3->startLine=line_count;
					$3->endLine=line_count;
				
					$$->addChildren({$1,$2,$3});
		}
		| CONST_INT {
			cout << "r58" << "\n";
			string str=""; char* nm;
	                        str=  "factor : CONST_INT \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("factor","CONST_INT");
				    
					// $1=new SymbolInfo("CONST_INT","const_int");
					$1->startLine=line_count;
					$1->endLine=line_count;
				
					$$->addChildren($1);
		}
		| CONST_FLOAT {
			cout << "r59 " << "\n";
			string str=""; char* nm;
	                        str=  "factor : CONST_FLOAT \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("factor","CONST_FLOAT"); 
			//$1=new SymbolInfo("CONST_FLOAT","const_float");
					$1->startLine=line_count;
					$1->endLine=line_count;
				
					$$->addChildren($1);
		}
		| variable INCOP {
			cout << "r60 " << "\n";
			string str=""; char* nm;
	                        str=  "factor : variable INCOP \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("factor","variable INCOP"); 
			//$2=new SymbolInfo("INCOP","++");
					$2->startLine=line_count;
					$2->endLine=line_count;
				
					$$->addChildren({$1,$2});
		}
		| variable DECOP {
			cout << "r61 " << "\n";
			string str=""; char* nm;
	                        str=  "factor : variable DECOP \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			$$ = new SymbolInfo("factor","variable DECOP"); 
			//$2=new SymbolInfo("DECOP","++");
					$2->startLine=line_count;
					$2->endLine=line_count;
				
					$$->addChildren({$1,$2});
		}
		;
	
argument_list : arguments {
	cout << "r62" << "\n";
	string str=""; char* nm;
	                        str=  "argument_list : arguments \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
				$$ = new SymbolInfo("argument_list","arguments"); 
					$$->addChildren($1);
			}
			| {
				$$ = new SymbolInfo("", "BLANK_ARGUMENT_LIST"); 
				//$$->addChildren($1);
			}
			;
	
arguments : arguments COMMA logic_expression {
	cout << "r63" << "\n";
	string str=""; char* nm;
	                        str=  "arguments : arguments COMMA logic_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							

			$$ = new SymbolInfo("arguments","arguments COMMA logic_expression"); 
			//$2=new SymbolInfo("COMMA",",");
					$2->startLine=line_count;
					$2->endLine=line_count;
				
					$$->addChildren({$1,$2,$3});
			SymbolInfo *tempSymbolInfo = new SymbolInfo($3->get_name(), $3->get_type());
			arguments.push_back(tempSymbolInfo);
		}
	    | logic_expression {
			cout << "r64 " << "\n";
			string str=""; char* nm;
	                        str=  "arguments : logic_expression \n";
		                    nm=(char*)malloc(str.size()+1);
                            memcpy(nm, str.c_str(),str.size()+1);
                            fprintf(logPrint, "%s", nm);
							
			        $$ = new SymbolInfo("arguments","logic_expression"); 
					$$->addChildren($1);	
			SymbolInfo *tempSymbolInfo = new SymbolInfo($1->get_name(), $1->get_type());
			arguments.push_back(tempSymbolInfo);
		}
	    ;
 

%%
int main(int argc,char *argv[])
{

	if((fp=fopen(argv[1],"r"))==NULL)
	{
		printf("Cannot Open Input File.\n");
		exit(1);
	}
	

	logPrint= fopen("log.txt","w");
	errorPrint= fopen("error.txt","w");	
    parser= fopen("parser.txt","w");	
	asm_file= fopen("assembly.asm","w");
	yyin=fp;

	yyparse();
	//symbolTable->print_all(logPrint);

	parse_pnt(root,0);
	
    asm_wrapper(root, asm_file);
	

	fprintf(logPrint, "Total Lines: %d\n", line_count);
	fprintf(logPrint, "Total Errors: %d", error_count);
	

	fclose(logPrint);
	fclose(errorPrint);
	
	return 0;
}