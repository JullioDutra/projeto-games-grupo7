-- Esquema do banco dados/projeto.db (SQLite)
-- Modelo: uma tabela fato de jogos + dimensões de gênero e equipe (N:N) + reviews (1:N)

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS jogo_equipe;
DROP TABLE IF EXISTS jogo_genero;
DROP TABLE IF EXISTS equipes;
DROP TABLE IF EXISTS generos;
DROP TABLE IF EXISTS jogos;

CREATE TABLE jogos (
    id_jogo               INTEGER PRIMARY KEY,
    titulo                TEXT    NOT NULL,
    data_lancamento       TEXT,            -- AAAA-MM-DD; nulo quando a fonte dizia "TBD"
    ano                   INTEGER,
    genero_principal      TEXT,            -- primeiro gênero listado na fonte
    nota                  REAL CHECK (nota BETWEEN 0 AND 5),
    num_reviews           INTEGER,
    jogaram               INTEGER,
    jogando               INTEGER,
    backlog               INTEGER,
    wishlist              INTEGER,
    interesse_por_jogador REAL,            -- (backlog + wishlist) / jogaram
    resumo                TEXT
);

CREATE TABLE generos (
    id_genero INTEGER PRIMARY KEY,
    nome      TEXT NOT NULL UNIQUE
);

CREATE TABLE jogo_genero (
    id_jogo   INTEGER NOT NULL REFERENCES jogos (id_jogo),
    id_genero INTEGER NOT NULL REFERENCES generos (id_genero),
    PRIMARY KEY (id_jogo, id_genero)
);

CREATE TABLE equipes (
    id_equipe INTEGER PRIMARY KEY,
    nome      TEXT NOT NULL UNIQUE
);

CREATE TABLE jogo_equipe (
    id_jogo   INTEGER NOT NULL REFERENCES jogos (id_jogo),
    id_equipe INTEGER NOT NULL REFERENCES equipes (id_equipe),
    PRIMARY KEY (id_jogo, id_equipe)
);

CREATE TABLE reviews (
    id_review INTEGER PRIMARY KEY,
    id_jogo   INTEGER NOT NULL REFERENCES jogos (id_jogo),
    ordem     INTEGER NOT NULL,
    texto     TEXT    NOT NULL
);

CREATE INDEX idx_jogos_ano ON jogos (ano);
CREATE INDEX idx_jogo_genero_genero ON jogo_genero (id_genero);
CREATE INDEX idx_jogo_equipe_equipe ON jogo_equipe (id_equipe);
CREATE INDEX idx_reviews_jogo ON reviews (id_jogo);
