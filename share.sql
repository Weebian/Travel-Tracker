create table public.shared (
  id uuid primary key default gen_random_uuid(),
  owner uuid not null references auth.users on delete cascade,
  code uuid not null default gen_random_uuid(),
  name text not null,
  items jsonb not null default '[]',
  version int not null default 1
);
create table public.members (
  trip uuid references public.shared on delete cascade,
  user_id uuid references auth.users on delete cascade,
  nick text not null,
  primary key (trip, user_id)
);
create function public.is_member(t uuid) returns boolean language sql security definer stable set search_path = public as
$$ select exists (select 1 from members where trip = t and user_id = auth.uid()) $$;

create function public.share_trip(trip_name text, trip_items jsonb, n text) returns uuid language plpgsql security definer set search_path = public as
$$ declare new_id uuid; begin
  if auth.uid() is null then raise exception 'sign in'; end if;
  insert into shared (owner, name, items) values (auth.uid(), trip_name, trip_items) returning id into new_id;
  insert into members values (new_id, auth.uid(), n);
  return new_id;
end $$;

create function public.join_trip(t uuid, c uuid, n text) returns void language plpgsql security definer set search_path = public as
$$ begin
  if auth.uid() is null or not exists (select 1 from shared where id = t and code = c) then raise exception 'bad invite'; end if;
  insert into members values (t, auth.uid(), n) on conflict do nothing;
end $$;

-- owner only; also replaces the invite code so old links stop working
create function public.remove_member(t uuid, u uuid) returns void language plpgsql security definer set search_path = public as
$$ begin
  if not exists (select 1 from shared where id = t and owner = auth.uid()) or u = auth.uid() then raise exception 'not allowed'; end if;
  delete from members where trip = t and user_id = u;
  update shared set code = gen_random_uuid() where id = t;
end $$;

alter table public.shared enable row level security;
alter table public.members enable row level security;
create policy "read" on public.shared for select to authenticated using (public.is_member(id));
create policy "edit" on public.shared for update to authenticated using (public.is_member(id)) with check (public.is_member(id));
create policy "owner deletes" on public.shared for delete to authenticated using (owner = auth.uid());
create policy "see members" on public.members for select to authenticated using (public.is_member(trip));
create policy "rename self" on public.members for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "leave" on public.members for delete to authenticated using (user_id = auth.uid());

revoke all on public.shared, public.members from anon, authenticated;
grant select, delete on public.shared, public.members to authenticated;
grant update (name, items, version) on public.shared to authenticated;
grant update (nick) on public.members to authenticated;
revoke execute on function public.share_trip, public.join_trip, public.remove_member from public, anon;
grant execute on function public.share_trip, public.join_trip, public.remove_member to authenticated;
