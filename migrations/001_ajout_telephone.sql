CREATE TABLE IF NOT EXISTS schema_migrations (
    version     VARCHAR(190) NOT NULL,
    applied_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description VARCHAR(255) NOT NULL,
    PRIMARY KEY (version)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE contacts
    ADD COLUMN telephone VARCHAR(30) NULL;

INSERT INTO schema_migrations (version, description)
VALUES ('001_ajout_telephone', 'Ajout de la colonne telephone aux contacts');
