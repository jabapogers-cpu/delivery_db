CREATE TABLE restaurant (
    restaurant_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    rating NUMERIC(2, 1) CHECK (rating BETWEEN 0 AND 5),
    status VARCHAR(20) CHECK (status IN ('open', 'closed', 'suspended')),
    opening_time TIME,
    closing_time TIME
);

CREATE TABLE client (
    client_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    registration_date TIMESTAMP DEFAULT NOW(),
    status VARCHAR(20) CHECK (status IN ('active', 'blocked'))
);

CREATE TABLE address (
    address_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES client (client_id) ON DELETE CASCADE,
    city VARCHAR(50) NOT NULL,
    street VARCHAR(100) NOT NULL,
    house VARCHAR(20) NOT NULL,
    apartment VARCHAR(20),
    comment TEXT,
    is_default BOOLEAN DEFAULT FALSE
);

CREATE TABLE category (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT
);

CREATE TABLE menu (
    menu_id SERIAL PRIMARY KEY,
    restaurant_id INT NOT NULL REFERENCES restaurant (restaurant_id) ON DELETE CASCADE,
    version VARCHAR(50) NOT NULL,
    date_from DATE,
    date_to DATE,
    is_active BOOLEAN DEFAULT TRUE,
    CHECK (date_to >= date_from)
);

CREATE INDEX idx_menu_active ON menu (restaurant_id, is_active);

CREATE TABLE dish (
    dish_id SERIAL PRIMARY KEY,
    menu_id INT NOT NULL REFERENCES menu (menu_id) ON DELETE CASCADE,
    category_id INT NOT NULL REFERENCES category (category_id) ON DELETE RESTRICT,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    weight_g INT,
    calories INT,
    is_available BOOLEAN DEFAULT TRUE
);

CREATE TABLE promocode (
    promo_id SERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    discount_type VARCHAR(20) CHECK (discount_type IN ('percent', 'fixed')),
    value NUMERIC(10, 2) CHECK (value > 0),
    date_from DATE,
    date_to DATE,
    usage_limit INT,
    used_count INT DEFAULT 0,
    CHECK (date_to >= date_from),
    CHECK (used_count <= usage_limit)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES client (client_id) ON DELETE RESTRICT,
    address_id INT NOT NULL REFERENCES address (address_id) ON DELETE RESTRICT,
    restaurant_id INT NOT NULL REFERENCES restaurant (restaurant_id) ON DELETE RESTRICT,
    promo_id INT REFERENCES promocode (promo_id) ON DELETE SET NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    status VARCHAR(30) DEFAULT 'new'
        CHECK (status IN ('new', 'cooking', 'delivering', 'done', 'cancelled', 'paid')),
    total_dishes NUMERIC(10, 2) NOT NULL,
    discount_amount NUMERIC(10, 2) DEFAULT 0,
    total_amount NUMERIC(10, 2) NOT NULL CHECK (total_amount >= 0)
);

CREATE TABLE order_item (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders (order_id) ON DELETE CASCADE,
    dish_id INT NOT NULL REFERENCES dish (dish_id) ON DELETE RESTRICT,
    quantity INT CHECK (quantity > 0),
    price_at_moment NUMERIC(10, 2) NOT NULL CHECK (price_at_moment > 0)
);

CREATE TABLE courier (
    courier_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    transport VARCHAR(50),
    rating NUMERIC(2, 1) CHECK (rating BETWEEN 0 AND 5),
    status VARCHAR(20) CHECK (status IN ('free', 'busy', 'offline')),
    hire_date DATE NOT NULL
);

CREATE TABLE delivery (
    delivery_id SERIAL PRIMARY KEY,
    order_id INT UNIQUE NOT NULL REFERENCES orders (order_id) ON DELETE RESTRICT,
    courier_id INT NOT NULL REFERENCES courier (courier_id) ON DELETE RESTRICT,
    assigned_at TIMESTAMP,
    delivered_at TIMESTAMP,
    distance_km NUMERIC(5, 2),
    status VARCHAR(20) CHECK (status IN ('assigned', 'in_transit', 'delivered', 'failed'))
);

CREATE TABLE payment (
    payment_id SERIAL PRIMARY KEY,
    order_id INT UNIQUE NOT NULL REFERENCES orders (order_id) ON DELETE RESTRICT,
    method VARCHAR(30) CHECK (method IN ('card', 'cash', 'online')),
    amount NUMERIC(10, 2) CHECK (amount > 0),
    payment_date TIMESTAMP DEFAULT NOW(),
    status VARCHAR(20) CHECK (status IN ('pending', 'success', 'failed'))
);
