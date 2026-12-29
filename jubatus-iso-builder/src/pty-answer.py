#!/usr/bin/python3
# Kullanım: jubatus-pty-answer "1,2,1,..." -- komut args   (terminal ister, soru sorar: sanki bir terminalmiş gibi cevap yazar)
import os, pty, select, sys, time
i = sys.argv.index("--"); answers = sys.argv[1].split(","); cmd = sys.argv[i + 1:]
pid, fd = pty.fork()
if pid == 0: os.execvp(cmd[0], cmd)
n = 0; last = time.time(); start = last
while time.time() - start < 120:
    r, _, _ = select.select([fd], [], [], 0.4)
    if r:
        try: d = os.read(fd, 4096)
        except OSError: break
        if not d: break
        sys.stdout.buffer.write(d); sys.stdout.flush(); last = time.time()
    elif n < len(answers) and time.time() - last > 0.4:
        os.write(fd, (answers[n] + "\n").encode()); n += 1; last = time.time()
_, st = os.waitpid(pid, 0); sys.exit(os.waitstatus_to_exitcode(st))
