#include<iostream>
#include<map>
#include<vector>
#include<fstream>
#include<sstream>
#include<string>
#include<stdlib.h>
#include<cmath>
#include<algorithm>


using namespace std;


int main(int argc,char* argv[])
{
	if (argc != 5) {
        cerr << "Usage: " << argv[0] << " <ground_truth> <prediction> <output> <top_n>\n";
        return 1;
    }
    char* end;
    long top_n = strtol(argv[4], &end, 10);
    if (*end != '\0' || top_n <= 0) {
        cerr << "Error: top_n must be a positive integer.\n";
        return 1;
    }

    ifstream ifs;
	istringstream istr;
	ofstream ofs(argv[3],ios::app);

	

	map<string,string> hash;
	map<string,string>::iterator iter;
	
	
	string temp;
	string temp_1;
	string temp_2;
	
	string file_our=argv[2];
	
	
	ifs.open(argv[1]);//file_real
	while(getline(ifs,temp))
	{
		istr.str(temp);
		istr>>temp_1>>temp_2;
		istr.clear();
		
		hash[temp_1]="1";
	}
	ifs.close();

	int flag=0;
	float sum=0;
	ifs.open(argv[2]);//file_our
	while(getline(ifs,temp))
	{
		flag++;
		istr.str(temp);
		istr>>temp_1>>temp_2;
		istr.clear();
		
		if(flag<=top_n)// Evaluate the top N predicted strains
		{
			iter=hash.find(temp_1);
			if(iter!=hash.end())
			{
				sum++;
			}
		}
		
	}
	ifs.close();
	
	float precision;
	float recall;
	
	precision=sum/top_n;
	recall=sum/top_n;
	
	ofs<<file_our<<"\t"<<precision<<"\t"<<recall<<"\n";
			

	
	hash.clear();

	return 0;
}



