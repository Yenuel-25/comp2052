-- =====================================================
-- RECIPESHARE DATABASE
-- Red social de recetas - Creado para tutorial educativo
-- =====================================================

DROP DATABASE IF EXISTS recipeshare_db;

CREATE DATABASE recipeshare_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE recipeshare_db;

-- =====================================================
-- TABLA: USUARIOS
-- =====================================================
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL COMMENT 'Nombre del usuario',
  email VARCHAR(150) NOT NULL UNIQUE COMMENT 'Email único',
  password_hash VARCHAR(255) NOT NULL COMMENT 'Hash SHA-256 de contraseña',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de creación'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de usuarios registrados en RecipeShare';

CREATE INDEX idx_users_email ON users(email);

-- =====================================================
-- TABLA: RECETAS
-- =====================================================
CREATE TABLE recipes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL COMMENT 'ID del autor',
  title VARCHAR(150) NOT NULL COMMENT 'Título de la receta',
  description VARCHAR(500) NOT NULL COMMENT 'Descripción breve',
  ingredients TEXT NOT NULL COMMENT 'Ingredientes (separados por línea)',
  steps TEXT NOT NULL COMMENT 'Pasos de preparación',
  prep_minutes INT NOT NULL COMMENT 'Tiempo en minutos',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de publicación',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Última actualización',

  CONSTRAINT fk_recipes_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

  CONSTRAINT chk_prep_minutes
    CHECK (prep_minutes > 0),

  CONSTRAINT chk_title_length
    CHECK (LENGTH(title) >= 3),

  CONSTRAINT chk_description_length
    CHECK (LENGTH(description) >= 10)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de recetas compartidas por usuarios';

CREATE INDEX idx_recipes_user_id ON recipes(user_id);
CREATE INDEX idx_recipes_created_at ON recipes(created_at DESC);
CREATE FULLTEXT INDEX idx_recipes_fulltext ON recipes(title, description);

-- =====================================================
-- TABLA: LIKES EN RECETAS
-- =====================================================
CREATE TABLE recipe_likes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL COMMENT 'Usuario que da like',
  recipe_id INT NOT NULL COMMENT 'Receta a la que le dan like',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha del like',

  CONSTRAINT fk_likes_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

  CONSTRAINT fk_likes_recipe
    FOREIGN KEY (recipe_id) REFERENCES recipes(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

  CONSTRAINT uq_user_recipe_like UNIQUE (user_id, recipe_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de likes/votos en recetas';

CREATE INDEX idx_likes_recipe_id ON recipe_likes(recipe_id);
CREATE INDEX idx_likes_user_id ON recipe_likes(user_id);

-- =====================================================
-- TABLA: RECETAS FAVORITAS
-- =====================================================
CREATE TABLE favorites (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL COMMENT 'Usuario que guardó',
  recipe_id INT NOT NULL COMMENT 'Receta guardada',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de guardado',

  CONSTRAINT fk_favorites_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

  CONSTRAINT fk_favorites_recipe
    FOREIGN KEY (recipe_id) REFERENCES recipes(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

  CONSTRAINT uq_user_recipe_favorite UNIQUE (user_id, recipe_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de recetas marcadas como favoritas';

CREATE INDEX idx_favorites_user_id ON favorites(user_id);
CREATE INDEX idx_favorites_recipe_id ON favorites(recipe_id);

-- =====================================================
-- DATOS DE EJEMPLO (OPCIONAL)
-- =====================================================

-- Usuarios de prueba
INSERT INTO users (name, email, password_hash) VALUES
('Juan Pérez', 'juan@example.com', '$2b$12$H8qhk8L5.vR1KlnqJ8zX.uMYjf8W3.8K8K8K8K8K8K8K8K8K8K8K8K'),
('María García', 'maria@example.com', '$2b$12$H8qhk8L5.vR1KlnqJ8zX.uMYjf8W3.8K8K8K8K8K8K8K8K8K8K8K8K'),
('Carlos López', 'carlos@example.com', '$2b$12$H8qhk8L5.vR1KlnqJ8zX.uMYjf8W3.8K8K8K8K8K8K8K8K8K8K8K8K');

-- Recetas de ejemplo
INSERT INTO recipes (user_id, title, description, ingredients, steps, prep_minutes) VALUES
(1, 'Pasta a la Carbonara', 'Clásica receta italiana de pasta cremosa',
'400g pasta\n200g panceta\n4 huevos\n100g queso pecorino\nSal y pimienta',
'1. Cocina la pasta\n2. Fríe la panceta\n3. Mezcla huevos con queso\n4. Combina todo',
25),

(2, 'Tacos al Pastor', 'Tacos tradicionales mexicanos con carne marinada',
'500g carne de cerdo\n8 tortillas\nPiña\nCebolla\nCilantro',
'1. Marina la carne 2 horas\n2. Cocina a fuego alto\n3. Sirve con piña\n4. Decora con cilantro',
45),

(3, 'Arroz con Pollo', 'Plato completo con arroz y pollo tierno',
'600g pechuga de pollo\n300g arroz\n1 cebolla\n2 dientes ajo\nCaldo de pollo',
'1. Sofríe el pollo\n2. Agrega verduras\n3. Incorpora el arroz\n4. Cocina 20 minutos',
40);

-- Likes de ejemplo
INSERT INTO recipe_likes (user_id, recipe_id) VALUES
(1, 2),
(2, 1),
(2, 3),
(3, 1),
(3, 2);

-- Favoritos de ejemplo
INSERT INTO favorites (user_id, recipe_id) VALUES
(1, 2),
(2, 1),
(3, 1),
(3, 2);

-- =====================================================
-- RESUMEN DE TABLAS
-- =====================================================
-- users: 3 usuarios
-- recipes: 3 recetas
-- recipe_likes: 5 likes
-- favorites: 4 favoritos
