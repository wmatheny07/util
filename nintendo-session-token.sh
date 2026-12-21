#!/usr/bin/env bash
# nintendo-session-token.sh — one-time Nintendo Account sign-in for the Switch
# parental-controls ingest. Prints a long-lived session token to store in 1Password.
#
# Run it in your own terminal (it is interactive):
#   /opt/util/nintendo-session-token.sh
set -eu

docker run --rm -it -e PIP_DISABLE_PIP_VERSION_CHECK=1 python:3.12-slim sh -c '
pip install -q --root-user-action=ignore pynintendoparental==2.7.1 >/dev/null
# Code goes in a file so stdin stays free for pasting the link.
cat > /tmp/login.py <<"PY"
import asyncio, aiohttp
from pynintendoparental.authenticator import Authenticator

async def main():
    async with aiohttp.ClientSession() as session:
        auth = Authenticator(client_session=session)
        print()
        print("1. Open this URL in a browser and sign in with the PARENT Nintendo Account:")
        print()
        print(auth.login_url)
        print()
        print("2. On the \"Select this person\" page, right-click the red button and")
        print("   copy the link (it starts with npf54789befb391a838://).")
        url = input("3. Paste it here: ").strip()
        await auth.async_complete_login(url)
        print()
        print("Signed in. Save this session token in 1Password")
        print("(vault: Peak Precision Data, item: Nintendo Parental, field: session_token):")
        print()
        print(auth.session_token)

asyncio.run(main())
PY
python /tmp/login.py
'
