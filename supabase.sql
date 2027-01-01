-- Jalankan melalui Supabase SQL Editor.
CREATE TYPE status_servis AS ENUM ('diterima', 'dikerjakan', 'selesai', 'diambil');

CREATE TABLE IF NOT EXISTS public.servis (
  kode TEXT PRIMARY KEY CHECK (kode ~ '^SV[0-9]{3,}$'),
  perangkat TEXT NOT NULL,
  keluhan TEXT NOT NULL,
  status status_servis NOT NULL DEFAULT 'diterima',
  perkiraan_biaya NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (perkiraan_biaya >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.admin_users (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE
);

CREATE OR REPLACE FUNCTION public.is_servistrack_admin()
RETURNS BOOLEAN LANGUAGE SQL SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.admin_users WHERE user_id = auth.uid());
$$;

ALTER TABLE public.servis ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;

-- Data servis hanya berisi informasi non-identitas yang memang ditampilkan pada pelacakan.
CREATE POLICY "public_can_read_service_status" ON public.servis
  FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "admin_can_insert_services" ON public.servis
  FOR INSERT TO authenticated WITH CHECK (public.is_servistrack_admin());
CREATE POLICY "admin_can_update_services" ON public.servis
  FOR UPDATE TO authenticated USING (public.is_servistrack_admin()) WITH CHECK (public.is_servistrack_admin());
CREATE POLICY "admin_can_delete_services" ON public.servis
  FOR DELETE TO authenticated USING (public.is_servistrack_admin());

-- Admin hanya dapat membaca daftar admin miliknya sendiri.
CREATE POLICY "admin_can_read_own_record" ON public.admin_users
  FOR SELECT TO authenticated USING (user_id = auth.uid());

-- Menolak perubahan status yang melompati tahapan, termasuk jika request dikirim di luar aplikasi.
CREATE OR REPLACE FUNCTION public.validate_service_status_transition()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.status IS DISTINCT FROM OLD.status THEN
    IF NOT (
      (OLD.status = 'diterima' AND NEW.status = 'dikerjakan') OR
      (OLD.status = 'dikerjakan' AND NEW.status = 'selesai') OR
      (OLD.status = 'selesai' AND NEW.status = 'diambil')
    ) THEN
      RAISE EXCEPTION 'Status servis harus berubah satu tahap secara berurutan.';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS service_status_transition ON public.servis;
CREATE TRIGGER service_status_transition BEFORE UPDATE ON public.servis
FOR EACH ROW EXECUTE FUNCTION public.validate_service_status_transition();

INSERT INTO public.servis (kode, perangkat, keluhan, status, perkiraan_biaya) VALUES
('SV001','ASUS VivoBook','Tidak bisa menyala','diterima',350000),
('SV002','Acer Aspire','Keyboard rusak','dikerjakan',250000),
('SV003','Lenovo ThinkPad','Laptop lambat','selesai',200000),
('SV004','HP Pavilion','Layar berkedip','diambil',450000),
('SV005','ASUS TUF','Overheat','diterima',300000),
('SV006','Dell Inspiron','Baterai tidak mengisi','dikerjakan',400000),
('SV007','Lenovo IdeaPad','Windows error','selesai',150000),
('SV008','Acer Nitro','Tidak ada tampilan','diterima',500000)
ON CONFLICT (kode) DO NOTHING;

-- Setelah membuat user melalui Supabase Authentication > Users,
-- masukkan UUID user admin tersebut:
-- INSERT INTO public.admin_users (user_id) VALUES ('UUID-USER-ADMIN');
