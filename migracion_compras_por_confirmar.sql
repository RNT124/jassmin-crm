-- Bandeja "Compras por confirmar": compras armadas por Claude desde WhatsApp
-- (último "resumen de pedido" + captura de Yape), que el equipo confirma en el CRM.
create table if not exists compras_por_confirmar (
  id uuid primary key default gen_random_uuid(),
  creado_en timestamptz default now(),
  lote text,
  creado_por text default 'Claude',
  chat_nombre text,
  cliente_nombre text,
  telefono text,
  items jsonb default '[]'::jsonb,   -- [{texto, prenda_id, prenda_nombre, talla, color, precio, cant}]
  resumen_texto text,                -- el "resumen de pedido" tal cual
  total_prendas numeric default 0,
  yape_monto numeric,
  yape_operacion text,
  yape_fecha text,
  yape_pagador text,
  yape_captura_url text,
  validacion text default 'dudoso',  -- validado | no_encontrado | dudoso
  validacion_nota text,
  envio_pagado boolean default false,
  notas text,
  estado text default 'pendiente',   -- pendiente | confirmada | rechazada
  resuelto_por text,
  resuelto_en timestamptz,
  motivo_rechazo text,
  pedido_id uuid
);
alter table compras_por_confirmar disable row level security;

-- Fotos de las capturas de Yape
insert into storage.buckets (id, name, public) values ('yapes','yapes',true) on conflict do nothing;
create policy "yapes_anon" on storage.objects for all to anon using (bucket_id='yapes') with check (bucket_id='yapes');

-- Captura del Yape RECIBIDO (lado del negocio) subida desde la tarjeta, y quién lo verificó
alter table compras_por_confirmar
  add column if not exists yape_recibido_url text,
  add column if not exists validado_por text,
  add column if not exists validado_en timestamptz;

-- Regularizar pagos antiguos
create table if not exists regularizaciones (
  id uuid primary key default gen_random_uuid(), creado_en timestamptz default now(), lote text, grupo text,
  pedido_id uuid, pedido_numero text, cliente_id uuid, cliente_nombre text, telefono text, saldo numeric,
  items jsonb default '[]'::jsonb, pago_monto numeric, pago_fecha timestamptz, pago_operacion text, pago_pagador text,
  pago_medio text, evidencia text, yape_match text default 'no_encontrado', seguridad text, match_nota text,
  enviado_sugerido boolean default false, envio_nota text, estado text default 'pendiente', enviado_marcado boolean default false,
  resuelto_por text, resuelto_en timestamptz, notas text);
alter table regularizaciones disable row level security;
