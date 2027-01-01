-- Run only AFTER data copy, owner ID mapping, and validation; once per new database.
create trigger profiles_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();

create trigger expenses_updated_at before update on public.expenses
  for each row execute function public.set_updated_at();

create trigger app_settings_updated_at before update on public.app_settings
  for each row execute function public.set_updated_at();

create trigger order_items_compute before insert or update on public.order_items
  for each row execute function public.order_items_compute();

create trigger order_items_sync_parent after insert or update or delete on public.order_items
  for each row execute function public.order_items_sync_parent();

create trigger orders_compute before insert or update on public.orders
  for each row execute function public.orders_compute();

grant usage on schema public to authenticated;
grant select, insert, update, delete on
  public.service_categories, public.expense_categories, public.app_settings,
  public.invoice_counters, public.orders, public.order_items, public.expenses
  to authenticated;
grant select on public.profiles to authenticated;
revoke update on public.profiles from anonymous, authenticated;
grant update (full_name) on public.profiles to authenticated;

-- Pengunjung anonim tidak boleh menyentuh data apa pun.
revoke all on public.profiles, public.service_categories, public.expense_categories,
              public.app_settings, public.invoice_counters, public.orders,
              public.order_items, public.expenses
  from anonymous;

-- Fungsi hanya untuk user yang login (RLS tetap berlaku di dalamnya).
revoke execute on function public.save_order(jsonb)                   from public, anonymous;
revoke execute on function public.get_order(uuid)                     from public, anonymous;
revoke execute on function public.next_invoice_number(date)           from public, anonymous;
grant  execute on function public.next_invoice_number(date)           to authenticated;
revoke execute on function public.get_financial_summary(date, date)   from public, anonymous;
revoke execute on function public.get_daily_series(date, date)        from public, anonymous;
revoke execute on function public.get_outstanding()                   from public, anonymous;
revoke execute on function public.get_balance(date)                   from public, anonymous;
grant  execute on function public.save_order(jsonb)                   to authenticated;
grant  execute on function public.get_order(uuid)                     to authenticated;
grant  execute on function public.get_financial_summary(date, date)   to authenticated;
grant  execute on function public.get_daily_series(date, date)        to authenticated;
grant  execute on function public.get_outstanding()                   to authenticated;
grant  execute on function public.get_balance(date)                   to authenticated;
grant  execute on function public.is_owner()                          to authenticated;

-- ---------------------------------------------------------------------
