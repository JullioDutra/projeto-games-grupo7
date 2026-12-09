# Dicionário de dados

**Fonte:** [Popular Video Games 1980-2023](https://www.kaggle.com/datasets/arnabchaki/popular-video-games-1980-2023) (Kaggle, autor arnabchaki), raspado do site [Backloggd](https://www.backloggd.com/). Coleta feita no início de 2023.

- **Arquivo bruto:** `dados/brutos/games.csv`, com 1.512 linhas e 14 colunas (SHA-256 `356da284…1fce7180`).
- **Base limpa:** `dados/processados/games_limpo.csv` e o banco `dados/projeto.db`, com 1.117 jogos únicos.

O esquema completo do banco está em [`sql/schema.sql`](../sql/schema.sql).

---

## 1. Base bruta → base limpa

| Coluna bruta | Coluna limpa | Tipo bruto | Tipo limpo | Transformação |
|---|---|---|---|---|
| `Unnamed: 0` | (removida) | int | – | Contador de linhas da raspagem. Escondia as 382 cópias exatas. |
| `Title` | `titulo` | texto | texto | `limpar_texto()` |
| `Release Date` | `data_lancamento`, `ano` | texto ("Feb 25, 2022") | data (AAAA-MM-DD), inteiro | `pd.to_datetime(format="%b %d, %Y")`. "releases on TBD" vira nulo. |
| `Team` | `equipe` + tabelas `equipes` / `jogo_equipe` | lista em texto | texto "A, B" + tabelas | `lista_para_texto()` / `texto_para_lista()` |
| `Rating` | `nota` | decimal | decimal | Sem alteração. 13 nulos mantidos. |
| `Times Listed` | (removida) | texto "3.9K" | – | Igual a `Number of Reviews` em 100% das linhas. |
| `Number of Reviews` | `num_reviews` | texto "3.9K" | inteiro | `k_para_numero()` |
| `Genres` | `generos`, `genero_principal` + tabelas `generos` / `jogo_genero` | lista em texto | texto + tabelas | `lista_para_texto()`. O gênero principal é o 1º da lista. |
| `Summary` | `resumo` | texto | texto | `limpar_texto()`: tira quebras de linha e espaços extras. |
| `Reviews` | `reviews` (CSV) + tabela `reviews` | lista em texto | texto separado por " \| " + tabela | `lista_para_texto(separador=" \| ")` |
| `Plays` | `jogaram` | texto "17K" | inteiro | `k_para_numero()` |
| `Playing` | `jogando` | texto | inteiro | `k_para_numero()` |
| `Backlogs` | `backlog` | texto | inteiro | `k_para_numero()` |
| `Wishlist` | `wishlist` | texto | inteiro | `k_para_numero()` |
| (nova) | `interesse_por_jogador` | – | decimal | `(backlog + wishlist) / jogaram` |
| (nova) | `qtd_reviews_amostra` (só no CSV) | – | inteiro | Quantidade de reviews de amostra do jogo. |

---

## 2. Tabelas do banco `dados/projeto.db`

### `jogos` (1.117 linhas): uma linha por jogo

| Coluna | Tipo | Nulos | Descrição | Exemplo |
|---|---|---|---|---|
| `id_jogo` | INTEGER, PK | 0 | Identificador do jogo (1 a 1.117) | 1 |
| `titulo` | TEXT | 0 | Nome do jogo | Elden Ring |
| `data_lancamento` | TEXT (AAAA-MM-DD) | 3 | Data de lançamento. Nula quando a fonte dizia "TBD". | 2022-02-25 |
| `ano` | INTEGER | 3 | Ano de lançamento (1980 a 2025) | 2022 |
| `genero_principal` | TEXT | 3 | Primeiro gênero listado na fonte | Adventure |
| `nota` | REAL (0 a 5) | 13 | Nota média dada pelos usuários do Backloggd (de 0,7 a 4,8 na base). Nula para jogos sem avaliações suficientes. | 4.5 |
| `num_reviews` | INTEGER | 0 | Número de reviews escritas no Backloggd | 3900 |
| `jogaram` | INTEGER | 0 | Usuários que marcaram o jogo como jogado | 17000 |
| `jogando` | INTEGER | 0 | Usuários jogando no momento da coleta | 3800 |
| `backlog` | INTEGER | 0 | Usuários que têm o jogo e pretendem jogar | 4600 |
| `wishlist` | INTEGER | 0 | Usuários que querem o jogo | 4800 |
| `interesse_por_jogador` | REAL | 1 | (backlog + wishlist) ÷ jogaram. Nulo quando `jogaram` = 0. | 0.553 |
| `resumo` | TEXT | 1 | Sinopse do jogo | Elden Ring is a fantasy… |

### `generos` (23 linhas)

| Coluna | Tipo | Descrição |
|---|---|---|
| `id_genero` | INTEGER, PK | Identificador |
| `nome` | TEXT, único | Gênero: Adventure, Arcade, Brawler, Card & Board Game, Fighting, Indie, MOBA, Music, Pinball, Platform, Point-and-Click, Puzzle, Quiz/Trivia, RPG, Racing, Real Time Strategy, Shooter, Simulator, Sport, Strategy, Tactical, Turn Based Strategy, Visual Novel |

### `jogo_genero` (2.682 linhas): ponte N:N

| Coluna | Tipo | Descrição |
|---|---|---|
| `id_jogo` | INTEGER, FK → `jogos` | Jogo |
| `id_genero` | INTEGER, FK → `generos` | Gênero do jogo (um jogo tem de 0 a vários) |

### `equipes` (664 linhas)

| Coluna | Tipo | Descrição |
|---|---|---|
| `id_equipe` | INTEGER, PK | Identificador |
| `nome` | TEXT, único | Desenvolvedora ou publicadora (ex.: Nintendo, FromSoftware) |

### `jogo_equipe` (1.998 linhas): ponte N:N

| Coluna | Tipo | Descrição |
|---|---|---|
| `id_jogo` | INTEGER, FK → `jogos` | Jogo |
| `id_equipe` | INTEGER, FK → `equipes` | Equipe envolvida |

### `reviews` (6.610 linhas): 1:N

| Coluna | Tipo | Descrição |
|---|---|---|
| `id_review` | INTEGER, PK | Identificador |
| `id_jogo` | INTEGER, FK → `jogos` | Jogo avaliado |
| `ordem` | INTEGER | Posição da review na página (1 a 6) |
| `texto` | TEXT | Texto da review, já limpo |

---

## 3. Arquivos intermediários

| Arquivo | Gerado por | Conteúdo |
|---|---|---|
| `dados/processados/diagnostico_bruto.csv` | notebook 01 | Contagem de cada tipo de problema na base bruta |
| `dados/processados/games_integrado.csv` | notebook 01 | 1.117 linhas, com cabeçalhos em português e valores ainda no formato original |
| `dados/processados/games_limpo.csv` | notebook 02 / `scripts/gerar_banco.py` | Base limpa e tipada, em um único arquivo |
| `docs/figuras/*.png` | notebook 03 | Gráficos e painel |

## 4. Recorte usado nas análises

Nas análises de nota (notebook 03 e consultas `q02`, `q04`, `q05` e `q08`) entram só os **1.080 jogos lançados até 31/12/2022 e com nota**. Jogos de 2023 em diante ainda tinham poucas jogadas registradas na data da coleta.
