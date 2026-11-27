# Mindset — Projeto ENEM + Supabase

## Visão geral
O Mindset identifica possíveis lacunas de aprendizagem de estudantes do 3º ano do Ensino Médio e recomenda conteúdos para revisão.

## Diagnóstico
- Com Supabase configurado e catálogo oficial carregado: usa 18 referências a itens oficiais do ENEM (6 por área); o estudante abre o PDF do INEP, lê a questão e registra A–E no site. Podem aparecer até 6 itens complementares, selecionados por relações de conteúdo.
- Sem Supabase: o site usa as questões autorais locais para demonstração. Elas não são questões oficiais.
- O texto integral de itens oficiais não é copiado para o código; a página aponta para o PDF oficial.

## Executar no VS Code
1. Abra a pasta `Mindset` que contém diretamente `package.json`.
2. Abra Terminal → New Terminal.
3. Execute `npm install`.
4. Configure `.env` a partir de `.env.example` (URL + chave pública/publishable do Supabase).
5. Execute `npm run dev`.

## Configuração Supabase
1. SQL Editor: execute `supabase-mindset.sql` (se ainda não executou; contém questões autorais para fallback).
2. Em outra query, execute `supabase-questoes-oficiais.sql`. Essa query cria/atualiza o catálogo ativo, guarda o gabarito em tabela separada não legível pelo navegador e adiciona funções RPC para corrigir o diagnóstico oficial. Referências antigas ficam inativas para preservar o histórico.
3. Confira a saída do SELECT final: 6 itens iniciais e 2 complementares por área, considerando apenas `active = true`.
4. Reinicie o servidor com `Ctrl+C` e `npm run dev` após mudar `.env`.

## Segurança e limitações
- Nunca coloque a chave `service_role`/secret no `.env` do frontend. Use a chave publishable/anon.
- As funções RPC armazenam e corrigem as respostas no banco; chaves de gabarito ficam em tabela sem grants de leitura para anon/authenticated.
- O identificador de sessão do protótipo é armazenado no navegador. Para uso público/produção, recomenda-se adicionar Supabase Auth e limitar tentativas por usuário autenticado.
- Os itens oficiais são acessados no PDF do INEP por número/caderno; o catálogo e o diagnóstico não reproduzem enunciados integrais. O catálogo atual usa o ENEM 2023 regular: Caderno 1 Azul no 1º dia para Linguagens e Caderno 7 Azul no 2º dia para Matemática e Ciências da Natureza. O gabarito foi conferido nos PDFs oficiais correspondentes.
- O pacote ainda precisa ser testado no ambiente local com as credenciais do seu próprio projeto Supabase.

- `banco-referencias-oficiais-enem.csv` contém apenas metadados e links de referência; os gabaritos não são incluídos nesse CSV. Os gabaritos são cadastrados pela query na tabela protegida `mindset_official_question_keys`.
