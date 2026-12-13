-- Run after bootstrap-postgres.sql, preparar-campanhas.sql and campaign_maps.sql.
begin;

insert into auth.users (id) values
  ('00000000-0000-4000-8000-000000000001'),
  ('00000000-0000-4000-8000-000000000002'),
  ('00000000-0000-4000-8000-000000000003');

insert into public.rpg_campaigns (id, name, created_by) values
  ('00000000-0000-4000-8000-000000000010', 'Mesa de teste',
   '00000000-0000-4000-8000-000000000001');

insert into public.rpg_members (campaign_id, user_id, role) values
  ('00000000-0000-4000-8000-000000000010', '00000000-0000-4000-8000-000000000001', 'gm'),
  ('00000000-0000-4000-8000-000000000010', '00000000-0000-4000-8000-000000000002', 'player');

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);

insert into public.rpg_campaign_maps (campaign_id, title)
values ('00000000-0000-4000-8000-000000000010', 'Mapa escondido');

do $$
begin
  begin
    update public.rpg_campaign_maps set published = true where title = 'Mapa escondido';
    raise exception 'Publicou um mapa sem imagem';
  exception when invalid_parameter_value then null;
  end;
end $$;

insert into storage.objects (bucket_id, name)
select 'rpg-campaign-maps', image_path from public.rpg_campaign_maps where title = 'Mapa escondido';

select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000002', true);

do $$
begin
  if exists (select 1 from public.rpg_campaign_maps)
    or exists (select 1 from storage.objects where bucket_id = 'rpg-campaign-maps') then
    raise exception 'Jogador viu o rascunho ou a imagem';
  end if;
  begin
    insert into public.rpg_campaign_maps (campaign_id, title)
    values ('00000000-0000-4000-8000-000000000010', 'Mapa de jogador');
    raise exception 'Jogador criou um mapa';
  exception when insufficient_privilege then null;
  end;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);
update public.rpg_campaign_maps set published = true where title = 'Mapa escondido';

select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000002', true);
do $$
begin
  if not exists (select 1 from public.rpg_campaign_maps where published)
    or not exists (select 1 from storage.objects where bucket_id = 'rpg-campaign-maps') then
    raise exception 'Jogador não viu o mapa publicado';
  end if;
  update public.rpg_campaign_maps set published = false where title = 'Mapa escondido';
  if found then raise exception 'Jogador alterou a publicação'; end if;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000003', true);
do $$
begin
  if exists (select 1 from public.rpg_campaign_maps)
    or exists (select 1 from storage.objects where bucket_id = 'rpg-campaign-maps') then
    raise exception 'Conta de fora da mesa viu o mapa';
  end if;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);
update public.rpg_campaign_maps set published = false where title = 'Mapa escondido';

select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000002', true);
do $$
begin
  if exists (select 1 from public.rpg_campaign_maps)
    or exists (select 1 from storage.objects where bucket_id = 'rpg-campaign-maps') then
    raise exception 'Mapa retirado continuou acessível ao jogador';
  end if;
end $$;

rollback;
