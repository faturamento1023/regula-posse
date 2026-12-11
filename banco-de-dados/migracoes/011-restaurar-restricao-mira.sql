-- MIGRACAO-011-INICIO
-- Restaura a verificacao de perfil da migracao 003, perdida na 009.
create or replace function public.mira_lote(p_de date default null, p_ate date default null)
returns setof public.vw_mira
language plpgsql stable security definer set search_path = public, pg_temp as $$
begin
  if not public.tem_papel('admin','regulador') then
    raise exception 'Acesso à exportação MIRA restrito à regulação.' using errcode = '42501';
  end if;
  return query
    select * from public.vw_mira
     where codigo_procedimento is not null
       and identificador_paciente is not null
       and cnes_solicitante is not null
       and motivo_solicitacao is not null
       and (p_de is null or atualizado_em::date >= p_de)
       and (p_ate is null or atualizado_em::date <= p_ate)
     order by atualizado_em;
end
$$;
revoke all on function public.mira_lote(date,date) from public, anon;
grant execute on function public.mira_lote(date,date) to authenticated;
-- MIGRACAO-011-FIM
