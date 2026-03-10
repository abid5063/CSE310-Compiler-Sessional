#include "2005063.cpp"
#include <bits/stdc++.h>
string code = "";
int current_offset = 0;


map<string, int> mp;
map<string, int> mp_val;
int off_val;
int lvl=0;
int is_loop=0;
stack<int> stk;
vector<SymbolInfo*> functions;
int enable=0;
int ret_val=0;
int is_arg=0;
vector<string> parameter_names;
string curr_func;

vector <int> arg_val;



int write_for_node(SymbolInfo *x, FILE *asm_file)
{

    if (x->name == "start" && x->type == "program")
    {
        code += ";start\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "program" && x->type == "program unit")
    {
        code += ";program\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "program" && x->type == "unit")
    {
        code += ";program\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "unit" && x->type == "var_declaration")
    {
        code += ";unit\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "unit" && x->type == "func_declaration")
    {
        code += ";unit\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "unit" && x->type == "func_definition")
    {
        code += ";unit\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "func_declaration" && x->type == "type_specifier ID LPAREN parameter_list RPAREN SEMICOLON")
    {
        code += ";func_declaration\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);
        write_for_node(x->child[5], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "func_declaration" && x->type == "type_specifier ID LPAREN RPAREN SEMICOLON")
    {
        code += ";func_declaration\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "func_definition" && x->type == "type_specifier ID LPAREN parameter_list RPAREN compound_statement")
    {
        if(enable==1){
        code += ";func_definition\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);

        for(int i=0;i<parameter_names.size();i++){
        mp_val[parameter_names[i]]=arg_val[i];
        off_val=mp[parameter_names[i]];
        code+="\n xor ax, ax\nadd ax , 0ffh\n mov bp, ax \nxor ax, ax\nadd ax ,"+to_string(off_val*2)+"\nadd bp, ax\n mov [bp],"+to_string(arg_val[i])+"\t ;"+to_string(x->startLine)+"\n";
    }
        write_for_node(x->child[5], asm_file);

        
        x->val=x->child[0]->val;
        enable=0;
        curr_func="";
        return x->val;

    }

    else functions.push_back(x);
    }

    if (x->name == "func_definition" && x->type == "type_specifier ID LPAREN RPAREN compound_statement")
    {
        if(x->child[1]->get_name()=="main"){
        code += ";func_definition\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);
        x->val=x->child[0]->val;
        enable=0;
        curr_func="";
        return x->val;
        
        }
        else if(enable==1){ 
            code += ";func_definition\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);
        x->val=x->child[0]->val;
        enable=0;
        curr_func="";
        return x->val;
        
        }

        else functions.push_back(x);
    }

    if (x->name == "parameter_list" && x->type == "parameter_list COMMA type_specifier ID")
    {
        //working 
        
        code += ";parameter_list\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);

        mp[x->child[3]->get_name()+curr_func]=++current_offset;
        parameter_names.push_back(x->child[3]->get_name()+curr_func);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "parameter_list" && x->type == "parameter_list COMMA type_specifier")
    {
        code += ";parameter_list\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "parameter_list" && x->type == "type_specifier ID")
    {
        //working 
        code += ";parameter_list\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);


        mp[x->child[1]->get_name()+curr_func]=++current_offset;
        parameter_names.push_back(x->child[1]->get_name()+curr_func);
        
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "parameter_list" && x->type == "type_specifier")
    {
        code += ";parameter_list\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "compound_statement" && x->type == "LCURL statements RCURL")
    {
        code += ";compound_statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        x->val=x->child[1]->val;
        return x->val;
    }

    if (x->name == "compound_statement" && x->type == "LCURL RCURL")
    {
        code += ";compound_statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "var_declaration" && x->type == "type_specifier declaration_list SEMICOLON")
    {
        code += ";var_declaration\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        x->val=x->child[1]->val;
        return x->val;
    }

    if (x->name == "type_specifier" && (x->type == "INT"))
    {
        code += ";type_specifier\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    
    if (x->name == "type_specifier" && (x->type == "VOID"))
    {
        code += ";type_specifier\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "declaration_list" && x->type == "declaration_list COMMA ID")
    {
        code += ";declaration_list\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
if (enable==0 || is_arg==0)
        mp[x->child[2]->get_name()] = ++current_offset;
else
        mp[x->child[2]->get_name()+curr_func] = ++current_offset;
       
       
        write_for_node(x->child[2], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "declaration_list" && x->type == "declaration_list COMMA ID LSQUARE CONST_INT RSQUARE")
    {
        code += ";declaration_list\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);

        //mp[x->child[2]->get_name()] = ++current_offset;
        for(int i=0;i<stoi(x->child[4]->get_name());i++){
            if(enable==0 || is_arg==0)
                mp[x->child[2]->get_name()+to_string(i)] = ++current_offset;
            else
                mp[x->child[2]->get_name()+to_string(i)+curr_func] = ++current_offset;
        }

        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);

        //current_offset += (stoi(x->child[4]->get_name()) - 1);
        write_for_node(x->child[4], asm_file);
        write_for_node(x->child[5], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "declaration_list" && x->type == "ID")
    {
        code += ";declaration_list\t" + to_string(x->startLine) + "\n";
        if(enable==0 || is_arg==0)
            mp[x->child[0]->get_name()] = ++current_offset;
        else
            mp[x->child[0]->get_name()+curr_func] = ++current_offset;
        
        write_for_node(x->child[0], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "declaration_list" && x->type == "ID LSQUARE CONST_INT RSQUARE")
    {
        code += ";declaration_list\t" + to_string(x->startLine) + "\n";

        //mp[x->child[0]->get_name()] = ++current_offset;
        for(int i=0;i<stoi(x->child[2]->get_name());i++){
           if(enable==0 || is_arg==0)
              mp[x->child[0]->get_name()+to_string(i)] = ++current_offset;
           else
              mp[x->child[0]->get_name()+to_string(i)+curr_func] = ++current_offset;     
        }
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);

        //current_offset += (stoi(x->child[2]->get_name()) - 1);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "statements" && x->type == "statement")
    {
        code += ";statements\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);


        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "statements" && x->type == "statements statement")
    {
        code += ";statements\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "statement" && x->type == "var_declaration")
    {
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "statement" && x->type == "expression_statement")
    {
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "statement" && x->type == "compound_statement")
    {
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "statement" && x->type == "FOR LPAREN expression_statement expression_statement expression RPAREN statement")
    {
        is_loop=0;
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);

        is_loop=x->child[3]->val;
        while(is_loop){
           
            
        
        write_for_node(x->child[5], asm_file);
        write_for_node(x->child[6], asm_file);
        write_for_node(x->child[4], asm_file);
        is_loop=write_for_node(x->child[3], asm_file);
        }
        
        x->val=x->child[6]->val;
        return x->val;
    }

    if (x->name == "statement" && (x->type == "IF LPAREN expression RPAREN statement"))
    {
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);

        code +="xor bx, bx\n";
        code+="add bx, "+to_string(x->child[2]->val)+"\n";
        code+="cmp bx, 0\n";
        code+="je level"+to_string(lvl)+"\n";
        if(x->child[2]->val) {
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);
        }
        code +="level"+to_string(lvl)+":\n";
        lvl++;

        x->val=x->child[4]->val;
        return x->val;
    }

    if (x->name == "statement" && x->type == "IF LPAREN expression RPAREN statement ELSE statement")
    {
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        code +="xor bx, bx\n";
        code+="add bx, "+to_string(x->child[2]->val)+"\n";
        code+="cmp bx, 0\n";
        code+="je level"+to_string(lvl)+"\n";
        lvl++;
        if(x->child[2]->val){
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);
        }
        code+="jmp level"+to_string(lvl)+"\n";
        code +="level"+to_string(lvl-1)+":\n";

        if(!x->child[2]->val){
        write_for_node(x->child[5], asm_file);
        write_for_node(x->child[6], asm_file);
        }
        code +="level"+to_string(lvl)+":\n";
        lvl++;
        x->val=x->child[4]->val;
        return x->val;
    }

    if (x->name == "statement" && x->type == "WHILE LPAREN expression RPAREN statement")
    {
        is_loop=0;
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        is_loop= write_for_node(x->child[2], asm_file);

       
        while (is_loop)
        {
          
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);
        
        is_loop=write_for_node(x->child[2], asm_file);
        }
        x->val=x->child[4]->val;
        return x->val;
    }

    if (x->name == "statement" && x->type == "PRINTLN LPAREN ID RPAREN SEMICOLON")
    {
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);
        write_for_node(x->child[4], asm_file);

        if (enable==0 || is_arg==0)
            off_val=mp[x->child[2]->name];
        else
            off_val=mp[x->child[2]->name+curr_func];
        //new idea
        int number;
        if (enable==0 || is_arg==0)
            number =(mp_val[x->child[2]->name]);
        else 
            number =(mp_val[x->child[2]->name+curr_func]);
        if(number==0){
            code+="\n xor ax, ax\nadd ax ,"+to_string(number+48)+"\nmov dx, ax\n  mov ah , 2 \n int 21h"+"\t    ;"+to_string(x->startLine)+"\n";
        }
        if(number<0){
            number=abs(number);
            code+="\n xor ax, ax\nadd ax ,"+to_string(45)+"\nmov dx, ax\n  mov ah , 2 \n int 21h"+"\t    ;"+to_string(x->startLine)+"\n";
        }
    
    int temp = number;
    int numDigits = 0;

    while (temp != 0) {
        temp /= 10;
        numDigits++;
    }

    for (int i = 0; i < numDigits; ++i) {
        int digit = number % 10;
        //code+="\n xor ax, ax\nadd ax ,"+to_string(digit+48)+"\nmov dx, ax\n  mov ah , 2 \n int 21h"+"\t    ;"+to_string(x->startLine)+"\n";
        stk.push(digit);
        number /= 10;
    }
    for (int i = 0; i < numDigits; ++i) {
        int digit = stk.top();
        code+="\n xor ax, ax\nadd ax ,"+to_string(digit+48)+"\nmov dx, ax\n  mov ah , 2 \n int 21h"+"\t    ;"+to_string(x->startLine)+"\n";
        stk.pop();
        
    }

    code+="MOV AH, 2\nMOV DL, 0AH\nINT 21H\nMOV DL, 0DH\nINT 21H\n";

        
        //new idea end 
     //code+="\n xor ax, ax\nadd ax , 0ffh\n mov bp, ax \nxor ax, ax\nadd ax ,"+to_string(off_val*2)+"\nadd bp, ax\n mov dx, [bp]\n mov ah , 2 \n int 21h"+"\t    ;"+to_string(x->startLine)+"\n";
    
    x->val=x->child[2]->val;
    return x->val;
    }

    if (x->name == "statement" && x->type == "RETURN expression SEMICOLON")
    {
        code += ";statement\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);

        x->val=x->child[1]->val;
        ret_val=x->child[1]->val;
        //cout<< ret_val;
        return x->val;
    }

    if (x->name == "expression_statement" && x->type == "SEMICOLON")
    {
        code += ";expression_statement\t" + to_string(x->startLine);
        write_for_node(x->child[0], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }
    if (x->name == "expression_statement" && x->type == "expression SEMICOLON")
    {
        code += ";expression_statement\t" + to_string(x->startLine);
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "variable" && x->type == "ID")
    {
        code += ";variable\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        if (enable==0 || is_arg==0)
            x->id_name=x->child[0]->name;
        else 
            x->id_name=x->child[0]->name+curr_func;
        //cout<<x->id_name;
        x->val=mp_val[x->id_name];
        return x->val;
        
    }

    if (x->name == "variable" && x->type == "ID LSQUARE expression RSQUARE")
    {
        code += ";variable\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        write_for_node(x->child[3], asm_file);
        
        x->arr_pos=x->child[2]->val;
        x->id_name=x->child[0]->name+to_string(x->arr_pos);
        x->val=mp_val[x->id_name];
        return x->val;
    }

    if (x->name == "expression" && x->type == "logic_expression")
    {
        code += ";expression\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);

        x->val=x->child[0]->val;
    
        return x->val;
    }

    if (x->name == "expression" && x->type == "variable ASSIGNOP logic_expression")
    {
        code += ";expression\t" + to_string(x->startLine) + "\n";
        
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);

        x->child[0]->val =x->child[2]->val;
        
        mp_val[x->child[0]->id_name]=x->child[0]->val;
        
        x->val=x->child[0]->val;

        off_val =mp[x->child[0]->id_name];
        
        //off_val+=x->child[0]->arr_pos;
        code+="\n xor ax, ax\nadd ax , 0ffh\n mov bp, ax \nxor ax, ax\nadd ax ,"+to_string(off_val*2)+"\nadd bp, ax\n mov [bp],"+to_string(x->child[0]->val)+"\t ;"+to_string(x->startLine)+"\n";
                //code+="\n xor ax, ax\nadd ax , 0ffh\n mov bp, ax \nxor ax, ax\nadd ax ,"+to_string(mp[x->child[0]->id_name]*2)+"\nadd bp, ax\n mov dx, [bp]\n mov ah , 2 \n int 21h"+"\n";
        return x->val;
    }

    if (x->name == "logic_expression" && x->type == "rel_expression")
    {
        code += ";logic_expression\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        x->val =x->child[0]->val;
        return x->val;
    }


    if (x->name == "logic_expression" && x->type == "rel_expression LOGICOP rel_expression")
    {
        code += ";logic_expression\t" + to_string(x->startLine) + "\n";


        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        
        if (x->child[1]->get_name()=="&&")
             x->val=(x->child[0]->val)&&(x->child[2]->val);
        else if (x->child[1]->get_name()=="||")
             x->val=(x->child[0]->val)||(x->child[2]->val);
             cout<<x->val<<endl;
        return x->val;
    }

    if (x->name == "rel_expression" && x->type == "simple_expression")
    {
        code += ";rel_expression\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);

        x->val=x->child[0]->val;
        return x->val;
    }



    if (x->name == "rel_expression" && x->type == "simple_expression RELOP simple_expression")
    {
        code += ";rel_expression\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);

        if (x->child[1]->get_name()=="==")
             x->val=(x->child[0]->val)==(x->child[2]->val);
        if (x->child[1]->get_name()=="!=")
             x->val=(x->child[0]->val)!=(x->child[2]->val);
        if (x->child[1]->get_name()==">")
             x->val=(x->child[0]->val)>(x->child[2]->val);
        if (x->child[1]->get_name()=="<")
             x->val=(x->child[0]->val)<(x->child[2]->val);
        if (x->child[1]->get_name()==">=")
             x->val=(x->child[0]->val)>=(x->child[2]->val);
        if (x->child[1]->get_name()=="<=")
             x->val=(x->child[0]->val)<=(x->child[2]->val);
        return x->val;
    }



    if (x->name == "simple_expression" && x->type == "term")
    {
        code += ";simple_expression\t" + to_string(x->startLine) + "\n";
        
        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "simple_expression" && x->type == "simple_expression ADDOP term")
    {
        code += ";simple_expression\t" + to_string(x->startLine) + "\n";


        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
        
        if (x->child[1]->get_name()=="+")
             x->val=(x->child[0]->val)+(x->child[2]->val);
        else if (x->child[1]->get_name()=="-")
             x->val=(x->child[0]->val) - (x->child[2]->val);
        return x->val;
    }

    if (x->name == "term" && x->type == "unary_expression")
    {
        code += ";term\t" + to_string(x->startLine) + "\n";


        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;
        return x->val;
    }

    if (x->name == "term" && x->type == "term MULOP unary_expression")
    {
        code += ";term\t" + to_string(x->startLine) + "\n";


        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);

        if (x->child[1]->get_name()=="*")
             x->val=x->child[0]->val*x->child[2]->val;
        else if(x->child[1]->get_name()=="/")
             x->val=x->child[0]->val / x->child[2]->val;
       else if (x->child[1]->get_name()=="%")
            x->val=x->child[0]->val % x->child[2]->val;
        
        
        return x->val;
    }

    if (x->name == "unary_expression" && x->type == "ADDOP unary_expression")
    {
        code += ";unary_expression\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        
        x->child[0]->get_name();
        if (x->child[0]->get_name()=="-")
             x->val=0-x->child[1]->val;
        return x->val;
    }


    if (x->name == "unary_expression" && x->type == "NOT unary_expression")
    {
        code += ";unary_expression\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);

        x->val =!(x->child[1]->val);
        return x->val;
    }

    if (x->name == "unary_expression" && x->type == "factor")
    {
        
        code += ";unary_expression\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        x->val=x->child[0]->val;

        return x->val;
    }

    if (x->name == "factor" && x->type == "variable")
    {
        code += ";factor\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);

        x->val=mp_val[x->child[0]->id_name];

        return x->val;
    }

    if (x->name == "factor" && x->type == "ID LPAREN argument_list RPAREN")
    {
        
        code += ";factor\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        
        write_for_node(x->child[1], asm_file);
        
        if(x->child[2]->get_name()!=""){
            write_for_node(x->child[2], asm_file);
            is_arg=1;
        }
        else{
            is_arg=0;
        }
        write_for_node(x->child[3], asm_file);

        for(int i=0;i<functions.size();i++){
            if(functions[i]->child[1]->get_name()==x->child[0]->get_name()){
                enable=1;
                curr_func=x->child[0]->get_name();
                write_for_node(functions[i], asm_file);
                //cout<<functions[i]->child[1]->get_name();
            }
        }

        x->val=ret_val;
    
        return x->val;
    }

    if (x->name == "factor" && x->type == "LPAREN expression RPAREN")
    {
        code += ";factor\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        write_for_node(x->child[2], asm_file);
    
        x->val=x->child[1]->val;

        return x->val;
    }


    if (x->name == "factor" && (x->type == "CONST_INT"))
    {
        code += ";factor\t" + to_string(x->startLine) + "\n";


        write_for_node(x->child[0], asm_file);
        x->val=stoi(x->child[0]->get_name());
        return x->val;
    }

    

    if (x->name == "factor" && (x->type == "variable INCOP"))
    {
        code += ";factor\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);

        x->val=x->child[0]->val;
        
        mp_val[x->child[0]->id_name]=x->child[0]->val+1;
        off_val =mp[x->child[0]->id_name];
        code+="\n xor ax, ax\nadd ax , 0ffh\n mov bp, ax \nxor ax, ax\nadd ax ,"+to_string(off_val*2)+"\nadd bp, ax\n mov [bp],"+to_string(x->child[0]->val+1)+"\t ;"+to_string(x->startLine)+"\n";
        x->child[0]->val++;

        return x->val;
    }

    if (x->name == "factor" && (x->type == "variable DECOP"))
    {
        code += ";factor\t" + to_string(x->startLine) + "\n";

        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);

        x->val=x->child[0]->val;

        mp_val[x->child[0]->id_name]=x->child[0]->val-1;
        off_val =mp[x->child[0]->id_name];
        code+="\n xor ax, ax\nadd ax , 0ffh\n mov bp, ax \nxor ax, ax\nadd ax ,"+to_string(off_val*2)+"\nadd bp, ax\n mov [bp],"+to_string(x->child[0]->val-1)+"\t ;"+to_string(x->startLine)+"\n";
        x->child[0]->val--;

        return x->val;
    }

    if (x->name == "argument_list" && x->type == "arguments")
    {
        code += ";argument_list\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);\

        x->val=x->child[0]->val;

        return x->val;
    }

    if (x->name == "" && x->type == "BLANK_ARGUMENT_LIST")
    {
        code += ";blank_argument_list\t" + to_string(x->startLine) + "\n";
        x->val=x->child[0]->val;

        return x->val;
    }

    if (x->name == "arguments" && x->type == "arguments COMMA logic_expression")
    {
        code += ";arguments\t" + to_string(x->startLine) + "\n";
        write_for_node(x->child[0], asm_file);
        write_for_node(x->child[1], asm_file);
        int tem_val=write_for_node(x->child[2], asm_file);
     
        arg_val.push_back(tem_val);

        x->val=x->child[0]->val;
      
        return x->val;
    }

    if (x->name == "arguments" && x->type == "logic_expression")
    {
        code += ";arguments\t" + to_string(x->startLine) + "\n";
        int tem_val=write_for_node(x->child[0], asm_file);
   
        arg_val.push_back(tem_val);

        x->val=x->child[0]->val;

        return x->val;
    }

   

}

void asm_wrapper(SymbolInfo *root, FILE *asm_file)
{

    code += "INCLUDE 'EMU8086.INC'\n.MODEL SMALL\n.STACK 100H\n.DATA\n.CODE\nMAIN PROC\nMOV AX, @DATA\n\nxor ax, ax\nadd ax , 0ffh\nmov bp ,ax\n\n\n";

    write_for_node(root, asm_file);

    code += ";Exit program\nMOV AH, 4CH\nINT 21H\nMAIN ENDP\nEND MAIN";
//\n\n\nPRINT PROC\nMOV BX, 10\nDIV BX \nPUSH DX\nXOR DX ,DX \nCMP AX, 0\nJE R1\nCALL PRINT\n R1: \nXOR CX ,CX\nPOP CX\nMOV DX, CX\nADD DX, 48\nMOV AH, 2\nINT 21H\nRET\nPRINT ENDP \n\n
    fprintf(asm_file, "%s", code.c_str());
   
}
