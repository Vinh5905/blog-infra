#!/usr/bin/env python3
"""Create the BlogApp dev databases and service accounts on RDS MySQL."""

import argparse
import getpass
import json
import os
import secrets
import warnings
from pathlib import Path
from tempfile import TemporaryDirectory

import pymysql


DATABASES = {
    "userdb": "user",
    "postdb": "post",
    "commentdb": "comment",
}
PRIVILEGES = {
    "service": "SELECT, INSERT, UPDATE, DELETE",
    "migrator": "SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX, REFERENCES",
}


def load_or_create_passwords(path):
    if not path.exists():
        passwords = {
            f"{prefix}_{role}": secrets.token_urlsafe(32) + "aA1!"
            for prefix in DATABASES.values()
            for role in PRIVILEGES
        }
        # Publish the complete file before creating users. A concurrent run can
        # reuse the winning file, and a retry keeps the same credentials.
        with TemporaryDirectory(dir=path.parent) as temporary_directory:
            pending = Path(temporary_directory) / path.name
            with pending.open("x", encoding="utf-8") as stream:
                json.dump(passwords, stream, indent=2)
                stream.write("\n")
            try:
                os.link(pending, path)
            except FileExistsError:
                pass

    return json.loads(path.read_text(encoding="utf-8"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--host", required=True, help="Dev RDS endpoint")
    args = parser.parse_args()

    os.umask(0o077)
    private_dir = Path.home() / ".blogapp-db-dev"
    ca_file = private_dir / "rds-ca.pem"
    if not ca_file.is_file():
        parser.error(f"RDS CA bundle is required at {ca_file}")
    private_dir.chmod(0o700)

    credential_file = private_dir / "mysql-users.json"
    connection_settings = {
        "host": args.host,
        "port": 3306,
        "ssl_ca": str(ca_file),
        "ssl_verify_cert": True,
        "ssl_verify_identity": True,
        "connect_timeout": 10,
        "autocommit": True,
    }

    step = "connect as blogapp_bootstrap"
    with warnings.catch_warnings():
        warnings.simplefilter("error", getpass.GetPassWarning)
        try:
            master_password = getpass.getpass("RDS master password: ")
        except getpass.GetPassWarning:
            raise SystemExit("Run from an interactive terminal for the password prompt.") from None

    try:
        with pymysql.connect(
            **connection_settings,
            user="blogapp_bootstrap",
            password=master_password,
        ) as admin, admin.cursor() as cursor:
            del master_password
            passwords = load_or_create_passwords(credential_file)
            for database, prefix in DATABASES.items():
                step = f"create {database}"
                cursor.execute(
                    f"CREATE DATABASE IF NOT EXISTS `{database}` CHARACTER SET utf8mb4"
                )
                for role, privileges in PRIVILEGES.items():
                    username = f"{prefix}_{role}"
                    password = passwords[username]
                    step = f"create account {username}"
                    cursor.execute(
                        "CREATE USER IF NOT EXISTS %s@%s IDENTIFIED BY %s REQUIRE SSL",
                        (username, "%", password),
                    )
                    step = f"verify password for {username}"
                    with pymysql.connect(
                        **connection_settings, user=username, password=password
                    ):
                        pass
                    step = f"grant access to {database} for {username}"
                    cursor.execute(
                        f"GRANT {privileges} ON `{database}`.* TO %s@%s",
                        (username, "%"),
                    )
                    print(f"OK {database} / {username}")
    except pymysql.MySQLError as error:
        raise SystemExit(f"MySQL error while trying to {step} (code {error.args[0]})") from None


if __name__ == "__main__":
    main()
