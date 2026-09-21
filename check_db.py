import duckdb
import os

# 1. Pindah ke folder dbt agar relative path '../' dibaca dengan benar
os.chdir('finance_dbt')

# 2. Karena sudah di dalam finance_dbt, panggil dev.duckdb secara langsung
con = duckdb.connect('dev.duckdb', read_only=True)

# 3. Eksekusi query
query = 'select * from "dev"."main"."stg_financial_report"'
print(con.sql(query))