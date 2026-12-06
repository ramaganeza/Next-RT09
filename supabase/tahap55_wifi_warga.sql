-- Tahap 55: Wi-Fi warga. Nama jaringan + password hanya terbaca setelah login KK (fungsi ini), tidak lewat pengaturan publik.
-- Jalankan di Supabase > SQL Editor. Aman diulang. Data diisi pengurus di Pengaturan > Wi-Fi warga (tersimpan di rahasia/wifi).
create or replace function public.wifi_warga(p_kk text, p_nik text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare d jsonb := public._warga_cek(p_kk,p_nik); w jsonb;
begin
  if d ? 'error' then return d; end if;
  select data into w from docs where coll='rahasia' and id='wifi';
  if w is null then return '{}'::jsonb; end if;
  return jsonb_build_object('ssid',coalesce(w->>'ssid',''),'pass',coalesce(w->>'pass',''),'diganti',coalesce(w->>'diganti',''),'catatan',coalesce(w->>'catatan',''));
end $$;
grant execute on function public.wifi_warga(text,text) to anon, authenticated;
