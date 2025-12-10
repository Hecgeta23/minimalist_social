-- ============================================
-- ACTUALIZACIÓN: Agregar campo BIO a profiles
-- ============================================

-- Agregar columna bio a la tabla profiles
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS bio TEXT;

-- Verificar que se agregó correctamente
DO $$
BEGIN
  RAISE NOTICE '✅ Campo bio agregado a la tabla profiles';
END $$;
