import os, pandas as pd, numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
P=os.path.dirname(os.path.abspath(__file__)); OUT=os.environ.get("OUT",P+"/output"); R=OUT+"/results/"; C=OUT+"/charts/"
os.makedirs(C,exist_ok=True)
plt.rcParams.update({"figure.dpi":130,"axes.spines.top":False,"axes.spines.right":False})
rd=lambda n: pd.read_csv(R+n+".tsv",sep="\t",na_values=["NULL"])

tot=pd.read_csv(R+"mr_total_co2.tsv",sep="\t",header=None,names=["country","total"]).sort_values("total",ascending=False).head(10)
pig=pd.read_csv(R+"pig_top10.csv",header=None,names=["country","total_co2_mt","avg_co2_per_person_t"])
pc=rd("q1_pc_2023")
fig,ax=plt.subplots(1,3,figsize=(17,5))
ax[0].barh(tot.country[::-1],tot.total[::-1]/1000,color="#3b6ea5"); ax[0].set_title("Top 10 cumulative CO2, 1750-2025 (MapReduce a)"); ax[0].set_xlabel("Gt CO2")
ax[1].barh(pig.country[::-1],pig.total_co2_mt[::-1]/1000,color="#c0504d"); ax[1].set_title("Top 10 emitters, 2014-2023 total (Pig)"); ax[1].set_xlabel("Gt CO2")
ax[2].barh(pc.country[::-1],pc.co2_per_capita[::-1],color="#4f9d69"); ax[2].set_title("Top 10 CO2 per person, 2023 (pop > 1M)"); ax[2].set_xlabel("t CO2 per person")
plt.tight_layout(); plt.savefig(C+"1_top10_emitters.png"); plt.close()

p=pig.sort_values("avg_co2_per_person_t")
fig,ax=plt.subplots(figsize=(7,4.5)); ax.barh(p.country,p.avg_co2_per_person_t,color="#8064a2")
ax.set_title("10-yr average CO2 per person, top 10 emitters (2014-2023)"); ax.set_xlabel("t CO2 per person")
plt.tight_layout(); plt.savefig(C+"1b_pig_avg_per_person.png"); plt.close()

i=rd("q2_india"); i=i[i.year>=1965]
cols=["coal_share","oil_share","gas_share","nuclear_share","hydro_share","wind_share","solar_share","biofuel_share","other_ren_share"]
lab=["Coal","Oil","Gas","Nuclear","Hydro","Wind","Solar","Biofuel","Other renew."]
fig,ax=plt.subplots(figsize=(10,5.5)); ax.stackplot(i.year,[i[k].fillna(0) for k in cols],labels=lab,
  colors=["#333","#8c564b","#ff7f0e","#9467bd","#1f77b4","#17becf","#f2c600","#2ca02c","#bcbd22"])
ax.set_title("India: share of primary energy by source"); ax.set_ylabel("%"); ax.set_xlim(i.year.min(),i.year.max()); ax.set_ylim(0,100)
ax.legend(loc="center left",bbox_to_anchor=(1,0.5)); plt.tight_layout(); plt.savefig(C+"2_india_mix.png"); plt.close()

d=rd("q3_pc_change"); top=d.head(10); tp=d.sort_values("pct_change").head(10)
fig,ax=plt.subplots(1,2,figsize=(14,5))
ax[0].barh(top.country[::-1],-top["change_t"][::-1],color="#4f9d69"); ax[0].set_title("Largest absolute cuts in CO2 per person, 2000-2023"); ax[0].set_xlabel("t CO2 per person")
ax[1].barh(tp.country[::-1],-tp["pct_change"][::-1],color="#2e7d9a"); ax[1].set_title("Largest percentage cuts, 2000-2023"); ax[1].set_xlabel("% reduction")
plt.tight_layout(); plt.savefig(C+"3_pc_cuts_since_2000.png"); plt.close()

p=rd("q4_points"); x,y=np.log10(p.gdp_pc),np.log10(p.co2_per_capita); m,b=np.polyfit(x,y,1)
fig,ax=plt.subplots(figsize=(8,6)); ax.scatter(p.gdp_pc,p.co2_per_capita,s=np.sqrt(p.population)/150,alpha=.5,color="#3b6ea5")
xs=np.linspace(x.min(),x.max(),50); ax.plot(10**xs,10**(m*xs+b),color="#c0504d")
for n in ["India","China","United States","Qatar","Germany","Nigeria"]:
    q=p[p.country==n]
    if len(q): ax.annotate(n,(q.gdp_pc.iloc[0],q.co2_per_capita.iloc[0]),fontsize=8)
ax.set_xscale("log"); ax.set_yscale("log"); ax.set_xlabel("GDP per person (intl-$, log)"); ax.set_ylabel("CO2 per person (t, log)")
ax.set_title(f"GDP vs CO2 per person, 2022 (log-log r = {np.corrcoef(x,y)[0,1]:.2f}, slope {m:.2f})")
plt.tight_layout(); plt.savefig(C+"4_gdp_vs_co2.png"); plt.close()

a=rd("q5_ren_elec"); bg=rd("q5_ren_elec_big")
fig,ax=plt.subplots(1,2,figsize=(13,5.5))
ax[0].barh(a.country[::-1],a.ren_share_elec[::-1],color="#4f9d69"); ax[0].set_title("Top 15 renewable share of electricity, 2023"); ax[0].set_xlim(0,105)
ax[1].barh(bg.country[::-1],bg.ren_share_elec[::-1],color="#2e7d9a"); ax[1].set_title("Top 10, countries above 10M people"); ax[1].set_xlim(0,105)
plt.tight_layout(); plt.savefig(C+"5_renewable_electricity.png"); plt.close()
print("charts written")
