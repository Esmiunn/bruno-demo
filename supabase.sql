-- Bruno · Reservas (prueba)
-- Pegar completo en Supabase → SQL Editor → Run.
-- La web (anónima) sólo puede CREAR solicitudes pendientes con los campos del formulario.
-- Leer, cambiar estados y la lista de espera requiere un usuario que figure en public.staff.
-- Estar logueado NO alcanza: Supabase permite registrarse con la clave pública.

create table if not exists public.reservas (
  id        uuid primary key default gen_random_uuid(),
  creada    timestamptz not null default now(),
  fecha     date not null,
  hora      text not null check (hora ~ '^[0-9]{2}:[0-9]{2}$'),
  personas  int  not null check (personas between 1 and 30),
  nombre    text not null check (char_length(nombre) between 1 and 60),
  notas     text check (char_length(notas) <= 200),
  estado    text not null default 'pendiente'
            check (estado in ('pendiente','confirmada','sentada','terminada','novino','cancelada')),
  origen    text not null default 'Web'
            check (origen in ('Web','Teléfono','WhatsApp','En el local'))
);

create table if not exists public.espera (
  id        uuid primary key default gen_random_uuid(),
  creada    timestamptz not null default now(),
  fecha     date not null,
  nombre    text not null check (char_length(nombre) between 1 and 60),
  personas  int  not null check (personas between 1 and 30)
);

-- Lista de usuarios del staff (sólo se edita desde el panel de Supabase)
create table if not exists public.staff (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.reservas enable row level security;
alter table public.espera   enable row level security;
alter table public.staff    enable row level security;

create or replace function public.es_staff() returns boolean
  language sql stable security definer set search_path = ''
  as $$ select exists (select 1 from public.staff where user_id = auth.uid()) $$;
revoke execute on function public.es_staff() from public, anon;
grant execute on function public.es_staff() to authenticated;

revoke all on public.staff from anon, authenticated;
revoke all on public.reservas from anon;
grant insert (fecha, hora, personas, nombre, notas) on public.reservas to anon;
grant select, insert, update, delete on public.reservas, public.espera to authenticated;

-- Web pública: sólo pedidos nuevos y razonables
create policy "web crea solicitudes" on public.reservas
  for insert to anon
  with check (
    estado = 'pendiente' and origen = 'Web'
    and fecha between current_date and current_date + 60
    and extract(dow from fecha) <> 1
    and personas between 1 and 11
  );

-- Staff: todo
create policy "staff lee"    on public.reservas for select to authenticated using (public.es_staff());
create policy "staff crea"   on public.reservas for insert to authenticated with check (public.es_staff());
create policy "staff edita"  on public.reservas for update to authenticated using (public.es_staff()) with check (public.es_staff());
create policy "staff borra"  on public.reservas for delete to authenticated using (public.es_staff());
create policy "staff espera" on public.espera   for all    to authenticated using (public.es_staff()) with check (public.es_staff());

-- Cambios en vivo para el panel
alter publication supabase_realtime add table public.reservas, public.espera;

-- Dar acceso al staff (reemplazar por los emails reales):
-- insert into public.staff (user_id) select id from auth.users where email in ('staff@ejemplo.com');
