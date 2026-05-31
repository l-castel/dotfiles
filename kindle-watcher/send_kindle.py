#!/usr/bin/env python3
import argparse
import smtplib
import ssl
import os
import sys
from email.mime.multipart import MIMEMultipart
from email.mime.base import MIMEBase
from email.mime.text import MIMEText
from email import encoders


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--from", dest="from_addr", required=True)
    parser.add_argument("--to", required=True)
    parser.add_argument("--subject", default="Convert")
    parser.add_argument("--attachment", required=True)
    parser.add_argument("--smtp-server", default="127.0.0.1")
    parser.add_argument("--smtp-port", type=int, default=1025)
    parser.add_argument("--user", required=True)
    parser.add_argument("--password", required=True)
    parser.add_argument("--tls", choices=["yes", "no"], default="yes")
    args = parser.parse_args()

    msg = MIMEMultipart()
    msg["From"] = args.from_addr
    msg["To"] = args.to
    msg["Subject"] = args.subject
    msg.attach(MIMEText(""))

    part = MIMEBase("application", "octet-stream")
    with open(args.attachment, "rb") as f:
        part.set_payload(f.read())
    encoders.encode_base64(part)
    fname = os.path.basename(args.attachment)
    part.add_header("Content-Disposition", f'attachment; filename="{fname}"')
    msg.attach(part)

    try:
        with smtplib.SMTP(args.smtp_server, args.smtp_port, timeout=30) as server:
            if args.tls == "yes":
                # Proton Bridge uses a self-signed cert on localhost
                ctx = ssl.create_default_context()
                ctx.check_hostname = False
                ctx.verify_mode = ssl.CERT_NONE
                server.starttls(context=ctx)
            server.login(args.user, args.password)
            server.send_message(msg)
        print("Sent successfully", file=sys.stderr)
    except Exception as e:
        print(f"SMTP error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
