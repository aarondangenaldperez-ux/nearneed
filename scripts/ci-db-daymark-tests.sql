begin;
insert into auth.users(id,raw_user_meta_data) values('10000000-0000-0000-0000-000000000001','{"display_name":"Daymark User A"}'),('10000000-0000-0000-0000-000000000002','{"display_name":"Daymark User B"}');
insert into public.spaces(id,name,kind,owner_id) values('10000000-0000-0000-0000-000000000101','A private space','personal','10000000-0000-0000-0000-000000000001');
insert into public.space_members(space_id,user_id,role) values('10000000-0000-0000-0000-000000000101','10000000-0000-0000-0000-000000000001','owner');
insert into public.tasks(space_id,created_by,title) values('10000000-0000-0000-0000-000000000101','10000000-0000-0000-0000-000000000001','Private task');
set role authenticated;select set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000002',false);
do $$ declare n integer;begin select count(*) into n from public.tasks;if n<>0 then raise exception 'Cross-user read of Daymark task';end if;begin insert into public.tasks(space_id,created_by,title) values('10000000-0000-0000-0000-000000000101','10000000-0000-0000-0000-000000000002','Cross-space write');raise exception 'Cross-space write unexpectedly succeeded';exception when insufficient_privilege then null;end;end $$;
do $daymark$ begin
  begin
    update public.profiles set plan='household' where id='10000000-0000-0000-0000-000000000002';
  exception when others then
    null;
  end;
  if (select plan from public.profiles where id='10000000-0000-0000-0000-000000000002') <> 'free' then
    raise exception 'A signed-in user must not upgrade their own plan';
  end if;
  begin
    insert into public.spaces(name,kind,owner_id) values('Unauthorized household','household','10000000-0000-0000-0000-000000000002');
  exception when others then
    null;
  end;
  if exists(select 1 from public.spaces where name='Unauthorized household') then
    raise exception 'A Free user must not create a household space';
  end if;
end $daymark$;
reset role;rollback;
