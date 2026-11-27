-- La Olla de Doña Marta — Vector Store para RAG
-- Ejecutar en Supabase > SQL Editor.
-- La columna "embedding" es de tipo vector SIN dimensión fija: así acepta el tamaño
-- que devuelva el modelo de embeddings elegido (en este proyecto, uno gratuito de OpenRouter).
-- Si cambiás de modelo de embeddings, vaciá la tabla y volvé a indexar el documento.
-- (Con una base chica, ~10 fragmentos, no hace falta índice: la búsqueda es instantánea.)

create extension if not exists vector;

drop function if exists match_documentos_olla;
drop table if exists documentos_olla;

create table documentos_olla (
  id bigserial primary key,
  content text,
  metadata jsonb,
  embedding vector
);

create or replace function match_documentos_olla (
  query_embedding vector,
  match_count int default null,
  filter jsonb default '{}'
) returns table (
  id bigint,
  content text,
  metadata jsonb,
  similarity float
)
language plpgsql
as $$
#variable_conflict use_column
begin
  return query
  select
    id,
    content,
    metadata,
    1 - (documentos_olla.embedding <=> query_embedding) as similarity
  from documentos_olla
  where metadata @> filter
  order by documentos_olla.embedding <=> query_embedding
  limit match_count;
end;
$$;

-- Para re-indexar después de actualizar el documento:
-- truncate table documentos_olla;
