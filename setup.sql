-- Buku Nota: jalankan sekali di Supabase > SQL Editor > Run

-- 1. Jadual nota. Akaun pengguna disimpan oleh Supabase sendiri (auth.users).
create table public.nota (
  id          bigint generated always as identity primary key,
  pengguna_id uuid not null default auth.uid()
              references auth.users (id) on delete cascade,
  tajuk       text not null check (char_length(tajuk) between 1 and 120),
  isi         text not null default '' check (char_length(isi) <= 5000),
  dicipta     timestamptz not null default now()
);
create index nota_pengguna_idx on public.nota (pengguna_id);

-- 2. Hanya orang yang sudah login boleh sentuh jadual ini.
revoke all on public.nota from anon, authenticated;
grant select, insert, update, delete on public.nota to authenticated;

-- 3. Setiap orang hanya boleh baca, tambah, ubah dan padam nota sendiri.
alter table public.nota enable row level security;
create policy "nota sendiri sahaja" on public.nota
  for all to authenticated
  using ((select auth.uid()) = pengguna_id)
  with check ((select auth.uid()) = pengguna_id);
