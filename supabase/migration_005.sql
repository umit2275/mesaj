-- Bekçi uygulaması aynı Supabase projesinde: onun hesapları (app = 'bekci') Chat X profili oluşturmaz.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  uname text := lower(coalesce(new.raw_user_meta_data ->> 'username', ''));
  av smallint := 0;
begin
  if coalesce(new.raw_user_meta_data ->> 'app', '') = 'bekci' then
    return new;
  end if;
  if uname !~ '^[a-z0-9_]{3,20}$' then
    uname := 'u_' || substr(replace(new.id::text, '-', ''), 1, 12);
  end if;
  if coalesce(new.raw_user_meta_data ->> 'avatar', '') ~ '^[0-9]{1,2}$' then
    av := least(19, (new.raw_user_meta_data ->> 'avatar')::int);
  end if;
  insert into public.profiles (id, username, display_name, avatar)
  values (new.id, uname, left(coalesce(nullif(new.raw_user_meta_data ->> 'display_name', ''), uname), 40), av)
  on conflict (id) do nothing;
  return new;
end $$;
