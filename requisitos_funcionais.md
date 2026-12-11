# Requisitos Funcionais — Gestão de Biblioteca Municipal

Cada requisito deriva de uma user story do enunciado (secção 5) ou de uma frase do enunciado sem user story associada (marcado como **origem: enunciado**).

Convenções:
- **(a clarificar)** — regra não definida no enunciado; deve ser confirmada com o cliente (ver secção 9).
- **(proposta)** — valor ou regra sugerida pelo grupo, ainda não confirmada.
- **NF-…** — requisitos não funcionais relacionados (ver `requisitos_nao_funcionais_furps.md`).

---

## WP#1 — Leitores

### RF-01 — Consultar e atualizar dados pessoais
- **Ator:** Leitor
- **US:** 1
- **Descrição:** O leitor consulta e atualiza os seus dados pessoais, a sua fotografia e os seus interesses (géneros de livros).
- **Pré-condições:** Leitor autenticado.
- **Regras de negócio:**
  - Só o próprio leitor vê e altera os seus dados (NF-F02).
  - A fotografia é guardada em armazenamento privado (NF-FIS02).
  - Os interesses são escolhidos da lista de géneros existentes (**a clarificar**: número mínimo/máximo).
  - Campos obrigatórios e formatos: **a clarificar**.
- **Critérios de aceitação:**
  - O leitor vê os seus dados atuais.
  - Uma alteração guardada aparece na consulta seguinte.
  - Uma fotografia nova substitui a anterior.
  - Outro leitor não consegue aceder a estes dados.
- **NF relacionados:** NF-F02, NF-L01, NF-FIS02

### RF-02 — Consultar detalhe de um leitor pelo número de leitor
- **Ator:** Bibliotecário
- **US:** 2
- **Descrição:** O bibliotecário consulta o detalhe de um leitor a partir do seu número de leitor.
- **Pré-condições:** Bibliotecário autenticado.
- **Regras de negócio:**
  - O número de leitor identifica um único leitor (**a clarificar**: formato e atribuição automática).
- **Critérios de aceitação:**
  - Um número existente devolve o detalhe do leitor.
  - Um número inexistente mostra mensagem de erro, sem dados.
  - Um leitor não consegue usar esta consulta.
- **NF relacionados:** NF-F01, NF-F02

### RF-03 — Pesquisar leitores por nome, telemóvel ou email
- **Ator:** Bibliotecário
- **US:** 3
- **Descrição:** O bibliotecário pesquisa leitores por nome, telemóvel ou email.
- **Pré-condições:** Bibliotecário autenticado.
- **Regras de negócio:**
  - Pesquisa exata ou parcial (**a clarificar**).
  - Número mínimo de caracteres para pesquisar (**a clarificar**).
- **Critérios de aceitação:**
  - Cada critério (nome, telemóvel, email) devolve os leitores correspondentes.
  - Pesquisa sem resultados mostra mensagem.
  - Um leitor não consegue usar esta pesquisa.
- **NF relacionados:** NF-F01, NF-F02

### RF-04 — Receber sugestões de livros pelos interesses
- **Ator:** Leitor
- **US:** 4
- **Descrição:** O leitor recebe uma lista de livros sugeridos com base nos seus interesses.
- **Pré-condições:** Leitor autenticado com pelo menos um interesse definido.
- **Regras de negócio:**
  - As sugestões pertencem aos géneros de interesse do leitor.
  - Ordenação das sugestões (**a clarificar**).
  - Se os livros sugeridos já estão requisitados ou sem exemplares, incluir ou não (**a clarificar**).
- **Critérios de aceitação:**
  - Todas as sugestões pertencem a pelo menos um género de interesse.
  - Sem interesses definidos, a app pede ao leitor que os escolha.
- **NF relacionados:** NF-P01

### RF-05 — Eliminar a conta
- **Ator:** Leitor
- **US:** 5
- **Descrição:** O leitor elimina a sua conta e os seus dados pessoais.
- **Pré-condições:** Leitor autenticado.
- **Regras de negócio:**
  - Deve confirmar a eliminação antes de a concluir.
  - Os dados pessoais são removidos ou anonimizados em até 30 dias (NF-L02, proposta); a fotografia é apagada do armazenamento.
  - Empréstimos ativos ou multas por pagar **impedem** a eliminação? (**a clarificar**).
  - O histórico de empréstimos é apagado ou anonimizado? (**a clarificar**).
- **Critérios de aceitação:**
  - Após confirmação, o leitor deixa de conseguir iniciar sessão.
  - Os dados pessoais deixam de estar acessíveis.
  - A fotografia deixa de existir no armazenamento.
- **NF relacionados:** NF-L01, NF-L02

---

## WP#2 — Livros e exemplares

### RF-06 — Registar um livro
- **Ator:** Bibliotecário
- **US:** 6
- **Descrição:** O bibliotecário regista um livro com ISBN, título, género, descrição, autor(es) e capa.
- **Pré-condições:** Bibliotecário autenticado; género existente.
- **Regras de negócio:**
  - O ISBN tem de ser válido (dígito de controlo de ISBN-10 ou ISBN-13) e único no catálogo.
  - Título, género, descrição, pelo menos um autor e capa são obrigatórios (**a clarificar**: a capa é obrigatória?).
  - Um autor pode ser criado na hora ou tem de existir (**a clarificar**).
- **Critérios de aceitação:**
  - ISBN inválido é recusado com mensagem.
  - ISBN já existente é recusado com mensagem.
  - Um livro com todos os campos obrigatórios é guardado e aparece no catálogo.
- **NF relacionados:** NF-F01, NF-INT01

### RF-07 — Preencher dados do livro pelo ISBN
- **Ator:** Bibliotecário
- **US:** 7
- **Descrição:** O bibliotecário introduz apenas o ISBN e a app preenche o título, os autores, a descrição e a capa a partir de várias fontes bibliográficas.
- **Pré-condições:** Bibliotecário autenticado; ISBN válido.
- **Regras de negócio:**
  - A app consulta as fontes disponíveis (Google Books e Open Library, NF-INT01).
  - Para cada campo, a app indica de que fonte veio o valor (NF-F06).
  - O bibliotecário pode editar qualquer campo antes de guardar.
  - Quando as fontes divergem, qual valor é sugerido por defeito (**a clarificar**: ex. a capa com melhor resolução, a descrição mais longa).
  - Uma fonte nova pode ser acrescentada sem alterar a lógica de combinação (NF-S04).
- **Critérios de aceitação:**
  - Um ISBN conhecido por pelo menos uma fonte preenche os campos correspondentes.
  - Cada campo mostra a fonte de origem.
  - Se uma fonte falhar, as restantes são usadas e o registo não é bloqueado (NF-R03).
  - Se nenhuma fonte devolver dados, o bibliotecário pode preencher manualmente.
- **NF relacionados:** NF-F06, NF-INT01, NF-R03, NF-P05, NF-S04

### RF-08 — Atualizar dados de um livro, incluindo a capa
- **Ator:** Bibliotecário
- **US:** 8
- **Descrição:** O bibliotecário altera os dados de um livro existente, incluindo a capa.
- **Pré-condições:** Bibliotecário autenticado; livro existente.
- **Regras de negócio:**
  - O ISBN pode ser alterado? (**a clarificar**; sugestão: não).
  - Uma capa nova substitui a anterior.
  - É guardado histórico de alterações? (**a clarificar**).
- **Critérios de aceitação:**
  - Após guardar, o detalhe do livro mostra os dados novos.
  - A capa nova fica disponível para leitores e bibliotecários.
- **NF relacionados:** NF-FIS02, NF-F01

### RF-09 — Registar e retirar exemplares
- **Ator:** Bibliotecário
- **US:** 9
- **Descrição:** O bibliotecário regista exemplares de um livro (código e estado de conservação) e retira um exemplar de circulação.
- **Pré-condições:** Bibliotecário autenticado; livro existente.
- **Regras de negócio:**
  - Cada exemplar tem um código próprio e único (**a clarificar**: formato).
  - Estados de conservação possíveis (**a clarificar**: lista de valores).
  - Um exemplar retirado de circulação deixa de poder ser requisitado.
  - Motivo da retirada é registado? (**a clarificar**).
- **Critérios de aceitação:**
  - Código de exemplar repetido é recusado.
  - Um exemplar retirado não aparece como disponível em nenhuma pesquisa.
- **NF relacionados:** NF-F01, NF-R04

---

## WP#2 — Catálogo (leitura)

### RF-10 — Ver detalhe de um livro pelo ISBN
- **Ator:** Leitor ou Bibliotecário
- **US:** 10
- **Descrição:** Mostra o detalhe de um livro a partir do seu ISBN.
- **Pré-condições:** Nenhuma (catálogo público).
- **Regras de negócio:**
  - O catálogo é público (NF-F03).
  - Mostra dados do livro, autores, género, capa, número de exemplares disponíveis e classificação média (ver RF-20).
  - Acesso sem login (**a confirmar**, NF-F03).
- **Critérios de aceitação:**
  - Um ISBN existente mostra o detalhe completo.
  - Um ISBN inexistente mostra mensagem, sem dados.
- **NF relacionados:** NF-F03, NF-P02

### RF-11 — Pesquisar livros por género, título ou autor
- **Ator:** Leitor
- **US:** 11
- **Descrição:** O leitor pesquisa livros por género, título ou autor.
- **Pré-condições:** Nenhuma (catálogo público).
- **Regras de negócio:**
  - Resultados paginados em blocos de até 20 (NF-P01).
  - É possível combinar critérios? (**a clarificar**).
  - Pesquisa exata ou parcial no título e no autor (**a clarificar**).
- **Critérios de aceitação:**
  - Cada critério devolve apenas livros que o cumprem.
  - Pesquisa sem resultados mostra mensagem.
- **NF relacionados:** NF-P01, NF-P02

---

## WP#3 — Empréstimos e reservas

### RF-12 — Requisitar um livro
- **Ator:** Leitor
- **US:** 12
- **Descrição:** O leitor requisita um livro na app. A data de devolução é apresentada.
- **Pré-condições:** Leitor autenticado; livro com pelo menos um exemplar disponível.
- **Regras de negócio:**
  - Só é aceite se o leitor não tiver livros em atraso.
  - Só é aceite se o leitor não tiver multas por pagar.
  - Só é aceite se o leitor tiver no máximo 3 livros requisitados (contando o pedido atual? **a clarificar**).
  - A data de devolução é 15 dias após o levantamento (**a clarificar**: se a contagem começa na requisição ou no levantamento).
  - A verificação e a criação do empréstimo são feitas no servidor, numa operação atómica (NF-D02, NF-R01, NF-R04).
  - Prazo para levantar o livro na biblioteca após a requisição (**a clarificar**).
- **Critérios de aceitação:**
  - Com todas as condições cumpridas, o empréstimo é criado e a data de devolução é mostrada.
  - Se alguma condição falhar, a requisição é recusada e a app indica a regra violada (NF-U04).
  - Com 20 pedidos simultâneos ao mesmo exemplar, apenas 1 é aceite (NF-R01).
- **NF relacionados:** NF-F04, NF-D02, NF-R01, NF-R04, NF-U04, NF-P03, NF-P04

### RF-13 — Devolver um livro
- **Ator:** Leitor
- **US:** 13
- **Descrição:** O leitor devolve um livro. Se a devolução estiver atrasada, é calculada uma multa por cada dia de atraso.
- **Pré-condições:** Leitor autenticado; empréstimo ativo do livro.
- **Regras de negócio:**
  - Multa = dias de atraso × valor por dia (**a clarificar**: valor, e forma de contar dias).
  - Quem regista a devolução física: o leitor na app ou o bibliotecário no balcão? (**a clarificar**).
  - A devolução e o cálculo da multa são feitos no servidor, numa operação atómica (NF-R04, NF-D02).
  - Após a devolução, o exemplar fica disponível ou passa a uma reserva em espera (ver RF-16 e RF-29).
- **Critérios de aceitação:**
  - Devolução dentro do prazo não gera multa.
  - Devolução atrasada gera uma multa com o valor calculado pelo servidor.
  - A multa fica visível para o leitor e para o bibliotecário.
- **NF relacionados:** NF-F04, NF-R04, NF-D02

### RF-14 — Registar dano num exemplar devolvido
- **Ator:** Bibliotecário
- **US:** 14
- **Descrição:** O bibliotecário regista um dano num exemplar devolvido, com fotografias, e retira o exemplar de circulação.
- **Pré-condições:** Bibliotecário autenticado; exemplar devolvido.
- **Regras de negócio:**
  - É obrigatório pelo menos uma fotografia (**a clarificar**: número mínimo).
  - O exemplar fica fora de circulação (ver RF-09).
  - As fotografias são guardadas em armazenamento privado (NF-FIS02).
  - O dano gera custo ou multa ao leitor? (**a clarificar**; não está no enunciado).
- **Critérios de aceitação:**
  - Um dano sem fotografia é recusado.
  - Após o registo, o exemplar deixa de aparecer como disponível.
- **NF relacionados:** NF-FIS02, NF-R04

### RF-15 — Ver empréstimos ativos e histórico; prolongar empréstimo
- **Ator:** Leitor
- **US:** 15
- **Descrição:** O leitor vê os seus empréstimos ativos e o histórico, e pode prolongar um empréstimo por mais 15 dias.
- **Pré-condições:** Leitor autenticado; empréstimo ativo para prolongar.
- **Regras de negócio:**
  - Só pode prolongar se o empréstimo não estiver em atraso.
  - Só pode prolongar se não houver reservas para o livro.
  - Número máximo de prolongamentos por empréstimo (**a clarificar**).
- **Critérios de aceitação:**
  - Prolongamento válido aumenta a data de devolução em 15 dias.
  - Prolongamento com empréstimo em atraso ou com reservas é recusado com a razão indicada.
  - O histórico mostra os empréstimos já devolvidos.
- **NF relacionados:** NF-F04, NF-U04

### RF-16 — Reservar um livro sem exemplares disponíveis
- **Ator:** Leitor
- **US:** 16
- **Descrição:** Quando todos os exemplares estão emprestados, o leitor reserva o livro e entra na lista de espera.
- **Pré-condições:** Leitor autenticado; livro sem exemplares disponíveis.
- **Regras de negócio:**
  - Só se pode reservar quando não há exemplares disponíveis (ver também a regra de requisição, RF-12).
  - Um leitor não pode ter duas reservas do mesmo livro (**proposta**).
  - Número máximo de reservas por leitor (**a clarificar**).
  - Validade da reserva depois de um exemplar ficar disponível (**a clarificar**; a US 27 fala em "12 horas antes de a reserva expirar").
- **Critérios de aceitação:**
  - Com exemplar disponível, a reserva é recusada com mensagem a sugerir requisição.
  - Sem exemplares, a reserva entra na fila e a app mostra a posição.
- **NF relacionados:** NF-R01, NF-U04

### RF-17 — Consultar e cancelar reservas, com posição na fila
- **Ator:** Leitor
- **US:** 17
- **Descrição:** O leitor consulta as suas reservas, vê a sua posição na fila e pode cancelar.
- **Pré-condições:** Leitor autenticado.
- **Regras de negócio:**
  - A posição é a ordem de chegada à fila.
  - Ao cancelar, as posições seguintes são recalculadas.
  - Quando um exemplar fica disponível, o próximo da fila é avisado (ver RF-29).
- **Critérios de aceitação:**
  - A app mostra todas as reservas ativas e a posição em cada uma.
  - Após cancelar, a reserva deixa de aparecer e a posição dos restantes desce.
- **NF relacionados:** NF-U04

---

## WP#4 — Avaliações

### RF-18 — Avaliar um livro ao devolvê-lo
- **Ator:** Leitor
- **US:** 18
- **Descrição:** Depois de devolver um livro, o leitor avalia-o com 1 a 5 estrelas e pode deixar um comentário.
- **Pré-condições:** Leitor autenticado; leitor devolveu o livro.
- **Regras de negócio:**
  - Só pode avaliar livros que requisitou (NF-F05).
  - A classificação é obrigatória, de 1 a 5 estrelas.
  - O comentário é opcional.
  - Comentários ofensivos não são permitidos (ver RF-23 e RF-24, denúncia e moderação); filtragem automática? (**a clarificar**).
  - Quantas avaliações por leitor e por livro (**proposta**: uma; ver RF-19).
- **Critérios de aceitação:**
  - Avaliação de quem nunca requisitou o livro é recusada no servidor.
  - Classificação fora de 1–5 é recusada.
  - Avaliação válida fica visível na lista de comentários do livro.
- **NF relacionados:** NF-F05

### RF-19 — Alterar ou eliminar uma avaliação
- **Ator:** Leitor
- **US:** 19
- **Descrição:** O leitor altera ou elimina uma avaliação que já fez.
- **Pré-condições:** Leitor autenticado; avaliação do próprio leitor.
- **Regras de negócio:**
  - Só o autor da avaliação pode alterá-la ou eliminá-la.
  - Alterar ou eliminar atualiza a classificação média (RF-20).
- **Critérios de aceitação:**
  - Após alterar, a nova classificação e comentário ficam visíveis.
  - Após eliminar, a avaliação deixa de aparecer e a média é recalculada.
  - Um leitor não consegue alterar a avaliação de outro.
- **NF relacionados:** NF-F05

### RF-20 — Ver classificação média, número de avaliações e comentários
- **Ator:** Leitor ou Bibliotecário
- **US:** 20
- **Descrição:** No detalhe de um livro, vê-se a classificação média, o número de avaliações e a lista de comentários, ordenada pelos mais recentes ou pelos mais úteis.
- **Pré-condições:** Livro existente.
- **Regras de negócio:**
  - Média com quantas casas decimais? (**a clarificar**; proposta: 1).
  - Sem avaliações, mostrar mensagem em vez de média.
  - Ordenação "mais úteis" usa o número de votos de utilidade (RF-21).
- **Critérios de aceitação:**
  - A média e o número de avaliações correspondem às avaliações existentes.
  - A ordenação escolhida reordena a lista corretamente.
- **NF relacionados:** NF-P01

### RF-21 — Marcar uma avaliação como útil
- **Ator:** Leitor
- **US:** 21
- **Descrição:** O leitor marca a avaliação de outro leitor como útil.
- **Pré-condições:** Leitor autenticado; avaliação de outro leitor.
- **Regras de negócio:**
  - Um leitor só pode marcar cada avaliação uma vez (**proposta**).
  - Não pode marcar a própria avaliação (**proposta**).
  - Pode desmarcar? (**a clarificar**).
- **Critérios de aceitação:**
  - O contador de utilidade sobe ao marcar.
  - Marcar a mesma avaliação duas vezes não aumenta o contador.
- **NF relacionados:** NF-F05

### RF-22 — Top 5 de livros mais bem avaliados
- **Ator:** Leitor ou Bibliotecário
- **US:** 22
- **Descrição:** Mostra o Top 5 de livros mais bem avaliados, num período e, opcionalmente, num género.
- **Pré-condições:** Nenhuma.
- **Regras de negócio:**
  - Período escolhido pelo utilizador (**a clarificar**: data inicial e final, ou predefinidos).
  - Género opcional.
  - Ordenação pela média; desempate por número de avaliações (**proposta**).
  - Mínimo de avaliações para entrar no ranking (**a clarificar**).
- **Critérios de aceitação:**
  - Devolve no máximo 5 livros.
  - Só entram livros com avaliações no período escolhido.
  - O filtro por género restringe o ranking.
- **NF relacionados:** NF-P02

---

## Requisitos derivados do enunciado (sem user story)

Estes requisitos vêm de frases do enunciado e das use cases UC20 e UC21, mas não têm user story. Confirmar com o docente se precisam de user story própria.

### RF-23 — Denunciar um comentário
- **Ator:** Leitor
- **US:** — (origem: enunciado, secção 2, "quando um comentário é denunciado"; UC20)
- **Descrição:** O leitor denuncia um comentário considerado ofensivo.
- **Pré-condições:** Leitor autenticado; comentário existente.
- **Regras de negócio:**
  - Um leitor denuncia cada comentário uma vez (**proposta**).
  - A denúncia fica disponível para moderação (RF-24).
- **Critérios de aceitação:**
  - A denúncia fica registada e aparece na fila de moderação.
- **NF relacionados:** NF-F01

### RF-24 — Moderar comentários denunciados
- **Ator:** Bibliotecário
- **US:** — (origem: enunciado, secção 2, "os bibliotecários precisam de poder intervir"; UC21)
- **Descrição:** O bibliotecário analisa comentários denunciados e pode removê-los ou mantê-los.
- **Pré-condições:** Bibliotecário autenticado; denúncia existente.
- **Regras de negócio:**
  - A decisão do bibliotecário fica registada (**proposta**).
  - Um comentário removido deixa de aparecer na lista de comentários e não conta para a média.
  - O autor é notificado da remoção? (**a clarificar**).
- **Critérios de aceitação:**
  - Um comentário removido deixa de ser visível para os leitores.
  - Um comentário mantido continua visível e a denúncia fica fechada.
- **NF relacionados:** NF-F01

---

## WP#5 — Notificações (bónus)

### RF-25 — Receber notificações com a app fechada
- **Ator:** Leitor ou Bibliotecário
- **US:** 23
- **Descrição:** O utilizador recebe notificações no telemóvel mesmo com a app fechada. Ao tocar numa notificação, a app abre o ecrã a que ela se refere.
- **Pré-condições:** Utilizador autenticado; notificações autorizadas no dispositivo.
- **Regras de negócio:**
  - Envio através do FCM (NF-I04).
  - Cada tipo de notificação abre um ecrã específico (NF-INT02).
- **Critérios de aceitação:**
  - Com a app fechada, a notificação chega ao dispositivo.
  - Tocar numa notificação abre o ecrã correto.
- **NF relacionados:** NF-I04, NF-INT02

### RF-26 — Escolher os tipos de notificação
- **Ator:** Leitor
- **US:** 24
- **Descrição:** O leitor escolhe que tipos de notificação quer receber: empréstimos, lembretes e reservas.
- **Pré-condições:** Leitor autenticado.
- **Regras de negócio:**
  - Os tipos são os de RF-27 a RF-29 (confirmação de empréstimo, lembretes e alterações de reservas).
- **Critérios de aceitação:**
  - Um tipo desativado deixa de gerar notificações.
  - A preferência é guardada entre sessões.
- **NF relacionados:** NF-F02

### RF-27 — Notificações de empréstimo e devolução
- **Ator:** Leitor
- **US:** 25
- **Descrição:** O leitor é notificado quando lhe é emprestado um livro (com a data de devolução) e quando a devolução é registada (com resumo e multa, se existir).
- **Pré-condições:** Empréstimo criado (RF-12) ou devolução registada (RF-13).
- **Regras de negócio:**
  - A notificação de devolução inclui a multa, se houver.
- **Critérios de aceitação:**
  - Cada empréstimo gera uma notificação com a data de devolução.
  - Cada devolução gera uma notificação com resumo e multa, se existir.
- **NF relacionados:** NF-I04

### RF-28 — Lembrete antes da devolução e aviso de atraso
- **Ator:** Leitor
- **US:** 26
- **Descrição:** O leitor é lembrado um dia antes da data de devolução e avisado no primeiro dia de atraso.
- **Pré-condições:** Empréstimo ativo.
- **Regras de negócio:**
  - Lembrete 1 dia antes da data de devolução.
  - Aviso no primeiro dia de atraso.
- **Critérios de aceitação:**
  - O lembrete chega 1 dia antes da data de devolução.
  - O aviso de atraso chega no primeiro dia de atraso.
- **NF relacionados:** NF-I04

### RF-29 — Notificações de alteração de disponibilidade de reserva
- **Ator:** Leitor
- **US:** 27
- **Descrição:** O leitor é notificado quando um livro reservado fica disponível para levantamento e 12 horas antes de a reserva expirar.
- **Pré-condições:** Reserva ativa (RF-16).
- **Regras de negócio:**
  - Notificação quando um exemplar fica disponível.
  - Notificação 12 horas antes de a reserva expirar.
- **Critérios de aceitação:**
  - Ao ficar disponível, o próximo da fila é notificado.
  - 12 horas antes da expiração, a notificação é enviada.
- **NF relacionados:** NF-I04

---

## Rastreabilidade

| RF | US | WP | Ator | NF relacionados |
|---|---|---|---|---|
| RF-01 | 1 | WP#1 | Leitor | NF-F02, NF-L01, NF-FIS02 |
| RF-02 | 2 | WP#1 | Bibliotecário | NF-F01, NF-F02 |
| RF-03 | 3 | WP#1 | Bibliotecário | NF-F01, NF-F02 |
| RF-04 | 4 | WP#1 | Leitor | NF-P01 |
| RF-05 | 5 | WP#1 | Leitor | NF-L01, NF-L02 |
| RF-06 | 6 | WP#2 | Bibliotecário | NF-F01, NF-INT01 |
| RF-07 | 7 | WP#2 | Bibliotecário | NF-F06, NF-INT01, NF-R03, NF-P05, NF-S04 |
| RF-08 | 8 | WP#2 | Bibliotecário | NF-FIS02, NF-F01 |
| RF-09 | 9 | WP#2 | Bibliotecário | NF-F01, NF-R04 |
| RF-10 | 10 | WP#2 | Leitor/Bibliotecário | NF-F03, NF-P02 |
| RF-11 | 11 | WP#2 | Leitor | NF-P01, NF-P02 |
| RF-12 | 12 | WP#3 | Leitor | NF-F04, NF-D02, NF-R01, NF-R04, NF-U04, NF-P03, NF-P04 |
| RF-13 | 13 | WP#3 | Leitor | NF-F04, NF-R04, NF-D02 |
| RF-14 | 14 | WP#3 | Bibliotecário | NF-FIS02, NF-R04 |
| RF-15 | 15 | WP#3 | Leitor | NF-F04, NF-U04 |
| RF-16 | 16 | WP#3 | Leitor | NF-R01, NF-U04 |
| RF-17 | 17 | WP#3 | Leitor | NF-U04 |
| RF-18 | 18 | WP#4 | Leitor | NF-F05 |
| RF-19 | 19 | WP#4 | Leitor | NF-F05 |
| RF-20 | 20 | WP#4 | Leitor/Bibliotecário | NF-P01 |
| RF-21 | 21 | WP#4 | Leitor | NF-F05 |
| RF-22 | 22 | WP#4 | Leitor/Bibliotecário | NF-P02 |
| RF-23 | — | WP#4 | Leitor | NF-F01 |
| RF-24 | — | WP#4 | Bibliotecário | NF-F01 |
| RF-25 | 23 | WP#5 | Leitor/Bibliotecário | NF-I04, NF-INT02 |
| RF-26 | 24 | WP#5 | Leitor | NF-F02 |
| RF-27 | 25 | WP#5 | Leitor | NF-I04 |
| RF-28 | 26 | WP#5 | Leitor | NF-I04 |
| RF-29 | 27 | WP#5 | Leitor | NF-I04 |

---

## Perguntas para o cliente

Estas perguntas resultam das marcas **(a clarificar)** acima. Registar as respostas aqui antes da entrega.

1. Como é atribuído o número de leitor e qual é o seu formato?
2. Como o leitor se regista na app? Quem valida o registo?
3. Quais são os interesses (géneros) possíveis e quantos pode escolher?
4. Ao eliminar a conta, empréstimos ativos ou multas por pagar impedem a eliminação? O histórico é apagado ou anonimizado?
5. A capa é obrigatória no registo de um livro? Um autor pode ser criado na hora?
6. Quando as fontes bibliográficas divergem, qual valor é sugerido por defeito?
7. O ISBN pode ser alterado depois de registado? Há histórico de alterações?
8. Quais são os estados de conservação possíveis e o que significa retirar um exemplar de circulação?
9. Pode-se combinar critérios de pesquisa (género + autor, por exemplo)?
10. A contagem do limite de 3 livros inclui o pedido atual?
11. Quanto tempo tem o leitor para levantar um livro depois da requisição?
12. Quanto vale a multa por dia de atraso? Como se contam os dias?
13. Quem regista a devolução física: o leitor na app ou o bibliotecário no balcão?
14. Quantas fotografias são obrigatórias num dano? O dano gera custo ao leitor?
15. Quantas vezes um empréstimo pode ser prolongado?
16. Quantas reservas um leitor pode ter em simultâneo? Quanto tempo dura uma reserva depois de um exemplar ficar disponível?
17. Um leitor pode avaliar um livro mais do que uma vez? Pode alterar a avaliação depois de a publicar?
18. Os comentários são filtrados automaticamente ou só depois de denunciados?
19. Com quantas casas decimais se mostra a classificação média?
20. A ordenação de "mais úteis" e a utilidade de avaliações: há limite de votos ou pode desmarcar?
21. Qual é o período por defeito do Top 5 e há mínimo de avaliações para entrar no ranking?
22. O autor de um comentário removido é notificado?
23. Quem é o responsável pela moderação e há prazo para responder a uma denúncia?
