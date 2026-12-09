-- =====================================================================
-- Projeto Games - Grupo 7
-- Consultas analíticas sobre dados/projeto.db (SQLite)
-- O esquema das tabelas está em sql/schema.sql.
-- Cada consulta começa com "-- name: <nome>"; o notebook 02 lê este
-- arquivo, separa as consultas por esse marcador e executa todas.
-- Recorte padrão das análises: jogos já lançados até 31/12/2022 e com
-- nota (a coleta é do início de 2023; jogos de 2023 em diante ainda
-- tinham poucas jogadas registradas).
-- =====================================================================


-- name: q01_visao_geral
-- Tamanho da base e completude das principais colunas.
SELECT
    COUNT(*)                                    AS total_jogos,
    SUM(nota IS NULL)                           AS sem_nota,
    SUM(data_lancamento IS NULL)                AS sem_data,
    MIN(ano)                                    AS primeiro_ano,
    MAX(ano)                                    AS ultimo_ano,
    ROUND(AVG(nota), 2)                         AS nota_media,
    SUM(jogaram)                                AS total_jogaram
FROM jogos;


-- name: q02_top10_nota
-- Os 10 jogos lançados com melhor nota (desempate: mais reviews).
SELECT titulo, ano, nota, num_reviews, jogaram
FROM jogos
WHERE nota IS NOT NULL AND data_lancamento <= '2022-12-31'
ORDER BY nota DESC, num_reviews DESC
LIMIT 10;


-- name: q03_top10_jogados
-- Os 10 jogos com mais jogadores registrados.
SELECT titulo, ano, nota, jogaram, wishlist
FROM jogos
ORDER BY jogaram DESC
LIMIT 10;


-- name: q04_generos_resumo
-- Por gênero (um jogo pode ter vários): quantidade, nota média,
-- % de jogos com nota >= 4 e média de jogadores e de wishlist.
SELECT
    g.nome                                        AS genero,
    COUNT(*)                                      AS jogos,
    ROUND(AVG(j.nota), 2)                         AS nota_media,
    ROUND(100.0 * AVG(j.nota >= 4), 1)            AS pct_nota_4_ou_mais,
    CAST(AVG(j.jogaram)  AS INTEGER)              AS media_jogaram,
    CAST(AVG(j.wishlist) AS INTEGER)              AS media_wishlist
FROM jogos j
JOIN jogo_genero jg ON jg.id_jogo = j.id_jogo
JOIN generos g      ON g.id_genero = jg.id_genero
WHERE j.nota IS NOT NULL AND j.data_lancamento <= '2022-12-31'
GROUP BY g.nome
HAVING COUNT(*) >= 20
ORDER BY nota_media DESC;


-- name: q05_faixas_de_nota
-- Engajamento médio por faixa de nota: a nota acompanha mais a
-- vontade de jogar (wishlist/backlog) do que o número de jogadores.
SELECT
    CASE
        WHEN nota <= 3.0 THEN '1) até 3,0'
        WHEN nota <= 3.5 THEN '2) 3,1 a 3,5'
        WHEN nota <  4.0 THEN '3) 3,6 a 3,9'
        ELSE                  '4) 4,0 ou mais'
    END                                 AS faixa_nota,
    COUNT(*)                            AS jogos,
    CAST(AVG(jogaram)  AS INTEGER)      AS media_jogaram,
    CAST(AVG(backlog)  AS INTEGER)      AS media_backlog,
    CAST(AVG(wishlist) AS INTEGER)      AS media_wishlist
FROM jogos
WHERE nota IS NOT NULL AND data_lancamento <= '2022-12-31'
GROUP BY faixa_nota
ORDER BY faixa_nota;


-- name: q06_lancamentos_por_decada
-- Quantos jogos da base saíram em cada década e a nota média.
SELECT
    (ano / 10) * 10                     AS decada,
    COUNT(*)                            AS jogos,
    ROUND(AVG(nota), 2)                 AS nota_media,
    CAST(AVG(jogaram) AS INTEGER)       AS media_jogaram
FROM jogos
WHERE ano IS NOT NULL
GROUP BY decada
ORDER BY decada;


-- name: q07_equipes_mais_presentes
-- Equipes (publicadoras/desenvolvedoras) com mais jogos na base e com
-- pelo menos 10 jogos avaliados.
SELECT
    e.nome                              AS equipe,
    COUNT(*)                            AS jogos,
    ROUND(AVG(j.nota), 2)               AS nota_media,
    SUM(j.jogaram)                      AS total_jogaram
FROM equipes e
JOIN jogo_equipe je ON je.id_equipe = e.id_equipe
JOIN jogos j        ON j.id_jogo = je.id_jogo
WHERE j.nota IS NOT NULL
GROUP BY e.nome
HAVING COUNT(*) >= 10
ORDER BY jogos DESC, nota_media DESC
LIMIT 15;


-- name: q08_joias_escondidas
-- Jogos com nota >= 4,2 e menos jogadores que a mediana da base:
-- bem avaliados, mas pouco descobertos.
WITH mediana AS (
    SELECT jogaram AS valor
    FROM jogos
    WHERE jogaram IS NOT NULL
    ORDER BY jogaram
    LIMIT 1 OFFSET (SELECT COUNT(*) FROM jogos WHERE jogaram IS NOT NULL) / 2
)
SELECT j.titulo, j.ano, j.genero_principal, j.nota, j.jogaram, j.wishlist
FROM jogos j, mediana m
WHERE j.nota >= 4.2 AND j.jogaram < m.valor AND j.data_lancamento <= '2022-12-31'
ORDER BY j.nota DESC, j.wishlist DESC
LIMIT 15;


-- name: q09_mais_aguardados
-- Jogos não lançados ou recém-lançados na data da coleta (2023+),
-- ordenados pela wishlist: a demanda reprimida da comunidade.
SELECT titulo, data_lancamento, wishlist, backlog, jogaram
FROM jogos
WHERE data_lancamento >= '2023-01-01' OR data_lancamento IS NULL
ORDER BY wishlist DESC
LIMIT 10;


-- name: q10_generos_combinados
-- Pares de gêneros que mais aparecem juntos (self-join na tabela ponte).
SELECT
    g1.nome || ' + ' || g2.nome         AS combinacao,
    COUNT(*)                            AS jogos,
    ROUND(AVG(j.nota), 2)               AS nota_media
FROM jogo_genero a
JOIN jogo_genero b ON b.id_jogo = a.id_jogo AND b.id_genero > a.id_genero
JOIN generos g1    ON g1.id_genero = a.id_genero
JOIN generos g2    ON g2.id_genero = b.id_genero
JOIN jogos j       ON j.id_jogo = a.id_jogo
WHERE j.nota IS NOT NULL
GROUP BY combinacao
HAVING COUNT(*) >= 15
ORDER BY nota_media DESC;


-- name: q11_reviews_por_jogo
-- Validação da tabela de reviews: quantas reviews de amostra cada jogo
-- tem (a fonte guarda no máximo algumas por jogo).
SELECT qtd_reviews, COUNT(*) AS jogos
FROM (
    SELECT j.id_jogo, COUNT(r.id_review) AS qtd_reviews
    FROM jogos j
    LEFT JOIN reviews r ON r.id_jogo = j.id_jogo
    GROUP BY j.id_jogo
)
GROUP BY qtd_reviews
ORDER BY qtd_reviews;


-- name: q12_checagem_integridade
-- Checagens de qualidade depois da carga: tudo deve dar 0.
SELECT
    (SELECT COUNT(*) FROM (SELECT titulo, data_lancamento FROM jogos
                           GROUP BY titulo, data_lancamento HAVING COUNT(*) > 1)) AS jogos_duplicados,
    (SELECT COUNT(*) FROM jogos WHERE nota < 0 OR nota > 5)                       AS notas_fora_da_escala,
    (SELECT COUNT(*) FROM jogo_genero WHERE id_jogo NOT IN (SELECT id_jogo FROM jogos)) AS generos_orfaos,
    (SELECT COUNT(*) FROM jogos WHERE titulo <> TRIM(titulo))                     AS titulos_com_espaco;
