-- Execute no SQL Editor do Supabase para conferir os registros.
SELECT role, area, COUNT(*) AS quantidade
FROM public.mindset_questions
GROUP BY role, area
ORDER BY role, area;

-- Histórico de tentativas armazenadas (as respostas individuais não são expostas por esta consulta pública).
SELECT status, COUNT(*) AS quantidade
FROM public.mindset_attempts
GROUP BY status
ORDER BY status;

-- Confira quantas referências oficiais existem, caso também tenha executado supabase-questoes-oficiais.sql.
SELECT area, role, COUNT(*) AS quantidade
FROM public.mindset_official_question_refs
WHERE active = true
GROUP BY area, role
ORDER BY area, role;
