-- =====================================================================
--  SISTEMA DA QUALIDADE (SGQ) — Labor
--  Importação (FUP › Dump › Inspeção), Avarias, RNC, Ocorrências,
--  Retrabalho, Recuperação, Descarte, Rastreabilidade, Pós-venda,
--  Cadastro Mestre de Produtos (Módulo 02), Regulatórios (Módulo 03) e
--  Esfigmomanômetros (Módulo 04, GRU como entidade principal), Avaliação de Fornecedores (Módulo 05),
--  CAPA, Auditorias, Treinamentos, Gestão Documental, Gestão de Mudanças, Gestão de Riscos,
--  Custos da Qualidade, Dashboard Executivo e IA Corporativa (Projeto SGQ redesenhado),
--  Parâmetros (listas de seleção e campos adicionais de cada aba), retrabalho e descarte avulsos,
--  controle do descarte (3.0), linha, categoria e cor do produto (3.2) e devoluções de clientes,
--  transportadoras e quem causou a avaria (3.4) e importação redesenhada: processo registrado com o dia
--  de chegada, inspeção com análise de embalagem e formulário FO.SQ.008 assinado (3.5)
--  Script do banco: Supabase > SQL Editor > New query > colar tudo > Run
--  Pode rodar mais de uma vez sem problema (inclusive por cima da versão anterior: nada é apagado).
--  Tabelas: sgq_ (sistema e qualidade), pv_ (pós-venda), reg_ (regulatórios), esf_ (esfigmos),
--  forn_ (fornecedores), capa / auditorias, dc_ (documentos), trn_ (treinamentos),
--  mud_ (mudanças), rsk_ (riscos) e cq_ (custos da qualidade).
--
--  Perfis:
--    admin         = tudo, inclusive Usuários e Log
--    editor        = lança e trata tudo, menos Usuários e Log
--    visualizador  = só consulta as abas liberadas
--    personalizado = o administrador escolhe as abas e se pode ver ou editar
-- =====================================================================
create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------------
-- 1. TABELAS
-- ---------------------------------------------------------------------
create table if not exists public.sgq_perfis (
  id         uuid primary key references auth.users(id) on delete cascade,
  nome       text not null,
  login      text not null,
  email      text not null,
  perfil     text not null default 'visualizador',
  abas       jsonb not null default '{}'::jsonb,
  ativo      boolean not null default true,
  criado_em  timestamptz not null default now()
);
alter table public.sgq_perfis drop constraint if exists sgq_perfis_perfil_check;
alter table public.sgq_perfis add constraint sgq_perfis_perfil_check check (perfil in ('admin','editor','visualizador','personalizado'));
create unique index if not exists sgq_perfis_login_idx on public.sgq_perfis(lower(login));

-- Cadastro mestre de produtos
create table if not exists public.pv_produtos (
  id              bigint generated always as identity primary key,
  codigo          text not null,
  descricao       text not null,
  fabricante      text,
  marca           text,
  pais_origem     text,
  qtd_master      numeric,
  qtd_embalagem   numeric,
  registro_anvisa text,
  ativo           boolean not null default true,
  criado_em       timestamptz not null default now()
);
create unique index if not exists pv_produtos_codigo_idx on public.pv_produtos(upper(codigo));

-- Clientes finais e distribuidores / revendas
create table if not exists public.pv_clientes (
  id        bigint generated always as identity primary key,
  nome      text not null,
  tipo      text not null default 'Cliente final',   -- Cliente final | Distribuidor / Revenda
  cidade    text,
  estado    text,
  contato   text,
  telefone  text,
  email     text,
  criado_em timestamptz not null default now()
);
create unique index if not exists pv_clientes_nome_idx on public.pv_clientes(upper(nome), tipo);

-- Listas de seleção editáveis (motivos, responsáveis)
create table if not exists public.pv_listas (
  id     bigint generated always as identity primary key,
  lista  text not null,     -- chave da lista (motivo, responsavel, nc.origem.rnc...) · aba Parâmetros
  valor  text not null,
  ordem  int not null default 0
);
create unique index if not exists pv_listas_idx on public.pv_listas(lista, upper(valor));

-- Reclamações (1 linha por ticket)
create table if not exists public.pv_reclamacoes (
  id                bigint generated always as identity primary key,
  numero            int not null,                 -- Nº do ticket (sequência automática)
  data_abertura     date not null default current_date,
  cliente           text,
  cliente_cidade    text,
  cliente_uf        text,
  revenda           text,
  produto_id        bigint references public.pv_produtos(id) on delete set null,
  codigo            text,
  produto           text,
  fabricante        text,
  marca             text,
  lote              text,
  validade          date,
  quantidade        numeric,
  nota_fiscal       text,
  motivo            text,
  queixa            text,
  risco             text,                         -- Baixo | Médio | Alto | Crítico
  tecnovigilancia   boolean not null default false,
  responsavel       text,
  status            text not null default 'Aberto',
  etapas            jsonb not null default '{}'::jsonb,   -- fluxo de tratativa: {etapa:{em,por,obs,pulada}}
  resultado         text,                         -- Procedente | Improcedente | Inconclusiva
  analise           text,                         -- conclusão da análise técnica
  acao              text,                         -- Reposição, Bonificação, Crédito...
  acao_detalhe      text,
  data_encerramento date,
  tv                jsonb not null default '{}'::jsonb,   -- tecnovigilância (registro ANVISA, evento adverso, notificação, parecer)
  observacao        text,
  criado_por        text,
  criado_em         timestamptz not null default now(),
  atualizado_por    text,
  atualizado_em     timestamptz not null default now()
);
create unique index if not exists pv_reclamacoes_numero_idx on public.pv_reclamacoes(numero);
create index if not exists pv_reclamacoes_data_idx on public.pv_reclamacoes(data_abertura);

-- Tratativas (histórico de cada passo da reclamação)
create table if not exists public.pv_tratativas (
  id             bigint generated always as identity primary key,
  reclamacao_id  bigint not null references public.pv_reclamacoes(id) on delete cascade,
  etapa          text,
  acao           text,
  responsavel    text,
  observacao     text,
  usuario        text,
  em             timestamptz not null default now()
);
create index if not exists pv_tratativas_rec_idx on public.pv_tratativas(reclamacao_id);

-- Evidências (fotos, vídeos, documentos) guardadas no Storage "sgq-evidencias"
create table if not exists public.pv_evidencias (
  id             bigint generated always as identity primary key,
  reclamacao_id  bigint not null references public.pv_reclamacoes(id) on delete cascade,
  nome           text not null,
  caminho        text not null,
  tipo           text,
  tamanho        bigint,
  enviado_por    text,
  em             timestamptz not null default now()
);
create index if not exists pv_evidencias_rec_idx on public.pv_evidencias(reclamacao_id);

-- Log de atividades
create table if not exists public.sgq_log (
  id          bigint generated always as identity primary key,
  em          timestamptz not null default now(),
  usuario_id  uuid,
  usuario     text,
  perfil      text,
  acao        text,
  detalhe     text,
  ref         text
);

-- ---------------------------------------------------------------------
-- 2. FUNÇÕES
-- ---------------------------------------------------------------------
create or replace function public.sgq_perfil_atual()
returns text language sql stable security definer set search_path = public as $$
  select perfil from public.sgq_perfis where id = auth.uid() and ativo
$$;

-- pode editar a aba k? (admin e editor: tudo; personalizado: o que foi marcado como "editar")
create or replace function public.sgq_pode(k text)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.sgq_perfis p where p.id = auth.uid() and p.ativo
                 and (p.perfil in ('admin','editor') or (p.perfil = 'personalizado' and p.abas ->> k = 'editar')))
$$;

-- Nº do ticket automático (o próximo da sequência), sem repetir mesmo com várias pessoas ao mesmo tempo
create or replace function public.pv_numero_auto()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(771001);
  if new.numero is null then
    select coalesce(max(numero), 0) + 1 into new.numero from public.pv_reclamacoes;
  end if;
  return new;
end $$;
drop trigger if exists pv_reclamacoes_numero on public.pv_reclamacoes;
create trigger pv_reclamacoes_numero before insert on public.pv_reclamacoes
  for each row execute function public.pv_numero_auto();

create or replace function public.pv_carimbo()
returns trigger language plpgsql as $$
begin new.atualizado_em := now(); return new; end $$;
drop trigger if exists pv_reclamacoes_carimbo on public.pv_reclamacoes;
create trigger pv_reclamacoes_carimbo before update on public.pv_reclamacoes
  for each row execute function public.pv_carimbo();

-- Usuários (cadastro direto pelo administrador, sem e-mail)
create or replace function public.sgq_criar_usuario(p_login text, p_senha text, p_nome text, p_perfil text, p_abas jsonb default '{}'::jsonb)
returns uuid language plpgsql security definer set search_path = public, extensions, auth as $$
declare uid uuid := gen_random_uuid(); lg text := lower(trim(p_login)); em text;
begin
  if public.sgq_perfil_atual() is distinct from 'admin' then raise exception 'Apenas o administrador pode cadastrar usuários.'; end if;
  if p_perfil not in ('admin','editor','visualizador','personalizado') then raise exception 'Perfil inválido.'; end if;
  if coalesce(trim(p_nome),'') = '' or lg = '' then raise exception 'Informe o nome e o usuário.'; end if;
  if length(coalesce(p_senha,'')) < 6 then raise exception 'A senha precisa ter pelo menos 6 caracteres.'; end if;
  em := case when lg like '%@%' then lg else lg || '@sgq-labor.com.br' end;
  if exists (select 1 from auth.users where lower(email) = em)
     or exists (select 1 from public.sgq_perfis where lower(login) = lg) then
    raise exception 'Esse usuário já existe.';
  end if;
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                          raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
                          confirmation_token, recovery_token, email_change, email_change_token_new)
  values ('00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated', em,
          crypt(p_senha, gen_salt('bf')), now(),
          '{"provider":"email","providers":["email"]}'::jsonb, jsonb_build_object('nome', p_nome),
          now(), now(), '', '', '', '');
  insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
  values (gen_random_uuid(), uid, uid::text,
          jsonb_build_object('sub', uid::text, 'email', em, 'email_verified', true),
          'email', now(), now(), now());
  insert into public.sgq_perfis (id, nome, login, email, perfil, abas, ativo)
  values (uid, trim(p_nome), lg, em, p_perfil, coalesce(p_abas, '{}'::jsonb), true);
  return uid;
end $$;

create or replace function public.sgq_resetar_senha(p_uid uuid, p_senha text)
returns void language plpgsql security definer set search_path = public, extensions, auth as $$
begin
  if public.sgq_perfil_atual() is distinct from 'admin' then raise exception 'Apenas o administrador pode trocar senhas.'; end if;
  if length(coalesce(p_senha,'')) < 6 then raise exception 'A senha precisa ter pelo menos 6 caracteres.'; end if;
  update auth.users set encrypted_password = crypt(p_senha, gen_salt('bf')), updated_at = now() where id = p_uid;
end $$;

create or replace function public.sgq_apagar_usuario(p_uid uuid)
returns void language plpgsql security definer set search_path = public, auth as $$
begin
  if public.sgq_perfil_atual() is distinct from 'admin' then raise exception 'Apenas o administrador pode apagar usuários.'; end if;
  if p_uid = auth.uid() then raise exception 'Você não pode apagar o seu próprio usuário.'; end if;
  delete from public.sgq_perfis where id = p_uid;
  delete from auth.users where id = p_uid;
end $$;

do $$ declare f text; begin
  foreach f in array array['sgq_perfil_atual()','sgq_pode(text)','sgq_criar_usuario(text,text,text,text,jsonb)',
                           'sgq_resetar_senha(uuid,text)','sgq_apagar_usuario(uuid)']
  loop
    execute format('revoke all on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end $$;

-- ---------------------------------------------------------------------
-- 3. SEGURANÇA (RLS)
-- ---------------------------------------------------------------------
alter table public.sgq_perfis      enable row level security;
alter table public.pv_produtos    enable row level security;
alter table public.pv_clientes    enable row level security;
alter table public.pv_listas      enable row level security;
alter table public.pv_reclamacoes enable row level security;
alter table public.pv_tratativas  enable row level security;
alter table public.pv_evidencias  enable row level security;
alter table public.sgq_log         enable row level security;

do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies
           where schemaname = 'public' and (tablename like 'pv\_%' or tablename in ('sgq_perfis','sgq_log'))
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;

create policy perfis_ler on public.sgq_perfis for select to authenticated
  using (id = auth.uid() or public.sgq_perfil_atual() = 'admin');
create policy perfis_admin on public.sgq_perfis for all to authenticated
  using (public.sgq_perfil_atual() = 'admin') with check (public.sgq_perfil_atual() = 'admin');

-- leitura: qualquer usuário ativo
create policy ler on public.pv_produtos    for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.pv_clientes    for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.pv_listas      for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.pv_reclamacoes for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.pv_tratativas  for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.pv_evidencias  for select to authenticated using (public.sgq_perfil_atual() is not null);

-- cadastros
create policy gravar on public.pv_produtos for all to authenticated
  using (public.sgq_pode('cad.produtos')) with check (public.sgq_pode('cad.produtos'));
create policy gravar on public.pv_clientes for all to authenticated
  using (public.sgq_pode('cad.clientes')) with check (public.sgq_pode('cad.clientes'));
create policy gravar on public.pv_listas for all to authenticated
  using (public.sgq_pode('cad.listas')) with check (public.sgq_pode('cad.listas'));

-- reclamações: cadastrar (Nova reclamação), tratar (Reclamações / Tecnovigilância), apagar só admin
create policy incluir on public.pv_reclamacoes for insert to authenticated
  with check (public.sgq_pode('rec.nova') or public.sgq_pode('rec.lista'));
create policy alterar on public.pv_reclamacoes for update to authenticated
  using (public.sgq_pode('rec.lista') or public.sgq_pode('tecno'))
  with check (public.sgq_pode('rec.lista') or public.sgq_pode('tecno'));
create policy apagar on public.pv_reclamacoes for delete to authenticated
  using (public.sgq_perfil_atual() = 'admin');

create policy incluir on public.pv_tratativas for insert to authenticated
  with check (public.sgq_pode('rec.nova') or public.sgq_pode('rec.lista') or public.sgq_pode('tecno'));
create policy apagar on public.pv_tratativas for delete to authenticated using (public.sgq_perfil_atual() = 'admin');

create policy incluir on public.pv_evidencias for insert to authenticated
  with check (public.sgq_pode('rec.nova') or public.sgq_pode('rec.lista') or public.sgq_pode('tecno'));
create policy apagar on public.pv_evidencias for delete to authenticated
  using (public.sgq_pode('rec.lista'));

create policy log_gravar on public.sgq_log for insert to authenticated
  with check (usuario_id = auth.uid() and public.sgq_perfil_atual() is not null);
create policy log_ler on public.sgq_log for select to authenticated using (public.sgq_perfil_atual() = 'admin');

-- ---------------------------------------------------------------------
-- 4. EVIDÊNCIAS (Storage privado "sgq-evidencias", até 50 MB por arquivo)
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit)
values ('sgq-evidencias', 'sgq-evidencias', false, 52428800)
on conflict (id) do update set public = false, file_size_limit = 52428800;

drop policy if exists pv_evid_ler on storage.objects;
drop policy if exists pv_evid_enviar on storage.objects;
drop policy if exists pv_evid_apagar on storage.objects;
create policy pv_evid_ler on storage.objects for select to authenticated
  using (bucket_id = 'sgq-evidencias' and public.sgq_perfil_atual() is not null);
create policy pv_evid_enviar on storage.objects for insert to authenticated
  with check (bucket_id = 'sgq-evidencias' and public.sgq_perfil_atual() in ('admin','editor','personalizado'));
create policy pv_evid_apagar on storage.objects for delete to authenticated
  using (bucket_id = 'sgq-evidencias' and public.sgq_perfil_atual() in ('admin','editor','personalizado'));

-- ---------------------------------------------------------------------
-- 5. TEMPO REAL (a lista atualiza sozinha para todo mundo)
-- ---------------------------------------------------------------------
do $$ begin
  begin alter publication supabase_realtime add table public.pv_reclamacoes; exception when others then null; end;
  begin alter publication supabase_realtime add table public.pv_tratativas;  exception when others then null; end;
end $$;

-- ---------------------------------------------------------------------
-- 6. LISTAS INICIAIS (podem ser editadas na aba Parâmetros)
-- ---------------------------------------------------------------------
insert into public.pv_listas (lista, valor, ordem) values
  ('motivo','Avaria / embalagem danificada',1), ('motivo','Produto com defeito',2), ('motivo','Falha de funcionamento',3),
  ('motivo','Material estranho / contaminação',4), ('motivo','Quantidade divergente',5), ('motivo','Rotulagem / identificação',6),
  ('motivo','Validade',7), ('motivo','Esterilidade / embalagem violada',8), ('motivo','Evento adverso',9), ('motivo','Outros',10)
on conflict do nothing;

-- =====================================================================
-- 8. QUALIDADE: IMPORTAÇÃO, NÃO CONFORMIDADES E DESTINAÇÃO
--    Regra crítica: nenhum registro pode ser encerrado sem destinação final.
-- =====================================================================
create table if not exists public.sgq_pos (
  id             bigint generated always as identity primary key,
  po             text not null,
  fornecedor     text,
  processo       text,
  previsao       date,                      -- previsão de chegada no CD (até 6 meses)
  etapa          text not null default 'previsto',   -- previsto | registrado (dump registrada, aguardando a chegada) | inspecao (aguardando inspeção) | liberado (liberado e finalizado)
  data_dump      date,
  numero_dump    text,
  obs_dump       text,
  inspetor       text,
  horas          numeric,
  laudo          text,
  data_liberacao date,
  obs            text,
  criado_por     text,
  criado_em      timestamptz not null default now()
);
alter table public.sgq_pos drop constraint if exists sgq_pos_etapa_check;
alter table public.sgq_pos add constraint sgq_pos_etapa_check check (etapa in ('previsto','registrado','inspecao','liberado'));
create unique index if not exists sgq_pos_po_idx on public.sgq_pos(upper(po));

create table if not exists public.sgq_po_itens (
  id               bigint generated always as identity primary key,
  po_id            bigint not null references public.sgq_pos(id) on delete cascade,
  sku              text,
  descricao        text,
  fabricante       text,
  lote             text,
  quantidade       numeric,
  fabricacao       date,
  validade         date,
  resultado        text,                    -- aprovado | reprovado (vazio = não inspecionado)
  obs              text,
  inspecionado_por text,
  inspecionado_em  timestamptz,
  item_pai         bigint references public.sgq_po_itens(id) on delete set null,   -- parte reprovada de uma reprovação parcial
  registro_id      bigint
);
create index if not exists sgq_po_itens_po_idx on public.sgq_po_itens(po_id);

create table if not exists public.sgq_registros (
  id                bigint generated always as identity primary key,
  tipo              text not null,          -- avaria | rnc | ocorrencia
  numero            int not null,
  data              date not null default current_date,
  origem            text,
  classificacao     text,
  po_id             bigint references public.sgq_pos(id) on delete set null,
  po_item_id        bigint references public.sgq_po_itens(id) on delete set null,
  po                text,
  sku               text,
  descricao         text,
  fabricante        text,
  lote              text,
  validade          date,
  quantidade        numeric,
  local             text,
  problema          text,
  causa             text,
  acao_imediata     text,
  acao_corretiva    text,
  prazo             date,
  responsavel       text,
  status            text not null default 'Aberto',
  destinacao        text,                   -- Retrabalho | Descarte | Devolução ao fornecedor | Liberado no estado
  destinacao_obs    text,
  resultado         text,                   -- Recuperado | Perda | Devolvido ao fornecedor | Liberado no estado...
  qtd_recuperada    numeric,
  qtd_perda         numeric,
  data_encerramento date,
  criado_por        text,
  criado_em         timestamptz not null default now()
);
alter table public.sgq_registros drop constraint if exists sgq_registros_tipo_check;
alter table public.sgq_registros add constraint sgq_registros_tipo_check check (tipo in ('avaria','rnc','ocorrencia'));
alter table public.sgq_registros drop constraint if exists sgq_registros_destinacao_final;
alter table public.sgq_registros add constraint sgq_registros_destinacao_final
  check (status not in ('Liberado','Encerrado') or destinacao is not null);   -- regra crítica
create unique index if not exists sgq_registros_num_idx on public.sgq_registros(tipo, numero);
alter table public.sgq_po_itens drop constraint if exists sgq_po_itens_registro_fk;
alter table public.sgq_po_itens add constraint sgq_po_itens_registro_fk foreign key (registro_id) references public.sgq_registros(id) on delete set null;

create table if not exists public.sgq_retrabalhos (
  id                 bigint generated always as identity primary key,
  numero             int not null,
  registro_id        bigint not null references public.sgq_registros(id) on delete restrict,
  sku                text, descricao text, lote text,
  quantidade         numeric,
  atividade          text,
  executor           text,
  local              text,
  status             text not null default 'Aguardando',   -- Aguardando | Em execução | Concluído
  data_inicio        date,
  data_fim           date,
  horas              numeric,
  qtd_recuperada     numeric,
  qtd_perda          numeric,
  obs                text,
  recuperacao_status text,                  -- Aguardando liberação | Liberado | Liberado parcial | Reprovado | Não se aplica
  qtd_liberada       numeric,
  liberado_por       text,
  liberado_em        timestamptz,
  obs_liberacao      text,
  criado_por         text,
  criado_em          timestamptz not null default now()
);
create unique index if not exists sgq_retrabalhos_num_idx on public.sgq_retrabalhos(numero);

create table if not exists public.sgq_descartes (
  id            bigint generated always as identity primary key,
  numero        int not null,
  registro_id   bigint not null references public.sgq_registros(id) on delete restrict,
  retrabalho_id bigint references public.sgq_retrabalhos(id) on delete set null,
  sku           text, descricao text, lote text,
  quantidade    numeric,
  motivo        text,
  status        text not null default 'Aguardando descarte',   -- Aguardando descarte | Descartado
  data_descarte date,
  metodo        text,
  empresa       text,
  documento     text,                       -- MTR / CDF
  custo         numeric,
  obs           text,
  criado_por    text,
  criado_em     timestamptz not null default now()
);
create unique index if not exists sgq_descartes_num_idx on public.sgq_descartes(numero);

create table if not exists public.sgq_historico (
  id          bigint generated always as identity primary key,
  entidade    text not null,                -- po | registro | retrabalho | descarte
  entidade_id bigint not null,
  acao        text,
  observacao  text,
  usuario     text,
  em          timestamptz not null default now()
);
create index if not exists sgq_historico_idx on public.sgq_historico(entidade, entidade_id);

create table if not exists public.sgq_arquivos (
  id          bigint generated always as identity primary key,
  entidade    text not null,
  entidade_id bigint not null,
  nome        text not null,
  caminho     text not null,
  tipo        text,
  tamanho     bigint,
  enviado_por text,
  em          timestamptz not null default now()
);
create index if not exists sgq_arquivos_idx on public.sgq_arquivos(entidade, entidade_id);

-- numeração automática: AV-0001, RNC-0001, OC-0001 (por tipo), RT-0001, DS-0001
create or replace function public.sgq_numero_auto()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(771002);
  if new.numero is null then
    if tg_table_name = 'sgq_registros' then
      select coalesce(max(numero), 0) + 1 into new.numero from public.sgq_registros where tipo = new.tipo;
    elsif tg_table_name = 'sgq_retrabalhos' then
      select coalesce(max(numero), 0) + 1 into new.numero from public.sgq_retrabalhos;
    else
      select coalesce(max(numero), 0) + 1 into new.numero from public.sgq_descartes;
    end if;
  end if;
  return new;
end $$;
drop trigger if exists sgq_registros_numero on public.sgq_registros;
create trigger sgq_registros_numero before insert on public.sgq_registros for each row execute function public.sgq_numero_auto();
drop trigger if exists sgq_retrabalhos_numero on public.sgq_retrabalhos;
create trigger sgq_retrabalhos_numero before insert on public.sgq_retrabalhos for each row execute function public.sgq_numero_auto();
drop trigger if exists sgq_descartes_numero on public.sgq_descartes;
create trigger sgq_descartes_numero before insert on public.sgq_descartes for each row execute function public.sgq_numero_auto();

-- pode editar alguma destas abas?
create or replace function public.sgq_pode_algum(ks text[])
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from unnest(ks) k where public.sgq_pode(k))
$$;
revoke all on function public.sgq_pode_algum(text[]) from public, anon;
grant execute on function public.sgq_pode_algum(text[]) to authenticated;

alter table public.sgq_pos         enable row level security;
alter table public.sgq_po_itens    enable row level security;
alter table public.sgq_registros   enable row level security;
alter table public.sgq_retrabalhos enable row level security;
alter table public.sgq_descartes   enable row level security;
alter table public.sgq_historico   enable row level security;
alter table public.sgq_arquivos    enable row level security;
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies where schemaname = 'public'
           and tablename in ('sgq_pos','sgq_po_itens','sgq_registros','sgq_retrabalhos','sgq_descartes','sgq_historico','sgq_arquivos')
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;
create policy ler on public.sgq_pos         for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_po_itens    for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_registros   for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_retrabalhos for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_descartes   for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_historico   for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_arquivos    for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.sgq_pos for all to authenticated
  using (public.sgq_pode_algum(array['imp.fup','imp.dump','imp.insp'])) with check (public.sgq_pode_algum(array['imp.fup','imp.dump','imp.insp']));
create policy gravar on public.sgq_po_itens for all to authenticated
  using (public.sgq_pode_algum(array['imp.fup','imp.dump','imp.insp'])) with check (public.sgq_pode_algum(array['imp.fup','imp.dump','imp.insp']));
create policy incluir on public.sgq_registros for insert to authenticated
  with check (public.sgq_pode_algum(array['nc.avarias','nc.rnc','nc.ocorrencias','imp.insp','pv.devol']));
create policy alterar on public.sgq_registros for update to authenticated
  using (public.sgq_pode_algum(array['nc.avarias','nc.rnc','nc.ocorrencias','imp.insp','dest.retrabalho','dest.recuperacao','dest.descarte','pv.devol']))
  with check (public.sgq_pode_algum(array['nc.avarias','nc.rnc','nc.ocorrencias','imp.insp','dest.retrabalho','dest.recuperacao','dest.descarte','pv.devol']));
create policy apagar on public.sgq_registros for delete to authenticated using (public.sgq_perfil_atual() = 'admin');
create policy gravar on public.sgq_retrabalhos for all to authenticated
  using (public.sgq_pode_algum(array['nc.avarias','nc.rnc','nc.ocorrencias','dest.retrabalho','dest.recuperacao','imp.insp']))
  with check (public.sgq_pode_algum(array['nc.avarias','nc.rnc','nc.ocorrencias','dest.retrabalho','dest.recuperacao','imp.insp']));
create policy gravar on public.sgq_descartes for all to authenticated
  using (public.sgq_pode_algum(array['nc.avarias','nc.rnc','nc.ocorrencias','dest.retrabalho','dest.recuperacao','dest.descarte','imp.insp']))
  with check (public.sgq_pode_algum(array['nc.avarias','nc.rnc','nc.ocorrencias','dest.retrabalho','dest.recuperacao','dest.descarte','imp.insp']));
create policy incluir on public.sgq_historico for insert to authenticated
  with check (public.sgq_perfil_atual() in ('admin','editor','personalizado'));
create policy gravar on public.sgq_arquivos for all to authenticated
  using (public.sgq_perfil_atual() in ('admin','editor','personalizado')) with check (public.sgq_perfil_atual() in ('admin','editor','personalizado'));

do $$ begin
  begin alter publication supabase_realtime add table public.sgq_registros; exception when others then null; end;
  begin alter publication supabase_realtime add table public.sgq_pos;       exception when others then null; end;
end $$;

-- =====================================================================
-- 9. MÓDULO 02 · CADASTRO MESTRE DE PRODUTOS
-- =====================================================================
alter table public.pv_produtos add column if not exists familia text;
alter table public.pv_produtos add column if not exists unidade text;
alter table public.pv_produtos add column if not exists registro_validade date;
alter table public.pv_produtos add column if not exists classe_risco text;
alter table public.pv_produtos add column if not exists tecnovigilancia boolean;
alter table public.pv_produtos add column if not exists perfurocortante boolean;
alter table public.pv_produtos add column if not exists esteril boolean;
alter table public.pv_produtos add column if not exists gtin_unidade text;
alter table public.pv_produtos add column if not exists gtin_embalagem text;
alter table public.pv_produtos add column if not exists gtin_master text;
alter table public.pv_produtos add column if not exists ncm text;
alter table public.pv_produtos add column if not exists peso_kg numeric;
alter table public.pv_produtos add column if not exists dimensoes text;
alter table public.pv_produtos add column if not exists armazenagem text;
alter table public.pv_produtos add column if not exists vida_util_meses numeric;
alter table public.pv_produtos add column if not exists observacao text;

create table if not exists public.sgq_fabricantes (
  id bigint generated always as identity primary key, nome text not null, pais text, documento text, contato text, email text, telefone text, endereco text,
  criado_em timestamptz not null default now());
create unique index if not exists sgq_fabricantes_nome_idx on public.sgq_fabricantes(upper(nome));
create table if not exists public.sgq_marcas (
  id bigint generated always as identity primary key, nome text not null, fabricante text, criado_em timestamptz not null default now());
create unique index if not exists sgq_marcas_nome_idx on public.sgq_marcas(upper(nome));
create table if not exists public.sgq_familias (
  id bigint generated always as identity primary key, nome text not null, descricao text, criado_em timestamptz not null default now());
create unique index if not exists sgq_familias_nome_idx on public.sgq_familias(upper(nome));

-- Documentos com categoria e validade (produtos e regulatório)
create table if not exists public.sgq_documentos (
  id bigint generated always as identity primary key,
  entidade text not null,              -- produto | certificacao
  entidade_id bigint,                  -- vazio = documento geral
  categoria text, titulo text, numero text, validade date,
  nome text not null, caminho text not null, tipo text, tamanho bigint, enviado_por text,
  em timestamptz not null default now());
create index if not exists sgq_documentos_idx on public.sgq_documentos(entidade, entidade_id);

-- =====================================================================
-- 10. MÓDULO 03 · REGULATÓRIOS
--     Alertas automáticos antes do vencimento: 365 abertura do processo, 180 confirmação de
--     amostras, 120 documentos do fabricante, 90 início do processo, 60 crítico, 30 risco.
-- =====================================================================
create table if not exists public.reg_certificacoes (
  id                  bigint generated always as identity primary key,
  orgao               text not null,          -- UL Solutions | ANVISA | INMETRO | CE Marking | ISO
  tipo                text,
  numero              text not null,
  titulo              text,                   -- escopo
  titular             text,
  fabricante          text,
  produtos            jsonb not null default '[]'::jsonb,   -- códigos dos produtos certificados
  emissao             date,
  validade            date,
  responsavel         text,
  cancelada           boolean not null default false,
  periodicidade_meses numeric,                -- manutenção periódica (ex.: UL follow-up)
  proxima_manutencao  date,
  ultima_manutencao   date,
  renovacao           jsonb not null default '{}'::jsonb,   -- etapas da renovação concluídas
  observacao          text,
  criado_por          text,
  criado_em           timestamptz not null default now()
);
create index if not exists reg_certificacoes_validade_idx on public.reg_certificacoes(validade);

create table if not exists public.reg_amostras (
  id bigint generated always as identity primary key, numero int not null,
  certificacao_id bigint references public.reg_certificacoes(id) on delete set null,
  codigo text, descricao text, lote text, quantidade numeric, finalidade text, laboratorio text,
  status text not null default 'Solicitada ao fabricante',
  solicitada_em date, recebida_em date, enviada_em date, lab_recebida_em date, rastreio text, obs text,
  criado_por text, criado_em timestamptz not null default now());
create unique index if not exists reg_amostras_num_idx on public.reg_amostras(numero);

create table if not exists public.reg_ensaios (
  id bigint generated always as identity primary key, numero int not null,
  certificacao_id bigint references public.reg_certificacoes(id) on delete set null,
  amostra_id bigint references public.reg_amostras(id) on delete set null,
  codigo text, descricao text, laboratorio text, norma text, tipo_ensaio text,
  inicio date, previsao date, resultado text not null default 'Em andamento', data_resultado date, relatorio text, custo numeric, obs text,
  criado_por text, criado_em timestamptz not null default now());
create unique index if not exists reg_ensaios_num_idx on public.reg_ensaios(numero);

create or replace function public.reg_numero_auto()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(771003);
  if new.numero is null then
    if tg_table_name = 'reg_amostras' then select coalesce(max(numero), 0) + 1 into new.numero from public.reg_amostras;
    else select coalesce(max(numero), 0) + 1 into new.numero from public.reg_ensaios; end if;
  end if;
  return new;
end $$;
drop trigger if exists reg_amostras_numero on public.reg_amostras;
create trigger reg_amostras_numero before insert on public.reg_amostras for each row execute function public.reg_numero_auto();
drop trigger if exists reg_ensaios_numero on public.reg_ensaios;
create trigger reg_ensaios_numero before insert on public.reg_ensaios for each row execute function public.reg_numero_auto();

alter table public.sgq_fabricantes   enable row level security;
alter table public.sgq_marcas        enable row level security;
alter table public.sgq_familias      enable row level security;
alter table public.sgq_documentos    enable row level security;
alter table public.reg_certificacoes enable row level security;
alter table public.reg_amostras      enable row level security;
alter table public.reg_ensaios       enable row level security;
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies where schemaname = 'public'
           and tablename in ('sgq_fabricantes','sgq_marcas','sgq_familias','sgq_documentos','reg_certificacoes','reg_amostras','reg_ensaios')
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;
create policy ler on public.sgq_fabricantes   for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_marcas        for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_familias      for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_documentos    for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.reg_certificacoes for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.reg_amostras      for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.reg_ensaios       for select to authenticated using (public.sgq_perfil_atual() is not null);
-- fabricantes, marcas e famílias novos também entram quando alguém cadastra um produto ou certificação
create policy gravar on public.sgq_fabricantes for all to authenticated
  using (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos','reg.cert'])) with check (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos','reg.cert']));
create policy gravar on public.sgq_marcas for all to authenticated
  using (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos'])) with check (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos']));
create policy gravar on public.sgq_familias for all to authenticated
  using (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos'])) with check (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos']));
create policy gravar on public.sgq_documentos for all to authenticated
  using (public.sgq_pode_algum(array['cad.docs','cad.produtos','reg.docs','reg.cert'])) with check (public.sgq_pode_algum(array['cad.docs','cad.produtos','reg.docs','reg.cert']));
create policy gravar on public.reg_certificacoes for all to authenticated
  using (public.sgq_pode('reg.cert')) with check (public.sgq_pode('reg.cert'));
create policy gravar on public.reg_amostras for all to authenticated
  using (public.sgq_pode_algum(array['reg.amostras','reg.cert'])) with check (public.sgq_pode_algum(array['reg.amostras','reg.cert']));
create policy gravar on public.reg_ensaios for all to authenticated
  using (public.sgq_pode_algum(array['reg.ensaios','reg.cert'])) with check (public.sgq_pode_algum(array['reg.ensaios','reg.cert']));
-- produtos: a validade do registro ANVISA também pode ser atualizada pela aba Registros ANVISA
drop policy if exists gravar on public.pv_produtos;
create policy gravar on public.pv_produtos for all to authenticated
  using (public.sgq_pode_algum(array['cad.produtos','cad.anvisa'])) with check (public.sgq_pode_algum(array['cad.produtos','cad.anvisa']));

-- =====================================================================
-- 11. MÓDULO 04 · ESFIGMOMANÔMETROS E AFERIÇÕES INMETRO (redesenhado)
--     A GRU é a entidade principal: cada GRU tem itens (SKU, lote e quantidade).
--     Por item: Desmontagem › Aferição (aprovados / reprovados). Sem controle de selo.
--     Status da GRU: Aguardando Desmontagem › Em Desmontagem › Em Aferição ›
--     Parcialmente Finalizada › Finalizada (sozinho, quando o último item é aferido).
-- =====================================================================
create table if not exists public.esf_grus (
  id bigint generated always as identity primary key, numero text, data_gru date not null default current_date,
  status text not null default 'Aguardando Desmontagem', data_finalizacao date,
  pagamento_status text not null default 'A emitir',      -- A emitir | Emitida | Paga
  valor_pago numeric, vencimento date, pagamento date, obs text, criado_por text, criado_em timestamptz not null default now());
-- quem já rodou a versão anterior (GRU por período): a tabela é adaptada, nada é apagado
alter table public.esf_grus add column if not exists data_gru date;
alter table public.esf_grus add column if not exists data_finalizacao date;
alter table public.esf_grus add column if not exists pagamento_status text;
do $$ begin
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'esf_grus' and column_name = 'inicio') then
    alter table public.esf_grus alter column inicio drop not null;
    update public.esf_grus set data_gru = coalesce(inicio, current_date),
      pagamento_status = case status when 'Paga' then 'Paga' when 'Emitida' then 'Emitida' else 'A emitir' end,
      data_finalizacao = case when status in ('Paga','Emitida') then coalesce(fim, inicio) end,
      status = case when status in ('Paga','Emitida') then 'Finalizada' else 'Aguardando Desmontagem' end
    where data_gru is null;
  end if;
end $$;
update public.esf_grus set data_gru = current_date where data_gru is null;
update public.esf_grus set pagamento_status = 'A emitir' where pagamento_status is null;
update public.esf_grus set status = 'Aguardando Desmontagem'
  where status not in ('Aguardando Desmontagem','Em Desmontagem','Em Aferição','Parcialmente Finalizada','Finalizada');
alter table public.esf_grus alter column data_gru set default current_date;
alter table public.esf_grus alter column data_gru set not null;
alter table public.esf_grus alter column status set default 'Aguardando Desmontagem';
alter table public.esf_grus alter column pagamento_status set default 'A emitir';
drop index if exists public.esf_grus_uma_aberta;
alter table public.esf_grus drop constraint if exists esf_grus_status_check;
alter table public.esf_grus add constraint esf_grus_status_check
  check (status in ('Aguardando Desmontagem','Em Desmontagem','Em Aferição','Em Montagem','Parcialmente Finalizada','Finalizada'));
do $$ begin
  create unique index if not exists esf_grus_numero_idx on public.esf_grus(upper(numero)) where numero is not null;
exception when others then raise notice 'Há GRUs com número repetido: o número único não foi ativado.';
end $$;

create table if not exists public.esf_itens (
  id bigint generated always as identity primary key, gru_id bigint not null references public.esf_grus(id) on delete cascade,
  sku text, descricao text, fabricante text, lote text not null, quantidade numeric not null check (quantidade > 0), obs text,
  criado_em timestamptz not null default now());
create index if not exists esf_itens_gru_idx on public.esf_itens(gru_id);

create table if not exists public.esf_movs (
  id bigint generated always as identity primary key,
  item_id bigint references public.esf_itens(id) on delete restrict,
  gru_id bigint references public.esf_grus(id) on delete restrict,
  tipo text not null,                       -- desmontagem | afericao
  data date not null default current_date, quantidade numeric not null check (quantidade > 0),
  aprovados numeric, reprovados numeric, motivo_reprovacao text, campanha text,   -- aferição (campanha = semana de aferição)
  responsavel text, horas numeric, registro_id bigint references public.sgq_registros(id) on delete set null, obs text,
  criado_por text, criado_em timestamptz not null default now());
alter table public.esf_movs add column if not exists item_id bigint references public.esf_itens(id) on delete restrict;
alter table public.esf_movs add column if not exists gru_id bigint references public.esf_grus(id) on delete restrict;
do $$ begin
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'esf_movs' and column_name = 'lote_id') then
    alter table public.esf_movs alter column lote_id drop not null;   -- movimentações antigas (modelo por lote) ficam guardadas
  end if;
end $$;
alter table public.esf_movs drop constraint if exists esf_movs_tipo_check;
alter table public.esf_movs add constraint esf_movs_tipo_check check (tipo in ('desmontagem','afericao','montagem')) not valid;
alter table public.esf_movs drop constraint if exists esf_movs_afericao_check;
alter table public.esf_movs add constraint esf_movs_afericao_check check (tipo <> 'afericao' or coalesce(aprovados,0) + coalesce(reprovados,0) = quantidade);
create index if not exists esf_movs_item_idx on public.esf_movs(item_id);
create index if not exists esf_movs_gru_idx on public.esf_movs(gru_id);

create table if not exists public.esf_gru_faixas (
  id bigint generated always as identity primary key, de numeric not null default 0, ate numeric, valor_fixo numeric not null default 0, valor_unitario numeric not null default 0);
create table if not exists public.esf_horas (
  id bigint generated always as identity primary key, data date not null default current_date, pessoa text, atividade text,
  gru_id bigint references public.esf_grus(id) on delete set null, item_id bigint references public.esf_itens(id) on delete set null,
  mov_id bigint references public.esf_movs(id) on delete cascade,
  horas numeric not null, obs text, criado_por text, criado_em timestamptz not null default now());
alter table public.esf_horas add column if not exists gru_id bigint references public.esf_grus(id) on delete set null;
alter table public.esf_horas add column if not exists item_id bigint references public.esf_itens(id) on delete set null;

-- saldo: não deixa desmontar mais do que o item tem, nem aferir mais do que foi desmontado
create or replace function public.esf_validar_mov()
returns trigger language plpgsql security definer set search_path = public as $$
declare q numeric; g bigint; desm numeric; afer numeric;
begin
  if new.item_id is null then return new; end if;
  select quantidade, gru_id into q, g from public.esf_itens where id = new.item_id;
  if q is null then raise exception 'Item da GRU não encontrado.'; end if;
  new.gru_id := g;
  select coalesce(sum(quantidade) filter (where tipo = 'desmontagem'), 0), coalesce(sum(quantidade) filter (where tipo = 'afericao'), 0)
    into desm, afer from public.esf_movs where item_id = new.item_id and id is distinct from new.id;
  if new.tipo = 'desmontagem' and desm + new.quantidade > q then
    raise exception 'Desmontagem acima da quantidade do item: saldo de % un.', q - desm; end if;
  if new.tipo = 'afericao' and afer + new.quantidade > desm then
    raise exception 'Aferição acima do que já foi desmontado: saldo de % un.', desm - afer; end if;
  return new;
end $$;
drop trigger if exists esf_movs_validar on public.esf_movs;
create trigger esf_movs_validar before insert or update on public.esf_movs for each row execute function public.esf_validar_mov();

create or replace function public.esf_validar_item()
returns trigger language plpgsql security definer set search_path = public as $$
declare desm numeric;
begin
  select coalesce(sum(quantidade), 0) into desm from public.esf_movs where item_id = new.id and tipo = 'desmontagem';
  if new.quantidade < desm then raise exception 'O lote % já tem % un. desmontadas.', new.lote, desm; end if;
  return new;
end $$;
drop trigger if exists esf_itens_validar on public.esf_itens;
create trigger esf_itens_validar before update on public.esf_itens for each row execute function public.esf_validar_item();

-- status da GRU calculado pelos itens; fecha sozinha quando o último item é aferido
create or replace function public.esf_status_gru(p_gru bigint)
returns text language plpgsql security definer set search_path = public as $$
declare g record; n_itens int; n_fin int; t_desm numeric; t_afer numeric; st text;
begin
  select * into g from public.esf_grus where id = p_gru;
  if not found then return null; end if;
  select count(*), count(*) filter (where afer >= quantidade), coalesce(sum(desm), 0), coalesce(sum(afer), 0)
    into n_itens, n_fin, t_desm, t_afer
  from (select i.quantidade,
          coalesce((select sum(m.quantidade) from public.esf_movs m where m.item_id = i.id and m.tipo = 'desmontagem'), 0) desm,
          coalesce((select sum(m.quantidade) from public.esf_movs m where m.item_id = i.id and m.tipo = 'afericao'), 0) afer
        from public.esf_itens i where i.gru_id = p_gru) x;
  st := case when n_itens = 0 then case when g.data_finalizacao is not null then 'Finalizada' else 'Aguardando Desmontagem' end
             when n_fin = n_itens then 'Finalizada'
             when n_fin > 0 then 'Parcialmente Finalizada'
             when t_afer > 0 then 'Em Aferição'
             when t_desm > 0 then 'Em Desmontagem'
             else 'Aguardando Desmontagem' end;
  if st is distinct from g.status then
    update public.esf_grus set status = st,
      data_finalizacao = case when st = 'Finalizada' then coalesce(g.data_finalizacao,
        (select max(m.data) from public.esf_movs m join public.esf_itens i on i.id = m.item_id where i.gru_id = p_gru and m.tipo = 'afericao'), current_date) end
    where id = p_gru;
    insert into public.sgq_historico (entidade, entidade_id, acao, usuario)
    values ('esf_gru', p_gru, case when st = 'Finalizada' then 'GRU ' || coalesce(g.numero, '') || ' finalizada automaticamente (último item aferido)' else 'Status: ' || st end, 'Sistema');
  end if;
  return st;
end $$;
create or replace function public.esf_status_gatilho()
returns trigger language plpgsql security definer set search_path = public as $$
declare g bigint;
begin
  if tg_table_name = 'esf_itens' then
    if tg_op <> 'INSERT' then perform public.esf_status_gru(old.gru_id); end if;
    if tg_op <> 'DELETE' then perform public.esf_status_gru(new.gru_id); end if;
  else
    if tg_op <> 'DELETE' then
      if new.item_id is not null then perform public.esf_status_gru((select gru_id from public.esf_itens where id = new.item_id)); end if;
    end if;
    if tg_op <> 'INSERT' then
      if old.item_id is not null then
        select gru_id into g from public.esf_itens where id = old.item_id;
        if g is not null then perform public.esf_status_gru(g); end if;
      end if;
    end if;
  end if;
  return null;
end $$;
drop trigger if exists esf_movs_status on public.esf_movs;
create trigger esf_movs_status after insert or update or delete on public.esf_movs for each row execute function public.esf_status_gatilho();
drop trigger if exists esf_itens_status on public.esf_itens;
create trigger esf_itens_status after insert or update or delete on public.esf_itens for each row execute function public.esf_status_gatilho();

alter table public.esf_grus       enable row level security;
alter table public.esf_itens      enable row level security;
alter table public.esf_movs       enable row level security;
alter table public.esf_gru_faixas enable row level security;
alter table public.esf_horas      enable row level security;
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies where schemaname = 'public' and tablename like 'esf\_%'
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;
create policy ler on public.esf_grus       for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.esf_itens      for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.esf_movs       for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.esf_gru_faixas for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.esf_horas      for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.esf_grus  for all to authenticated using (public.sgq_pode('esf.gru')) with check (public.sgq_pode('esf.gru'));
create policy gravar on public.esf_itens for all to authenticated using (public.sgq_pode('esf.gru')) with check (public.sgq_pode('esf.gru'));
create policy gravar on public.esf_movs for all to authenticated
  using (public.sgq_pode_algum(array['esf.desm','esf.af'])) with check (public.sgq_pode_algum(array['esf.desm','esf.af']));
create policy gravar on public.esf_gru_faixas for all to authenticated using (public.sgq_pode('esf.gru')) with check (public.sgq_pode('esf.gru'));
create policy gravar on public.esf_horas for all to authenticated
  using (public.sgq_pode_algum(array['esf.horas','esf.desm','esf.af'])) with check (public.sgq_pode_algum(array['esf.horas','esf.desm','esf.af']));
-- a RNC dos reprovados na aferição pode ser aberta por quem lança a aferição
drop policy if exists incluir on public.sgq_registros;
create policy incluir on public.sgq_registros for insert to authenticated
  with check (public.sgq_pode_algum(array['nc.avarias','nc.rnc','nc.ocorrencias','imp.insp','esf.af']));

-- =====================================================================
-- 12. MÓDULO 05 · AVALIAÇÃO DE FORNECEDORES
--     O fornecedor é o mesmo cadastro de fabricantes (sgq_fabricantes).
-- =====================================================================
alter table public.sgq_fabricantes add column if not exists tipo text;
alter table public.sgq_fabricantes add column if not exists categoria text;
alter table public.sgq_fabricantes add column if not exists homologacao text default 'Homologado';
alter table public.sgq_fabricantes add column if not exists data_homologacao date;
alter table public.sgq_fabricantes add column if not exists criticidade text;
alter table public.sgq_fabricantes add column if not exists proxima_reavaliacao date;
alter table public.sgq_fabricantes add column if not exists obs text;

create table if not exists public.forn_parametros (id int primary key default 1, valores jsonb not null default '{}'::jsonb, atualizado_por text, atualizado_em timestamptz not null default now());
create table if not exists public.forn_avaliacoes (
  id bigint generated always as identity primary key, fornecedor_id bigint not null references public.sgq_fabricantes(id) on delete cascade,
  ano text not null, periodo text not null, inicio date, fim date,
  notas jsonb not null default '{}'::jsonb, bases jsonb not null default '{}'::jsonb, pesos jsonb not null default '{}'::jsonb,
  indice numeric, classificacao text, avaliador text, obs text, criado_em timestamptz not null default now());
create unique index if not exists forn_avaliacoes_per_idx on public.forn_avaliacoes(fornecedor_id, ano, periodo);
alter table public.forn_parametros enable row level security;
alter table public.forn_avaliacoes enable row level security;
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies where schemaname = 'public' and tablename like 'forn\_%'
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;
create policy ler on public.forn_parametros for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.forn_avaliacoes for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.forn_parametros for all to authenticated using (public.sgq_pode('forn.aval')) with check (public.sgq_pode('forn.aval'));
create policy gravar on public.forn_avaliacoes for all to authenticated using (public.sgq_pode('forn.aval')) with check (public.sgq_pode('forn.aval'));
drop policy if exists gravar on public.sgq_fabricantes;
create policy gravar on public.sgq_fabricantes for all to authenticated
  using (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos','reg.cert','forn.cad'])) with check (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos','reg.cert','forn.cad']));

-- =====================================================================
-- 13. CAPA CORPORATIVO E AUDITORIAS (internas, de fornecedores e de certificações)
--     Origem › Causa raiz › Plano de ação › Execução › Eficácia › Encerramento.
--     NC maior e NC menor de auditoria abrem CAPA automaticamente.
-- =====================================================================
create table if not exists public.capa (
  id bigint generated always as identity primary key, numero int not null,
  titulo text, origem text not null default 'Outra', origem_tipo text, origem_id bigint, origem_ref text,
  problema text, contencao text, area text, fornecedor_id bigint references public.sgq_fabricantes(id) on delete set null,
  responsavel text, prazo date, status text not null default 'Análise de causa',
  metodo_causa text, causa_raiz text, observacao_reabertura text,
  eficacia_prazo date, eficacia_resultado text, eficacia_data date, eficacia_evidencia text, eficacia_por text,
  data_encerramento date, cancelada boolean not null default false, legado_id text,
  criado_por text, criado_em timestamptz not null default now());
create unique index if not exists capa_num_idx on public.capa(numero);
create index if not exists capa_origem_idx on public.capa(origem_tipo, origem_id);
alter table public.capa drop constraint if exists capa_encerramento_check;
alter table public.capa add constraint capa_encerramento_check   -- só encerra depois da eficácia comprovada
  check (data_encerramento is null or cancelada or coalesce(eficacia_resultado, '') = 'Eficaz') not valid;
create table if not exists public.capa_acoes (
  id bigint generated always as identity primary key, capa_id bigint not null references public.capa(id) on delete cascade,
  descricao text not null, tipo text, responsavel text, prazo date, status text not null default 'Pendente',
  evidencia text, concluida_em date, criado_em timestamptz not null default now());
create index if not exists capa_acoes_capa_idx on public.capa_acoes(capa_id);
alter table public.capa_acoes drop constraint if exists capa_acoes_evidencia_check;
alter table public.capa_acoes add constraint capa_acoes_evidencia_check check (status <> 'Concluída' or coalesce(evidencia, '') <> '') not valid;

create table if not exists public.auditorias (
  id bigint generated always as identity primary key, numero int not null,
  tipo text not null default 'Interna',            -- Interna | Fornecedor | Certificação
  fornecedor_id bigint references public.sgq_fabricantes(id) on delete set null,
  certificacao_id bigint references public.reg_certificacoes(id) on delete set null,
  area_processo text, norma text, escopo text, status text not null default 'Planejada',   -- Planejada | Realizada | Cancelada
  data_prevista date, data_realizada date, auditor text, equipe text, nota numeric, resultado text, custo numeric, conclusao text,
  achados jsonb not null default '[]'::jsonb,       -- [{tipo, requisito, descricao, capa_id}]
  legado_id text, criado_por text, criado_em timestamptz not null default now());
create unique index if not exists auditorias_num_idx on public.auditorias(numero);

-- numeração automática simples: CAPA-0001, AUD-0001, MUD-0001, RSK-0001
create or replace function public.sgq_numero_simples()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(hashtext('sgq_numero_' || tg_table_name));
  if new.numero is null then execute format('select coalesce(max(numero), 0) + 1 from public.%I', tg_table_name) into new.numero; end if;
  return new;
end $$;
drop trigger if exists capa_numero on public.capa;
create trigger capa_numero before insert on public.capa for each row execute function public.sgq_numero_simples();
drop trigger if exists auditorias_numero on public.auditorias;
create trigger auditorias_numero before insert on public.auditorias for each row execute function public.sgq_numero_simples();

-- as auditorias e os planos de ação do Módulo 05 (versão anterior) passam para as tabelas corporativas
do $$ begin
  if exists (select 1 from information_schema.tables where table_schema = 'public' and table_name = 'forn_auditorias') then
    insert into public.auditorias (tipo, fornecedor_id, status, data_prevista, data_realizada, auditor, nota, resultado, escopo, conclusao, legado_id, criado_por, criado_em)
    select 'Fornecedor', fa.fornecedor_id, coalesce(fa.status, 'Planejada'), fa.data_prevista, fa.data_realizada, fa.auditor, fa.nota, fa.resultado, fa.escopo, fa.constatacoes,
           'forn_auditorias:' || fa.id, fa.criado_por, fa.criado_em
    from public.forn_auditorias fa
    where not exists (select 1 from public.auditorias a where a.legado_id = 'forn_auditorias:' || fa.id);
  end if;
  if exists (select 1 from information_schema.tables where table_schema = 'public' and table_name = 'forn_acoes') then
    insert into public.capa (titulo, origem, origem_ref, problema, fornecedor_id, responsavel, prazo, metodo_causa, causa_raiz,
                             eficacia_resultado, eficacia_data, eficacia_evidencia, data_encerramento, status, legado_id, criado_por, criado_em)
    select left(coalesce(fa.problema, 'Plano de ação'), 90),
           case when fa.origem ilike 'auditoria%' then 'Auditoria de fornecedor' when fa.origem ilike '%avalia%' then 'Avaliação de fornecedor'
                when fa.origem in ('RNC','Avaria','Ocorrência','Reclamação') then fa.origem else 'Outra' end,
           fa.origem_ref, fa.problema, fa.fornecedor_id, fa.responsavel, fa.prazo,
           case when fa.causa is not null then 'Outro' end, fa.causa,
           case when fa.status = 'Eficaz' then 'Eficaz' end, case when fa.status = 'Eficaz' then coalesce(fa.data_conclusao, current_date) end,
           case when fa.status = 'Eficaz' then coalesce(fa.verificacao, 'Migrado do Módulo 05') end,
           case when fa.status = 'Eficaz' then coalesce(fa.data_conclusao, current_date) end,
           case when fa.status = 'Eficaz' then 'Encerrada' when fa.causa is null then 'Análise de causa' else 'Em execução' end, 'forn_acoes:' || fa.id, fa.criado_por, fa.criado_em
    from public.forn_acoes fa
    where not exists (select 1 from public.capa c where c.legado_id = 'forn_acoes:' || fa.id);
    insert into public.capa_acoes (capa_id, descricao, tipo, responsavel, prazo, status, evidencia, concluida_em)
    select c.id, coalesce(fa.acao, fa.problema, 'Ação'), coalesce(fa.tipo_acao, 'Corretiva'), fa.responsavel, fa.prazo,
           case when fa.status in ('Concluída','Eficaz','Ineficaz') then 'Concluída' when fa.status = 'Em andamento' then 'Em andamento' else 'Pendente' end,
           case when fa.status in ('Concluída','Eficaz','Ineficaz') then coalesce(fa.verificacao, 'Migrado do Módulo 05') end, fa.data_conclusao
    from public.forn_acoes fa join public.capa c on c.legado_id = 'forn_acoes:' || fa.id
    where not exists (select 1 from public.capa_acoes x where x.capa_id = c.id);
  end if;
end $$;

alter table public.capa       enable row level security;
alter table public.capa_acoes enable row level security;
alter table public.auditorias enable row level security;
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies where schemaname = 'public' and tablename in ('capa','capa_acoes','auditorias')
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;
create policy ler on public.capa       for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.capa_acoes for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.auditorias for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.capa for all to authenticated   -- quem audita e quem avalia fornecedor também abre CAPA
  using (public.sgq_pode_algum(array['capa','auditorias','forn.aval'])) with check (public.sgq_pode_algum(array['capa','auditorias','forn.aval']));
create policy gravar on public.capa_acoes for all to authenticated using (public.sgq_pode('capa')) with check (public.sgq_pode('capa'));
create policy gravar on public.auditorias for all to authenticated using (public.sgq_pode('auditorias')) with check (public.sgq_pode('auditorias'));
drop policy if exists gravar on public.sgq_documentos;
create policy gravar on public.sgq_documentos for all to authenticated
  using (public.sgq_pode_algum(array['cad.docs','cad.produtos','reg.docs','reg.cert','auditorias']))
  with check (public.sgq_pode_algum(array['cad.docs','cad.produtos','reg.docs','reg.cert','auditorias']));
-- fabricantes e fornecedores: um cadastro só, editado pela tela Fabricantes e fornecedores
drop policy if exists gravar on public.sgq_fabricantes;
create policy gravar on public.sgq_fabricantes for all to authenticated
  using (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos','reg.cert','forn.cad'])) with check (public.sgq_pode_algum(array['cad.fabricantes','cad.produtos','reg.cert','forn.cad']));

-- validade do registro ANVISA num lugar só: a certificação ANVISA manda e os produtos com o mesmo nº acompanham
create or replace function public.reg_sincronizar_anvisa()
returns trigger language plpgsql security definer set search_path = public as $$
declare dig text := regexp_replace(coalesce(new.numero, ''), '\D', '', 'g');
begin
  if new.orgao is distinct from 'ANVISA' or coalesce(new.cancelada, false) or new.validade is null or dig = '' then return new; end if;
  with alterados as (
    update public.pv_produtos p set registro_validade = new.validade
    where regexp_replace(coalesce(p.registro_anvisa, ''), '\D', '', 'g') = dig and p.registro_validade is distinct from new.validade
    returning p.id)
  insert into public.sgq_historico (entidade, entidade_id, acao, observacao, usuario)
  select 'produto', a.id, 'Validade do registro ANVISA ' || new.numero || ' atualizada pela certificação', to_char(new.validade, 'DD/MM/YYYY'), 'Sistema' from alterados a;
  return new;
end $$;
drop trigger if exists reg_sincronizar_anvisa on public.reg_certificacoes;
create trigger reg_sincronizar_anvisa after insert or update on public.reg_certificacoes for each row execute function public.reg_sincronizar_anvisa();
-- alinha o que já existe: produto com registro ANVISA que tem certificação cadastrada passa a ter a validade da certificação
with alterados as (
  update public.pv_produtos p set registro_validade = c.validade
  from public.reg_certificacoes c
  where c.orgao = 'ANVISA' and not coalesce(c.cancelada, false) and c.validade is not null
    and regexp_replace(coalesce(c.numero, ''), '\D', '', 'g') <> ''
    and regexp_replace(coalesce(p.registro_anvisa, ''), '\D', '', 'g') = regexp_replace(c.numero, '\D', '', 'g')
    and p.registro_validade is distinct from c.validade
  returning p.id, c.numero, c.validade)
insert into public.sgq_historico (entidade, entidade_id, acao, observacao, usuario)
select 'produto', id, 'Validade do registro ANVISA ' || numero || ' alinhada com a certificação', to_char(validade, 'DD/MM/YYYY'), 'Sistema' from alterados;

-- =====================================================================
-- 14. GESTÃO DOCUMENTAL, TREINAMENTOS, GESTÃO DE MUDANÇAS E GESTÃO DE RISCOS
-- =====================================================================
create table if not exists public.dc_documentos (
  id bigint generated always as identity primary key, codigo text not null, titulo text not null,
  tipo text not null default 'POP',               -- POP | IT | Formulário | Manual | Política | Procedimento | Plano
  area text, elaborador text, revisor text, aprovador text, periodicidade_meses int,
  requer_treinamento boolean not null default false, funcoes_treinamento jsonb not null default '[]'::jsonb,
  status text not null default 'Rascunho',         -- Rascunho | Em aprovação | Vigente | Obsoleto
  revisao_vigente int, data_vigencia date, proxima_revisao date, criado_por text, criado_em timestamptz not null default now());
create unique index if not exists dc_documentos_cod_idx on public.dc_documentos(upper(codigo));
create table if not exists public.dc_revisoes (
  id bigint generated always as identity primary key, documento_id bigint not null references public.dc_documentos(id) on delete cascade,
  revisao int not null, descricao_alteracao text, status text not null default 'Rascunho',   -- Rascunho | Em aprovação | Aprovada | Obsoleta
  arquivo_nome text, arquivo_caminho text, elaborado_por text, enviado_em timestamptz,
  aprovado_por text, aprovado_em timestamptz, parecer text, criado_em timestamptz not null default now());
create unique index if not exists dc_revisoes_rev_idx on public.dc_revisoes(documento_id, revisao);

create table if not exists public.trn_colaboradores (
  id bigint generated always as identity primary key, nome text not null, funcao text, area text, admissao date,
  ativo boolean not null default true, criado_em timestamptz not null default now());
create table if not exists public.trn_cursos (
  id bigint generated always as identity primary key, codigo text, nome text not null, tipo text, carga_horaria numeric,
  validade_meses int,                               -- vazio = não vence
  doc_id bigint references public.dc_documentos(id) on delete set null, doc_revisao int,
  funcoes jsonb not null default '[]'::jsonb,       -- funções para as quais é obrigatório ("*" = todas)
  ativo boolean not null default true, criado_em timestamptz not null default now());
create table if not exists public.trn_registros (
  id bigint generated always as identity primary key,
  colaborador_id bigint not null references public.trn_colaboradores(id) on delete cascade,
  curso_id bigint not null references public.trn_cursos(id) on delete cascade,
  data date not null default current_date, instrutor text, carga_horaria numeric, resultado text default 'Aprovado', nota numeric,
  validade date, revisao_doc int, criado_por text, criado_em timestamptz not null default now());
create index if not exists trn_registros_idx on public.trn_registros(colaborador_id, curso_id);

create table if not exists public.mud_mudancas (
  id bigint generated always as identity primary key, numero int not null, titulo text not null, tipo text,
  solicitante text, area text, data_solicitacao date not null default current_date, descricao text, justificativa text,
  produtos jsonb not null default '[]'::jsonb, documentos jsonb not null default '[]'::jsonb,
  fornecedor_id bigint references public.sgq_fabricantes(id) on delete set null,
  status text not null default 'Solicitada',
  imp_reg_avaliado boolean not null default false, imp_reg_notificacao text, imp_reg_orgao text, imp_reg_descricao text,
  imp_qual_nivel text, imp_validacao boolean, imp_treinamento boolean, imp_qual_descricao text, avaliado_por text,
  decisao text, parecer text, aprovado_por text, aprovado_em timestamptz, plano_implantacao text, data_prevista date,
  data_implantacao date, verificacao text, encerrada_em date, criado_por text, criado_em timestamptz not null default now());
create unique index if not exists mud_mudancas_num_idx on public.mud_mudancas(numero);
alter table public.mud_mudancas drop constraint if exists mud_impacto_antes_check;
alter table public.mud_mudancas add constraint mud_impacto_antes_check   -- impacto regulatório e da qualidade avaliados antes de aprovar e implantar
  check (status not in ('Aguardando aprovação','Aprovada','Em implantação','Implantada','Encerrada')
         or (imp_reg_avaliado and coalesce(imp_reg_descricao, '') <> '' and imp_qual_nivel is not null and coalesce(imp_qual_descricao, '') <> '')) not valid;
drop trigger if exists mud_mudancas_numero on public.mud_mudancas;
create trigger mud_mudancas_numero before insert on public.mud_mudancas for each row execute function public.sgq_numero_simples();

create table if not exists public.rsk_riscos (
  id bigint generated always as identity primary key, numero int not null, categoria text, processo text, responsavel text,
  modo_falha text not null, efeito text, causa text, controles text,
  s int not null check (s between 1 and 10), o int not null check (o between 1 and 10), d int not null check (d between 1 and 10),
  rpn int, nivel text, acoes text, status text not null default 'Aberto',   -- Aberto | Em tratamento | Controlado | Aceito
  revisao date, s2 int check (s2 between 1 and 10), o2 int check (o2 between 1 and 10), d2 int check (d2 between 1 and 10),
  origem_tipo text, origem_id bigint, criado_por text, criado_em timestamptz not null default now());
create unique index if not exists rsk_riscos_num_idx on public.rsk_riscos(numero);
create or replace function public.rsk_calcular()
returns trigger language plpgsql set search_path = public as $$
begin
  new.rpn := new.s * new.o * new.d;
  new.nivel := case when new.rpn >= 200 then 'Crítico' when new.rpn >= 120 or new.s >= 9 then 'Alto' when new.rpn >= 60 then 'Médio' else 'Baixo' end;
  return new;
end $$;
drop trigger if exists rsk_riscos_numero on public.rsk_riscos;
create trigger rsk_riscos_numero before insert on public.rsk_riscos for each row execute function public.sgq_numero_simples();
drop trigger if exists rsk_riscos_rpn on public.rsk_riscos;
create trigger rsk_riscos_rpn before insert or update on public.rsk_riscos for each row execute function public.rsk_calcular();

alter table public.dc_documentos     enable row level security;
alter table public.dc_revisoes       enable row level security;
alter table public.trn_colaboradores enable row level security;
alter table public.trn_cursos        enable row level security;
alter table public.trn_registros     enable row level security;
alter table public.mud_mudancas      enable row level security;
alter table public.rsk_riscos        enable row level security;
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies where schemaname = 'public'
           and tablename in ('dc_documentos','dc_revisoes','trn_colaboradores','trn_cursos','trn_registros','mud_mudancas','rsk_riscos')
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;
create policy ler on public.dc_documentos     for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.dc_revisoes       for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.trn_colaboradores for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.trn_cursos        for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.trn_registros     for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.mud_mudancas      for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.rsk_riscos        for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.dc_documentos for all to authenticated using (public.sgq_pode('docsq')) with check (public.sgq_pode('docsq'));
create policy gravar on public.dc_revisoes   for all to authenticated using (public.sgq_pode('docsq')) with check (public.sgq_pode('docsq'));
create policy gravar on public.trn_colaboradores for all to authenticated using (public.sgq_pode('treinamentos')) with check (public.sgq_pode('treinamentos'));
create policy gravar on public.trn_cursos for all to authenticated   -- a aprovação de documento atualiza o treinamento ligado a ele
  using (public.sgq_pode_algum(array['treinamentos','docsq'])) with check (public.sgq_pode_algum(array['treinamentos','docsq']));
create policy gravar on public.trn_registros for all to authenticated using (public.sgq_pode('treinamentos')) with check (public.sgq_pode('treinamentos'));
create policy gravar on public.mud_mudancas for all to authenticated using (public.sgq_pode('mudancas')) with check (public.sgq_pode('mudancas'));
create policy gravar on public.rsk_riscos for all to authenticated
  using (public.sgq_pode_algum(array['riscos','mudancas'])) with check (public.sgq_pode_algum(array['riscos','mudancas']));

-- =====================================================================
-- 15. CUSTOS DA QUALIDADE (prevenção, avaliação, falha interna, falha externa)
--     Automáticos: retrabalho, descarte, devoluções e bonificações do pós-venda,
--     inspeção, GRU, ensaios, auditorias e treinamentos. O resto entra por lançamento.
-- =====================================================================
alter table public.pv_reclamacoes add column if not exists acao_valor numeric;      -- valor da reposição / bonificação / crédito / devolução
alter table public.pv_produtos    add column if not exists custo_unitario numeric;  -- custo do material descartado
create table if not exists public.cq_lancamentos (
  id bigint generated always as identity primary key, data date not null default current_date,
  categoria text not null check (categoria in ('Prevenção','Avaliação','Falha interna','Falha externa')),
  tipo text, valor numeric not null check (valor > 0), descricao text, criado_por text, criado_em timestamptz not null default now());
create table if not exists public.cq_parametros (id int primary key default 1, valores jsonb not null default '{}'::jsonb, atualizado_por text, atualizado_em timestamptz not null default now());
insert into public.cq_parametros (id, valores) values (1, '{"custo_hora_qualidade":60,"custo_hora_operacao":40}'::jsonb) on conflict (id) do nothing;
alter table public.cq_lancamentos enable row level security;
alter table public.cq_parametros  enable row level security;
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies where schemaname = 'public' and tablename in ('cq_lancamentos','cq_parametros')
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;
create policy ler on public.cq_lancamentos for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.cq_parametros  for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.cq_lancamentos for all to authenticated using (public.sgq_pode('custos')) with check (public.sgq_pode('custos'));
create policy gravar on public.cq_parametros  for all to authenticated using (public.sgq_pode('custos')) with check (public.sgq_pode('custos'));

-- =====================================================================
-- 16. PARÂMETROS · LISTAS DE SELEÇÃO E CAMPOS ADICIONAIS DE CADA ABA
--     Listas: pv_listas (lista = chave da lista). Lista sem itens gravados usa o padrão do sistema.
--     Campos adicionais: sgq_campos; o valor de cada campo vai na coluna "extras" do registro.
--     Quem pode mudar: quem tem "Parâmetros" (chave cad.listas) com Editar, além de admin e editor.
-- =====================================================================
create table if not exists public.sgq_campos (
  id          bigint generated always as identity primary key,
  alvo        text not null,          -- aba do formulário: rnc, avaria, capa, gru, esf_afer, produto...
  chave       text not null,          -- nome interno do valor em "extras" (não muda depois de criado)
  rotulo      text not null,
  tipo        text not null default 'texto' check (tipo in ('texto','longo','numero','data','selecao','simnao')),
  opcoes      jsonb not null default '[]'::jsonb,   -- opções do campo de seleção
  obrigatorio boolean not null default false,
  ativo       boolean not null default true,
  ordem       int not null default 0,
  ajuda       text,
  criado_por  text,
  criado_em   timestamptz not null default now()
);
create unique index if not exists sgq_campos_chave_idx on public.sgq_campos(alvo, chave);
alter table public.sgq_campos enable row level security;
do $$ declare r record; begin
  for r in select policyname from pg_policies where schemaname = 'public' and tablename = 'sgq_campos'
  loop execute format('drop policy %I on public.sgq_campos', r.policyname); end loop;
end $$;
create policy ler on public.sgq_campos for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.sgq_campos for all to authenticated using (public.sgq_pode('cad.listas')) with check (public.sgq_pode('cad.listas'));

-- valores dos campos adicionais: um jsonb em cada tabela que tem formulário com campos adicionais
do $$ declare t text; begin
  foreach t in array array['capa','auditorias','trn_colaboradores','trn_cursos','dc_documentos','mud_mudancas','rsk_riscos','sgq_pos','esf_grus','esf_movs',
    'sgq_registros','sgq_retrabalhos','sgq_descartes','sgq_fabricantes','pv_reclamacoes','reg_certificacoes','reg_amostras','reg_ensaios','pv_produtos','pv_clientes'] loop
    execute format('alter table public.%I add column if not exists extras jsonb not null default %L::jsonb', t, '{}');
  end loop;
end $$;

-- =====================================================================
-- 17. RETRABALHO E DESCARTE AVULSOS (lançados direto, sem avaria, RNC ou ocorrência)
-- =====================================================================
alter table public.sgq_retrabalhos alter column registro_id drop not null;
alter table public.sgq_descartes   alter column registro_id drop not null;
alter table public.sgq_retrabalhos add column if not exists origem text;   -- só nos avulsos: Inventário, Estoque, Vencimento...
alter table public.sgq_descartes   add column if not exists origem text;

-- =====================================================================
-- 18. CONTROLE DO DESCARTE (versão 3.0): os campos da planilha de controle do descarte
--     Motivo (Vencido, Importação, Devolução, Desvio de Qualidade, Estoque, Certificação, Nacional,
--     Reciclável), classificação do material, custos, validade, perfurocortante, baixa de estoque,
--     horas-homem e o mês de entrada no descarte. O painel por motivo soma por estes campos.
-- =====================================================================
alter table public.sgq_descartes add column if not exists categoria       text;      -- motivo do descarte (lista do Parâmetros)
alter table public.sgq_descartes add column if not exists classificacao   text;      -- Descarte | Reciclável
alter table public.sgq_descartes add column if not exists data_entrada    date;      -- mês em que o material entrou no descarte
alter table public.sgq_descartes add column if not exists validade        date;
alter table public.sgq_descartes add column if not exists perfurocortante boolean;
alter table public.sgq_descartes add column if not exists fabricante      text;
alter table public.sgq_descartes add column if not exists pais_origem     text;
alter table public.sgq_descartes add column if not exists custo_unit      numeric;   -- custo unitário do material (por caixa)
alter table public.sgq_descartes add column if not exists custo_material  numeric;   -- caixas × custo unitário
alter table public.sgq_descartes add column if not exists baixa_estoque   text;      -- nº ou data da baixa no estoque
alter table public.sgq_descartes add column if not exists horas           numeric;   -- horas-homem da Qualidade
create index if not exists sgq_descartes_categoria_idx on public.sgq_descartes(categoria);
create index if not exists sgq_descartes_entrada_idx on public.sgq_descartes(data_entrada);

-- =====================================================================
-- 19. LINHA, CATEGORIA E COR DO PRODUTO (versão 3.2)
--     Linha (ex.: Hospitalar) e categoria (ex.: Anestesia) para separar os produtos nas listas,
--     no dashboard do cadastro e na importação; cor para os produtos que têm cor.
--     As sugestões ficam em Parâmetros › Produtos (tabela pv_listas, sem mudança).
-- =====================================================================
alter table public.pv_produtos add column if not exists linha     text;
alter table public.pv_produtos add column if not exists categoria text;
alter table public.pv_produtos add column if not exists cor       text;
create index if not exists pv_produtos_linha_idx on public.pv_produtos(upper(linha));
create index if not exists pv_produtos_categoria_idx on public.pv_produtos(upper(categoria));

-- =====================================================================
-- 20. DEVOLUÇÕES DE CLIENTES, TRANSPORTADORAS E QUEM CAUSOU (versão 3.4)
--     Devolução de cliente no Pós-venda (motivo, conferência no CD, avaria, transportadora, resolução);
--     a avaria aberta pela conferência fica ligada à devolução. "Quem causou" na avaria/RNC decide
--     quem é avaliado: Fornecedor (avaliação de fornecedores) ou Transportadora (avaliação de transportadoras).
-- =====================================================================
create table if not exists public.sgq_transportadoras (
  id          bigint generated always as identity primary key,
  nome        text not null,
  cnpj        text,
  contato     text,
  email       text,
  telefone    text,
  ativo       boolean not null default true,
  observacao  text,
  extras      jsonb not null default '{}'::jsonb,
  criado_por  text,
  criado_em   timestamptz not null default now()
);
create unique index if not exists sgq_transportadoras_nome_idx on public.sgq_transportadoras(upper(nome));

create table if not exists public.sgq_devolucoes (
  id                bigint generated always as identity primary key,
  numero            int not null,
  cliente           text not null,
  nf_devolucao      text,
  nf_venda          text,
  motivo            text,
  reclamacao_id     bigint references public.pv_reclamacoes(id) on delete set null,
  data_chegada      date,                       -- chegada ao CD
  transportadora    text,
  cte               text,
  volumes           int,                        -- volumes recebidos
  volumes_avariados int,
  conferida         boolean not null default false,
  conferido_por     text,
  conferido_em      timestamptz,
  avaria            boolean,                    -- caixas avariadas na conferência
  ressalva          boolean,                    -- ressalva anotada no CT-e / canhoto
  causador          text,                       -- quem causou a avaria: Transportadora | Cliente | CD (interno) | Fornecedor
  itens             jsonb not null default '[]'::jsonb,   -- [{sku, descricao, lote, quantidade, qtd_avariada, registro_id}]
  resolucao         text,                       -- Crédito ao cliente | Troca | Reposição | Sem crédito | Outro
  data_resolucao    date,
  valor             numeric,                    -- valor da NF de devolução (opcional)
  observacao        text,
  extras            jsonb not null default '{}'::jsonb,
  criado_por        text,
  criado_em         timestamptz not null default now()
);
create unique index if not exists sgq_devolucoes_num_idx on public.sgq_devolucoes(numero);
create index if not exists sgq_devolucoes_chegada_idx on public.sgq_devolucoes(data_chegada);

create or replace function public.sgq_dev_numero()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(771003);
  if new.numero is null then select coalesce(max(numero), 0) + 1 into new.numero from public.sgq_devolucoes; end if;
  return new;
end $$;
drop trigger if exists sgq_devolucoes_numero on public.sgq_devolucoes;
create trigger sgq_devolucoes_numero before insert on public.sgq_devolucoes for each row execute function public.sgq_dev_numero();

alter table public.sgq_registros add column if not exists causador       text;     -- Fornecedor | Transportadora | Cliente | CD (interno); vazio = sugerido pela origem
alter table public.sgq_registros add column if not exists transportadora text;
alter table public.sgq_registros add column if not exists devolucao_id   bigint references public.sgq_devolucoes(id) on delete set null;
create index if not exists sgq_registros_devolucao_idx on public.sgq_registros(devolucao_id);

alter table public.sgq_transportadoras enable row level security;
alter table public.sgq_devolucoes      enable row level security;
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies where schemaname = 'public' and tablename in ('sgq_transportadoras','sgq_devolucoes')
  loop execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop;
end $$;
create policy ler on public.sgq_transportadoras for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy ler on public.sgq_devolucoes      for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.sgq_transportadoras for all to authenticated
  using (public.sgq_pode_algum(array['forn.transp','pv.devol','nc.avarias','nc.rnc'])) with check (public.sgq_pode_algum(array['forn.transp','pv.devol','nc.avarias','nc.rnc']));
create policy incluir on public.sgq_devolucoes for insert to authenticated with check (public.sgq_pode('pv.devol'));
create policy alterar on public.sgq_devolucoes for update to authenticated
  using (public.sgq_pode_algum(array['pv.devol','nc.avarias'])) with check (public.sgq_pode_algum(array['pv.devol','nc.avarias']));
create policy apagar on public.sgq_devolucoes for delete to authenticated using (public.sgq_perfil_atual() = 'admin');

-- ---------------------------------------------------------------------
-- 7. PRIMEIRO USUÁRIO (administrador de teste)
--    Usuário: nataly   Senha: 123456   → troque em "Alterar senha" depois de entrar.
-- ---------------------------------------------------------------------
do $$
declare uid uuid; em text := 'nataly@sgq-labor.com.br';
begin
  select id into uid from auth.users where lower(email) = em;
  if uid is null then
    uid := gen_random_uuid();
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
                            confirmation_token, recovery_token, email_change, email_change_token_new)
    values ('00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated', em,
            extensions.crypt('123456', extensions.gen_salt('bf')), now(),
            '{"provider":"email","providers":["email"]}'::jsonb, '{"nome":"Nataly"}'::jsonb,
            now(), now(), '', '', '', '');
    insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
    values (gen_random_uuid(), uid, uid::text,
            jsonb_build_object('sub', uid::text, 'email', em, 'email_verified', true),
            'email', now(), now(), now());
  end if;
  insert into public.sgq_perfis (id, nome, login, email, perfil, ativo)
  values (uid, 'Nataly', 'nataly', em, 'admin', true)
  on conflict (id) do update set perfil = 'admin', ativo = true;
end $$;

-- ---------------------------------------------------------------------
-- 21. IMPORTAÇÃO REDESENHADA (versão 3.5)
--     Dump registrada → Processo registrado (com o dia de chegada no CD) → no dia, Aguardando inspeção →
--     inspeção dos lotes (aprovado/reprovado, motivo e destinação) + análise de embalagem →
--     formulário FO.SQ.008 assinado → Processo liberado e finalizado.
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
alter table public.sgq_pos add column if not exists data_chegada    date;                          -- dia de chegada no CD (no dia, o PO vai sozinho para Aguardando inspeção)
alter table public.sgq_pos add column if not exists nf              text;                          -- NF de entrada
alter table public.sgq_pos add column if not exists checklist       jsonb not null default '{}'::jsonb;   -- análise de embalagem e rotulagem (C / NC / NA por nível de embalagem)
alter table public.sgq_pos add column if not exists inspecao        jsonb not null default '{}'::jsonb;   -- data da inspeção, plano de amostragem, condição da carga, ocorrências
alter table public.sgq_pos add column if not exists assinatura      text;                          -- imagem da assinatura (PNG)
alter table public.sgq_pos add column if not exists assinado_por    text;
alter table public.sgq_pos add column if not exists assinado_em     timestamptz;
alter table public.sgq_pos add column if not exists formulario      jsonb;                         -- o formulário como foi assinado (não muda depois)
alter table public.sgq_pos add column if not exists formulario_hash text;                          -- código de verificação do formulário assinado
alter table public.sgq_po_itens add column if not exists qtd_inspecionada numeric;                -- amostra inspecionada no lote
alter table public.sgq_po_itens add column if not exists motivo           text;                   -- motivo da reprovação
alter table public.sgq_po_itens add column if not exists destinacao       text;                   -- destinação escolhida na reprovação
update public.sgq_pos set data_chegada = data_dump where data_chegada is null and data_dump is not null;   -- antes da 3.5, a data do dump era a da chegada
create index if not exists sgq_pos_chegada_idx on public.sgq_pos(data_chegada);

-- formulário assinado não muda (só o administrador reabre o processo, e isso fica no histórico)
create or replace function public.sgq_po_assinado()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if old.assinado_em is not null and auth.uid() is not null and coalesce(public.sgq_perfil_atual(), '') <> 'admin'
     and (new.formulario is distinct from old.formulario or new.assinatura is distinct from old.assinatura or new.assinado_por is distinct from old.assinado_por
          or new.assinado_em is distinct from old.assinado_em or new.formulario_hash is distinct from old.formulario_hash) then
    raise exception 'Formulário assinado não pode ser alterado: só o administrador reabre o processo.';
  end if;
  return new;
end $$;
drop trigger if exists sgq_pos_assinado on public.sgq_pos;
create trigger sgq_pos_assinado before update on public.sgq_pos for each row execute function public.sgq_po_assinado();

-- ---------------------------------------------------------------------
-- 22. PALETIZAÇÃO DO DUMP E ETIQUETAS GS1-128 (versão 3.9)
--     Caixas por palete no cadastro de produtos: com a Quantidade máster (un. por caixa), o Dump divide
--     a quantidade que chega em paletes fechados e quebra; a etiqueta GS1-128 usa o GTIN/DUN master.
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
alter table public.pv_produtos add column if not exists caixas_palete numeric;                    -- caixas por palete fechado
do $$ begin
  alter table public.pv_produtos add constraint pv_produtos_caixas_palete_chk check (caixas_palete is null or caixas_palete > 0);
exception when duplicate_object then null; end $$;
notify pgrst, 'reload schema';

-- ---------------------------------------------------------------------
-- 23. DESCARTE POR DEMANDA (versão 3.11)
--     O relatório da demanda (código, descrição, lote, fabricação, validade, caixas e motivo) entra no saldo
--     (Aguardando descarte) com o custo do cadastro de produtos; só conta como descartado quando é marcado Descartado.
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
alter table public.sgq_descartes add column if not exists fabricacao date;                        -- data de fabricação do lote
alter table public.sgq_descartes add column if not exists demanda    text;                        -- relatório da demanda em que o item entrou
create index if not exists sgq_descartes_demanda_idx on public.sgq_descartes(demanda);
create index if not exists sgq_descartes_status_idx  on public.sgq_descartes(status, data_descarte);
notify pgrst, 'reload schema';

-- ---------------------------------------------------------------------
-- 24. RETRABALHO: ACOMPANHAMENTO DIA A DIA E SIMULAÇÃO (versão 3.12)
--     Cada dia do retrabalho é lançado com a quantidade feita, quem fez, quantas pessoas e quantas horas;
--     a simulação (pacotes, unidades, caixas, horas e dias úteis) fica salva no retrabalho como estimativa.
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
alter table public.sgq_retrabalhos add column if not exists estimativa jsonb;   -- simulação salva: quantidade, embalagens, minutos, jornada, horas e dias
create table if not exists public.sgq_retrabalho_dias (
  id            bigserial primary key,
  retrabalho_id bigint not null references public.sgq_retrabalhos(id) on delete cascade,
  data          date not null,
  quantidade    numeric not null default 0 check (quantidade >= 0),             -- feito no dia, na unidade lançada
  unidade       text not null default 'un' check (unidade in ('un','pct','cx')), -- unidades, pacotes de venda ou caixas master
  unidades      numeric not null default 0 check (unidades >= 0),               -- o mesmo, convertido em unidades
  pessoas       integer check (pessoas is null or pessoas > 0),
  executores    text,                                                           -- quem fez
  horas_pessoa  numeric check (horas_pessoa is null or horas_pessoa >= 0),
  horas         numeric check (horas is null or horas >= 0),                    -- horas-homem do dia
  obs           text,
  criado_por    text,
  criado_em     timestamptz not null default now()
);
create index if not exists sgq_retrabalho_dias_ret_idx on public.sgq_retrabalho_dias(retrabalho_id, data);
alter table public.sgq_retrabalho_dias enable row level security;
drop policy if exists ler    on public.sgq_retrabalho_dias;
drop policy if exists gravar on public.sgq_retrabalho_dias;
create policy ler    on public.sgq_retrabalho_dias for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.sgq_retrabalho_dias for all to authenticated
  using (public.sgq_pode('dest.retrabalho')) with check (public.sgq_pode('dest.retrabalho'));
notify pgrst, 'reload schema';

-- ---------------------------------------------------------------------
-- 25. IMPORTAÇÃO · PROCESSOS FINALIZADOS E HISTÓRICO ANTERIOR (versão 3.13)
--     Os processos liberados e finalizados têm uma tela própria; o histórico anterior ao sistema entra por
--     planilha, marcado em "origem" (Histórico importado), sem o formulário FO.SQ.008 do sistema.
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
alter table public.sgq_pos add column if not exists origem text;                                  -- vazio = sistema · 'Histórico importado'
create index if not exists sgq_pos_etapa_lib_idx on public.sgq_pos(etapa, data_liberacao);
notify pgrst, 'reload schema';

-- ---------------------------------------------------------------------
-- 26. DESCARTE · FORMULÁRIO FO.LG.007 (versão 3.14)
--     Formulário de Solicitação para Destinação de Materiais (Revisão 02), no mesmo formato do Estoque
--     de Amostra: perfurocortante, não perfurocortante ou os dois juntos; os itens vêm do saldo do descarte
--     e ficam guardados no formulário (itens jsonb). "Dar baixa" marca os itens como descartados.
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
create table if not exists public.sgq_desc_formularios (
  id                bigserial primary key,
  numero            text unique,                                                 -- FO.LG.007-AAAA-NNNN
  grupo             text not null check (grupo in ('perfuro','nao','todos')),
  motivo            text not null default 'descarte',
  solicitante       text,
  data_solicitacao  date,
  responsavel_baixa text,
  data_baixa        date,
  armazem_origem    text,
  destino           text,
  observacoes       text,
  itens             jsonb not null default '[]'::jsonb,                          -- descarte_id, código, descrição, lote, validade, quantidade, custos, perfuro
  custo_total       numeric not null default 0,
  autorizadores     jsonb not null default '[]'::jsonb,                          -- departamento e gestor da área
  status            text not null default 'emitido' check (status in ('emitido','baixado')),
  baixado_em        timestamptz,
  baixado_por       text,
  criado_por        text,
  criado_em         timestamptz not null default now()
);
create index if not exists sgq_desc_formularios_status_idx on public.sgq_desc_formularios(status);
alter table public.sgq_desc_formularios enable row level security;
drop policy if exists ler    on public.sgq_desc_formularios;
drop policy if exists gravar on public.sgq_desc_formularios;
create policy ler    on public.sgq_desc_formularios for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.sgq_desc_formularios for all to authenticated
  using (public.sgq_pode('dest.descarte')) with check (public.sgq_pode('dest.descarte'));
notify pgrst, 'reload schema';

-- ---------------------------------------------------------------------
-- 27. GRU · QUANTIDADE, FAIXAS PROGRESSIVAS E SEM O Nº DO PROCESSO INMETRO (versão 3.15)
--     A GRU guarda a quantidade (ex.: 17.500 un.); o valor é preenchido pelas faixas e fica gravado na GRU.
--     Faixas progressivas: cada faixa cobra o valor por unidade só sobre as unidades que caem nela.
--     Se ainda não houver faixas, entram as da regra (1 a 10: 12,52 · 11 a 100: 7,51 · 101 a 299: 5,84 · 300 ou mais: 4,03).
--     O campo adicional "Nº do processo INMETRO" da GRU fica inativo (os valores já gravados continuam guardados).
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
alter table public.esf_grus add column if not exists quantidade numeric;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'esf_grus_quantidade_chk') then
    alter table public.esf_grus add constraint esf_grus_quantidade_chk check (quantidade is null or quantidade > 0);
  end if;
end $$;
insert into public.esf_gru_faixas (de, ate, valor_fixo, valor_unitario)
select v.de, v.ate, 0, v.valor_unitario
from (values (1::numeric, 10::numeric, 12.52::numeric), (11, 100, 7.51), (101, 299, 5.84), (300, null, 4.03)) as v(de, ate, valor_unitario)
where not exists (select 1 from public.esf_gru_faixas);
update public.sgq_campos set ativo = false
where alvo = 'gru' and ativo and (chave = 'processo_inmetro' or translate(lower(rotulo), 'ºª°.', '') like '%processo%inmetro%');
notify pgrst, 'reload schema';

-- ---------------------------------------------------------------------
-- 28. DIAGNÓSTICO DA QUALIDADE, NOVOS REGISTROS E MONTAGEM DOS ESFIGMOS (versão 3.16)
--     Montagem: nova etapa depois da aferição (só os aprovados); a GRU fecha quando tudo foi montado.
--       As GRUs que já estavam finalizadas ficam sem montagem (com_montagem = false) e não reabrem.
--     Tempo da montagem (esf_parametros): 1 caixa de 50 un. em 1:00:00, 2 pessoas, 8 h por dia (ajustável na tela).
--     Novos registros (reg_novos): Documentação → Solicitado / protocolado → Em verificação no órgão → Exigência → Concedido.
--     Comentário do gestor por área e semana (sgq_diagnostico).
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
alter table public.esf_grus drop constraint if exists esf_grus_status_check;
alter table public.esf_grus add constraint esf_grus_status_check
  check (status in ('Aguardando Desmontagem','Em Desmontagem','Em Aferição','Em Montagem','Parcialmente Finalizada','Finalizada'));
alter table public.esf_movs drop constraint if exists esf_movs_tipo_check;
alter table public.esf_movs add constraint esf_movs_tipo_check check (tipo in ('desmontagem','afericao','montagem')) not valid;
do $$ begin
  if not exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'esf_grus' and column_name = 'com_montagem') then
    alter table public.esf_grus add column com_montagem boolean not null default true;
    update public.esf_grus set com_montagem = false where status = 'Finalizada' or data_finalizacao is not null;   -- as já finalizadas não reabrem
  end if;
end $$;
-- saldo: não deixa desmontar mais do que o item tem, aferir mais do que foi desmontado, nem montar mais do que foi aprovado
create or replace function public.esf_validar_mov()
returns trigger language plpgsql security definer set search_path = public as $$
declare q numeric; g bigint; desm numeric; afer numeric; aprov numeric; mont numeric;
begin
  if new.item_id is null then return new; end if;
  select quantidade, gru_id into q, g from public.esf_itens where id = new.item_id;
  if q is null then raise exception 'Item da GRU não encontrado.'; end if;
  new.gru_id := g;
  select coalesce(sum(quantidade) filter (where tipo = 'desmontagem'), 0), coalesce(sum(quantidade) filter (where tipo = 'afericao'), 0),
         coalesce(sum(aprovados) filter (where tipo = 'afericao'), 0), coalesce(sum(quantidade) filter (where tipo = 'montagem'), 0)
    into desm, afer, aprov, mont from public.esf_movs where item_id = new.item_id and id is distinct from new.id;
  if new.tipo = 'desmontagem' and desm + new.quantidade > q then
    raise exception 'Desmontagem acima da quantidade do item: saldo de % un.', q - desm; end if;
  if new.tipo = 'afericao' and afer + new.quantidade > desm then
    raise exception 'Aferição acima do que já foi desmontado: saldo de % un.', desm - afer; end if;
  if new.tipo = 'montagem' and mont + new.quantidade > aprov then
    raise exception 'Montagem acima do que foi aprovado na aferição: saldo de % un.', aprov - mont; end if;
  return new;
end $$;
-- status da GRU com a montagem (as GRUs com com_montagem = false seguem a regra antiga: fecham na aferição)
create or replace function public.esf_status_gru(p_gru bigint)
returns text language plpgsql security definer set search_path = public as $$
declare g record; n_itens int; n_fin int; t_desm numeric; t_afer numeric; t_mont numeric; t_qtd numeric; cm boolean; st text;
begin
  select * into g from public.esf_grus where id = p_gru;
  if not found then return null; end if;
  cm := coalesce(g.com_montagem, false);
  select count(*), count(*) filter (where afer >= quantidade and (not cm or mont >= aprov)), coalesce(sum(desm), 0), coalesce(sum(afer), 0), coalesce(sum(mont), 0), coalesce(sum(quantidade), 0)
    into n_itens, n_fin, t_desm, t_afer, t_mont, t_qtd
  from (select i.quantidade,
          coalesce((select sum(m.quantidade) from public.esf_movs m where m.item_id = i.id and m.tipo = 'desmontagem'), 0) desm,
          coalesce((select sum(m.quantidade) from public.esf_movs m where m.item_id = i.id and m.tipo = 'afericao'), 0) afer,
          coalesce((select sum(m.aprovados) from public.esf_movs m where m.item_id = i.id and m.tipo = 'afericao'), 0) aprov,
          coalesce((select sum(m.quantidade) from public.esf_movs m where m.item_id = i.id and m.tipo = 'montagem'), 0) mont
        from public.esf_itens i where i.gru_id = p_gru) x;
  st := case when n_itens = 0 then case when g.data_finalizacao is not null then 'Finalizada' else 'Aguardando Desmontagem' end
             when n_fin = n_itens then 'Finalizada'
             when n_fin > 0 then 'Parcialmente Finalizada'
             when cm and (t_mont > 0 or (t_qtd > 0 and t_afer >= t_qtd)) then 'Em Montagem'
             when t_afer > 0 then 'Em Aferição'
             when t_desm > 0 then 'Em Desmontagem'
             else 'Aguardando Desmontagem' end;
  if st is distinct from g.status then
    update public.esf_grus set status = st,
      data_finalizacao = case when st = 'Finalizada' then coalesce(g.data_finalizacao,
        (select max(m.data) from public.esf_movs m join public.esf_itens i on i.id = m.item_id where i.gru_id = p_gru and m.tipo in ('afericao','montagem')), current_date) end
    where id = p_gru;
    insert into public.sgq_historico (entidade, entidade_id, acao, usuario)
    values ('esf_gru', p_gru, case when st = 'Finalizada' then 'GRU ' || coalesce(g.numero, '') || ' finalizada automaticamente (último item ' || case when cm then 'montado' else 'aferido' end || ')' else 'Status: ' || st end, 'Sistema');
  end if;
  return st;
end $$;
select public.esf_status_gru(id) from public.esf_grus where com_montagem and status <> 'Finalizada';
create table if not exists public.esf_parametros (id int primary key default 1, valores jsonb not null default '{}'::jsonb, atualizado_por text, atualizado_em timestamptz not null default now());
insert into public.esf_parametros (id, valores) values (1, '{"un_caixa":50,"seg_caixa":3600,"pessoas":2,"jornada_seg":28800}'::jsonb) on conflict (id) do nothing;
alter table public.esf_parametros enable row level security;
drop policy if exists ler    on public.esf_parametros;
drop policy if exists gravar on public.esf_parametros;
create policy ler    on public.esf_parametros for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.esf_parametros for all to authenticated
  using (public.sgq_pode_algum(array['esf.gru','diagnostico'])) with check (public.sgq_pode_algum(array['esf.gru','diagnostico']));
-- novos registros
create table if not exists public.reg_novos (
  id               bigint generated always as identity primary key,
  numero           int not null,
  orgao            text not null,                          -- ANVISA, INMETRO...
  tipo             text,                                   -- Registro | Notificação | Cadastro | Certificação | Alteração / revalidação
  codigo           text,                                   -- código do produto
  descricao        text not null,
  fabricante       text,
  etapa            text not null default 'Documentação'
                   check (etapa in ('Documentação','Solicitado / protocolado','Em verificação no órgão','Exigência','Concedido','Indeferido / cancelado')),
  data_etapa       date not null default current_date,     -- desde quando está na etapa
  historico_etapas jsonb not null default '[]'::jsonb,     -- [{etapa, data, por, obs}]
  protocolo        text,
  previsao         date,
  responsavel      text,
  numero_registro  text,                                   -- quando concedido
  validade         date,
  certificacao_id  bigint references public.reg_certificacoes(id) on delete set null,
  obs              text,
  criado_por       text,
  criado_em        timestamptz not null default now()
);
create unique index if not exists reg_novos_num_idx on public.reg_novos(numero);
create index if not exists reg_novos_etapa_idx on public.reg_novos(etapa, data_etapa);
create or replace function public.reg_novos_numero()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(771016);
  if new.numero is null then select coalesce(max(numero), 0) + 1 into new.numero from public.reg_novos; end if;
  return new;
end $$;
drop trigger if exists reg_novos_numero on public.reg_novos;
create trigger reg_novos_numero before insert on public.reg_novos for each row execute function public.reg_novos_numero();
alter table public.reg_novos enable row level security;
drop policy if exists ler    on public.reg_novos;
drop policy if exists gravar on public.reg_novos;
create policy ler    on public.reg_novos for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.reg_novos for all to authenticated using (public.sgq_pode('reg.novos')) with check (public.sgq_pode('reg.novos'));
-- comentário do gestor por semana e área do diagnóstico
create table if not exists public.sgq_diagnostico (
  id             bigint generated always as identity primary key,
  semana         date not null,                            -- segunda-feira da semana
  area           text not null,                            -- importacao | nc | destinacao | esfig | regulatorio | posvenda
  comentario     text,
  atualizado_por text,
  atualizado_em  timestamptz not null default now()
);
create unique index if not exists sgq_diagnostico_sem_idx on public.sgq_diagnostico(semana, area);
alter table public.sgq_diagnostico enable row level security;
drop policy if exists ler    on public.sgq_diagnostico;
drop policy if exists gravar on public.sgq_diagnostico;
create policy ler    on public.sgq_diagnostico for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.sgq_diagnostico for all to authenticated using (public.sgq_pode('diagnostico')) with check (public.sgq_pode('diagnostico'));
-- quem gravava certificações pela concessão do novo registro: precisa de reg.cert ou reg.novos
drop policy if exists gravar_novos on public.reg_certificacoes;
create policy gravar_novos on public.reg_certificacoes for insert to authenticated with check (public.sgq_pode('reg.novos'));
notify pgrst, 'reload schema';

-- ---------------------------------------------------------------------
-- 29. RELATÓRIO ANUAL DA QUALIDADE (versão 3.17)
--     sgq_rel_anual: as planilhas enviadas por ano e parte (chegadas, horas, aferição, descarte, retrabalho, nc);
--       sem planilha, o relatório calcula com os dados do sistema (a partir de 2027 tudo sai do sistema).
--     Campos que o relatório usa a partir de agora: custo com insumo e custo terceirizado no retrabalho,
--       equipe (Qualidade, Logística, Terceirizado) nas horas do dia do retrabalho e mão de obra ambiental no descarte.
--     Pode rodar mais de uma vez; nada é apagado.
-- ---------------------------------------------------------------------
create table if not exists public.sgq_rel_anual (
  id           bigint generated always as identity primary key,
  ano          int not null,
  secao        text not null check (secao in ('chegadas','horas','afericao','descarte','retrabalho','nc')),
  arquivo      text,
  linhas       jsonb not null default '[]'::jsonb,
  total_linhas int,
  enviado_por  text,
  enviado_em   timestamptz not null default now()
);
create unique index if not exists sgq_rel_anual_idx on public.sgq_rel_anual(ano, secao);
alter table public.sgq_rel_anual enable row level security;
drop policy if exists ler    on public.sgq_rel_anual;
drop policy if exists gravar on public.sgq_rel_anual;
create policy ler    on public.sgq_rel_anual for select to authenticated using (public.sgq_perfil_atual() is not null);
create policy gravar on public.sgq_rel_anual for all to authenticated using (public.sgq_pode('relanual')) with check (public.sgq_pode('relanual'));
alter table public.sgq_retrabalhos add column if not exists custo_insumo       numeric check (custo_insumo is null or custo_insumo >= 0);
alter table public.sgq_retrabalhos add column if not exists custo_terceirizado numeric check (custo_terceirizado is null or custo_terceirizado >= 0);
alter table public.sgq_retrabalho_dias add column if not exists equipe text not null default 'Qualidade';
alter table public.sgq_retrabalho_dias drop constraint if exists sgq_retrabalho_dias_equipe_check;
alter table public.sgq_retrabalho_dias add constraint sgq_retrabalho_dias_equipe_check check (equipe in ('Qualidade','Logística','Terceirizado'));
alter table public.sgq_descartes add column if not exists custo_mao_obra numeric check (custo_mao_obra is null or custo_mao_obra >= 0);   -- mão de obra ambiental (R$)
notify pgrst, 'reload schema';
