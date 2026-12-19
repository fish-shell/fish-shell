#!/usr/bin/env python3
# A soft-wrapped autosuggestion hides the right prompt. Clearing to the end of a
# line that reaches the last column cancels the terminal's pending wrap, so the
# next character overwrites the last column instead of starting the next line.
from pexpect_helper import SpawnedProc
import os
import re

env = os.environ.copy()
env["TERM"] = "not-dumb"
env["FISH_TEST_NO_RECURRENT_QUERIES"] = ""
sp = SpawnedProc(env=env, dimensions=(10, 30))
send, sendline = sp.send, sp.sendline


def expect_prompt():
    sp.expect_prompt()
    # Leave room below the prompt, so the autosuggestion may soft-wrap.
    sp.send_cursor_position_report(y=1, x=10)
    sp.send_primary_device_attribute()


expect_prompt()
sendline("function fish_right_prompt; echo RP; end")
expect_prompt()
sendline("echo " + "a" * 40 + "Z")
expect_prompt()

send("e")
sp.expect_str("Z")
drawn = sp.spawn.before
clear_then_text = re.compile(r"\x1b\[K(?:\x1b\[[0-9;]*m)*[^\x1b\r\n]")
assert not clear_then_text.search(drawn), repr(drawn)
