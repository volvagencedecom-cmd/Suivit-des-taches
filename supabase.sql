-- À coller dans Supabase > SQL Editor > New query, puis cliquer sur "Run".
-- Crée la table qui stocke clients, livrables et objectifs,
-- et fait en sorte que chaque utilisateur ne voie que ses propres données.

create table if not exists public.elements (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id         text not null,
  kind       text not null check (kind in ('clients', 'livrable', 'objectif')),
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

alter table public.elements enable row level security;

drop policy if exists "Lire ses données" on public.elements;
drop policy if exists "Ajouter ses données" on public.elements;
drop policy if exists "Modifier ses données" on public.elements;
drop policy if exists "Supprimer ses données" on public.elements;

create policy "Lire ses données" on public.elements
  for select to authenticated using (user_id = auth.uid());
create policy "Ajouter ses données" on public.elements
  for insert to authenticated with check (user_id = auth.uid());
create policy "Modifier ses données" on public.elements
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "Supprimer ses données" on public.elements
  for delete to authenticated using (user_id = auth.uid());
