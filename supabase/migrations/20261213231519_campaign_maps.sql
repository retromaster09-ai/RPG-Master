begin;

create table public.rpg_campaign_maps (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.rpg_campaigns(id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 1 and 100),
  published boolean not null default false,
  created_at timestamptz not null default now(),
  image_path text generated always as (campaign_id::text || '/' || id::text || '.png') stored unique
);

create index rpg_campaign_maps_campaign_created_idx
  on public.rpg_campaign_maps (campaign_id, created_at);

alter table public.rpg_campaign_maps enable row level security;
revoke all on public.rpg_campaign_maps from public, anon, authenticated;
grant select on public.rpg_campaign_maps to authenticated;
grant insert (campaign_id, title), update (published)
  on public.rpg_campaign_maps to authenticated;

create policy rpg_maps_read on public.rpg_campaign_maps
  for select to authenticated using (
    (published and rpg_private.is_member(campaign_id))
    or exists (
      select 1 from public.rpg_campaigns c
      where c.id = campaign_id and c.created_by = (select auth.uid())
    )
  );

create policy rpg_maps_create_draft on public.rpg_campaign_maps
  for insert to authenticated with check (
    not published and exists (
      select 1 from public.rpg_campaigns c
      where c.id = campaign_id and c.created_by = (select auth.uid())
    )
  );

create policy rpg_maps_change_publication on public.rpg_campaign_maps
  for update to authenticated
  using (
    exists (
      select 1 from public.rpg_campaigns c
      where c.id = campaign_id and c.created_by = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1 from public.rpg_campaigns c
      where c.id = campaign_id and c.created_by = (select auth.uid())
    )
  );

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('rpg-campaign-maps', 'rpg-campaign-maps', false, 10485760, array['image/png']);

-- The map row's SELECT policy also protects downloads through the private bucket.
create policy rpg_map_image_read on storage.objects
  for select to authenticated using (
    bucket_id = 'rpg-campaign-maps' and exists (
      select 1 from public.rpg_campaign_maps m where m.image_path = storage.objects.name
    )
  );

create policy rpg_map_image_upload on storage.objects
  for insert to authenticated with check (
    bucket_id = 'rpg-campaign-maps' and exists (
      select 1
      from public.rpg_campaign_maps m
      join public.rpg_campaigns c on c.id = m.campaign_id
      where m.image_path = storage.objects.name
        and not m.published
        and c.created_by = (select auth.uid())
    )
  );

-- The trigger keeps the storage lookup outside the policies that govern maps.
create function rpg_private.require_campaign_map_image() returns trigger
language plpgsql security invoker set search_path = '' as $$
begin
  if new.published and not old.published and not exists (
    select 1 from storage.objects o
    where o.bucket_id = 'rpg-campaign-maps' and o.name = old.image_path
  ) then
    raise exception 'Envie a imagem antes de publicar o mapa.' using errcode = '22023';
  end if;
  return new;
end $$;
revoke all on function rpg_private.require_campaign_map_image() from public, anon, authenticated;
create trigger rpg_campaign_maps_require_image
  before update of published on public.rpg_campaign_maps
  for each row execute function rpg_private.require_campaign_map_image();

commit;
