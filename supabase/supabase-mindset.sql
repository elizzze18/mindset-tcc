-- Banco inicial de questões do Mindset (PostgreSQL/Supabase)
-- Protótipo: não envie correct_index/explanation ao navegador antes de o aluno responder.
create table if not exists public.mindset_questions (
  id text primary key,
  role text not null check (role in ('inicial','complementar')),
  area text not null,
  topic text not null,
  scope text not null,
  skill text not null,
  difficulty text not null,
  question text not null,
  options jsonb not null,
  correct_index integer not null check (correct_index between 0 and 3),
  explanation text not null,
  trigger_ids text[] not null default '{}',
  source_type text not null default 'autoral_mindset',
  source_note text not null,
  reference_alignment text not null,
  created_at timestamptz not null default now()
);

insert into public.mindset_questions
(id, role, area, topic, scope, skill, difficulty, question, options, correct_index, explanation, trigger_ids, source_type, source_note, reference_alignment)
values
('MAT-01', 'inicial', 'Matemática', 'Porcentagem', 'pre_requisito', 'Calcular porcentagem em uma situação cotidiana.', 'basica', 'Uma mochila custa R$ 150,00. Em uma promoção, recebe desconto de 20% sobre o preço original. Qual é o preço após o desconto?', '["R$ 100,00","R$ 120,00","R$ 125,00","R$ 130,00"]'::jsonb, 1, '20% de 150 é 30. Subtraindo o desconto: 150 − 30 = R$ 120,00.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('MAT-02', 'inicial', 'Matemática', 'Equação do 1º grau', 'pre_requisito', 'Isolar a incógnita em uma equação simples.', 'basica', 'Um estudante resolve a equação 3x + 5 = 26 para descobrir um valor desconhecido. Qual é o valor de x?', '["5","6","7","9"]'::jsonb, 2, 'Subtraindo 5 dos dois lados, temos 3x = 21. Dividindo por 3, x = 7.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('MAT-03', 'inicial', 'Matemática', 'Função afim e modelagem', 'ponte_pre_requisito_3ano', 'Representar uma situação por uma expressão do tipo y = ax + b.', 'intermediaria', 'Um serviço de entrega cobra uma taxa fixa de R$ 6,00 mais R$ 2,00 por quilômetro percorrido. Quanto custa uma entrega de 8 km?', '["R$ 14,00","R$ 16,00","R$ 22,00","R$ 24,00"]'::jsonb, 2, 'O valor é a taxa fixa somada ao valor por quilômetro: 6 + 2 × 8 = R$ 22,00. A situação pode ser representada por C(x) = 2x + 6.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('MAT-04', 'inicial', 'Matemática', 'Área de figuras planas', 'pre_requisito', 'Calcular área de retângulo e interpretar unidade de área.', 'basica', 'Um quarto retangular mede 4,5 m de comprimento e 3 m de largura. Qual é a área do piso que será coberta?', '["7,5 m²","12 m²","13,5 m²","15 m²"]'::jsonb, 2, 'A área do retângulo é comprimento × largura: 4,5 × 3 = 13,5 m².', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('MAT-05', 'inicial', 'Matemática', 'Estatística e média aritmética', 'conteudo_enem', 'Calcular e interpretar a média de dados numéricos.', 'basica', 'O consumo de energia de uma casa foi de 120, 150, 130 e 200 kWh em quatro meses. Qual foi o consumo médio mensal nesse período?', '["140 kWh","145 kWh","150 kWh","160 kWh"]'::jsonb, 2, 'Somando os valores: 120 + 150 + 130 + 200 = 600. Dividindo por 4 meses, a média é 150 kWh.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('MAT-06', 'inicial', 'Matemática', 'Probabilidade simples', 'conteudo_enem', 'Determinar a probabilidade de um resultado em um experimento equiprovável.', 'basica', 'Uma caixa contém 4 cartões vermelhos, 3 azuis e 3 amarelos, todos do mesmo tamanho. Retirando um cartão ao acaso, qual é a probabilidade de ele ser azul?', '["3/10","1/3","1/2","7/10"]'::jsonb, 0, 'Há 10 cartões ao todo e 3 são azuis. A probabilidade é 3/10.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('LIN-01', 'inicial', 'Linguagens', 'Interpretação e inferência', 'pre_requisito', 'Inferir uma conclusão a partir de informações explícitas no texto.', 'basica', 'Uma escola instalou lixeiras para reciclagem, mas muitos resíduos continuaram indo para o lixo comum. Depois, estudantes colocaram placas explicativas nos corredores e orientaram as turmas; a separação correta aumentou. Qual conclusão é mais bem sustentada pelo texto?', '["As lixeiras nunca funcionam em escolas.","A estrutura pode funcionar melhor quando acompanhada de orientação clara.","Os estudantes só reciclam quando recebem dinheiro.","A escola deveria retirar as lixeiras."]'::jsonb, 1, 'O texto indica que a combinação de lixeiras com orientação melhorou a separação; não afirma que a estrutura, sozinha, seja inútil.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('LIN-02', 'inicial', 'Linguagens', 'Gênero textual e finalidade', 'conteudo_enem', 'Identificar a finalidade comunicativa de um aviso de campanha.', 'basica', 'Leia o aviso: “Biblioteca comunitária: doe livros infantojuvenis em bom estado. Cada livro entregue será catalogado e disponibilizado gratuitamente aos leitores do bairro.” Qual é a finalidade principal do texto?', '["Narrar uma experiência pessoal.","Convencer o público a doar livros.","Ensinar a escrever uma história.","Criticar o uso de bibliotecas."]'::jsonb, 1, 'O aviso apresenta uma ação concreta e convida o leitor a participar; sua finalidade principal é incentivar doações.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('LIN-03', 'inicial', 'Linguagens', 'Tese e argumentação', 'conteudo_enem', 'Reconhecer a ideia defendida em um texto argumentativo.', 'intermediaria', 'Leia o trecho: “Embora exijam planejamento e manutenção, as áreas verdes urbanas não devem ser tratadas como simples ornamento: ajudam a amenizar a temperatura, favorecem a convivência e contribuem para a qualidade do ar.” Qual ideia o autor defende?', '["Áreas verdes são apenas elementos decorativos.","Áreas verdes devem ser evitadas porque exigem manutenção.","Áreas verdes são importantes para a qualidade de vida nas cidades.","A qualidade do ar depende exclusivamente dos parques."]'::jsonb, 2, 'O autor apresenta benefícios ambientais e sociais para defender que áreas verdes são importantes para a vida urbana.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('LIN-04', 'inicial', 'Linguagens', 'Linguagem figurada', 'pre_requisito_3ano', 'Interpretar o efeito de sentido de uma expressão figurada.', 'intermediaria', 'Em um relato sobre a preparação de uma apresentação, lê-se: “Naquele dia, o relógio devorava os minutos enquanto a equipe terminava os últimos detalhes.” A expressão “o relógio devorava os minutos” sugere que:', '["O relógio estava quebrado.","O tempo parecia passar rapidamente, aumentando a sensação de urgência.","A equipe não sabia ler as horas.","A apresentação foi cancelada."]'::jsonb, 1, 'A expressão usa linguagem figurada para transmitir a sensação de que o tempo estava passando depressa e havia pouco tempo disponível.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('LIN-05', 'inicial', 'Linguagens', 'Variação linguística', 'conteudo_enem', 'Reconhecer a variação linguística como fenômeno natural da língua.', 'basica', 'No Brasil, diferentes grupos usam expressões como “oxente”, “uai”, “tu” e “você” em situações e regiões variadas. Qual interpretação é adequada?', '["Toda expressão regional é um erro que deve ser eliminado.","A língua apresenta variações relacionadas a fatores regionais e sociais.","Somente a fala formal pode comunicar ideias corretamente.","As diferenças de fala provam que não existe organização na língua."]'::jsonb, 1, 'As línguas variam conforme região, grupo social e contexto. Uma variedade não torna seu falante menos capaz.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('LIN-06', 'inicial', 'Linguagens', 'Intertextualidade e efeito de sentido', 'conteudo_enem', 'Identificar a adaptação de uma expressão conhecida para criar novo sentido.', 'intermediaria', 'Em uma campanha de incentivo à leitura, um cartaz diz: “Não deixe para amanhã a leitura que você pode começar hoje.” O efeito principal da frase é:', '["Reproduzir uma instrução técnica sem apelo ao leitor.","Adaptar uma expressão conhecida para incentivar o início da leitura.","Defender que a leitura deve ser adiada.","Informar o horário de funcionamento de uma biblioteca."]'::jsonb, 1, 'A frase reformula um dito popular conhecido para aproximá-lo do tema da campanha e estimular uma ação imediata.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('NAT-01', 'inicial', 'Ciências da Natureza', 'Ecologia e fluxo de energia', 'pre_requisito_3ano', 'Explicar por que a energia disponível diminui ao longo da cadeia alimentar.', 'basica', 'Em uma cadeia alimentar formada por capim → gafanhoto → sapo → cobra, a energia disponível tende a diminuir a cada nível trófico. Qual é a principal explicação?', '["A energia é criada pelos consumidores em cada etapa.","Parte da energia é usada no metabolismo e dissipada como calor.","Os produtores não armazenam energia.","A matéria deixa de existir quando passa de um organismo a outro."]'::jsonb, 1, 'Os organismos utilizam parte da energia nas atividades vitais, e parte é dissipada como calor; por isso, apenas uma fração passa ao nível seguinte.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('NAT-02', 'inicial', 'Ciências da Natureza', 'Genética mendeliana', 'pre_requisito_3ano', 'Calcular a probabilidade genotípica em cruzamento entre heterozigotos.', 'intermediaria', 'Em determinada espécie, o alelo B é dominante sobre b. No cruzamento entre dois indivíduos Bb, qual é a probabilidade de nascer um descendente com genótipo bb?', '["0%","25%","50%","75%"]'::jsonb, 1, 'O cruzamento Bb × Bb produz, em proporções esperadas, BB, Bb, Bb e bb. Um de quatro resultados é bb: 25%.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('NAT-03', 'inicial', 'Ciências da Natureza', 'Concentração comum de soluções', 'pre_requisito_3ano', 'Relacionar massa de soluto e volume da solução com conversão de mL para L.', 'intermediaria', 'Uma solução contém 12 g de soluto em 300 mL de solução. Qual é a concentração comum em g/L?', '["4 g/L","30 g/L","40 g/L","400 g/L"]'::jsonb, 2, '300 mL = 0,3 L. A concentração comum é massa/volume: 12 ÷ 0,3 = 40 g/L.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('NAT-04', 'inicial', 'Ciências da Natureza', 'Química orgânica: funções', 'conteudo_enem', 'Reconhecer a função orgânica a partir de um grupo funcional.', 'basica', 'O etanol pode ser representado por CH₃–CH₂–OH. A presença do grupo –OH ligado à cadeia carbônica caracteriza essa substância como:', '["Um álcool.","Um ácido carboxílico.","Um éster.","Um aldeído."]'::jsonb, 0, 'O grupo hidroxila (–OH) ligado a carbono saturado caracteriza a função orgânica álcool.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('NAT-05', 'inicial', 'Ciências da Natureza', 'Eletricidade: Lei de Ohm', 'pre_requisito_3ano', 'Relacionar tensão, corrente e resistência elétrica pela Lei de Ohm.', 'intermediaria', 'Um resistor de 6 Ω é percorrido por uma corrente elétrica de 2 A. Considerando um resistor ôhmico, qual é a tensão elétrica aplicada?', '["3 V","8 V","12 V","24 V"]'::jsonb, 2, 'Pela Lei de Ohm, V = R × I. Assim, V = 6 × 2 = 12 V.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('NAT-06', 'inicial', 'Ciências da Natureza', 'Energia elétrica e kWh', 'conteudo_enem', 'Calcular consumo de energia a partir da potência e do tempo de uso.', 'intermediaria', 'Um aparelho de potência 1.500 W fica ligado durante 2 horas. Desconsiderando variações de potência, quanta energia ele consome nesse período?', '["0,75 kWh","1,5 kWh","3 kWh","3.000 kWh"]'::jsonb, 2, '1.500 W = 1,5 kW. Consumo = potência (kW) × tempo (h): 1,5 × 2 = 3 kWh.', '{}'::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('MAT-19', 'complementar', 'Matemática', 'Porcentagem', 'pre_requisito', 'Investigar se a dificuldade em calcular porcentagem persiste em outro contexto.', 'basica', 'Uma conta de R$ 80,00 teve acréscimo de 10%. Qual passou a ser o valor da conta?', '["R$ 8,00","R$ 72,00","R$ 88,00","R$ 90,00"]'::jsonb, 2, '10% de 80 é 8. Somando o acréscimo: 80 + 8 = R$ 88,00.', ARRAY['MAT-01']::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('MAT-20', 'complementar', 'Matemática', 'Equação do 1º grau', 'pre_requisito', 'Verificar a compreensão de incógnitas e equações simples.', 'intermediaria', 'Uma função é dada por f(x) = 4x − 7. Qual é o valor de x quando f(x) = 17?', '["4","5","6","7"]'::jsonb, 2, 'Resolvemos 4x − 7 = 17; então 4x = 24 e x = 6.', ARRAY['MAT-02']::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('LIN-19', 'complementar', 'Linguagens', 'Interpretação e inferência', 'pre_requisito', 'Confirmar se a dificuldade de inferência textual persiste em outro contexto.', 'intermediaria', 'Leia: “A ciclovia foi construída, mas permaneceu pouco usada. Depois que passou a se conectar às principais ruas e recebeu iluminação, mais moradores começaram a pedalar.” O que o trecho permite concluir?', '["A ciclovia foi removida.","Conectividade e condições de uso podem influenciar a adesão.","A iluminação impede o uso de bicicletas.","Os moradores rejeitam qualquer alternativa ao carro."]'::jsonb, 1, 'A mudança de uso acontece depois de melhorias de conexão e iluminação, sugerindo que a infraestrutura precisa atender às condições reais dos usuários.', ARRAY['LIN-01']::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('LIN-20', 'complementar', 'Linguagens', 'Tese e argumentação', 'conteudo_enem', 'Confirmar a identificação da tese em texto argumentativo.', 'intermediaria', 'Leia: “É comum afirmar que a tecnologia afasta as pessoas. No entanto, ela também pode aproximar familiares distantes, organizar ações coletivas e ampliar o acesso à informação. O desafio é utilizá-la de modo consciente.” Qual é a tese central?', '["A tecnologia sempre prejudica as relações.","A tecnologia deve ser completamente abandonada.","Os efeitos da tecnologia dependem também da forma como é utilizada.","A tecnologia serve exclusivamente para entretenimento."]'::jsonb, 2, 'O texto contrapõe uma crítica comum a usos positivos e defende o uso consciente, sem afirmar que a tecnologia é sempre boa ou ruim.', ARRAY['LIN-03']::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('NAT-19', 'complementar', 'Ciências da Natureza', 'Concentração e conversão de unidades', 'pre_requisito', 'Aprofundar o uso de massa/volume e conversão de mililitros para litros.', 'intermediaria', 'Uma solução contém 15 g de soluto em 500 mL de solução. Qual é sua concentração comum?', '["15 g/L","30 g/L","45 g/L","75 g/L"]'::jsonb, 1, '500 mL = 0,5 L. A concentração é 15 ÷ 0,5 = 30 g/L.', ARRAY['NAT-03']::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') ,
('NAT-20', 'complementar', 'Ciências da Natureza', 'Eletricidade: Lei de Ohm', 'pre_requisito_3ano', 'Relacionar potência, tensão e corrente usando conceitos básicos de eletricidade.', 'intermediaria', 'Um dispositivo opera com tensão de 12 V e potência elétrica de 24 W. Qual corrente elétrica ele consome nessas condições?', '["0,5 A","1 A","2 A","12 A"]'::jsonb, 2, 'Usando P = V × I, temos I = P/V = 24/12 = 2 A.', ARRAY['NAT-05']::text[], 'autoral_mindset', 'Questão autoral do Mindset; não é uma questão oficial do ENEM.', 'Matriz de Referência do Enem (INEP): competências, habilidades e objetos de conhecimento da área correspondente.') 
on conflict (id) do update set
  role=excluded.role, area=excluded.area, topic=excluded.topic, scope=excluded.scope,
  skill=excluded.skill, difficulty=excluded.difficulty, question=excluded.question,
  options=excluded.options, correct_index=excluded.correct_index, explanation=excluded.explanation,
  trigger_ids=excluded.trigger_ids, source_type=excluded.source_type,
  source_note=excluded.source_note, reference_alignment=excluded.reference_alignment;

-- ---------------------------------------------------------------------------
-- Persistência real das avaliações do Mindset.
-- Este script não expõe o gabarito por consultas diretas do navegador.
-- O identificador de sessão é aleatório, armazenado no browser, e não contém PII.
-- Para lançamento público, recomenda-se acrescentar autenticação Supabase Auth.
-- ---------------------------------------------------------------------------

create table if not exists public.mindset_attempts (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null,
  status text not null default 'started' check (status in ('started', 'initial_submitted', 'completed')),
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  initial_score integer,
  final_score integer
);
create index if not exists mindset_attempts_session_idx on public.mindset_attempts(session_id, started_at desc);

create table if not exists public.mindset_attempt_questions (
  attempt_id uuid not null references public.mindset_attempts(id) on delete cascade,
  question_id text not null references public.mindset_questions(id) on delete restrict,
  role text not null check (role in ('inicial', 'complementar')),
  position integer not null,
  primary key (attempt_id, question_id),
  unique (attempt_id, position)
);

create table if not exists public.mindset_attempt_answers (
  attempt_id uuid not null references public.mindset_attempts(id) on delete cascade,
  question_id text not null references public.mindset_questions(id) on delete restrict,
  selected_index integer not null check (selected_index between 0 and 3),
  is_correct boolean not null,
  answered_at timestamptz not null default now(),
  primary key (attempt_id, question_id)
);

alter table public.mindset_questions enable row level security;
alter table public.mindset_attempts enable row level security;
alter table public.mindset_attempt_questions enable row level security;
alter table public.mindset_attempt_answers enable row level security;

-- Remove qualquer permissão ampla e libera apenas as colunas exibidas na interface.
grant usage on schema public to anon, authenticated;
revoke all on table public.mindset_questions from public, anon, authenticated;
grant select (
  id, role, area, topic, scope, skill, difficulty, question, options,
  trigger_ids, source_type, source_note, reference_alignment
) on table public.mindset_questions to anon, authenticated;

drop policy if exists "Ler enunciados Mindset sem gabarito" on public.mindset_questions;
create policy "Ler enunciados Mindset sem gabarito"
on public.mindset_questions for select to anon, authenticated using (true);

-- Não permite acesso direto às tabelas de tentativas e respostas.
revoke all on table public.mindset_attempts from public, anon, authenticated;
revoke all on table public.mindset_attempt_questions from public, anon, authenticated;
revoke all on table public.mindset_attempt_answers from public, anon, authenticated;

-- Remove a função de correção antiga, que devolvia um resultado por questão e
-- poderia ser consultada repetidamente para tentar inferir o gabarito.
drop function if exists public.evaluate_mindset_answers(jsonb);

create or replace function public.mindset_attempt_summary(p_attempt_id uuid, p_session_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_result jsonb;
begin
  select jsonb_build_object(
    'attempt_id', a.id,
    'status', a.status,
    'started_at', a.started_at,
    'completed_at', a.completed_at,
    'overall_score', coalesce((
      select round(100.0 * sum(case when ans.is_correct then 1 else 0 end)::numeric / nullif(count(*), 0))::integer
      from public.mindset_attempt_answers ans where ans.attempt_id = a.id
    ), 0),
    'correct_count', coalesce((
      select count(*)::integer from public.mindset_attempt_answers ans
      where ans.attempt_id = a.id and ans.is_correct
    ), 0),
    'total_questions', coalesce((
      select count(*)::integer from public.mindset_attempt_answers ans where ans.attempt_id = a.id
    ), 0),
    'area_scores', coalesce((
      select jsonb_object_agg(x.area, x.score)
      from (
        select q.area,
          round(100.0 * sum(case when ans.is_correct then 1 else 0 end)::numeric / nullif(count(*),0))::integer as score
        from public.mindset_attempt_answers ans
        join public.mindset_questions q on q.id = ans.question_id
        where ans.attempt_id = a.id
        group by q.area
      ) x
    ), '{}'::jsonb),
    'topic_results', coalesce((
      select jsonb_agg(jsonb_build_object(
        'area', x.area, 'topic', x.topic, 'correct', x.correct_count,
        'total', x.total_count, 'score', x.score
      ) order by case x.area when 'Matemática' then 1 when 'Linguagens' then 2 else 3 end, x.score, x.topic)
      from (
        select q.area, q.topic,
          sum(case when ans.is_correct then 1 else 0 end)::integer as correct_count,
          count(*)::integer as total_count,
          round(100.0 * sum(case when ans.is_correct then 1 else 0 end)::numeric / nullif(count(*),0))::integer as score
        from public.mindset_attempt_answers ans
        join public.mindset_questions q on q.id = ans.question_id
        where ans.attempt_id = a.id
        group by q.area, q.topic
      ) x
    ), '[]'::jsonb),
    'followup_question_ids', coalesce((
      select jsonb_agg(aq.question_id order by aq.position)
      from public.mindset_attempt_questions aq
      where aq.attempt_id = a.id and aq.role = 'complementar'
    ), '[]'::jsonb)
  ) into v_result
  from public.mindset_attempts a
  where a.id = p_attempt_id and a.session_id = p_session_id;
  return v_result;
end;
$$;

create or replace function public.start_mindset_attempt(p_session_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_attempt_id uuid;
  v_count integer;
begin
  if p_session_id is null then raise exception 'ID de sessão inválido.'; end if;
  if (select count(*) from public.mindset_attempts a where a.session_id = p_session_id and a.started_at > now() - interval '1 hour') >= 12 then
    raise exception 'Muitas tentativas em pouco tempo. Aguarde antes de iniciar outra avaliação.';
  end if;
  insert into public.mindset_attempts(session_id) values (p_session_id) returning id into v_attempt_id;
  insert into public.mindset_attempt_questions(attempt_id, question_id, role, position)
  select v_attempt_id, q.id, q.role,
    row_number() over (order by case q.area when 'Matemática' then 1 when 'Linguagens' then 2 else 3 end, q.id)::integer
  from public.mindset_questions q where q.role = 'inicial';
  select count(*)::integer into v_count from public.mindset_attempt_questions where attempt_id = v_attempt_id and role = 'inicial';
  if v_count <> 18 then raise exception 'O banco precisa ter exatamente 18 questões iniciais (6 por área). Foram encontradas %.', v_count; end if;
  return v_attempt_id;
end;
$$;

create or replace function public.submit_mindset_initial_answers(
  p_attempt_id uuid, p_session_id uuid, p_answers jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_status text;
  v_expected integer;
  v_received integer;
  v_wrong_ids text[];
  v_followup_ids text[];
  v_score integer;
begin
  select status into v_status from public.mindset_attempts
  where id = p_attempt_id and session_id = p_session_id for update;
  if not found then raise exception 'Avaliação não encontrada para esta sessão.'; end if;
  if v_status <> 'started' then raise exception 'Esta avaliação já foi enviada ou não está disponível.'; end if;
  if jsonb_typeof(p_answers) is distinct from 'array' then raise exception 'As respostas devem ser enviadas como uma lista.'; end if;
  select count(*)::integer into v_expected from public.mindset_attempt_questions where attempt_id=p_attempt_id and role='inicial';
  select count(*)::integer into v_received from jsonb_array_elements(p_answers);
  if v_received <> v_expected then raise exception 'Esperadas % respostas iniciais; recebidas %.', v_expected, v_received; end if;
  if exists (select 1 from jsonb_array_elements(p_answers) x(value) where coalesce(x.value->>'selected_index','') !~ '^[0-3]$' or coalesce(x.value->>'question_id','') = '') then
    raise exception 'Uma ou mais respostas são inválidas.';
  end if;
  if (select count(distinct x.value->>'question_id') from jsonb_array_elements(p_answers) x(value)) <> v_received then
    raise exception 'A lista contém questões repetidas.';
  end if;
  if exists (
    select 1 from jsonb_array_elements(p_answers) x(value)
    left join public.mindset_attempt_questions aq on aq.attempt_id=p_attempt_id and aq.question_id=x.value->>'question_id' and aq.role='inicial'
    where aq.question_id is null
  ) then raise exception 'Há uma resposta para uma questão que não pertence à avaliação.'; end if;

  insert into public.mindset_attempt_answers(attempt_id, question_id, selected_index, is_correct)
  select p_attempt_id, q.id, (x.value->>'selected_index')::integer,
    q.correct_index = (x.value->>'selected_index')::integer
  from jsonb_array_elements(p_answers) x(value)
  join public.mindset_questions q on q.id=x.value->>'question_id';

  select coalesce(array_agg(ans.question_id), array[]::text[]) into v_wrong_ids
  from public.mindset_attempt_answers ans where ans.attempt_id=p_attempt_id and not ans.is_correct;
  select coalesce(array_agg(y.id order by y.id), array[]::text[]) into v_followup_ids from (
    select q.id from public.mindset_questions q
    where q.role='complementar' and q.trigger_ids && v_wrong_ids
    order by q.id limit 6
  ) y;
  insert into public.mindset_attempt_questions(attempt_id, question_id, role, position)
  select p_attempt_id, f.id, 'complementar', 18 + f.ordinality::integer
  from unnest(v_followup_ids) with ordinality as f(id, ordinality);

  select round(100.0 * sum(case when is_correct then 1 else 0 end)::numeric / nullif(count(*),0))::integer
  into v_score from public.mindset_attempt_answers where attempt_id=p_attempt_id;
  update public.mindset_attempts set
    status = case when cardinality(v_followup_ids)>0 then 'initial_submitted' else 'completed' end,
    initial_score = v_score,
    final_score = case when cardinality(v_followup_ids)>0 then null else v_score end,
    completed_at = case when cardinality(v_followup_ids)>0 then null else now() end
  where id=p_attempt_id;
  return public.mindset_attempt_summary(p_attempt_id, p_session_id);
end;
$$;

create or replace function public.submit_mindset_followup_answers(
  p_attempt_id uuid, p_session_id uuid, p_answers jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_status text;
  v_expected integer;
  v_received integer;
  v_score integer;
begin
  select status into v_status from public.mindset_attempts
  where id=p_attempt_id and session_id=p_session_id for update;
  if not found then raise exception 'Avaliação não encontrada para esta sessão.'; end if;
  if v_status <> 'initial_submitted' then raise exception 'Esta avaliação não está aguardando questões complementares.'; end if;
  if jsonb_typeof(p_answers) is distinct from 'array' then raise exception 'As respostas devem ser enviadas como uma lista.'; end if;
  select count(*)::integer into v_expected from public.mindset_attempt_questions where attempt_id=p_attempt_id and role='complementar';
  select count(*)::integer into v_received from jsonb_array_elements(p_answers);
  if v_expected < 1 or v_received <> v_expected then raise exception 'Esperadas % respostas complementares; recebidas %.', v_expected, v_received; end if;
  if exists (select 1 from jsonb_array_elements(p_answers) x(value) where coalesce(x.value->>'selected_index','') !~ '^[0-3]$' or coalesce(x.value->>'question_id','') = '') then
    raise exception 'Uma ou mais respostas são inválidas.';
  end if;
  if (select count(distinct x.value->>'question_id') from jsonb_array_elements(p_answers) x(value)) <> v_received then
    raise exception 'A lista contém questões repetidas.';
  end if;
  if exists (
    select 1 from jsonb_array_elements(p_answers) x(value)
    left join public.mindset_attempt_questions aq on aq.attempt_id=p_attempt_id and aq.question_id=x.value->>'question_id' and aq.role='complementar'
    where aq.question_id is null
  ) then raise exception 'Há uma resposta para uma questão complementar que não pertence à avaliação.'; end if;

  insert into public.mindset_attempt_answers(attempt_id, question_id, selected_index, is_correct)
  select p_attempt_id, q.id, (x.value->>'selected_index')::integer,
    q.correct_index = (x.value->>'selected_index')::integer
  from jsonb_array_elements(p_answers) x(value)
  join public.mindset_questions q on q.id=x.value->>'question_id';

  select round(100.0 * sum(case when is_correct then 1 else 0 end)::numeric / nullif(count(*),0))::integer
  into v_score from public.mindset_attempt_answers where attempt_id=p_attempt_id;
  update public.mindset_attempts set status='completed', completed_at=now(), final_score=v_score where id=p_attempt_id;
  return public.mindset_attempt_summary(p_attempt_id, p_session_id);
end;
$$;

create or replace function public.get_mindset_history(p_session_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_history jsonb;
begin
  if p_session_id is null then return '[]'::jsonb; end if;
  select coalesce(jsonb_agg(public.mindset_attempt_summary(x.id, p_session_id) order by x.started_at desc), '[]'::jsonb)
  into v_history
  from (
    select id, started_at from public.mindset_attempts
    where session_id=p_session_id and status='completed'
    order by started_at desc limit 20
  ) x;
  return v_history;
end;
$$;

-- As funções internas de resumo não são chamadas diretamente pela API pública.
revoke all on function public.mindset_attempt_summary(uuid, uuid) from public, anon, authenticated;
revoke all on function public.start_mindset_attempt(uuid) from public;
revoke all on function public.submit_mindset_initial_answers(uuid, uuid, jsonb) from public;
revoke all on function public.submit_mindset_followup_answers(uuid, uuid, jsonb) from public;
revoke all on function public.get_mindset_history(uuid) from public;
grant execute on function public.start_mindset_attempt(uuid) to anon, authenticated;
grant execute on function public.submit_mindset_initial_answers(uuid, uuid, jsonb) to anon, authenticated;
grant execute on function public.submit_mindset_followup_answers(uuid, uuid, jsonb) to anon, authenticated;
grant execute on function public.get_mindset_history(uuid) to anon, authenticated;

-- Verificação após executar a query:
-- select role, area, count(*) as quantidade
-- from public.mindset_questions group by role, area order by role, area;
-- select count(*) from public.mindset_attempts;
