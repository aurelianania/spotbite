-- ============ EXTENSIONS ============
create extension if not exists "pgcrypto";
create extension if not exists "cube";
create extension if not exists "earthdistance";  -- untuk hitung jarak

-- ============ ENUM ============
create type portion_size as enum ('kecil', 'pas', 'jumbo', 'sharing');
create type reorder_status as enum ('wajib', 'biasa', 'skip');

-- ============ TABEL PLACES ============
create table public.places (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid()
              references auth.users(id) on delete cascade,
  name        text not null check (char_length(name) between 1 and 120),
  address     text,
  latitude    double precision not null check (latitude between -90 and 90),
  longitude   double precision not null check (longitude between -180 and 180),
  created_at  timestamptz not null default now()
);

-- ============ TABEL MENU_LOGS ============
create table public.menu_logs (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid()
               references auth.users(id) on delete cascade,
  place_id     uuid not null references public.places(id) on delete cascade,
  menu_name    text not null check (char_length(menu_name) between 1 and 120),
  category     text,                       -- mis. 'nasi', 'mie', 'minuman'
  price        integer check (price >= 0), -- rupiah, tanpa desimal
  portion      portion_size,
  taste_rating smallint check (taste_rating between 1 and 5),
  reorder      reorder_status not null default 'biasa',
  note         text check (char_length(note) <= 500),
  photo_path   text,                       -- path di Storage, bukan URL penuh
  eaten_at     timestamptz not null default now(),
  created_at   timestamptz not null default now()
);

-- ============ INDEX ============
create index idx_places_user      on public.places(user_id);
create index idx_places_geo       on public.places using gist (ll_to_earth(latitude, longitude));
create index idx_menu_logs_user   on public.menu_logs(user_id, eaten_at desc);
create index idx_menu_logs_place  on public.menu_logs(place_id);
create index idx_menu_logs_reorder on public.menu_logs(user_id, reorder);

-- ============ RLS ============
alter table public.places    enable row level security;
alter table public.menu_logs enable row level security;

create policy "places: owner full access"
  on public.places for all
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "menu_logs: owner full access"
  on public.menu_logs for all
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- ============ FUNGSI: TEMPAT TERDEKAT ============
create or replace function public.nearby_places(
  lat double precision,
  lng double precision,
  radius_m integer default 200
)
returns table (
  id uuid, name text, address text,
  latitude double precision, longitude double precision,
  distance_m double precision
)
language sql stable
security invoker   -- RLS tetap berlaku
as $$
  select p.id, p.name, p.address, p.latitude, p.longitude,
         earth_distance(ll_to_earth(lat, lng),
                        ll_to_earth(p.latitude, p.longitude)) as distance_m
  from public.places p
  where earth_box(ll_to_earth(lat, lng), radius_m)
        @> ll_to_earth(p.latitude, p.longitude)
    and earth_distance(ll_to_earth(lat, lng),
                       ll_to_earth(p.latitude, p.longitude)) <= radius_m
  order by distance_m;
$$;

-- ============ STORAGE BUCKET ============
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('food-photos', 'food-photos', false, 2097152,
        array['image/jpeg', 'image/webp'])
on conflict (id) do nothing;

-- Struktur path file: {user_id}/{menu_log_id}.jpg
create policy "food-photos: owner read"
  on storage.objects for select to authenticated
  using (bucket_id = 'food-photos'
         and (storage.foldername(name))[1] = auth.uid()::text);

create policy "food-photos: owner upload"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'food-photos'
         and (storage.foldername(name))[1] = auth.uid()::text);

create policy "food-photos: owner update"
  on storage.objects for update to authenticated
  using (bucket_id = 'food-photos'
         and (storage.foldername(name))[1] = auth.uid()::text);

create policy "food-photos: owner delete"
  on storage.objects for delete to authenticated
  using (bucket_id = 'food-photos'
         and (storage.foldername(name))[1] = auth.uid()::text);