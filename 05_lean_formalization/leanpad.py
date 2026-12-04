#!/usr/bin/env python3
"""leanpad — scratch-pad Lean checker for res-nova.

Paste Lean code in the browser, get pass/fail + diagnostics back, using the
repo's pinned toolchain and warm Mathlib cache. Nothing touches the repo:
each submission is written to /tmp/leanpad/<sha>.lean and checked with
`lake env lean` from 05_lean_formalization/.

WARNING: this executes arbitrary Lean (including #eval IO). Bind localhost
only unless you know what you're doing.

Usage:
    python3 leanpad.py [--host 127.0.0.1] [--port 8642] [--timeout 600]
"""

import argparse
import hashlib
import json
import os
import subprocess
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = os.path.dirname(os.path.abspath(__file__))
SCRATCH = "/tmp/leanpad"
CACHE = {}
BUSY = threading.Semaphore(2)  # at most 2 concurrent elaborations

INDEX_HTML = """<!doctype html>
<html><head><meta charset="utf-8"><title>leanpad</title>
<style>
body{background:#0a0e14;color:#d7e3f4;font:14px/1.5 ui-monospace,Menlo,monospace;margin:0;padding:24px;max-width:1100px}
h1{color:#57e6d9;font-weight:600;font-size:18px;margin:0 0 4px}
.sub{color:#8aa0bf;font-size:12px;margin-bottom:16px}
textarea{width:100%;height:42vh;background:#0f1622;color:#d7e3f4;border:1px solid #234;border-radius:6px;padding:12px;font:13px/1.45 ui-monospace,monospace;box-sizing:border-box}
button{background:#123;color:#57e6d9;border:1px solid #2a5;border-radius:6px;padding:8px 18px;font:inherit;cursor:pointer;margin:10px 8px 10px 0}
button:hover{background:#1a3}
pre{background:#0f1622;border:1px solid #234;border-radius:6px;padding:12px;white-space:pre-wrap;min-height:3em}
.ok{color:#57e6d9}.err{color:#ff7a90}.dim{color:#8aa0bf}
.examples button{padding:4px 10px;font-size:12px}
</style></head><body>
<h1>leanpad</h1>
<div class="sub">res-nova toolchain · lake env lean · scratch only, nothing is committed</div>
<div class="examples">
examples:
<button onclick="ex(0)">trivial</button>
<button onclick="ex(1)">balanced trit</button>
<button onclick="ex(2)">power series order</button>
<button onclick="ex(3)">axioms print</button>
</div>
<textarea id="code" spellcheck="false"></textarea><br>
<button onclick="check()">check</button>
<span id="meta" class="dim"></span>
<pre id="out" class="dim">// output appears here</pre>
<script>
const EX=[
"theorem hello : 1 + 1 = 2 := rfl\n#print axioms hello",
"inductive Trit | neg | held | pos\ndef balAdd : Trit → Trit → Trit\n  | .held, b => b\n  | a, .held => a\n  | .pos, .pos => .neg\n  | .neg, .neg => .pos\n  | .pos, .neg => .held\n  | .neg, .pos => .held\ntheorem idem : ∀ a, balAdd a a = a ↔ a = .held := by decide",
"import Mathlib.RingTheory.PowerSeries.Order\nopen PowerSeries\nopen scoped PowerSeries\nvariable {R : Type*} [CommRing R] [IsDomain R]\nexample (f g : R⟦X⟧) : (f * g).order = f.order + g.order :=\n  PowerSeries.order_mul f g",
"import Mathlib.RingTheory.PowerSeries.Order\nopen PowerSeries\nopen scoped PowerSeries\n#check PowerSeries.orderHom\n#check PowerSeries.constantCoeff\n#check PowerSeries.trunc"
];
function ex(i){document.getElementById('code').value=EX[i]}
async function check(){
 const code=document.getElementById('code').value;
 const out=document.getElementById('out'), meta=document.getElementById('meta');
 out.className='dim'; out.textContent='elaborating…'; meta.textContent='';
 const t0=performance.now();
 try{
  const r=await fetch('/api/check',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({code})});
  const j=await r.json();
  const dt=((performance.now()-t0)/1000).toFixed(1);
  meta.textContent=j.cached?`cached · server ${j.elapsed_s}s · total ${dt}s`:`server ${j.elapsed_s}s · total ${dt}s`;
  out.className=j.exit_code===0?'ok':'err';
  out.textContent=(j.exit_code===0?'PASS':'FAIL (exit '+j.exit_code+')')+'\\n\\n'+(j.output||'(no output)');
 }catch(e){out.className='err';out.textContent='request failed: '+e}
}
</script></body></html>"""


def run_lean(code: str) -> dict:
    sha = hashlib.sha256(code.encode()).hexdigest()[:16]
    path = os.path.join(SCRATCH, sha + ".lean")
    os.makedirs(SCRATCH, exist_ok=True)
    if sha in CACHE:
        r = dict(CACHE[sha])
        r["cached"] = True
        return r
    with open(path, "w") as f:
        f.write(code if code.endswith("\n") else code + "\n")
    t0 = time.time()
    try:
        p = subprocess.run(
            ["lake", "env", "lean", path],
            cwd=HERE, capture_output=True, text=True, timeout=TIMEOUT,
        )
        out = (p.stdout + p.stderr).strip()
        code_out = p.returncode
    except subprocess.TimeoutExpired:
        out = f"TIMEOUT after {TIMEOUT}s"
        code_out = -1
    elapsed = round(time.time() - t0, 1)
    r = {"exit_code": code_out, "output": out, "elapsed_s": elapsed,
         "file": path, "cached": False}
    CACHE[sha] = r
    return r


TIMEOUT = 600


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, body, ctype="application/json"):
        data = body.encode() if isinstance(body, str) else body
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path == "/":
            self._send(200, INDEX_HTML, "text/html; charset=utf-8")
        elif self.path == "/api/health":
            self._send(200, json.dumps({
                "ok": True, "busy": BUSY._value == 0,
                "cache_entries": len(CACHE), "timeout_s": TIMEOUT,
                "cwd": HERE}))
        else:
            self._send(404, json.dumps({"error": "not found"}))

    def do_POST(self):
        if self.path != "/api/check":
            self._send(404, json.dumps({"error": "not found"}))
            return
        try:
            n = int(self.headers.get("Content-Length", 0))
            body = json.loads(self.rfile.read(n) or b"{}")
            code = body.get("code", "")
        except Exception as e:
            self._send(400, json.dumps({"error": f"bad request: {e}"}))
            return
        if not code.strip():
            self._send(400, json.dumps({"error": "empty code"}))
            return
        if not BUSY.acquire(blocking=False):
            self._send(429, json.dumps({
                "error": "busy — two elaborations already running; retry shortly"}))
            return
        try:
            self._send(200, json.dumps(run_lean(code)))
        finally:
            BUSY.release()

    def log_message(self, fmt, *args):
        pass


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=8642)
    ap.add_argument("--timeout", type=int, default=600)
    a = ap.parse_args()
    TIMEOUT = a.timeout
    srv = ThreadingHTTPServer((a.host, a.port), Handler)
    print(f"leanpad on http://{a.host}:{a.port}  (cwd={HERE}, timeout={TIMEOUT}s)")
    print("WARNING: executes arbitrary Lean code. localhost/tailnet only.")
    srv.serve_forever()
