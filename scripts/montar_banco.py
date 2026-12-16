"""Monta o banco SQLite a partir dos CSV e roda as consultas do projeto.

Uso:
    python scripts/montar_banco.py            # cria producao.db e mostra os resultados
    python scripts/montar_banco.py --so-banco # só cria o banco

Só usa a biblioteca padrão do Python.
"""
import csv
import re
import sqlite3
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
DADOS = RAIZ / "data"
SQL = RAIZ / "sql"
BANCO = RAIZ / "producao.db"

TABELAS = [
    "milk_production",
    "cheese_production",
    "coffee_production",
    "honey_production",
    "yogurt_production",
    "state_lookup",
]
NUMERICAS = {"Year", "State_ANSI", "Commodity_ID", "Value"}


def limpar(coluna, valor):
    """Tira as vírgulas de milhar ("1,035,000" -> 1035000).

    Campo vazio vira NULL. Valores suprimidos pelo USDA, como "(D)",
    ficam como texto para não serem confundidos com zero.
    """
    if coluna not in NUMERICAS:
        return valor
    texto = (valor or "").replace(",", "").strip()
    if texto == "":
        return None
    return int(texto) if texto.lstrip("-").isdigit() else texto


def comandos(arquivo):
    """Divide um arquivo .sql em comandos completos."""
    atual = ""
    for linha in arquivo.read_text(encoding="utf-8").splitlines(keepends=True):
        atual += linha
        if sqlite3.complete_statement(atual):
            yield atual.strip()
            atual = ""


def montar():
    BANCO.unlink(missing_ok=True)
    con = sqlite3.connect(BANCO)
    for cmd in comandos(SQL / "01_criar_tabelas.sql"):
        con.execute(cmd)
    for tabela in TABELAS:
        with open(DADOS / f"{tabela}.csv", encoding="utf-8-sig", newline="") as f:
            leitor = csv.DictReader(f)
            colunas = leitor.fieldnames
            linhas = [[limpar(c, r[c]) for c in colunas] for r in leitor]
        marcas = ",".join("?" * len(colunas))
        con.executemany(f"INSERT INTO {tabela} ({','.join(colunas)}) VALUES ({marcas})", linhas)
        print(f"{tabela:<18} {len(linhas):>6} linhas")
    con.commit()
    return con


def rodar(con, arquivo):
    print(f"\n===== {arquivo.name} =====")
    for cmd in comandos(arquivo):
        cursor = con.execute(cmd)
        linhas = cursor.fetchall()
        titulo = next((l for l in cmd.splitlines() if re.match(r"-- [0-9A-Z]+\. ", l)), "")
        print(f"\n{titulo}")
        print("  " + " | ".join(d[0] for d in cursor.description))
        for linha in linhas[:10]:
            print("  " + " | ".join("NULL" if v is None else str(v) for v in linha))
        if len(linhas) > 10:
            print(f"  ... ({len(linhas)} linhas no total)")


if __name__ == "__main__":
    con = montar()
    print(f"\nBanco criado em {BANCO.name}")
    if "--so-banco" not in sys.argv:
        rodar(con, SQL / "02_perguntas_do_negocio.sql")
        rodar(con, SQL / "03_tendencias_e_anomalias.sql")
    con.close()
