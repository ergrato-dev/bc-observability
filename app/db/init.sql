-- Esquema y datos iniciales de la tienda. PostgreSQL lo ejecuta una sola vez,
-- cuando el volumen de datos está vacío (docker-entrypoint-initdb.d).

CREATE TABLE categories (
    id   serial PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE products (
    id          serial PRIMARY KEY,
    name        text           NOT NULL,
    description text           NOT NULL,
    price       numeric(10, 2) NOT NULL CHECK (price > 0),
    stock       integer        NOT NULL CHECK (stock >= 0),
    category_id integer        NOT NULL REFERENCES categories (id)
);

CREATE TABLE orders (
    id         bigserial PRIMARY KEY,
    email      text           NOT NULL,
    total      numeric(12, 2) NOT NULL,
    status     text           NOT NULL CHECK (status IN ('paid', 'payment_failed')),
    created_at timestamptz    NOT NULL DEFAULT now()
);

CREATE TABLE order_items (
    id         bigserial PRIMARY KEY,
    order_id   bigint         NOT NULL REFERENCES orders (id),
    product_id integer        NOT NULL,
    quantity   integer        NOT NULL CHECK (quantity > 0),
    price      numeric(10, 2) NOT NULL
);

-- Descripción de cada tabla y columna. smoke-test.sh falla si falta alguna.
COMMENT ON TABLE categories IS 'Categorías del catálogo.';
COMMENT ON COLUMN categories.id IS 'Identificador de la categoría.';
COMMENT ON COLUMN categories.name IS 'Nombre visible, único.';

COMMENT ON TABLE products IS 'Productos a la venta. Los sirve el servicio catalogo.';
COMMENT ON COLUMN products.id IS 'Identificador del producto.';
COMMENT ON COLUMN products.name IS 'Nombre visible.';
COMMENT ON COLUMN products.description IS 'Descripción para el cliente; la búsqueda ?q= también la lee.';
COMMENT ON COLUMN products.price IS 'Precio unitario en la moneda de la tienda, mayor que 0.';
COMMENT ON COLUMN products.stock IS 'Unidades disponibles, 0 o más. Baja al reservar y sube al liberar.';
COMMENT ON COLUMN products.category_id IS 'Categoría del producto (categories.id).';

COMMENT ON TABLE orders IS 'Pedidos del checkout, cobrados o no. Los escribe el servicio pedidos.';
COMMENT ON COLUMN orders.id IS 'Identificador del pedido.';
COMMENT ON COLUMN orders.email IS 'Correo del cliente. Dato personal, sin cifrar: nunca va a logs, métricas ni trazas.';
COMMENT ON COLUMN orders.total IS 'Importe total en la moneda de la tienda.';
COMMENT ON COLUMN orders.status IS 'Resultado del cobro: paid o payment_failed.';
COMMENT ON COLUMN orders.created_at IS 'Momento en que se guardó el pedido, con zona horaria.';

COMMENT ON TABLE order_items IS 'Líneas de cada pedido.';
COMMENT ON COLUMN order_items.id IS 'Identificador de la línea.';
COMMENT ON COLUMN order_items.order_id IS 'Pedido al que pertenece (orders.id).';
COMMENT ON COLUMN order_items.product_id IS 'Producto comprado (products.id). Sin clave foránea: pedidos no depende de las tablas de catalogo.';
COMMENT ON COLUMN order_items.quantity IS 'Unidades compradas, mayor que 0.';
COMMENT ON COLUMN order_items.price IS 'Precio unitario en el momento de la compra, en la moneda de la tienda.';

INSERT INTO categories (name) VALUES
    ('Café'), ('Té'), ('Cacao'), ('Tazas'), ('Molinos'), ('Cafeteras'), ('Filtros'), ('Termos');

-- 500 productos deterministas: mismo catálogo en cada máquina.
-- Stock alto para que el tráfico de fondo no lo agote en días.
INSERT INTO products (name, description, price, stock, category_id)
SELECT
    (ARRAY['Café', 'Té', 'Cacao', 'Taza', 'Molino', 'Cafetera', 'Filtro', 'Termo'])[1 + i % 8]
        || ' ' || (ARRAY['clásico', 'orgánico', 'premium', 'de origen', 'artesanal'])[1 + i % 5]
        || ' ' || i,
    'Producto ' || (ARRAY['ligero', 'intenso', 'equilibrado', 'aromático'])[1 + i % 4]
        || ' seleccionado para la tienda, lote ' || (1000 + i),
    5 + (i * 37 % 9500) / 100.0,
    1000000,
    1 + i % 8
FROM generate_series(1, 500) AS i;
