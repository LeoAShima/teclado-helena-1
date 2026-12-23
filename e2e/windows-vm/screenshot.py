"""Saves what the Windows VM is showing to a file, through the QEMU monitor. Usage: screenshot.py FILE"""
import subprocess
import sys

subprocess.run(["docker", "exec", "windows", "bash", "-c",
    "exec 3<>/dev/tcp/127.0.0.1/7100; echo 'screendump /storage/screen.ppm' >&3; sleep 2; chmod 644 /storage/screen.ppm"], check=True)
subprocess.run(["convert", "storage/screen.ppm", sys.argv[1]], check=True)
