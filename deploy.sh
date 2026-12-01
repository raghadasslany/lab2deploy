#!/bin/sh
mkdir -p candyshop && cd candyshop
cat > docker-compose.yml <<'EOF_doc'
services:
  frontend:
    image: raghadasslany/candyshop-frontend
    ports: ["80:80"]
    depends_on: [users-service, comments-service]
  users-service:
    image: raghadasslany/candyshop-users
    environment: {DB_HOST: users-db, DB_USER: root, DB_PASS: secret, DB_NAME: users_db}
    depends_on: {users-db: {condition: service_healthy}}
  comments-service:
    image: raghadasslany/candyshop-comments
    environment: {DB_HOST: comments-db, DB_USER: root, DB_PASS: secret, DB_NAME: comments_db}
    depends_on: {comments-db: {condition: service_healthy}}
  users-db:
    image: mariadb:10.11
    environment: {MARIADB_ROOT_PASSWORD: secret, MARIADB_DATABASE: users_db}
    volumes: ["users-data:/var/lib/mysql", "./users-init.sql:/docker-entrypoint-initdb.d/init.sql"]
    healthcheck: {test: ["CMD","healthcheck.sh","--connect","--innodb_initialized"], interval: 5s, retries: 20}
  comments-db:
    image: mariadb:10.11
    environment: {MARIADB_ROOT_PASSWORD: secret, MARIADB_DATABASE: comments_db}
    volumes: ["comments-data:/var/lib/mysql", "./comments-init.sql:/docker-entrypoint-initdb.d/init.sql"]
    healthcheck: {test: ["CMD","healthcheck.sh","--connect","--innodb_initialized"], interval: 5s, retries: 20}
volumes:
  users-data:
  comments-data:
EOF_doc
cat > users-init.sql <<'EOF_use'
CREATE TABLE IF NOT EXISTS users (
  id int(11) NOT NULL AUTO_INCREMENT PRIMARY KEY,
  username varchar(255) DEFAULT NULL,
  email varchar(255) DEFAULT NULL,
  password varchar(255) DEFAULT NULL
);
INSERT INTO users (id, username, email, password) VALUES
(1, 'raghad', 'raghadasslany@gmail.com', '$2y$10$guHysJihg0O0RnZIYjg8feBaijeY9bSb8T1O9IuQ3.fr1AhUn23wy'),
(2, 'raghad', 'raghadasslany@gmail.com', '$2y$10$ioWoDpZ862Me9YIqioj26eNwFdBUmMo0Vml/oUKD06HE0u6BXyxZm'),
(3, 'rama', 'rama@gmail.com', '$2y$10$X7upguHw5JNuD01gRwaz5.9LHMwslmYZ8Xx4Xcq85YBLIk36HXemm'),
(4, 'raghad', 'raghad@gmail.com', '$2y$10$K5FXYIHQ016uyjn4ji9g/O0SomRVm9mnBbb1ROlX/PYSXdMJq9yO.');
EOF_use
cat > comments-init.sql <<'EOF_com'
CREATE TABLE IF NOT EXISTS comments (
  id int(11) NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name varchar(100) DEFAULT NULL,
  email varchar(100) DEFAULT NULL,
  message text DEFAULT NULL,
  created_at timestamp NOT NULL DEFAULT current_timestamp()
);
INSERT INTO comments (id, name, email, message, created_at) VALUES
(1, 'rama', 'rama@gmail.com', 'gummies are delicious.', '2025-07-29 18:44:15'),
(2, 'Sara', 'sara@gmail.com', 'I Love Candies.', '2025-07-29 18:51:38'),
(3, 'raghad', 'raghad@gmail.com', 'yummy', '2025-07-29 18:52:56');
EOF_com
docker compose up -d
