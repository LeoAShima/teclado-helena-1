"""Saves what the Windows VM is showing to windows.png, through the QEMU monitor."""
import subprocess

subprocess.run(["docker", "exec", "windows", "bash", "-c",
    "exec 3<>/dev/tcp/127.0.0.1/7100; echo 'screendump /storage/screen.ppm' >&3; sleep 2; chmod 644 /storage/screen.ppm"], check=True)
subprocess.run(["convert", "storage/screen.ppm", "windows.png"], check=True)
