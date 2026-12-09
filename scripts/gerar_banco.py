"""
Gera dados/processados/*.csv e dados/projeto.db a partir de dados/brutos/games.csv.

Faz, em um só passo, o mesmo que os notebooks 01 (extração e integração)
e 02 (ETL e SQL). Uso, a partir da raiz do repositório:

    python scripts/gerar_banco.py
"""

from __future__ import annotations

import ast
import re
import sqlite3
from pathlib import Path

import pandas as pd

RAIZ = Path(__file__).resolve().parents[1]
ARQ_BRUTO = RAIZ / "dados" / "brutos" / "games.csv"
DIR_PROC = RAIZ / "dados" / "processados"
ARQ_DB = RAIZ / "dados" / "projeto.db"
ARQ_SCHEMA = RAIZ / "sql" / "schema.sql"

NOMES_COLUNAS = {
    "Title": "titulo",
    "Release Date": "data_lancamento",
    "Team": "equipe",
    "Rating": "nota",
    "Times Listed": "vezes_listado",
    "Number of Reviews": "num_reviews",
    "Genres": "generos",
    "Summary": "resumo",
    "Reviews": "reviews",
    "Plays": "jogaram",
    "Playing": "jogando",
    "Backlogs": "backlog",
    "Wishlist": "wishlist",
}
COLUNAS_K = ["vezes_listado", "num_reviews", "jogaram", "jogando", "backlog", "wishlist"]


# --------------------------------------------------------------------------
# Funções de padronização (as mesmas do notebook 02)
# --------------------------------------------------------------------------
def limpar_texto(valor):
    """Troca quebras de linha e espaços repetidos por um espaço e tira as pontas."""
    if pd.isna(valor):
        return pd.NA
    texto = re.sub(r"\s+", " ", str(valor)).strip()
    return texto if texto and texto.lower() != "nan" else pd.NA


def texto_para_lista(valor) -> list[str]:
    """Converte "['A', 'B']" em ['A', 'B'] com literal_eval (seguro, não executa código)."""
    if pd.isna(valor):
        return []
    try:
        itens = ast.literal_eval(str(valor))
    except (ValueError, SyntaxError):
        return []
    if not isinstance(itens, (list, tuple)):
        itens = [itens]
    limpos = [limpar_texto(i) for i in itens]
    return [i for i in limpos if isinstance(i, str)]


def lista_para_texto(valor, separador: str = ", "):
    """Converte "['A', 'B']" em 'A, B'; lista vazia vira nulo."""
    itens = texto_para_lista(valor)
    return separador.join(itens) if itens else pd.NA


def k_para_numero(valor):
    """'17K' -> 17000, '3.9K' -> 3900, '496' -> 496."""
    if pd.isna(valor):
        return pd.NA
    texto = str(valor).strip().upper().replace(",", "")
    multiplicador = 1
    if texto.endswith("K"):
        multiplicador, texto = 1_000, texto[:-1]
    elif texto.endswith("M"):
        multiplicador, texto = 1_000_000, texto[:-1]
    try:
        return int(round(float(texto) * multiplicador))
    except ValueError:
        return pd.NA


# --------------------------------------------------------------------------
# Etapa 1: extração e integração
# --------------------------------------------------------------------------
def extrair() -> pd.DataFrame:
    return pd.read_csv(ARQ_BRUTO)


def integrar(df_bruto: pd.DataFrame) -> pd.DataFrame:
    """Remove o contador, as cópias exatas e consolida o mesmo jogo coletado duas vezes."""
    df = df_bruto.drop(columns=["Unnamed: 0"]).drop_duplicates(keep="first")
    df = df.rename(columns=NOMES_COLUNAS)
    # Mesmo título + mesma data = mesmo jogo raspado em momentos diferentes.
    # Fica a versão com mais listas (a coleta mais recente/completa).
    df["_ordem"] = df["vezes_listado"].map(k_para_numero)
    df = (
        df.sort_values("_ordem", ascending=False, kind="stable")
        .drop_duplicates(subset=["titulo", "data_lancamento"], keep="first")
        .sort_index()
        .drop(columns="_ordem")
        .reset_index(drop=True)
    )
    return df


# --------------------------------------------------------------------------
# Etapa 2: transformação
# --------------------------------------------------------------------------
def transformar(df: pd.DataFrame) -> pd.DataFrame:
    out = pd.DataFrame()
    out["id_jogo"] = range(1, len(df) + 1)
    out["titulo"] = df["titulo"].map(limpar_texto)
    datas = df["data_lancamento"].replace("releases on TBD", pd.NA)
    out["data_lancamento"] = pd.to_datetime(datas, format="%b %d, %Y", errors="coerce")
    out["ano"] = out["data_lancamento"].dt.year.astype("Int64")
    out["equipe"] = df["equipe"].map(lista_para_texto)
    out["generos"] = df["generos"].map(lista_para_texto)
    out["genero_principal"] = df["generos"].map(lambda v: (texto_para_lista(v) or [pd.NA])[0])
    out["nota"] = pd.to_numeric(df["nota"], errors="coerce")
    for col in COLUNAS_K:
        out[col] = df[col].map(k_para_numero).astype("Int64")
    out["resumo"] = df["resumo"].map(limpar_texto)
    out["reviews"] = df["reviews"].map(lambda v: lista_para_texto(v, separador=" | "))
    out["qtd_reviews_amostra"] = df["reviews"].map(lambda v: len(texto_para_lista(v)))
    # Coluna redundante: vezes_listado é 100% igual a num_reviews.
    assert (out["vezes_listado"] == out["num_reviews"]).all()
    out = out.drop(columns="vezes_listado")
    # Métrica derivada: quantos jogadores ainda querem jogar para cada um que já jogou.
    out["interesse_por_jogador"] = (
        (out["backlog"] + out["wishlist"]) / out["jogaram"].replace(0, pd.NA)
    ).astype("Float64").round(3)
    return out


def tabelas_normalizadas(df_original: pd.DataFrame, limpo: pd.DataFrame) -> dict[str, pd.DataFrame]:
    """Quebra as listas (gêneros, equipes, reviews) em tabelas próprias."""
    def explodir(coluna_original: str, nome: str):
        pares = [
            (id_jogo, item)
            for id_jogo, valor in zip(limpo["id_jogo"], df_original[coluna_original])
            for item in dict.fromkeys(texto_para_lista(valor))  # sem repetição
        ]
        ponte = pd.DataFrame(pares, columns=["id_jogo", nome])
        dim = (
            ponte[[nome]].drop_duplicates().sort_values(nome).reset_index(drop=True)
        )
        dim.insert(0, f"id_{nome}", range(1, len(dim) + 1))
        ponte = ponte.merge(dim, on=nome)[["id_jogo", f"id_{nome}"]]
        return dim, ponte.sort_values(["id_jogo", f"id_{nome}"]).reset_index(drop=True)

    generos, jogo_genero = explodir("generos", "genero")
    equipes, jogo_equipe = explodir("equipe", "equipe")
    reviews = pd.DataFrame(
        [
            (id_jogo, ordem, texto)
            for id_jogo, valor in zip(limpo["id_jogo"], df_original["reviews"])
            for ordem, texto in enumerate(texto_para_lista(valor), start=1)
        ],
        columns=["id_jogo", "ordem", "texto"],
    )
    reviews.insert(0, "id_review", range(1, len(reviews) + 1))
    return {
        "generos": generos.rename(columns={"genero": "nome"}),
        "jogo_genero": jogo_genero,
        "equipes": equipes.rename(columns={"equipe": "nome"}),
        "jogo_equipe": jogo_equipe,
        "reviews": reviews,
    }


# --------------------------------------------------------------------------
# Etapa 3: carga
# --------------------------------------------------------------------------
COLUNAS_JOGOS = [
    "id_jogo", "titulo", "data_lancamento", "ano", "genero_principal", "nota",
    "num_reviews", "jogaram", "jogando", "backlog", "wishlist",
    "interesse_por_jogador", "resumo",
]


def carregar(limpo: pd.DataFrame, tabelas: dict[str, pd.DataFrame]) -> None:
    ARQ_DB.unlink(missing_ok=True)
    with sqlite3.connect(ARQ_DB) as con:
        con.executescript(ARQ_SCHEMA.read_text(encoding="utf-8"))
        jogos = limpo[COLUNAS_JOGOS].copy()
        jogos["data_lancamento"] = jogos["data_lancamento"].dt.strftime("%Y-%m-%d")
        jogos = jogos.astype(object).where(jogos.notna(), None)
        jogos.to_sql("jogos", con, if_exists="append", index=False)
        for nome in ["generos", "equipes", "jogo_genero", "jogo_equipe", "reviews"]:
            tabelas[nome].to_sql(nome, con, if_exists="append", index=False)
        con.commit()


def main() -> None:
    DIR_PROC.mkdir(parents=True, exist_ok=True)
    bruto = extrair()
    integrado = integrar(bruto)
    limpo = transformar(integrado)
    tabelas = tabelas_normalizadas(integrado, limpo)

    integrado.to_csv(DIR_PROC / "games_integrado.csv", index=False)
    limpo.to_csv(DIR_PROC / "games_limpo.csv", index=False, date_format="%Y-%m-%d")
    carregar(limpo, tabelas)

    print(f"Bruto: {len(bruto)} linhas | integrado: {len(integrado)} | limpo: {len(limpo)}")
    for nome, t in tabelas.items():
        print(f"  {nome}: {len(t)} linhas")
    print(f"Banco salvo em {ARQ_DB.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
