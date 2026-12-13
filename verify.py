# Cross-checks the cluster outputs against a plain pandas computation.
import os, pandas as pd
P=os.path.dirname(os.path.abspath(__file__)); OUT=os.environ.get("OUT",P+"/output"); R=OUT+"/results/"
c=pd.read_csv(P+"/data/raw/owid-co2-data.csv")
f=c[c.iso_code.notna()&~c.iso_code.astype(str).str.startswith("OWID")]
mr=pd.read_csv(R+"mr_total_co2.tsv",sep="\t",header=None,index_col=0)[1]
d=(mr-f.groupby("country").co2.sum().reindex(mr.index)).abs().max()
print(f"MapReduce (a) vs pandas: {len(mr)} countries, max abs diff {d:.3f} Mt ->","OK" if d<0.05 else "MISMATCH")
r=f[f.year.between(2014,2023)&f.co2.notna()&f.co2_per_capita.notna()]
exp=r.groupby("country").agg(t=("co2","sum"),a=("co2_per_capita","mean")).sort_values("t",ascending=False).head(10)
pig=pd.read_csv(R+"pig_top10.csv",header=None,names=["country","t","a"]).set_index("country")
same=list(exp.index)==list(pig.index) and ((exp.a-pig.a.reindex(exp.index)).abs().max()<1e-6)
print("Pig top 10 vs pandas:","OK" if same else "MISMATCH")
