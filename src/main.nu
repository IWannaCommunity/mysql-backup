let backup_time = ((((date now) - 2020-01-01T00:00:00-00:00 | into int) / 1000) / 1000 ) / 1000 | math round; 

mkdir /var/backups;
mkdir /var/backups/mysql;

mydumper --user $env.MYSQL_USER --password $env.MYSQL_PASS --host $env.MYSQL_HOST --port $env.MYSQL_HOST_PORT --database $env.MYSQL_TARGET_DATABASE --outputdir /var/backups/mysql --threads 2 --rows 1000000 --skip-ddl-locks --trx-tables=0;

mydumper --version | save /var/backups/mysql/.__MYDUMPER.META
rclone --version | save /var/backups/mysql/.__RCLONE.META
zstd --version | save /var/backups/mysql/.__ZSTD.META

rclone config create S3_DESTINATION s3 provider=$"($env.S3_PROVIDER)" access_key_id=$"($env.S3_ACCESS_KEY)" secret_access_key=$"($env.S3_SECRET_KEY)" endpoint=$"($env.S3_ENDPOINT)" acl=private region=$"($env.S3_REGION)" --non-interactive;

rclone copy --verbose --checksum --bwlimit 2M --transfers 1 --checkers 2 --s3-upload-concurrency 1 --retries 10 --low-level-retries 20 /var/backups/mysql $"S3_DESTINATION:$($env.S3_BUCKET):$($backup_time)";

rclone check --verbose --download /var/backups/mysql $"S3_DESTINATION:($env.S3_BUCKET):($backup_time)";