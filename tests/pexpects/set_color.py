#!/usr/bin/env python3
from pexpect_helper import SpawnedProc
import os

env = os.environ.copy()
env["TERM"] = "xterm"

sp = SpawnedProc(env=env)
send, sendline, sleep, expect_prompt, expect_re, expect_str = (
    sp.send,
    sp.sendline,
    sp.sleep,
    sp.expect_prompt,
    sp.expect_re,
    sp.expect_str,
)
expect_prompt()

# See that --print-colors prints the colors colored.
sendline("set_color --print-colors")
# expect_re/expect_str match on a big output blob (so no anchoring with `^..$`),
# ignoring anything between matches (so we need a "\r\n" at both the beginning
# and ending of a line, except that we can't match the same "\r\n" between
# consecutive tests)
expect_str(
    "\x1b[30mblack\x1b[m\r\n"
    "\x1b[34mblue\x1b[m\r\n"
    "\x1b[90mbrblack\x1b[m or \x1b[90mbrgrey\x1b[m\r\n"
    "\x1b[94mbrblue\x1b[m\r\n"
    "\x1b[96mbrcyan\x1b[m\r\n"
    "\x1b[92mbrgreen\x1b[m\r\n"
    "\x1b[95mbrmagenta\x1b[m or \x1b[95mbrpurple\x1b[m\r\n"
    "\x1b[91mbrred\x1b[m\r\n"
    "\x1b[97mbrwhite\x1b[m\r\n"
    "\x1b[93mbryellow\x1b[m or \x1b[93mbrbrown\x1b[m\r\n"
    "\x1b[36mcyan\x1b[m\r\n"
    "\x1b[32mgreen\x1b[m\r\n"
    "\x1b[35mmagenta\x1b[m or \x1b[35mpurple\x1b[m\r\n"
    "\x1b[31mred\x1b[m\r\n"
    "\x1b[37mwhite\x1b[m or \x1b[37mgrey\x1b[m\r\n"
    "\x1b[33myellow\x1b[m or \x1b[33mbrown\x1b[m\r\n"
    "normal\x1b[m\r\n"
)
expect_prompt()

sendline("set_color --background blue --print-colors")
expect_str(
    "\x1b[30;44mblack\x1b[m\r\n"
    "\x1b[37;44mblue\x1b[m\r\n"
    "\x1b[90;44mbrblack\x1b[m or \x1b[90;44mbrgrey\x1b[m\r\n"
    "\x1b[94;44mbrblue\x1b[m\r\n"  # note the blue-on-blue forced to white-on-blue
    "\x1b[96;44mbrcyan\x1b[m\r\n"
    "\x1b[92;44mbrgreen\x1b[m\r\n"
    "\x1b[95;44mbrmagenta\x1b[m or \x1b[95;44mbrpurple\x1b[m\r\n"
    "\x1b[91;44mbrred\x1b[m\r\n"
    "\x1b[97;44mbrwhite\x1b[m\r\n"
    "\x1b[93;44mbryellow\x1b[m or \x1b[93;44mbrbrown\x1b[m\r\n"
    "\x1b[36;44mcyan\x1b[m\r\n"
    "\x1b[32;44mgreen\x1b[m\r\n"
    "\x1b[35;44mmagenta\x1b[m or \x1b[35;44mpurple\x1b[m\r\n"
    "\x1b[31;44mred\x1b[m\r\n"
    "\x1b[37;44mwhite\x1b[m or \x1b[37;44mgrey\x1b[m\r\n"
    "\x1b[33;44myellow\x1b[m or \x1b[33;44mbrown\x1b[m\r\n"
    "\x1b[44mnormal\x1b[m\r\n"
)
expect_prompt()

# This used to crash
sendline("set_color --print-colors --background normal")
expect_str(
    "\x1b[30mblack\x1b[m\r\n"
    "\x1b[34mblue\x1b[m\r\n"
    "\x1b[90mbrblack\x1b[m or \x1b[90mbrgrey\x1b[m\r\n"
    "\x1b[94mbrblue\x1b[m\r\n"
    "\x1b[96mbrcyan\x1b[m\r\n"
    "\x1b[92mbrgreen\x1b[m\r\n"
    "\x1b[95mbrmagenta\x1b[m or \x1b[95mbrpurple\x1b[m\r\n"
    "\x1b[91mbrred\x1b[m\r\n"
    "\x1b[97mbrwhite\x1b[m\r\n"
    "\x1b[93mbryellow\x1b[m or \x1b[93mbrbrown\x1b[m\r\n"
    "\x1b[36mcyan\x1b[m\r\n"
    "\x1b[32mgreen\x1b[m\r\n"
    "\x1b[35mmagenta\x1b[m or \x1b[35mpurple\x1b[m\r\n"
    "\x1b[31mred\x1b[m\r\n"
    "\x1b[37mwhite\x1b[m or \x1b[37mgrey\x1b[m\r\n"
    "\x1b[33myellow\x1b[m or \x1b[33mbrown\x1b[m\r\n"
    "normal\x1b[m\r\n"
)
expect_prompt()

# ENABLE RGB MODE - turn this off if you want to test anything after this!
sendline("set -g fish_term24bit 1")
expect_prompt()

# See that --print-colors prints the given colors.
sendline("set_color --print-colors ff0 red")
# fmt: off
expect_str(
    "\x1b[38;2;255;255;0mff0\x1b[m\r\n"
    "\x1b[31mred\x1b[m\r\n"
)
# fmt: on
expect_prompt()
