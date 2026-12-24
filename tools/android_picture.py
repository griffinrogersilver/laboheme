"""Does the game's view have the same shape as the phone's screen? If the system bars or black
bands take some of it, the two differ. Usage: android_picture.py <screenshot.png> <heartbeat.txt>"""
import re
import struct
import sys

w, h = struct.unpack(">II", open(sys.argv[1], "rb").read()[16:24])
seen = re.findall(r"view=\(([\d.]+), ([\d.]+)\)", open(sys.argv[2]).read())
print("screen", w, h, "view", seen[-1] if seen else None)
sys.exit(0 if seen and abs(float(seen[-1][0]) / float(seen[-1][1]) - w / h) < 0.02 else 1)
