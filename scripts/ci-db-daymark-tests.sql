begin;
insert into auth.users(id,raw_user_meta_data) values('10000000-0000-0000-0000-000000000001','{"display_name":"Daymark User A"}'),('10000000-0000-0000-0000-000000000002','{"display_name":"Daymark User B"}');
insert into public.spaces(id,name,kind,owner_id) values('10000000-0000-0000-0000-000000000101','A private space','personal','10000000-0000-0000-0000-000000000001');
insert into public.space_members(space_id,user_id,role) values('10000000-0000-0000-0000-000000000101','10000000-0000-0000-0000-000000000001','owner');
insert into public.tasks(space_id,created_by,title) values('10000000-0000-0000-0000-000000000101','10000000-0000-0000-0000-000000000001','Private task');
set role authenticated;select set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000002',false);
do $$ declare n integer;begin select count(*) into n from public.tasks;if n<>0 then raise exception 'Cross-user read of Daymark task';end if;begin insert into public.tasks(space_id,created_by,title) values('10000000-0000-0000-0000-000000000101','10000000-0000-0000-0000-000000000002','Cross-space write');raise exception 'Cross-space write unexpectedly succeeded';exception when insufficient_privilege then null;end;end $$;
reset role;rollback;
