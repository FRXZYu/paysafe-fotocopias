-- PaySafe · Control de fotocopias
-- Ejecutar en Supabase > SQL Editor > New query

-- 1) Tabla de registros.
--    price, pd y total se guardan en CENTAVOS (10 = $0.10).
--    id es un timestamp (Date.now()) y sirve además para filtrar por fecha.
create table if not exists public.records (
  id         bigint primary key,
  name       text not null,
  year       text not null,
  type       text not null check (type in ('bn', 'color')),
  copies     integer not null check (copies > 0),
  price      integer not null,
  pd         integer not null default 0,
  paid_at    bigint,
  created_at timestamptz not null default now()
);

create index if not exists records_name_idx on public.records (name);
create index if not exists records_pd_idx   on public.records (pd);

-- 2) Seguridad: RLS activado. Como la app es de un solo usuario y no
--    tiene login, se permiten todas las operaciones al rol 'anon'.
--    (La clave 'anon public' es pública por diseño; nunca uses la
--     clave 'service_role' en el navegador.)
alter table public.records enable row level security;

drop policy if exists "paysafe_all" on public.records;
create policy "paysafe_all"
  on public.records
  for all
  to anon
  using (true)
  with check (true);

-- 3) Permisos explícitos (por si el proyecto tiene los defaults cambiados).
grant usage on schema public to anon;
grant select, insert, update, delete on public.records to anon;

-- Opcional: si quieres partir de cero, descomenta estas dos líneas.
-- truncate table public.records;
