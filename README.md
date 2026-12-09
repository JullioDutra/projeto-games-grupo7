# Nota alta não traz jogadores agora, mas multiplica quem quer jogar depois

**Projeto final · Grupo 7**: análise da base de jogos do Backloggd (1980-2023), do dado bruto à recomendação.

> **Big Idea:** para escolher o próximo projeto, um estúdio deve **apostar em gêneros em que a qualidade é reconhecida (RPG, Estratégia por turnos, Visual Novel)** e **medir o sucesso também pela wishlist**, porque jogos com nota 4 ou mais têm **4,6 vezes mais wishlist**, e não mais jogadores no curto prazo.

![Painel final](docs/figuras/painel_final.png)

## 🎬 Vídeo do pitch

**Link:** _ADICIONAR AQUI o link do YouTube (não listado) ou do Google Drive (acesso para "qualquer pessoa com o link")_

Slides: [`docs/pitch_slides.pdf`](docs/pitch_slides.pdf) · Resumo executivo: [`docs/resumo_executivo.pdf`](docs/resumo_executivo.pdf)

## Tema

**Público:** estúdios e publicadoras de jogos que vão escolher o próximo projeto.

**Perguntas:**
1. A nota da comunidade acompanha o **alcance** de um jogo (quantos jogaram) ou a **demanda** (quantos querem jogar)?
2. Em quais **gêneros** é mais fácil ser bem avaliado?

**Principais resultados** (1.080 jogos lançados até 2022 e com nota):

| Achado | Número |
|---|---|
| Correlação nota × jogadores (Spearman) | **0,09**: quase nenhuma |
| Correlação nota × wishlist (Spearman) | **0,51**: moderada |
| Wishlist dos jogos com nota ≥ 4, comparada à dos jogos com nota ≤ 3 | **4,6×** (jogadores: só 1,5×) |
| % de jogos com nota ≥ 4 | Visual Novel **64%**, Estratégia por turnos **46%**, RPG **42%**, média geral 33%, Racing 16%, Fighting **10%** |

## Integrantes

| Nome | Matrícula |
|---|---|
| Thales Murillo Siqueira Teodoro | 2320908 |
| Jullio Cesar Godoi Dutra | 2310206 |
| Ryan Gustavo Leite Teodoro | 2311671 |
| João Marcelo Conceição Sousa | 2311149 |

## Fontes de dados

Todos os dados são reais e públicos.

| Fonte | Link | Uso |
|---|---|---|
| Popular Video Games 1980-2023 (Kaggle, autor arnabchaki) | https://www.kaggle.com/datasets/arnabchaki/popular-video-games-1980-2023 | Arquivo `games.csv` (1.512 linhas, 14 colunas), salvo em `dados/brutos/games.csv` |
| Backloggd (origem da raspagem) | https://www.backloggd.com/ | Site de onde o autor do dataset coletou os dados (coleta do início de 2023) |

## Estrutura do repositório

```
├── README.md
├── requirements.txt
├── notebooks/
│   ├── 01_extracao_integracao.ipynb   # leitura, diagnóstico, remoção de duplicatas, integração
│   ├── 02_etl_sql.ipynb               # funções de limpeza, modelagem, carga no SQLite, consultas, auditoria
│   └── 03_eda_visualizacao.ipynb      # 7 gráficos (7 tipos), antes e depois, painel final
├── sql/
│   ├── schema.sql                     # criação das 6 tabelas
│   └── consultas.sql                  # 12 consultas analíticas e de validação
├── dados/
│   ├── brutos/games.csv               # arquivo original da fonte
│   ├── processados/                   # games_integrado.csv, games_limpo.csv, diagnostico_bruto.csv
│   └── projeto.db                     # banco SQLite final
├── scripts/
│   └── gerar_banco.py                 # recria dados/processados e dados/projeto.db em um comando
└── docs/
    ├── dicionario_dados.md
    ├── fluxo_pipeline.md / .png       # diagrama do pipeline
    ├── resumo_executivo.pdf           # 1 página: Big Idea, 2 gráficos, recomendações, limitações
    ├── pitch_slides.pdf
    ├── roteiro_pitch.md               # divisão das falas do vídeo
    ├── figuras/                       # PNGs gerados pelo notebook 03
    └── fontes/                        # HTML de origem do resumo, slides e diagrama
```

## Pipeline

![Fluxo do pipeline](docs/fluxo_pipeline.png)

Detalhes em [`docs/fluxo_pipeline.md`](docs/fluxo_pipeline.md) e no [dicionário de dados](docs/dicionario_dados.md).

| Etapa | O que faz | Números |
|---|---|---|
| 01 Extração e integração | Lê o CSV, mede os problemas, remove cópias exatas e junta o mesmo jogo coletado duas vezes | 1.512 → 1.130 → **1.117 jogos** |
| 02 ETL e SQL | `limpar_texto()`, `lista_para_texto()`, `k_para_numero()`, datas; carga no SQLite; 12 consultas; auditoria de antes e depois | 4.535 listas, 3.356 números com "K" e 1.135 espaços extras → 0 |
| 03 EDA e visualização | Histograma, linha, boxplot, barras, dispersão, mapa de calor, barras agrupadas, antes e depois, painel | 1.080 jogos no recorte |

## Como rodar

Requisitos: Python 3.10 ou mais novo.

```bash
git clone https://github.com/JullioDutra/projeto-games-grupo7.git
cd projeto-games-grupo7
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

**Opção 1: notebooks (o pipeline completo).** Abra o Jupyter e rode, nesta ordem, **Kernel → Restart & Run All** em cada notebook:

```bash
jupyter notebook notebooks/
```

1. `01_extracao_integracao.ipynb`
2. `02_etl_sql.ipynb` (recria `dados/projeto.db`)
3. `03_eda_visualizacao.ipynb` (recria `docs/figuras/`)

Ou, pelo terminal:

```bash
cd notebooks && for n in 01_extracao_integracao 02_etl_sql 03_eda_visualizacao; do jupyter nbconvert --to notebook --execute --inplace $n.ipynb; done
```

**Opção 2: só o banco.**

```bash
python scripts/gerar_banco.py
```

**Consultas SQL avulsas:** abra `dados/projeto.db` no [DB Browser for SQLite](https://sqlitebrowser.org/) ou rode `sqlite3 dados/projeto.db < sql/consultas.sql`.

**No Google Colab:** suba a pasta do repositório para o Drive (ou rode `!git clone` no Colab), entre na pasta `notebooks` com `%cd` e execute os notebooks na ordem. Os caminhos são relativos à raiz do repositório.

## Limitações

- **Amostra, não o mercado:** são os jogos mais populares do Backloggd. Clássicos antigos aparecem porque sobreviveram (viés de sobrevivência).
- **Uma única coleta (início de 2023):** jogos de 2023 em diante ficaram fora das análises de nota.
- **Comunidade ≠ vendas:** "jogaram" e "wishlist" são registros de usuários, não receita.
- **Contagens arredondadas** na fonte ("3.9K") e só 6 reviews de amostra por jogo.
- **Correlação não é causa.**
- Um jogo conta em todos os seus gêneros, então as categorias se sobrepõem.
