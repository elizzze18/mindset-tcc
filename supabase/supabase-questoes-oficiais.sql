-- Mindset: catálogo de referências reais do ENEM 2023 + diagnóstico por referência oficial.
-- Não copia os enunciados integrais: o estudante abre o PDF oficial do INEP e registra a alternativa no site.
-- Compatível com catálogo anterior; mantém referências antigas inativas para preservar histórico.

create extension if not exists pgcrypto;

create table if not exists public.mindset_official_question_refs (
  id text primary key,
  role text not null check (role in ('inicial','complementar')),
  area text not null check (area in ('Matemática','Linguagens','Ciências da Natureza')),
  topic text not null,
  year integer not null,
  application text not null default 'regular',
  day integer not null check (day in (1,2)),
  booklet text not null,
  question_number integer not null,
  scope text not null,
  skill_summary text not null,
  official_source text not null,
  official_source_page_url text not null,
  official_proof_url text not null,
  official_answer_key_url text not null,
  external_item_url text not null,
  note text not null,
  trigger_ids text[] not null default '{}',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(year, application, day, booklet, question_number, area)
);

alter table public.mindset_official_question_refs add column if not exists trigger_ids text[] not null default '{}';
alter table public.mindset_official_question_refs add column if not exists active boolean not null default true;
alter table public.mindset_official_question_refs enable row level security;
grant usage on schema public to anon, authenticated;
revoke all on table public.mindset_official_question_refs from public, anon, authenticated;
grant select (id, role, area, topic, year, application, day, booklet, question_number, scope, skill_summary, official_source, official_source_page_url, official_proof_url, official_answer_key_url, external_item_url, note, active, created_at) on public.mindset_official_question_refs to anon, authenticated;
drop policy if exists "Public can read official question references" on public.mindset_official_question_refs;
drop policy if exists "Public can read active official question references" on public.mindset_official_question_refs;
create policy "Public can read active official question references" on public.mindset_official_question_refs for select to anon, authenticated using (active = true);

-- The active flag is used below to archive outdated references without breaking historical attempts.
create table if not exists public.mindset_official_question_keys (
  id text primary key references public.mindset_official_question_refs(id) on delete cascade,
  correct_option text not null check (correct_option in ('A','B','C','D','E')),
  created_at timestamptz not null default now()
);
alter table public.mindset_official_question_keys enable row level security;
revoke all on table public.mindset_official_question_keys from public, anon, authenticated;

insert into public.mindset_official_question_refs
(id, role, area, topic, year, application, day, booklet, question_number, scope, skill_summary, official_source, official_source_page_url, official_proof_url, official_answer_key_url, external_item_url, note, trigger_ids)
values
('OF-MAT-137', 'inicial', 'Matemática', 'Estatística — média ponderada', 2023, 'regular', 2, 'Caderno 7 — Azul', 137, 'conteudo_enem', 'Calcular média ponderada a partir de uma distribuição de frequências.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/matematica/questao-137', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-MAT-138', 'inicial', 'Matemática', 'Probabilidade composta e porcentagem', 2023, 'regular', 2, 'Caderno 7 — Azul', 138, 'ponte_pre_requisito_3ano', 'Relacionar probabilidades independentes com porcentagens e quantidades.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/matematica/questao-138', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-MAT-142', 'inicial', 'Matemática', 'Geometria espacial — volume e grandezas', 2023, 'regular', 2, 'Caderno 7 — Azul', 142, 'pre_requisito', 'Resolver uma situação com volume de cilindro, conversão de unidades e consumo proporcional.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/matematica/questao-142', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-MAT-143', 'inicial', 'Matemática', 'Porcentagem e proporcionalidade', 2023, 'regular', 2, 'Caderno 7 — Azul', 143, 'pre_requisito', 'Aplicar crescimento e redução percentual em uma situação de planejamento.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/matematica/questao-143', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-MAT-150', 'inicial', 'Matemática', 'Representação algébrica de porcentagem', 2023, 'regular', 2, 'Caderno 7 — Azul', 150, 'ponte_pre_requisito_3ano', 'Traduzir uma relação percentual entre grandezas para uma expressão algébrica.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/matematica/questao-150', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-MAT-155', 'inicial', 'Matemática', 'Geometria plana — área de uma região', 2023, 'regular', 2, 'Caderno 7 — Azul', 155, 'pre_requisito', 'Calcular a área de uma região formada por figuras planas relacionadas.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/matematica/questao-155', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-LIN-006', 'inicial', 'Linguagens', 'Interpretação — cooperação e lema olímpico', 2023, 'regular', 1, 'Caderno 1 — Azul', 6, 'pre_requisito', 'Inferir a finalidade de uma mudança textual e reconhecer a ênfase na cooperação.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D1_CD1.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D1_CD1.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/linguagens/questao-6', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-LIN-009', 'inicial', 'Linguagens', 'Tecnologias e circulação de informações', 2023, 'regular', 1, 'Caderno 1 — Azul', 9, 'conteudo_enem', 'Relacionar meios de comunicação a contextos históricos e à circulação de informações.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D1_CD1.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D1_CD1.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/linguagens/questao-9', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-LIN-020', 'inicial', 'Linguagens', 'Linguagem, poder e exclusão social', 2023, 'regular', 1, 'Caderno 1 — Azul', 20, 'conteudo_enem', 'Interpretar uma argumentação sobre a linguagem, participação social e relações de poder.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D1_CD1.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D1_CD1.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/linguagens/questao-20', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-LIN-022', 'inicial', 'Linguagens', 'Patrimônio linguístico e identidade', 2023, 'regular', 1, 'Caderno 1 — Azul', 22, 'conteudo_enem', 'Reconhecer a tradição oral como forma de preservar memória e identidade cultural.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D1_CD1.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D1_CD1.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/linguagens/questao-22', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-LIN-023', 'inicial', 'Linguagens', 'Relação entre textos e construção social dos papéis de gênero', 2023, 'regular', 1, 'Caderno 1 — Azul', 23, 'conteudo_enem', 'Relacionar duas perspectivas sobre representações sociais de gênero e identificar estereótipos construídos socialmente.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D1_CD1.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D1_CD1.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/linguagens/questao-23', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-LIN-026', 'inicial', 'Linguagens', 'Texto literário e denúncia social', 2023, 'regular', 1, 'Caderno 1 — Azul', 26, 'conteudo_enem', 'Interpretar recursos expressivos de texto literário ligado à memória histórica e à desigualdade.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D1_CD1.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D1_CD1.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/linguagens/questao-26', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-NAT-091', 'inicial', 'Ciências da Natureza', 'Ecologia — polinização e conservação', 2023, 'regular', 2, 'Caderno 7 — Azul', 91, 'pre_requisito', 'Relacionar a oferta de recursos vegetais nativos à conservação de polinizadores.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/ciencias-natureza/questao-91', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-NAT-093', 'inicial', 'Ciências da Natureza', 'Energia nuclear e combustíveis fósseis', 2023, 'regular', 2, 'Caderno 7 — Azul', 93, 'conteudo_enem', 'Reconhecer características da geração de energia nuclear em comparação com fontes fósseis.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/ciencias-natureza/questao-93', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-NAT-096', 'inicial', 'Ciências da Natureza', 'Transformação química e porcentagem em massa', 2023, 'regular', 2, 'Caderno 7 — Azul', 96, 'ponte_pre_requisito_3ano', 'Calcular variação percentual de massa em uma transformação química.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/ciencias-natureza/questao-96', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-NAT-097', 'inicial', 'Ciências da Natureza', 'Fisiologia vegetal — amadurecimento de frutos', 2023, 'regular', 2, 'Caderno 7 — Azul', 97, 'pre_requisito', 'Reconhecer o papel do etileno no amadurecimento dos frutos.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/ciencias-natureza/questao-97', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-NAT-100', 'inicial', 'Ciências da Natureza', 'Física — cinemática no ponto mais alto', 2023, 'regular', 2, 'Caderno 7 — Azul', 100, 'pre_requisito', 'Relacionar velocidade e aceleração no lançamento vertical.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/ciencias-natureza/questao-100', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-NAT-107', 'inicial', 'Ciências da Natureza', 'Biologia — fecundação e ação enzimática', 2023, 'regular', 2, 'Caderno 7 — Azul', 107, 'conteudo_enem', 'Relacionar a ação de enzimas do acrossomo ao processo de fecundação.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/ciencias-natureza/questao-107', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY[]::text[]),
('OF-MAT-140', 'complementar', 'Matemática', 'Estatística — média, mediana e moda', 2023, 'regular', 2, 'Caderno 7 — Azul', 140, 'pre_requisito', 'Investigar interpretação de distribuição de frequências e medidas de tendência central.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/matematica/questao-140', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY['OF-MAT-137']::text[]),
('OF-MAT-168', 'complementar', 'Matemática', 'Probabilidade em sorteio por etapas', 2023, 'regular', 2, 'Caderno 7 — Azul', 168, 'conteudo_enem', 'Investigar o cálculo de probabilidades quando a segunda etapa depende da primeira.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/matematica/questao-168', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY['OF-MAT-138']::text[]),
('OF-LIN-015', 'complementar', 'Linguagens', 'Registro de línguas e memória cultural', 2023, 'regular', 1, 'Caderno 1 — Azul', 15, 'ponte_pre_requisito_3ano', 'Investigar a relação entre tecnologias de registro, preservação linguística e memória coletiva.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D1_CD1.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D1_CD1.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/linguagens/questao-15', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY['OF-LIN-022']::text[]),
('OF-LIN-025', 'complementar', 'Linguagens', 'Metáfora e construção de sentido literário', 2023, 'regular', 1, 'Caderno 1 — Azul', 25, 'conteudo_enem', 'Investigar a leitura de metáforas e a construção de sentido em texto literário.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D1_CD1.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D1_CD1.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/linguagens/questao-25', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY['OF-LIN-026']::text[]),
('OF-NAT-098', 'complementar', 'Ciências da Natureza', 'Biologia — fotossíntese e produção de carboidratos', 2023, 'regular', 2, 'Caderno 7 — Azul', 98, 'pre_requisito', 'Relacionar a atividade de cloroplastos e a fotossíntese à produção de matéria orgânica.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/ciencias-natureza/questao-98', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY['OF-NAT-091']::text[]),
('OF-NAT-101', 'complementar', 'Ciências da Natureza', 'Biologia — ciclo ovariano e regulação hormonal', 2023, 'regular', 2, 'Caderno 7 — Azul', 101, 'pre_requisito', 'Relacionar a variação de hormônios ovarianos às etapas do ciclo reprodutivo.', 'INEP — Exame Nacional do Ensino Médio (ENEM)', 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos/2023', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_PV_impresso_D2_CD7.pdf', 'https://download.inep.gov.br/enem/provas_e_gabaritos/2023_GB_impresso_D2_CD7.pdf', 'https://matrix.chapeudomago.com.br/enem/2023/regular/ciencias-natureza/questao-101', 'Referência a item oficial do ENEM. O Mindset não armazena o enunciado integral; abra o PDF oficial do INEP, localize o número da questão e registre no site a alternativa marcada.', ARRAY['OF-NAT-107']::text[])

on conflict (id) do update set
  role=excluded.role, area=excluded.area, topic=excluded.topic, year=excluded.year,
  application=excluded.application, day=excluded.day, booklet=excluded.booklet,
  question_number=excluded.question_number, scope=excluded.scope, skill_summary=excluded.skill_summary,
  official_source=excluded.official_source, official_source_page_url=excluded.official_source_page_url,
  official_proof_url=excluded.official_proof_url, official_answer_key_url=excluded.official_answer_key_url,
  external_item_url=excluded.external_item_url, note=excluded.note, trigger_ids=excluded.trigger_ids, active=true;

-- Arquiva IDs que não fazem mais parte do diagnóstico atual; mantém gabaritos e histórico antigo.
update public.mindset_official_question_refs set active = false where id in ('OF-NAT-092','OF-NAT-094','OF-MAT-141','OF-MAT-154');

insert into public.mindset_official_question_keys(id, correct_option) values
('OF-MAT-137', 'C'),
('OF-MAT-138', 'C'),
('OF-MAT-142', 'A'),
('OF-MAT-143', 'B'),
('OF-MAT-150', 'A'),
('OF-MAT-155', 'D'),
('OF-LIN-006', 'D'),
('OF-LIN-009', 'E'),
('OF-LIN-020', 'E'),
('OF-LIN-022', 'C'),
('OF-LIN-023', 'C'),
('OF-LIN-026', 'C'),
('OF-NAT-091', 'D'),
('OF-NAT-093', 'E'),
('OF-NAT-096', 'D'),
('OF-NAT-097', 'A'),
('OF-NAT-100', 'C'),
('OF-NAT-107', 'D'),
('OF-MAT-140', 'E'),
('OF-MAT-168', 'A'),
('OF-LIN-015', 'B'),
('OF-LIN-025', 'B'),
('OF-NAT-098', 'B'),
('OF-NAT-101', 'A')
on conflict (id) do update set correct_option=excluded.correct_option;

create table if not exists public.mindset_official_attempts (
  id uuid primary key default gen_random_uuid(),
  session_id text not null,
  status text not null default 'in_progress' check (status in ('in_progress','completed')),
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  correct_count integer,
  total_questions integer,
  overall_score integer,
  area_scores jsonb not null default '{}'::jsonb,
  topic_results jsonb not null default '[]'::jsonb,
  followup_question_ids text[] not null default '{}'
);
create table if not exists public.mindset_official_answers (
  attempt_id uuid not null references public.mindset_official_attempts(id) on delete cascade,
  question_id text not null references public.mindset_official_question_refs(id),
  selected_option text not null check (selected_option in ('A','B','C','D','E')),
  is_correct boolean not null,
  answered_at timestamptz not null default now(),
  primary key (attempt_id, question_id)
);
alter table public.mindset_official_attempts enable row level security;
alter table public.mindset_official_answers enable row level security;
revoke all on table public.mindset_official_attempts from public, anon, authenticated;
revoke all on table public.mindset_official_answers from public, anon, authenticated;

create or replace function public._finish_mindset_official_attempt(p_attempt_id uuid)
returns jsonb
language plpgsql security definer set search_path = public, pg_temp
as $$
declare
  v_total integer;
  v_correct integer;
  v_area_scores jsonb;
  v_topic_results jsonb;
  v_overall integer;
  v_started timestamptz;
  v_completed timestamptz := now();
  v_followups text[];
begin
  with scored as (
    select a.is_correct, r.area, r.topic
    from public.mindset_official_answers a
    join public.mindset_official_question_refs r on r.id = a.question_id
    where a.attempt_id = p_attempt_id
  ),
  area_agg as (
    select area, count(*)::integer as total, count(*) filter (where is_correct)::integer as correct,
      round(100.0 * count(*) filter (where is_correct) / nullif(count(*),0))::integer as score
    from scored group by area
  ),
  topic_agg as (
    select area, topic, count(*)::integer as total, count(*) filter (where is_correct)::integer as correct,
      round(100.0 * count(*) filter (where is_correct) / nullif(count(*),0))::integer as score
    from scored group by area, topic
  )
  select (select count(*)::integer from scored),
         (select count(*) filter (where is_correct)::integer from scored),
         coalesce((select jsonb_object_agg(area, score) from area_agg), '{}'::jsonb),
         coalesce((select jsonb_agg(jsonb_build_object('area',area,'topic',topic,'correct',correct,'total',total,'score',score) order by score asc, area, topic) from topic_agg), '[]'::jsonb)
    into v_total, v_correct, v_area_scores, v_topic_results;
  if coalesce(v_total,0) < 18 then
    raise exception 'A avaliação oficial ainda não tem as 18 questões iniciais respondidas.';
  end if;
  v_overall := round(100.0 * v_correct / nullif(v_total,0))::integer;
  update public.mindset_official_attempts
    set status='completed', completed_at=v_completed, total_questions=v_total, correct_count=v_correct,
        overall_score=v_overall, area_scores=v_area_scores, topic_results=v_topic_results
    where id=p_attempt_id and status='in_progress'
    returning started_at, followup_question_ids into v_started, v_followups;
  return jsonb_build_object('attempt_id', p_attempt_id, 'status', 'completed', 'overall_score', v_overall,
    'correct_count', v_correct, 'total_questions', v_total, 'area_scores', v_area_scores,
    'topic_results', v_topic_results, 'followup_question_ids', coalesce(to_jsonb(v_followups),'[]'::jsonb),
    'started_at', v_started, 'completed_at', v_completed, 'finished_at', v_completed);
end;
$$;

create or replace function public.start_mindset_official_attempt(p_session_id text)
returns uuid
language plpgsql security definer set search_path = public, pg_temp
as $$
declare v_id uuid;
begin
  if p_session_id is null or length(trim(p_session_id)) < 10 then raise exception 'Identificador de sessão inválido.'; end if;
  if (select count(*) from public.mindset_official_question_refs where role='inicial' and active = true) <> 18 then
    raise exception 'O catálogo oficial precisa conter 18 referências iniciais.';
  end if;
  if (select count(*) from public.mindset_official_question_refs where role='complementar' and active = true) <> 6 then
    raise exception 'O catálogo oficial precisa conter 6 referências complementares.';
  end if;
  insert into public.mindset_official_attempts(session_id) values (p_session_id) returning id into v_id;
  return v_id;
end;
$$;

create or replace function public.submit_mindset_official_initial_answers(p_attempt_id uuid, p_session_id text, p_answers jsonb)
returns jsonb
language plpgsql security definer set search_path = public, pg_temp
as $$
declare
  v_followups text[];
  v_attempt public.mindset_official_attempts%rowtype;
begin
  select * into v_attempt from public.mindset_official_attempts where id=p_attempt_id and session_id=p_session_id for update;
  if not found or v_attempt.status <> 'in_progress' then raise exception 'Tentativa não encontrada ou já finalizada.'; end if;
  if exists (select 1 from public.mindset_official_answers where attempt_id=p_attempt_id) then raise exception 'As respostas iniciais já foram enviadas.'; end if;
  if jsonb_typeof(p_answers) <> 'array' or jsonb_array_length(p_answers) <> 18 then raise exception 'Envie exatamente 18 respostas iniciais.'; end if;
  if (select count(distinct e->>'question_id') from jsonb_array_elements(p_answers) e) <> 18 then raise exception 'Existem IDs de questão repetidos.'; end if;
  if exists (
    select 1 from jsonb_array_elements(p_answers) e
    left join public.mindset_official_question_refs r on r.id=e->>'question_id'
    where r.id is null or r.role <> 'inicial' or r.active is not true or coalesce(upper(e->>'selected_option'),'') not in ('A','B','C','D','E')
  ) then raise exception 'Resposta inválida ou questão não inicial.'; end if;
  if exists (
    select 1 from (select r.area, count(*) n from jsonb_array_elements(p_answers) e join public.mindset_official_question_refs r on r.id=e->>'question_id' group by r.area) c
    where c.n <> 6
  ) or (select count(distinct r.area) from jsonb_array_elements(p_answers) e join public.mindset_official_question_refs r on r.id=e->>'question_id') <> 3 then
    raise exception 'O diagnóstico deve conter seis questões de cada uma das três áreas.';
  end if;
  insert into public.mindset_official_answers(attempt_id, question_id, selected_option, is_correct)
  select p_attempt_id, r.id, upper(e->>'selected_option'), upper(e->>'selected_option')=k.correct_option
  from jsonb_array_elements(p_answers) e
  join public.mindset_official_question_refs r on r.id=e->>'question_id'
  join public.mindset_official_question_keys k on k.id=r.id;
  select coalesce(array_agg(q.id order by q.area, q.question_number), array[]::text[]) into v_followups
  from (
    select distinct f.id, f.area, f.question_number
    from public.mindset_official_question_refs f
    where f.role='complementar' and f.active = true
      and exists (
        select 1 from public.mindset_official_answers a
        where a.attempt_id=p_attempt_id and not a.is_correct and a.question_id = any(f.trigger_ids)
      )
    order by f.area, f.question_number limit 6
  ) q;
  update public.mindset_official_attempts set followup_question_ids=coalesce(v_followups,array[]::text[]) where id=p_attempt_id;
  if cardinality(coalesce(v_followups,array[]::text[])) > 0 then
    return jsonb_build_object('status','awaiting_complementary','followup_question_ids',to_jsonb(v_followups));
  end if;
  return public._finish_mindset_official_attempt(p_attempt_id);
end;
$$;

create or replace function public.submit_mindset_official_followup_answers(p_attempt_id uuid, p_session_id text, p_answers jsonb)
returns jsonb
language plpgsql security definer set search_path = public, pg_temp
as $$
declare v_attempt public.mindset_official_attempts%rowtype;
begin
  select * into v_attempt from public.mindset_official_attempts where id=p_attempt_id and session_id=p_session_id for update;
  if not found or v_attempt.status <> 'in_progress' then raise exception 'Tentativa não encontrada ou já finalizada.'; end if;
  if coalesce(cardinality(v_attempt.followup_question_ids),0) = 0 then raise exception 'Esta tentativa não possui questões complementares.'; end if;
  if jsonb_typeof(p_answers) <> 'array' or jsonb_array_length(p_answers) <> cardinality(v_attempt.followup_question_ids) then raise exception 'Envie todas as questões complementares selecionadas.'; end if;
  if (select count(distinct e->>'question_id') from jsonb_array_elements(p_answers) e) <> jsonb_array_length(p_answers) then raise exception 'Existem respostas duplicadas.'; end if;
  if exists (
    select 1 from jsonb_array_elements(p_answers) e
    where not ((e->>'question_id') = any(v_attempt.followup_question_ids))
       or coalesce(upper(e->>'selected_option'),'') not in ('A','B','C','D','E')
  ) then raise exception 'Resposta complementar inválida.'; end if;
  insert into public.mindset_official_answers(attempt_id, question_id, selected_option, is_correct)
  select p_attempt_id, r.id, upper(e->>'selected_option'), upper(e->>'selected_option')=k.correct_option
  from jsonb_array_elements(p_answers) e
  join public.mindset_official_question_refs r on r.id=e->>'question_id'
  join public.mindset_official_question_keys k on k.id=r.id;
  return public._finish_mindset_official_attempt(p_attempt_id);
end;
$$;

create or replace function public.get_mindset_official_history(p_session_id text)
returns table (
  attempt_id uuid, status text, overall_score integer, correct_count integer, total_questions integer,
  area_scores jsonb, topic_results jsonb, followup_question_ids text[], started_at timestamptz, completed_at timestamptz, finished_at timestamptz
)
language sql stable security definer set search_path = public, pg_temp
as $$
  select a.id, a.status, coalesce(a.overall_score,0), coalesce(a.correct_count,0), coalesce(a.total_questions,0),
         a.area_scores, a.topic_results, a.followup_question_ids, a.started_at, a.completed_at, a.completed_at
  from public.mindset_official_attempts a
  where a.session_id=p_session_id and a.status='completed'
  order by a.completed_at desc nulls last, a.started_at desc
  limit 20;
$$;

revoke all on function public._finish_mindset_official_attempt(uuid) from public, anon, authenticated;
revoke all on function public.start_mindset_official_attempt(text) from public;
revoke all on function public.submit_mindset_official_initial_answers(uuid,text,jsonb) from public;
revoke all on function public.submit_mindset_official_followup_answers(uuid,text,jsonb) from public;
revoke all on function public.get_mindset_official_history(text) from public;
grant execute on function public.start_mindset_official_attempt(text) to anon, authenticated;
grant execute on function public.submit_mindset_official_initial_answers(uuid,text,jsonb) to anon, authenticated;
grant execute on function public.submit_mindset_official_followup_answers(uuid,text,jsonb) to anon, authenticated;
grant execute on function public.get_mindset_official_history(text) to anon, authenticated;

-- Checagem rápida: deve retornar 18 iniciais e 6 complementares, com 6 itens por área nas iniciais.
select role, area, count(*) as quantidade
from public.mindset_official_question_refs
where active = true
group by role, area order by role, area;
