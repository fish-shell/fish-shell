#!/usr/bin/env python3
import os
from pathlib import Path
import tempfile

from pexpect_helper import SpawnedProc


def check_autosuggestion(more_recent_entry):
    with tempfile.TemporaryDirectory() as data_home:
        history = Path(data_home, "fish", "fish_history")
        history.parent.mkdir()
        contents = b"- cmd: echo autosuggest-lf-ok\n  when: 1\n" + more_recent_entry
        history.write_bytes(contents)

        sp = SpawnedProc(
            env={**os.environ, "XDG_DATA_HOME": data_home, "TERM": "xterm-256color"}
        )
        try:
            sp.expect_prompt()
            sp.send("echo autosuggest-")
            sp.expect_str("lf-ok")
        finally:
            # Do not accept or run a history entry.
            sp.spawn.close()
        assert history.read_bytes() == contents


# The latest entry must not hide an older valid autosuggestion.
check_autosuggestion(b"")
check_autosuggestion(b"- cmd: echo autosuggest-crlf\r\n  when: 2\r\n")
check_autosuggestion(b"- cmd: echo autosuggest-embedded\rcr\n  when: 2\n")
