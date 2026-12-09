# Fluxo do pipeline

![Fluxo do pipeline](fluxo_pipeline.png)

O mesmo fluxo em Mermaid (o GitHub desenha o diagrama automaticamente):

```mermaid
flowchart LR
    A[("Kaggle / Backloggd<br/>games.csv<br/>1.512 linhas")] --> B["01_extracao_integracao.ipynb<br/>diagnóstico · remove 382 cópias<br/>consolida 13 coletas repetidas"]
    B -->|"games_integrado.csv (1.117 jogos)"| C["02_etl_sql.ipynb<br/>limpar_texto · lista_para_texto<br/>k_para_numero · datas"]
    S1[/"sql/schema.sql"/] --> C
    C --> D[("dados/projeto.db<br/>6 tabelas SQLite")]
    C --> E[/"games_limpo.csv"/]
    S2[/"sql/consultas.sql<br/>12 consultas"/] --> C
    D --> F["03_eda_visualizacao.ipynb<br/>7 gráficos · antes e depois · painel"]
    F --> G[/"docs/figuras/*.png"/]
    G --> H["Resumo executivo<br/>+ slides + vídeo do pitch"]
    R["scripts/gerar_banco.py<br/>(atalho: 01 + 02 em um comando)"] -.-> D
```

| Etapa | Entrada | Saída |
|---|---|---|
| 01 Extração e integração | `dados/brutos/games.csv` | `dados/processados/games_integrado.csv`, `diagnostico_bruto.csv` |
| 02 ETL e SQL | `games_integrado.csv`, `sql/schema.sql`, `sql/consultas.sql` | `dados/projeto.db`, `dados/processados/games_limpo.csv` |
| 03 EDA e visualização | `dados/projeto.db` | `docs/figuras/*.png` |
| Entrega | figuras e conclusões | `docs/resumo_executivo.pdf`, `docs/pitch_slides.pdf`, vídeo |

As fontes HTML do diagrama, do resumo e dos slides ficam em `docs/fontes/`.
