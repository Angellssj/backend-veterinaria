-- La URL elegida en React se conserva al recargar y editar el producto.
ALTER TABLE products ADD COLUMN image_url VARCHAR(2048);
