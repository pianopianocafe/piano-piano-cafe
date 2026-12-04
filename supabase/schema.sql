-- Piano Piano Café: esquema inicial con control de acceso por administrador.
-- Ejecutar completo desde Supabase > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.cafe_events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  artist text not null,
  description text not null default '',
  starts_at timestamptz not null,
  venue text not null default 'Carlos Villate 4409, Munro',
  published boolean not null default false,
  created_at timestamptz not null default now()
);

-- Solo los usuarios cuyo UUID figure en esta tabla pueden administrar eventos.
create table if not exists public.cafe_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.cafe_events enable row level security;
alter table public.cafe_admins enable row level security;

-- Función SECURITY DEFINER para consultar el padrón sin exponerlo al público.
create or replace function public.is_cafe_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.cafe_admins
    where user_id = auth.uid()
  );
$$;

revoke all on function public.is_cafe_admin() from public;
grant execute on function public.is_cafe_admin() to authenticated;

-- Ningún visitante ni usuario normal puede leer la lista de administradores.
revoke all on public.cafe_admins from anon, authenticated;

-- La web pública solo ve eventos publicados. El administrador puede ver todos.
drop policy if exists "Public can read published events" on public.cafe_events;
create policy "Public can read published events"
  on public.cafe_events for select
  using (published = true or public.is_cafe_admin());

drop policy if exists "Authenticated admins can insert events" on public.cafe_events;
drop policy if exists "Authenticated admins can update events" on public.cafe_events;
drop policy if exists "Authenticated admins can delete events" on public.cafe_events;
create policy "Only café admins can insert events"
  on public.cafe_events for insert to authenticated
  with check (public.is_cafe_admin());
create policy "Only café admins can update events"
  on public.cafe_events for update to authenticated
  using (public.is_cafe_admin()) with check (public.is_cafe_admin());
create policy "Only café admins can delete events"
  on public.cafe_events for delete to authenticated
  using (public.is_cafe_admin());

insert into public.cafe_events(title, artist, description, starts_at, venue, published)
select v.title, v.artist, v.description, v.starts_at::timestamptz, v.venue, true
from (values
  ('Cosas Raras', 'Cosas Raras', 'Rock acústico en vivo.', '2026-12-05 19:00:00-03', 'Carlos Villate 4409, Munro'),
  ('La Dama del Bolero', 'Nadiah Demarco', 'Una tarde para disfrutar grandes boleros.', '2026-12-07 18:30:00-03', 'Carlos Villate y Bernardino Rivadavia, Munro'),
  ('Songs by Four', 'Songs by Four', 'Covers acústicos en vivo.', '2026-12-26 21:00:00-03', 'Carlos Villate 4409, Munro')
) as v(title, artist, description, starts_at, venue)
where not exists (select 1 from public.cafe_events e where e.title = v.title and e.starts_at = v.starts_at::timestamptz);

-- PASO FINAL DE SEGURIDAD:
-- 1) En Supabase Authentication > Users, crea el usuario administrador.
-- 2) Copia su UUID (User UID).
-- 3) Ejecuta esta sentencia reemplazando UUID_DEL_ADMINISTRADOR:
-- insert into public.cafe_admins(user_id) values ('UUID_DEL_ADMINISTRADOR');
-- No habilites el registro público de usuarios. No uses service_role en el frontend.
