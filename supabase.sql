-- Bruno · Reservas (prueba)
-- Pegar completo en Supabase → SQL Editor → Run.
-- La web (anónima) sólo puede CREAR solicitudes pendientes.
-- Leer, cambiar estados y la lista de espera requiere usuario del staff (login).

create table if not exists public.reservas (
  id        uuid primary key default gen_random_uuid(),
  creada    timestamptz not null default now(),
  fecha     date not null,
  hora      text not null check (hora ~ '^\d{2}:\d{2}$'),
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

alter table public.reservas enable row level security;
alter table public.espera   enable row level security;

grant insert on public.reservas to anon;
grant select, insert, update, delete on public.reservas, public.espera to authenticated;

-- Web pública: sólo pedidos nuevos, pendientes, desde hoy en adelante
create policy "web crea solicitudes" on public.reservas
  for insert to anon
  with check (estado = 'pendiente' and origen = 'Web' and fecha >= current_date);

-- Staff logueado: todo
create policy "staff lee"    on public.reservas for select to authenticated using (true);
create policy "staff crea"   on public.reservas for insert to authenticated with check (true);
create policy "staff edita"  on public.reservas for update to authenticated using (true) with check (true);
create policy "staff borra"  on public.reservas for delete to authenticated using (true);
create policy "staff espera" on public.espera   for all    to authenticated using (true) with check (true);

-- Cambios en vivo para el panel
alter publication supabase_realtime add table public.reservas, public.espera;
