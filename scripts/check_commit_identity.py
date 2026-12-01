#!/usr/bin/env python3
"""Commit identity check. No agent lands work unsigned.

Every commit must carry an identity trailer naming the agent that produced it:

    Agent: claude-code
    Agent: antigravity-cli
    Agent: muse
    Agent: devin
    Agent: vesper

Rationale: on 2026-12-01 a forensic trace of the circular Millennium files could not name an
author, because every commit in every repository was authored by the same account. Work that
cannot be attributed cannot be corrected at the source.

  python3 check_commit_identity.py [--range origin/main..HEAD]
Exit 1 on any commit without a valid trailer.
"""
import re, subprocess, sys

TRAILER = re.compile(r'^Agent:\s*([a-z0-9][a-z0-9._-]{1,39})\s*$', re.M | re.I)
SKIP = re.compile(r'^(Merge |Revert |Initial commit|chore\(release\))', re.I)

args = sys.argv[1:]
rng = args[args.index('--range') + 1] if '--range' in args else 'origin/main..HEAD'
out = subprocess.run(['git', 'log', '--format=%H%x1f%an%x1f%s%x1f%b%x1e', rng],
                     capture_output=True, text=True).stdout
if not out.strip():
    print('no commits in range', rng)
    sys.exit(0)

bad, ok = [], 0
for chunk in out.split('\x1e'):
    if not chunk.strip():
        continue
    sha, author, subject, body = (chunk.strip().split('\x1f') + ['', '', ''])[:4]
    if SKIP.search(subject):
        ok += 1
        continue
    m = TRAILER.search(body or '')
    if m:
        ok += 1
    else:
        bad.append((sha[:10], author, subject[:70]))

print(f'commits checked: {ok + len(bad)}, signed: {ok}, unsigned: {len(bad)}')
for sha, author, subj in bad:
    print(f'  UNSIGNED {sha} by {author}: {subj}')
if bad:
    print('\nEvery commit must include a trailer line: Agent: <agent-name>')
    sys.exit(1)
