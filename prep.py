import os, pandas as pd
P=os.path.dirname(os.path.abspath(__file__)); R=P+"/data/raw/"
co2=pd.read_csv(R+"owid-co2-data.csv"); en=pd.read_csv(R+"owid-energy-data.csv")
co2[["country","year","iso_code","population","gdp","co2","co2_per_capita"]].to_csv(P+"/data/co2.csv",index=False,header=False)
en[["country","year","iso_code","primary_energy_consumption","renewables_share_energy","renewables_share_elec",
    "fossil_share_energy","coal_share_energy","oil_share_energy","gas_share_energy","nuclear_share_energy",
    "hydro_share_energy","solar_share_energy","wind_share_energy","biofuel_share_energy","other_renewables_share_energy"
   ]].to_csv(P+"/data/energy.csv",index=False,header=False)
print("trimmed files written:",len(co2),"co2 rows,",len(en),"energy rows")
