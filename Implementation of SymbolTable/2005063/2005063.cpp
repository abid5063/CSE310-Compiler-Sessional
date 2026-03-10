#include <bits/stdc++.h>
int pos1, pos2;

using namespace std;

vector<string> tokens;

class SymbolInfo
{
    string name, type;
    SymbolInfo* pt;
public:

    SymbolInfo(string nm, string tp)
    {
        name=nm;
        type=tp;
        pt=NULL;
    }

    SymbolInfo()
    {
        name="n/a";
        type="n/a";
        pt=NULL;
    }


    void set_name(string nm)
    {
        name=nm;
    }
    string get_name()
    {
        return name;
    }
    void set_type(string tp)
    {
        type=tp;
    }
    string get_type()
    {
        return type;
    }

    void set_pt ( string nm, string tp, int pos,ofstream &out)
    {
        if (pt!= NULL)
        {
            pt->set_pt(nm,tp,pos+1, out);

        }
        else
        {
            pt=new SymbolInfo(nm,tp);
            out<<", "<<pos+1<<"> of ScopeTable# ";
        }
    }


    SymbolInfo* get_pt()
    {
        return pt;
    }


    void Delete()
    {
        if(pt->get_pt()==NULL)
        {
            delete pt;
            pt=NULL;
        }
        else
        {
            pt->set_name(pt->get_pt()->get_name());
            pt->set_type(pt->get_pt()->get_type());
            pt->Delete();
        }
    }

    void Delete(string nm)
    {
        if (pt!=NULL)
        {
            if (pt->get_name()==nm)
            {
                if (pt->get_pt()==NULL)
                {
                    delete pt;
                    pt=NULL;
                }
                else
                {
                    pt->set_name(pt->get_pt()->get_name());
                    pt->set_type(pt->get_pt()->get_type());
                    pt->Delete();
                }
            }
            else
            {
                pt->Delete(nm);
            }

        }

    }





};





static unsigned long long
    hash_func
(
    string str, int cap)
    {
        unsigned long long hash = 0;
        int c;

        for(char c: str)
            hash = (int)c + (hash << 6) + (hash << 16) - hash;

        return (hash%cap);
    }



class ScopeTable
{
public:
    SymbolInfo* table;
    int capacity;
    ScopeTable* parentScope;
    string id ;
    int cur_child;


    ScopeTable(ScopeTable* par, int cap, string table_id )
    {
        parentScope=par;
        table=new SymbolInfo[cap];
        capacity=cap;
        id=table_id;
        cur_child=0;
    }


    bool Insert( string nm, string tp, ofstream &out)
    {


        int index =hash_func(nm,capacity);


        if (table[index].get_name()!="n/a")
        {
            if (table[index].get_name()==nm)return false;
            else
            {
                SymbolInfo* temp=table[index].get_pt();
                while(temp!=NULL)
                {
                    if(temp->get_name()==nm)return false;
                    temp=temp->get_pt();
                }
            }
        }


        if (table[index].get_name()=="n/a")
        {
            table[index].set_name(nm);
            table[index].set_type(tp);
            out<<"\tInserted  at position <"<<index+1<<", 1> of ScopeTable# ";
        }
        else
        {
            out<<"\tInserted  at position <"<<index+1;
            table[index].set_pt(nm,tp,1, out);

        }
        return true;

    }


    SymbolInfo* loock_up(string nm)
    {
        int index =hash_func(nm, capacity);
        pos1=index+1;
        pos2=1;
        if (table[index].get_name()=="n/a")return NULL;
        else if (table[index].get_name()==nm)return &table[index];
        else
        {
            SymbolInfo* temp=table[index].get_pt();

            while(temp!=NULL)
            {
                pos2++;
                if(temp->get_name()==nm)
                {

                    return temp;
                }
                temp=temp->get_pt();
            }
            return NULL;

        }

    }

    bool Delete(string nm, ofstream &out)
    {

        SymbolInfo* found=loock_up(nm);



        int index =hash_func(nm, capacity);
        if (table[index].get_name()=="n/a")return false;
        else if (table[index].get_name()==nm)
        {
            if (table[index].get_pt()==NULL)
            {
                table[index].set_name("n/a");
                table[index].set_type("n/a");
            }
            else
            {
                table[index].set_name(table[index].get_pt()->get_name());
                table[index].set_type(table[index].get_pt()->get_type());
                table[index].Delete();
            }
        }
        else
        {
            table[index].Delete(nm);
        }


        if (found ==NULL)return false;
        else
        {
            out<<"\tDeleted '"<<nm<<"' from position <"<<pos1<<", "<<pos2<<"> of ScopeTable# ";
            return true;
        }
    }



    void print(int ind , ofstream &out)
    {
        SymbolInfo* temp=table[ind].get_pt();
        while(temp!=NULL)
        {
            out<<" --> ("<<temp->get_name()<<','<<temp->get_type()<<')';
            temp=temp->get_pt();
        }

    }


    void print(ofstream &out)
    {
        out<<"\tScopeTable# "<<id<<endl;
        for (int i =1; i<= capacity; i++)
        {
            out<<"\t"<<i;
            if (table[i-1].get_name()!="n/a")
            {
                out<<" --> ("<<table[i-1].get_name()<<','<<table[i-1].get_type()<<')';
                print(i-1, out);
            }
            out<<endl;
        }
    }

};

class SymbolTable
{
public:
    ScopeTable* current_table ;
    int capacity;


    SymbolTable(int cap, ofstream &out)
    {
        capacity=cap;
        current_table=new ScopeTable(NULL, capacity, "1");
        out<<"\tScopeTable# 1 created"<<endl;
    }



    void enter_scope()
    {
        string id=current_table->id+"."+to_string(current_table->cur_child+1);
        ScopeTable* x=new ScopeTable(current_table,capacity,id);
        current_table->cur_child++;
        current_table=x;

    }

    void exit_scope()
    {
        if (current_table->id=="1")
        {

        }
        else
        {
            ScopeTable* tem=current_table;
            current_table=current_table->parentScope;
            delete tem;
        }
    }


    bool Insert(string nm, string tp, ofstream &out)
    {
        return current_table->Insert(nm, tp,out);
    }

    bool Remove(string nm, ofstream &out)
    {
        return current_table->Delete(nm, out);
    }

    SymbolInfo* look_up(string nm, ofstream &out)
    {
        ScopeTable* tem=current_table;
        while (true)
        {
            if(tem->loock_up(nm)!=NULL)
            {
                out<<"\t\'"<<nm<<"\' found at position <"<<pos1<<", "<<pos2<<"> of ScopeTable# "<<tem->id<<endl ;
                return tem->loock_up(nm);

            }

            else
            {
                if (tem->id!="1")
                    tem=tem->parentScope;
                else break;

            }
        }
        return NULL;
    }

    void print_cur(ofstream &out)
    {
        current_table->print(out);
    }

    void print_all(ofstream &out)
    {
        ScopeTable* tem =current_table;
        while (true)
        {
            tem->print(out);
            if (tem->id!="1")tem=tem->parentScope;
            else break;
        }
    }


};



void customSplit(string str, char separator)
{
    int startIndex = 0, endIndex = 0;
    for (int i = 0; i <= str.size(); i++)
    {

        // If we reached the end of the word or the end of the input.
        if (str[i] == separator || i == str.size())
        {
            endIndex = i;
            string temp;
            temp.append(str, startIndex, endIndex - startIndex);
            tokens.push_back(temp);
            startIndex = endIndex + 1;
        }
    }
}

int main()
{


    ifstream in;
    ofstream out;

    in.open("input.txt");
    out.open("output.txt");

    int capacity ;
    string line;
    long cmd_no=1;

//reading command in vector 'tokens'
    getline(in, line );
    customSplit(line, ' ');
    capacity=stoi(tokens[0]);
    tokens.clear();



    //creating new symbol table
    SymbolTable our_sym_tab(capacity, out);


    string x ;
    string name ;
    string type ;

    while (true)
    {
        getline(in, line);
        customSplit(line,' ');

        x=tokens[0];




        if(x=="I")
        {

            if (tokens.size()==3)
            {
                name=tokens[1];
                type=tokens[2];

                out<<"Cmd "<<cmd_no<<':'<<' '<<x<<' '<<name<<' '<<type<<endl;
                cmd_no++;
                SymbolInfo* tem=our_sym_tab.current_table->loock_up(name);
                our_sym_tab.Insert(name, type, out);

                if (tem==NULL)out<<our_sym_tab.current_table->id<<endl;
                else
                {
                    out<<"\t'"<<name<<"' already exists in the current ScopeTable# "<<our_sym_tab.current_table->id<<endl;
                }

            }
             else
            {
                out<<"Cmd "<<cmd_no<<':';
                for(string c:tokens)
                {
                    out<<' '<<c;
                }
                out<<endl;
                cmd_no++;
                out<<"\tWrong number of arugments for the command "<<x<<endl;

            }


        }

        if (x=="L")
        {
            if (tokens.size()==2)
            {
                name=tokens[1];
                out<<"Cmd "<<cmd_no<<':'<<' '<<x<<' '<<name<<endl;
                cmd_no++;

                SymbolInfo* tem=our_sym_tab.look_up(name,out);

                if(tem==NULL)out<<"\t\'"<<name<<"\' not found in any of the ScopeTables"<<endl ;

            }
             else
            {
                out<<"Cmd "<<cmd_no<<':';
                for(string c:tokens)
                {
                    out<<' '<<c;
                }
                out<<endl;
                cmd_no++;
                out<<"\tWrong number of arugments for the command "<<x<<endl;

            }
        }

        if (x=="P")
        {
            if(tokens.size()==2&& (tokens[1]=="A"||tokens[1]=="C"))
            {
                type=tokens[1];
                out<<"Cmd "<<cmd_no<<':'<<' '<<x<<' '<<type<<endl;
                cmd_no++;


                if (type=="A")our_sym_tab.print_all(out);
                else if (type=="C")our_sym_tab.print_cur(out);
                else out<<"\tInvalid argument for the command P"<<endl;

            }
            else if(tokens.size()!=2)
            {
                out<<"Cmd "<<cmd_no<<':'<<' ';
                for(string c:tokens)
                {
                    out<<c<<' ';
                }
                out<<endl;
                cmd_no++;
                out<<"\tWrong number of arugments for the command "<<x<<endl;

            }
             else
            {
                out<<"Cmd "<<cmd_no<<':';
                for(string c:tokens)
                {
                    out<<' '<<c;
                }
                out<<endl;
                cmd_no++;
                out<<"\tInvalid argument for the command "<<x<<endl;

            }

        }

        if (x=="D")
        {
            if(tokens.size()==2)
            {
                name=tokens[1];
                out<<"Cmd "<<cmd_no<<':'<<' '<<x<<' '<<name<<endl;
                cmd_no++;

                bool tem=our_sym_tab.Remove(name, out);
                if(tem==0)out<<"\tNot found in the current ScopeTable# "<<our_sym_tab.current_table->id<<endl;
                else out<<our_sym_tab.current_table->id<<endl;
            }
             else
            {
                out<<"Cmd "<<cmd_no<<':';
                for(string c:tokens)
                {
                    out<<' '<<c;
                }
                out<<endl;
                cmd_no++;
                out<<"\tWrong number of arugments for the command "<<x<<endl;

            }
        }

        if(x=="S")
        {

            if (tokens.size()==1)
            {
                out<<"Cmd "<<cmd_no<<':'<<' '<<x<<endl;
                cmd_no++;
                our_sym_tab.enter_scope();
                out<<"\tScopeTable# "<<our_sym_tab.current_table->id<<" created"<<endl;
            }
             else
            {
                out<<"Cmd "<<cmd_no<<':';
                for(string c:tokens)
                {
                    out<<' '<<c;
                }
                out<<endl;
                cmd_no++;
                out<<"\tWrong number of arugments for the command "<<x<<endl;

            }
        }

        if (x=="E")
        {
            if (tokens.size()==1)
            {
                out<<"Cmd "<<cmd_no<<':'<<' '<<x<<endl;
                cmd_no++;

                if(our_sym_tab.current_table->id!="1")
                {
                    out<<"\tScopeTable# "<<our_sym_tab.current_table->id<<" deleted"<<endl;
                    our_sym_tab.exit_scope();
                }
                else
                    out<<"\tScopeTable# 1 cannot be deleted"<<endl;


            }
             else
            {
                out<<"Cmd "<<cmd_no<<':';
                for(string c:tokens)
                {
                    out<<' '<<c;
                }
                out<<endl;
                cmd_no++;
                out<<"\tWrong number of arugments for the command "<<x<<endl;

            }
        }


        if(x=="Q")
        {
            if(tokens.size()==1)
            {
                out<<"Cmd "<<cmd_no<<':'<<' '<<x<<endl;
                cmd_no++;
                while(our_sym_tab.current_table->id!="1")
                {
                    out<<"\tScopeTable# "<<our_sym_tab.current_table->id<<" deleted"<<endl;
                    our_sym_tab.exit_scope();
                }
                out<<"\tScopeTable# 1 deleted"<<endl;
                return 0;
            }
            else
            {
                out<<"Cmd "<<cmd_no<<':';
                for(string c:tokens)
                {
                    out<<' '<<c;
                }
                out<<endl;
                cmd_no++;
                out<<"\tWrong number of arugments for the command "<<x<<endl;

            }
        }



        tokens.clear();
    }



    return 0;
}
