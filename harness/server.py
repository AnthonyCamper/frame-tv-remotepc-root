# pyright: reportMissingImports=false
"""Disposable SMB2 server with the same literal credential as xrdp."""

from __future__ import annotations

import os

from impacket import smbserver
from impacket.examples import logger
from impacket.ntlm import compute_lmhash, compute_nthash

USERNAME = os.environ.get("LAB_USER", "frame")
PASSWORD = os.environ.get("LAB_PASSWORD", "")
SHARE = os.environ.get("LAB_SHARE", "FRAME")
SHARE_ROOT = "/srv/frame-share"

if not PASSWORD:
    raise SystemExit("LAB_PASSWORD is required")

logger.init(True, False)
server = smbserver.SimpleSMBServer(listenAddress="0.0.0.0", listenPort=445)
server.addShare(SHARE, SHARE_ROOT, "disposable Remote PC lab share", readOnly="yes")
server.setSMB2Support(True)
server.setSMBChallenge("")
server.addCredential(USERNAME, 0, compute_lmhash(PASSWORD), compute_nthash(PASSWORD))
server.start()
