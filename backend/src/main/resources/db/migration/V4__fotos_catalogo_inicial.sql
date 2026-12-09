-- Fotos locales incluidas en el frontend. Se respetan las fotos ya elegidas.
UPDATE products SET image_url = '/img/productos/alimento-perro.webp' WHERE name = 'Alimento perro adulto' AND image_url IS NULL;
UPDATE products SET image_url = '/img/productos/arena-sanitaria.webp' WHERE name = 'Arena sanitaria premium' AND image_url IS NULL;
UPDATE products SET image_url = '/img/productos/antiparasitario.webp' WHERE name = 'Antiparasitario externo' AND image_url IS NULL;
UPDATE products SET image_url = '/img/productos/snack-dental.webp' WHERE name = 'Snack dental' AND image_url IS NULL;
UPDATE products SET image_url = '/img/productos/shampoo.webp' WHERE name = 'Shampoo hipoalergénico' AND image_url IS NULL;
UPDATE products SET image_url = '/img/productos/vitaminas.webp' WHERE name = 'Vitaminas multiespecie' AND image_url IS NULL;
