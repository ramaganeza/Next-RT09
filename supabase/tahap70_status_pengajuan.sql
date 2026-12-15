-- Tahap 70: warga melihat progres pengajuan (laporan, pesanan, usaha, sewa) di Notifikasi Area Warga,
-- dan foto usaha bisa dikirim saat "Daftarkan usaha".
-- Tempel SELURUH isi berkas ini di Supabase > SQL Editor (query baru), klik Run. Aman dijalankan berulang.

-- 1) Kirim masukan: batas 6000 huruf tetap untuk laporan/pesanan/sewa, usaha (dengan foto) boleh sampai 120000.
create or replace function public.kirim_masukan(p_jenis text, p_data jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_id text;
begin
  if p_jenis is null or p_jenis not in ('laporan','pesanan','umkm','sewa') then
    return jsonb_build_object('error','jenis_tidak_valid');
  end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object'
     or length(p_data::text) > (case when p_jenis = 'umkm' then 120000 else 6000 end) then
    return jsonb_build_object('error','data_tidak_valid');
  end if;
  if (select count(*) from public.docs where coll = 'masukan' and updated_at > now() - interval '1 hour') >= 60 then
    return jsonb_build_object('error','terlalu_sering');
  end if;
  v_id := 'm-' || floor(extract(epoch from clock_timestamp()) * 1000)::bigint::text || '-' || substr(md5(random()::text), 1, 5);
  insert into public.docs(coll, id, data, updated_at)
  values ('masukan', v_id,
    jsonb_build_object('jenis', p_jenis, 'status', 'baru', 'dibuat', to_char(now() at time zone 'utc', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'), 'isi', p_data),
    now());
  return jsonb_build_object('ok', true, 'id', v_id);
end $$;
revoke all on function public.kirim_masukan(text,jsonb) from public;
grant execute on function public.kirim_masukan(text,jsonb) to anon, authenticated;

-- 2) Status pengajuan milik satu keluarga (dicocokkan lewat No. KK saat login, atau No. HP terdaftar).
create or replace function public.status_pengajuan_warga(p_kk text, p_nik text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare d jsonb := public._warga_cek(p_kk,p_nik); v_kk text := regexp_replace(coalesce(p_kk,''),'\D','','g'); v_hp text; r jsonb;
begin
  if d ? 'error' then return d; end if;
  v_hp := right(regexp_replace(coalesce(d->>'hp',''),'\D','','g'),9);
  select coalesce(jsonb_agg(t.x order by t.dibuat desc),'[]'::jsonb) into r from (
    select data->>'dibuat' as dibuat,
      jsonb_build_object('id',id,'jenis',data->>'jenis','status',data->>'status','dibuat',data->>'dibuat',
        'isi',jsonb_build_object('produk',data#>>'{isi,produk}','kategori',data#>>'{isi,kategori}','aset',data#>>'{isi,aset}','nama',data#>>'{isi,nama}','tanggal',data#>>'{isi,tanggal}')) as x
    from docs
    where coll = 'masukan'
      and ( data#>>'{isi,kk}' = v_kk
         or (length(v_hp) >= 8 and right(regexp_replace(coalesce(data#>>'{isi,hp}', data#>>'{isi,wa}', ''),'\D','','g'),9) = v_hp) )
    order by data->>'dibuat' desc limit 12) t;
  return r;
end $$;
grant execute on function public.status_pengajuan_warga(text,text) to anon, authenticated;
