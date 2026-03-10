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

    void set_pt ( string nm, string tp, int pos)
    {
        if (pt!= NULL)
        {
            pt->set_pt(nm,tp,pos+1);

        }
        else
        {
            pt=new SymbolInfo(nm,tp);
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


    bool Insert( string nm, string tp)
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
        }
        else
        {
            table[index].set_pt(nm,tp,1);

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



    void print(int ind ,FILE* out)
    {
        SymbolInfo* temp=table[ind].get_pt();
        char* nm;char* tp;
        
        while(temp!=NULL)
        {
            nm=(char*)malloc(temp->get_name().size()+1);
            memcpy(nm, temp->get_name().c_str(),temp->get_name().size()+1);
            tp=(char*)malloc(temp->get_type().size()+1);
            memcpy(tp, temp->get_type().c_str(),temp->get_type().size()+1);
            fprintf(out, " --> (%s,%s)",nm,tp);
            temp=temp->get_pt();
        }

    }


    void print(FILE* out)
    {
        char* ID;
        ID=(char*)malloc(id.size()+1);
            memcpy(ID, id.c_str(),id.size()+1);
        fprintf(out, "\tScopeTable# %s\n",ID);
        for (int i =1; i<= capacity; i++)
        {
            fprintf(out, "\t%d",i);
            if (table[i-1].get_name()!="n/a")
            {
                char* nm; char* tp;
                nm=(char*)malloc(table[i-1].get_name().size()+1);
            memcpy(nm, table[i-1].get_name().c_str(),table[i-1].get_name().size()+1);
            tp=(char*)malloc(table[i-1].get_type().size()+1);
            memcpy(tp, table[i-1].get_type().c_str(),table[i-1].get_type().size()+1);

                fprintf(out, " --> (%s,%s)",nm,tp);
                print(i-1, out);
            }
            fprintf(out, "\n");
        }
    }

};

class SymbolTable
{
public:
    ScopeTable* current_table ;
    int capacity;


    SymbolTable(int cap)
    {
        capacity=cap;
        current_table=new ScopeTable(NULL, capacity, "1");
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


    bool Insert(string nm, string tp)
    {
        return current_table->Insert(nm, tp);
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

    void print_cur(FILE* out)
    {
        current_table->print(out);
    }

    void print_all(FILE* out)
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


