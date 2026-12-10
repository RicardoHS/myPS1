# Usado por "geninclude host.py" en kitty.conf: imprime kitty/hosts/<hostname>.conf si existe.
import os, socket
path = os.path.join(os.path.dirname(os.path.realpath(__file__)), "hosts", socket.gethostname() + ".conf")
if os.path.exists(path):
    print(open(path).read())
