# Requisitos Não Funcionais (FURPS+) — Gestão de Biblioteca Municipal

Cada requisito indica a frase do enunciado de onde foi extraído e um critério mensurável.
Os valores marcados com **(proposta)** não vêm do enunciado e devem ser confirmados com o cliente (ver secção 8).

---

## 1. Funcionalidade (F)

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-F01 | A app distingue dois papéis, Leitor e Bibliotecário, com permissões diferentes. | 100% das operações exclusivas do bibliotecário são recusadas pelo servidor quando pedidas por um leitor (teste automático por operação). | "leitores e bibliotecários usam a mesma app, com funcionalidades diferentes consoante o papel" |
| NF-F02 | Os dados pessoais, a fotografia e o histórico de leituras de um leitor só são acessíveis ao próprio e aos bibliotecários. | Um leitor autenticado obtém 0 registos de outro leitor em qualquer consulta (teste com dois leitores). Fotografias em armazenamento privado, sem URL público. | "os dados de cada leitor, a sua fotografia e o seu histórico de leituras só podem ser vistos pelo próprio leitor e pelos bibliotecários" |
| NF-F03 | O catálogo de livros é de consulta pública. | A pesquisa e o detalhe de livros funcionam sem dados pessoais de leitores expostos. Acesso sem login **(a confirmar)**. | "O catálogo é público" |
| NF-F04 | O cálculo de prazos, multas e elegibilidade para requisitar é feito apenas no servidor. | A app não envia datas nem valores de multa; alterar a versão da app ou adulterar um pedido não altera o resultado (teste com pedido manipulado). | "o cálculo de prazos e multas [não pode] depender da versão da app [...] as regras têm de ser iguais para todos e não podem ser contornadas" |
| NF-F05 | O servidor só aceita avaliações de leitores que tenham requisitado o livro. | 0 avaliações aceites de leitores sem empréstimo do livro (teste no servidor, independentemente da app). | "não quer [...] avaliações de quem nunca requisitou o livro" |
| NF-F06 | Os dados bibliográficos preenchidos automaticamente indicam a fonte de cada campo. | Cada campo (título, autores, descrição, capa) mostra a fonte de origem, e o bibliotecário pode editá-lo antes de guardar. | "indicar de onde veio cada dado e permitir ao bibliotecário corrigir" |

## 2. Usabilidade (U)

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-U01 | A app é legível para pessoas com dificuldades de visão. | Contraste texto/fundo ≥ 4,5:1 (WCAG 2.1 AA); a app suporta aumentar o tamanho do texto do sistema até 200% sem cortar conteúdo. | "mais de 65 anos, alguns com dificuldades de visão" |
| NF-U02 | A app é compatível com leitores de ecrã e tem alvos de toque grandes. | Elementos interativos com ≥ 48×48 dp e etiquetas (`Semantics`) em todos os botões e imagens relevantes; fluxo principal utilizável com TalkBack/VoiceOver. | "alguns com dificuldades de visão" |
| NF-U03 | Os fluxos principais são curtos e simples. | Requisitar um livro em ≤ 4 toques a partir do detalhe do livro **(proposta)**. | "Uma parte significativa tem mais de 65 anos" |
| NF-U04 | Quando uma requisição é recusada, a app indica o motivo em linguagem clara. | Cada recusa mostra qual a regra violada (sem exemplar, livro em atraso, multa por pagar, limite de 3 livros). | "só é aceite se houver um exemplar disponível e se eu não tiver livros em atraso, [...]" (US12) |
| NF-U05 | A interface está em português e adapta-se ao tamanho do ecrã. | Layout utilizável em telemóvel, tablet e computador, sem scroll horizontal. | "dispositivos móveis Android e iPhone, como tablets e computadores" |

## 3. Fiabilidade (R)

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-R01 | Um exemplar nunca é emprestado a duas pessoas ao mesmo tempo. | Num teste com ≥ 20 pedidos simultâneos ao mesmo exemplar, exatamente 1 é aceite e os restantes são recusados. A garantia é feita na base de dados (transação/restrição), não só na app. | "o mesmo exemplar ficar registado como emprestado a duas pessoas" |
| NF-R02 | A app funciona com rede fraca ou intermitente. | Catálogo já visitado consultável sem rede (cache). Se a rede falhar a meio de uma operação de escrita, o resultado fica consistente (feita uma vez ou não feita) e o utilizador é informado. | "A cobertura de rede é fraca em algumas zonas do concelho" |
| NF-R03 | A falha de uma fonte bibliográfica não impede o registo de livros. | Se uma fonte der erro ou exceder 5 s **(proposta)**, a app usa as restantes; se todas falharem, o bibliotecário pode introduzir os dados manualmente. | "por vezes só uma conhece o ISBN"; "fontes nem sempre têm os mesmos dados" |
| NF-R04 | As operações compostas são atómicas. | Devolução com multa, dano com retirada de circulação e passagem de reserva a empréstimo não deixam estados intermédios em caso de erro (teste com falha simulada). | "o exemplar é retirado de circulação"; "é calculada uma multa por cada dia de atraso" |
| NF-R05 | Existem cópias de segurança da base de dados. | Backup diário com restauro testado **(proposta)**. | "substituir o seu sistema de gestão em papel" (dados passam a ser críticos) |

## 4. Desempenho (P)

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-P01 | A app poupa dados móveis. | Listas paginadas (≤ 20 itens por pedido); miniaturas de capas ≤ 100 KB; imagens em cache após o primeiro carregamento; fotografias comprimidas antes do envio **(valores propostos)**. | "muitos usam tarifários com poucos dados móveis" |
| NF-P02 | A pesquisa de livros responde depressa. | ≥ 95% das pesquisas respondem em ≤ 2 s em rede 4G **(proposta)**. | "Uma biblioteca municipal quer [...] uma app" (uso corrente) e rede limitada |
| NF-P03 | A requisição de um livro conclui em tempo aceitável. | ≥ 95% das requisições concluídas em ≤ 3 s **(proposta)**. | "Os leitores requisitam os livros diretamente na app" |
| NF-P04 | O sistema suporta picos de afluência. | 50 leitores simultâneos a requisitar sem erros e sem degradação superior a 2× o tempo normal **(proposta)**. | "Nas horas de maior afluência, vários leitores tentam requisitar o mesmo exemplar ao mesmo tempo" |
| NF-P05 | O preenchimento automático por ISBN é rápido. | Fontes consultadas em paralelo; resultado combinado em ≤ 10 s **(proposta)**. | "ver a app preencher automaticamente [...] a partir de vários catálogos" |

## 5. Suportabilidade (S)

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-S01 | Cobertura de testes automáticos da app. | `flutter test --coverage` ≥ 60% de linhas cobertas. | "cobertura de pelo menos 60% do código da aplicação móvel" |
| NF-S02 | Testes automáticos da lógica no servidor. | Edge Functions e regras de negócio do servidor com testes que correm sem intervenção manual. | "testes automáticos"; "Testes: [...] na app e no servidor quando aplicável" |
| NF-S03 | Código organizado e documentado. | Arquitetura em camadas (apresentação/Bloc, domínio, dados); `flutter analyze` sem erros; comentários de documentação nas classes públicas; README com instruções de execução. | "código organizado, documentado" |
| NF-S04 | Novas fontes bibliográficas podem ser acrescentadas sem alterar as existentes. | Adicionar uma fonte implica criar uma classe que cumpre uma interface comum e registá-la; 0 alterações na lógica de combinação (demonstrável com uma fonte fictícia em teste). | "A biblioteca admite acrescentar outras fontes no futuro" |
| NF-S05 | O código pode evoluir sem partir o existente. | Testes executados automaticamente (ex.: CI) a cada alteração no repositório **(proposta)**. | "para poder evoluir sem medo de 'partir' o que já funciona" |
| NF-S06 | A estrutura da base de dados é versionada. | Esquema e Edge Functions no Git, recriáveis a partir de *migrations*. | "A app vai ser mantida no futuro pelo departamento de informática"; "O código-fonte, incluindo a estrutura da base de dados e as Edge Functions, fica num repositório Git" |

## 6. Restrições (+)

### 6.1 Design

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-D01 | Uma única aplicação serve leitores e bibliotecários. | Não existe segunda aplicação nem backoffice separado; o papel determina o que é mostrado. | "leitores e bibliotecários usam a mesma app" |
| NF-D02 | As regras de negócio vivem no servidor (Supabase), não na app. | Regras de empréstimo, multa e avaliação implementadas na base de dados/Edge Functions; a app só apresenta resultados. | "as regras têm de ser iguais para todos e não podem ser contornadas" |

### 6.2 Implementação

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-I01 | Aplicação desenvolvida em Flutter. | Um só código-base para Android, iOS e restantes dispositivos. | "aplicação móvel multiplataforma em Flutter" |
| NF-I02 | Gestão de estado com Bloc e/ou Cubit. | 100% dos ecrãs com estado usam Bloc/Cubit (sem `setState` para lógica de negócio). | "gestão de estado em Bloc e/ou Cubit" |
| NF-I03 | Backend em Supabase (base de dados, autenticação, Storage, Edge Functions). | Todo o acesso a dados passa pelo projeto Supabase do grupo. | "backend em Supabase" |
| NF-I04 | Notificações via FCM (se implementadas). | Notificações entregues com a app fechada através do FCM. | "enviadas através do Firebase Cloud Messaging (FCM)" |
| NF-I05 | Código-fonte em repositório Git. | Repositório com histórico de contribuições de todos os membros. | "fica num repositório Git" |

### 6.3 Interface

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-INT01 | Integração com catálogos bibliográficos públicos. | Pelo menos Google Books e Open Library; erros, limites de pedidos e respostas incompletas são tratados sem falhar a app. | "Google Books e a Open Library" |
| NF-INT02 | Ao tocar numa notificação, a app abre o ecrã correspondente (se implementadas). | 100% dos tipos de notificação abrem o ecrã certo (empréstimo, reserva, lembrete). | "ao tocar numa notificação, a app abre o ecrã a que ela se refere" |
| NF-INT03 | O pagamento de multas é externo à app. | O bibliotecário só marca a multa como paga; não há integração de pagamento. | "Pagamentos de multas: assume-se que são feitos com sucesso por um componente de terceiros" |

### 6.4 Físicas

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-FIS01 | A app corre em Android, iPhone, tablets e computadores. | Testada em emulador/dispositivo Android, iOS e num ecrã de tablet; computador via web ou desktop **(a confirmar)**. | "dispositivos móveis Android e iPhone, como tablets e computadores" |
| NF-FIS02 | A app usa a câmara/galeria para fotografias. | Fotografia de perfil do leitor e fotografias de dano guardadas no Supabase Storage. | "regista o dano com fotografias"; "a sua fotografia" |

### 6.5 Legais

| ID | Requisito | Critério mensurável | Fonte (enunciado) |
|---|---|---|---|
| NF-L01 | Cumprimento do RGPD no tratamento de dados dos leitores. | Recolha só dos dados necessários; consentimento no registo; acesso restrito (NF-F02). | "A biblioteca é responsável pelo tratamento de dados pessoais ao abrigo do RGPD" |
| NF-L02 | O leitor pode eliminar a conta e os seus dados. | Após eliminação, os dados pessoais são removidos ou anonimizados em ≤ 30 dias; fotografia apagada do Storage. Tratamento de empréstimos/multas pendentes **(a confirmar)**. | US5: "quero eliminar a minha conta"; RGPD |

---

## 7. Rastreabilidade (resumo)

| Categoria | Requisitos |
|---|---|
| Funcionalidade | NF-F01 a NF-F06 |
| Usabilidade | NF-U01 a NF-U05 |
| Fiabilidade | NF-R01 a NF-R05 |
| Desempenho | NF-P01 a NF-P05 |
| Suportabilidade | NF-S01 a NF-S06 |
| Restrições | NF-D, NF-I, NF-INT, NF-FIS, NF-L |

## 8. Perguntas a fazer ao cliente (clarificações)

Registar aqui a resposta de cada uma (e atualizar os requisitos marcados com **(a confirmar)** / **(proposta)**).

1. Quantos leitores simultâneos se esperam nas horas de maior afluência? Qual o tempo de resposta aceitável?
2. O catálogo pode ser consultado sem fazer login?
3. "Computadores" significa versão web, desktop, ou ambas? Há versão mínima de Android e iOS?
4. Quando começa a contar o prazo de 15 dias: na requisição na app ou no levantamento na biblioteca? Quanto tempo tem o leitor para levantar o livro?
5. Qual o valor da multa por dia? Existe um limite máximo?
6. Quanto tempo dura uma reserva antes de expirar?
7. Ao eliminar a conta, o que acontece se houver empréstimos ativos ou multas por pagar? O histórico fica anonimizado?
8. Como se regista um leitor: auto-registo ou feito pelo bibliotecário?
9. Há requisitos de disponibilidade (horário, tempo máximo de indisponibilidade) e de cópias de segurança?
