-- =====================================================
-- Entre Fronteiras · Tabela de reservas
-- O público (visitante do site) só pode ENVIAR reservas.
-- Só a equipe logada (authenticated) pode VER e ATUALIZAR.
-- Pode ser executado mais de uma vez sem problema.
-- =====================================================

create table if not exists public.ef_reservas (
  id             bigint generated always as identity primary key,
  criado_em      timestamptz not null default now(),
  nome           text not null check (char_length(nome) between 2 and 120),
  telefone       text not null check (char_length(telefone) between 6 and 30),
  email          text check (email is null or char_length(email) <= 160),
  passeio        text not null check (passeio in ('Turístico', 'Compras', 'Personalizado')),
  duracao        text check (duracao in ('Meio dia', 'Dia inteiro')),
  modalidade     text check (modalidade in ('Em grupo', 'Privado')),
  data_preferida date not null,
  pessoas        int  not null check (pessoas between 1 and 60),
  lugares        text[] not null default '{}' check (cardinality(lugares) <= 30),
  mensagem       text check (mensagem is null or char_length(mensagem) <= 1000),
  status         text not null default 'nova' check (status in ('nova', 'confirmada', 'cancelada'))
);

alter table public.ef_reservas enable row level security;

drop policy if exists "publico_envia_reserva" on public.ef_reservas;
drop policy if exists "equipe_ve_reservas"    on public.ef_reservas;
drop policy if exists "equipe_atualiza"       on public.ef_reservas;

-- visitante: só insere, e sempre como "nova"
create policy "publico_envia_reserva" on public.ef_reservas
  for insert to anon with check (status = 'nova');

-- equipe logada: vê e atualiza (ex.: marcar como confirmada)
create policy "equipe_ve_reservas" on public.ef_reservas
  for select to authenticated using (true);
create policy "equipe_atualiza" on public.ef_reservas
  for update to authenticated using (true) with check (true);

revoke all on public.ef_reservas from anon;
grant insert (nome, telefone, email, passeio, duracao, modalidade, data_preferida, pessoas, lugares, mensagem)
  on public.ef_reservas to anon;
grant select, update on public.ef_reservas to authenticated;
