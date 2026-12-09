# Roteiro do pitch: narração única (cerca de 6min30)

**Formato:** o Jullio narra o vídeo inteiro, com a tela compartilhada nos slides (`docs/pitch_slides.pdf`) e a câmera ligada num canto.

**Ritmo:** cerca de 140 palavras por minuto. Leia em voz alta uma vez com cronômetro antes de gravar.

> ⚠️ **Atenção:** a tarefa pede que **todos os integrantes falem**. Para cumprir esse requisito com o mínimo de esforço, a **Abertura** tem 4 falas curtas, uma de cada integrante (cerca de 5 segundos cada). Os outros podem gravar a sua fala no celular e mandar o arquivo. Eu junto na edição.

**Legenda das marcações:**
- `[TELA]`: o que aparece na tela
- `[INSERÇÃO]`: o que eu coloco na edição (número animado, destaque, legenda)
- `(pausa)`: respirar um segundo antes de seguir

---

## 0. Abertura com o grupo (0:00 – 0:25)

`[TELA]` Slide 1 (capa) · `[INSERÇÃO]` nome e matrícula na parte de baixo da tela, enquanto cada um fala

> **Thales:** "Oi, eu sou o Thales."
> **Ryan:** "Eu sou o Ryan."
> **João Marcelo:** "Eu sou o João Marcelo."
> **Jullio:** "E eu sou o Jullio. Somos o Grupo 7, e eu vou apresentar o nosso projeto."

*(Se ninguém mais for falar, o Jullio diz: "Eu sou o Jullio, do Grupo 7, formado também pelo Thales, pelo Ryan e pelo João Marcelo.")*

---

## 1. O gancho (0:25 – 0:55)

`[TELA]` Slide 1 · `[INSERÇÃO]` o título do slide aparece palavra por palavra

> "Imagine que você tem um estúdio de games e precisa decidir qual vai ser o próximo jogo. (pausa)
> A intuição diz: faça um jogo bem avaliado que ele vai vender. Os dados mostram uma coisa mais interessante.
> Nota alta **não** traz mais jogadores logo de cara. Mas ela **multiplica** a quantidade de gente que **quer** jogar. E é isso que este projeto mostra."

---

## 2. A pergunta e os dados (0:55 – 1:45)

`[TELA]` Slide 2 · `[INSERÇÃO]` logo/print do Backloggd e o selo "dados reais e públicos"

> "Partimos de duas perguntas. Primeira: a nota que a comunidade dá a um jogo acompanha o **alcance** dele, ou seja, quantas pessoas já jogaram, ou a **demanda**, quantas ainda querem jogar? Segunda: em quais gêneros é mais fácil ser bem avaliado?
>
> Para responder, usamos uma base pública do Kaggle raspada do **Backloggd**. O Backloggd é uma rede social em que os jogadores registram o que jogaram, o que estão jogando e o que querem jogar, e dão nota de meio ponto a cinco. São jogos lançados de 1980 até 2023."

---

## 3. O pipeline (1:45 – 2:30)

`[TELA]` Slide 3 (diagrama do pipeline) · `[INSERÇÃO]` cada caixa do diagrama acende quando for citada

> "Organizamos o trabalho em um pipeline com três notebooks.
> No primeiro, de **extração e integração**, lemos o arquivo bruto, medimos cada problema e juntamos os registros repetidos.
> No segundo, de **ETL e SQL**, criamos funções de limpeza, transformamos as listas em tabelas e carregamos tudo num banco **SQLite**, com seis tabelas e doze consultas.
> No terceiro fizemos a **análise exploratória** e os gráficos. Tudo roda do início ao fim e está no GitHub."

---

## 4. A limpeza (2:30 – 3:20)

`[TELA]` Slide 4 (tabela de antes e depois) · `[INSERÇÃO]` contador animado **1.512 → 1.117** e "−382 duplicatas" em destaque

> "E a base precisava de muita limpeza. (pausa) **Um quarto das linhas era cópia.** Eram 382 linhas duplicadas, escondidas por uma coluna de contador que deixava cada linha diferente.
> Os números estavam escritos como texto, tipo '17K', então não dava para somar. Mais de **3.300 células** estavam assim. Listas de gêneros e de equipes estavam salvas como texto, e havia datas 'TBD' e espaços sobrando.
> Depois da limpeza, todos esses problemas chegaram a **zero**. Das 1.512 linhas brutas sobraram **1.117 jogos únicos**. Na análise de notas usamos os **1.080** jogos já lançados e com nota."

---

## 5. Achado 1: nota não é alcance (3:20 – 4:05)

`[TELA]` Slide 5 (dispersão) · `[INSERÇÃO]` "**0,09**" em cinza sobre o gráfico da esquerda; depois "**0,51**" em azul sobre o da direita

> "Primeiro achado. Neste gráfico, cada ponto é um jogo. À esquerda está a nota comparada a quantas pessoas jogaram. É uma nuvem sem direção: a correlação é de **0,09**, praticamente zero.
> Quem decide quantas pessoas jogam é a franquia, o marketing e o tempo que o jogo tem no mercado. (pausa)
> À direita está a nota comparada à **wishlist**, a lista de desejos. Aqui os pontos sobem juntos: a correlação é **0,51**. A nota anda junto com a **vontade de jogar**."

---

## 6. Achado 2: o multiplicador (4:05 – 4:40)

`[TELA]` Slide 6 (barras por faixa) · `[INSERÇÃO]` "**4,6×**" grande e azul sobre a barra da wishlist; "1,5×" pequeno sobre a de jogadores

> "Olhando por faixas de nota fica ainda mais claro. Comparando os jogos de nota 4 ou mais com os de nota até 3: os jogadores sobem só **uma vez e meia**. A wishlist sobe **quatro vírgula seis vezes**. (pausa)
> Ou seja, a nota não mostra o passado do jogo. Ela mostra a **demanda futura**."

---

## 7. Achado 3: gênero importa (4:40 – 5:15)

`[TELA]` Slide 7 (barras por gênero) · `[INSERÇÃO]` círculo nas três barras azuis e depois na barra laranja de Fighting

> "Terceiro achado: a chance de ser bem avaliado depende do gênero. Na média, um em cada três jogos tem nota 4 ou mais.
> Em **Visual Novel** são **64%**. Em **Estratégia por turnos**, **46%**. Em **RPG**, **42%**.
> No outro extremo, nos jogos de luta só **10%** chegam lá, e nos de corrida, **16%**."

---

## 8. Big Idea (5:15 – 5:40)

`[TELA]` Slide 8 · `[INSERÇÃO]` nenhuma; deixar o texto respirar · **falar devagar**

> "Então, a nossa recomendação em uma frase: (pausa)
> para escolher o próximo projeto, um estúdio deve **apostar em gêneros em que a qualidade é reconhecida**, como RPG, Estratégia por turnos e Visual Novel, e **medir o sucesso também pela wishlist**, porque é aí que a qualidade aparece primeiro."

---

## 9. Recomendações (5:40 – 6:15)

`[TELA]` Slide 9 · `[INSERÇÃO]` os 4 cartões aparecem um por vez, no ritmo da fala

> "Na prática, são quatro ações.
> **Um:** priorizar RPG e Estratégia por turnos. Têm a melhor taxa de avaliação e público grande.
> **Dois:** usar Visual Novel como aposta de nicho, para construir reputação.
> **Três:** acompanhar wishlist e backlog como meta antes do lançamento.
> **Quatro:** em jogos de luta e de corrida, só entrar com um diferencial muito claro."

---

## 10. Limitações (6:15 – 6:40)

`[TELA]` Slide 10

> "E temos que ser honestos sobre os limites. É uma amostra dos jogos mais populares de uma rede social, não do mercado inteiro. É uma coleta só, do início de 2023. Wishlist não é venda. E correlação não é causa. Como próximo passo, queremos cruzar esses dados com informações de vendas."

---

## 11. Encerramento (6:40 – 6:55)

`[TELA]` Slide 11 · `[INSERÇÃO]` link do GitHub e a frase-título

> "Resumindo: nota alta não enche o jogo de jogadores amanhã, mas enche a fila de quem quer jogar. (pausa) O código, o banco e o resumo executivo estão no nosso GitHub. Obrigado!"

---

## Como gravar para eu conseguir editar

1. **Grave a tela e a câmera juntas** (OBS, Zoom, Meet ou o gravador do PowerPoint ou Google Slides), em **MP4, 1080p ou 720p**.
2. **Se errar, não pare a gravação.** Faça uma pausa de 3 segundos e repita a frase. Eu corto os erros na edição.
3. Deixe **2 segundos de silêncio** no começo e no fim.
4. Mande o arquivo aqui no chat. Se for grande demais para anexar, coloque no **Google Drive** e me passe o link, que eu baixo por lá.
5. As falas dos outros integrantes na abertura podem ser gravadas no celular, cada uma em um arquivo.

**O que eu faço na edição:** cortes de erros e pausas longas; os números e destaques marcados com `[INSERÇÃO]`; nome e matrícula na parte de baixo da tela; legendas em português (opcional); e uma checagem da duração final (entre 5 e 7 minutos).
