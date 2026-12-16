-- DEVELOPMENT ONLY: storage profiles for the MinIO from deploy/compose/dev/compose.services.katta.yaml, applied by Hub's Flyway in quarkus:dev only (see `%dev.quarkus.flyway.locations`).
-- Repeatable migration: rerun whenever this file changes. Fixed ids and ON CONFLICT DO NOTHING keep existing rows (e.g. edited or archived in the UI) untouched; a deleted profile is re-added.
-- Adjust this file when a migration changes the storage profile tables, otherwise dev mode fails to start.

INSERT INTO "storage_profile" ("id", "name", "archived", "protocol")
VALUES ('00000000-0000-4000-8000-00000000d001', 'MinIO S3 STS', false, 'S3STS'),
       ('00000000-0000-4000-8000-00000000d002', 'MinIO S3 static', false, 'S3STATIC')
ON CONFLICT ("id") DO NOTHING;

INSERT INTO "storage_profile_s3_static" ("id", "endpoint", "path_style_access_enabled", "storage_class", "region", "regions", "bucket_prefix")
VALUES ('00000000-0000-4000-8000-00000000d001', 'http://localhost:9100', true, 'STANDARD', 'eu-central-1',
        '{eu-west-1,eu-west-2,eu-west-3,eu-north-1,eu-south-1,eu-south-2,eu-central-1,eu-central-2}', 'katta-'),
       ('00000000-0000-4000-8000-00000000d002', 'http://localhost:9100', true, 'STANDARD', 'eu-central-1', '{}', 'katta-')
ON CONFLICT ("id") DO NOTHING;

-- role ARNs of MinIO's OIDC providers cryptomator, cryptomatorhub and cryptomatorvaults (registered by minio-setup): arn:minio:iam:::role/ + base64url(sha1(client id))
INSERT INTO "storage_profile_s3_sts" ("id", "sts_role_create_bucket_client", "sts_role_create_bucket_hub", "sts_endpoint", "sts_role_access_bucket_assume_role_with_web_identity")
VALUES ('00000000-0000-4000-8000-00000000d001',
        'arn:minio:iam:::role/IqZpDC5ahW_DCAvZPZA4ACjEnDE',
        'arn:minio:iam:::role/HGKdlY4eFFsXVvJmwlMYMhmbnDE',
        'http://localhost:9100',
        'arn:minio:iam:::role/Hdms6XDZ6oOpuWYI3gu4gmgHN94')
ON CONFLICT ("id") DO NOTHING;
